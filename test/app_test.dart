import 'dart:io';
import 'dart:async';

import 'package:chabarkhi/models/note.dart';

import 'dart:ui' as ui;

import 'package:chabarkhi/data/note_repository.dart';
import 'package:chabarkhi/data/note_store.dart';
import 'package:chabarkhi/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late NoteRepository repository;
  late _TestStore store;
  late Directory directory;
  final boundary = GlobalKey();
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('chabarkhi-ui-');
    repository = NoteRepository(path: '${directory.path}/notes.db');
    store = _TestStore(repository);
    await store.initialize();
  });
  tearDown(() async {
    store.dispose();
    await repository.close();
    await directory.delete(recursive: true);
  });

  Future<void> launch(
    WidgetTester tester, {
    Size size = const Size(420, 900),
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: Chabarkhi(store: store),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    if (!const bool.fromEnvironment('CAPTURE_DESIGN')) return;
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final picture = await render.toImage(pixelRatio: 2);
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      final output = Directory('docs/screenshots');
      await output.create(recursive: true);
      await File('${output.path}/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
      picture.dispose();
    });
  }

  testWidgets('empty state and create/edit/autosave/back/search flow', (
    tester,
  ) async {
    await launch(tester);
    expect(find.text('Your first note'), findsOneWidget);
    await capture(tester, 'empty');
    await tester.tap(find.text('Your first note'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'A quiet morning',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Tea, a book, and a little breathing room.',
    );
    await tester.pump(const Duration(milliseconds: 800));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await capture(tester, 'editor');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('A quiet morning'), findsOneWidget);
    expect(
      store.notes.single.body,
      'Tea, a book, and a little breathing room.',
    );
    await tester.enterText(find.byType(TextField), 'not found');
    await tester.pumpAndSettle();
    expect(find.text('Nothing here just yet'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('A quiet morning'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sample collection, checklist, archive/undo and trash/restore', (
    tester,
  ) async {
    await tester.runAsync(store.addExamples);
    await launch(tester);
    expect(find.text('Pinned'), findsOneWidget);
    await capture(tester, 'phone');
    final checkbox = find.byIcon(Icons.check_box_outline_blank_rounded).first;
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(
      store.notes
          .firstWhere((e) => e.title == 'A slower Sunday')
          .completedCount,
      2,
    );
    final options = find.byTooltip('Note options').first;
    await tester.tap(options);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive').last);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('Note archived'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(store.notes.where((e) => e.archived), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tablet and dark layouts remain usable', (tester) async {
    await tester.runAsync(store.addExamples);
    await launch(tester, size: const Size(1200, 900));
    await capture(tester, 'tablet');
    expect(find.text('Only on this device'), findsOneWidget);
    await tester.runAsync(() => store.setAppearance('dark'));
    await tester.pumpAndSettle();
    await capture(tester, 'dark');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('large text and reduced motion fit a narrow phone', (
    tester,
  ) async {
    await tester.runAsync(store.addExamples);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await launch(tester, size: const Size(360, 800));
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('A little room for everything'));
    await tester.tap(find.text('A little room for everything'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(
      find.widgetWithText(TextField, 'A little room for everything'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('earlier versions can be previewed and restored in the editor', (
    tester,
  ) async {
    final first = await tester.runAsync(
      () => store.save(Note(title: 'A thought', body: 'First words')),
    );
    await tester.runAsync(
      () => store.save(first!.copyWith(body: 'Second words')),
    );
    await launch(tester);
    await tester.tap(find.text('A thought'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Earlier versions'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Version 1'));
    await tester.pumpAndSettle();
    expect(find.text('First words'), findsOneWidget);
    await tester.tap(find.text('Restore version'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'First words'), findsOneWidget);
    expect(store.notes.single.body, 'First words');
    expect(store.notes.single.version, 3);
    await tester.tap(find.byTooltip('Note color'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(store.notes.single.color, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a failed save retains text and blocks Back until retry succeeds',
    (tester) async {
      await launch(tester);
      store.failWrites = true;
      await tester.tap(find.text('Your first note'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Keep this safe');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Keep this safe'), findsOneWidget);
      expect(store.notes, isEmpty);
      store.failWrites = false;
      await tester.tap(find.text('Retry'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(store.notes.single.title, 'Keep this safe');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('typing during an in-flight save keeps one stream and all text', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Your first note'));
    await tester.pumpAndSettle();
    final gate = Completer<void>();
    store.writeGate = gate.future;
    await tester.enterText(find.byType(TextField).first, 'One note');
    await tester.pump(const Duration(milliseconds: 800));
    await tester.enterText(
      find.byType(TextField).at(1),
      'Text typed while saving',
    );
    store.writeGate = null;
    gate.complete();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pumpAndSettle();
    expect(store.notes.length, 1);
    expect(store.notes.single.body, 'Text typed while saving');
    expect(
      (await tester.runAsync(() => repository.history(store.notes.single.id!)))!
          .length,
      2,
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('trash, restore and permanent deletion remove the note history', (
    tester,
  ) async {
    final note = await tester.runAsync(
      () => store.save(Note(title: 'A private note')),
    );
    await launch(tester);
    Future<void> settleWrite() async {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Note options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to trash'));
    await settleWrite();
    await tester.tap(find.text('Trash').last);
    await tester.pumpAndSettle();
    expect(find.text('A private note'), findsOneWidget);
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore'));
    await settleWrite();
    expect(store.notes.single.trashed, isFalse);
    await tester.tap(find.text('Notes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to trash'));
    await settleWrite();
    await tester.tap(find.text('Trash').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete forever'));
    await tester.pumpAndSettle();
    expect(find.text('Delete forever?'), findsOneWidget);
    await tester.tap(find.text('Delete forever'));
    await settleWrite();
    expect(store.notes, isEmpty);
    expect(
      await tester.runAsync(() => repository.events.read(note!.id!)),
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox());
  });
}

class _TestStore extends NoteStore {
  _TestStore(super.repository);
  bool failWrites = false;
  Future<void>? writeGate;
  @override
  Future<Note> save(Note note) async {
    if (failWrites) throw const FileSystemException('Simulated disk failure');
    if (writeGate != null) await writeGate;
    return super.save(note);
  }
}
