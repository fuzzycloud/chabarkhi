import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/note_repository.dart';
import 'data/note_store.dart';
import 'home.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Chabarkhi(store: NoteStore(NoteRepository())));
}

class Chabarkhi extends StatefulWidget {
  const Chabarkhi({super.key, required this.store});
  final NoteStore store;
  @override
  State<Chabarkhi> createState() => _ChabarkhiState();
}

class _ChabarkhiState extends State<Chabarkhi> {
  String _appearance = 'system';
  @override
  void initState() {
    super.initState();
    _appearance = widget.store.appearance;
    widget.store.addListener(_onPreferences);
    if (!widget.store.loaded) unawaited(widget.store.initialize());
  }

  void _onPreferences() {
    if (_appearance != widget.store.appearance) {
      setState(() => _appearance = widget.store.appearance);
    }
  }

  @override
  void dispose() {
    widget.store.removeListener(_onPreferences);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Chabarkhi',
    debugShowCheckedModeBanner: false,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    themeMode: switch (_appearance) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    },
    home: HomeScreen(store: widget.store),
  );
}
