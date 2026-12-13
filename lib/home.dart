import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'data/note_store.dart';
import 'models/note.dart';
import 'note_editor.dart';
import 'widgets/note_card.dart';
import 'widgets/paper_mark.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});
  final NoteStore store;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _destination = 0;
  int _filter = 0;
  final _search = TextEditingController();
  bool _addingExamples = false;
  static const _titles = ['Your notes', 'Archive', 'Trash'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _edit([Note? note, bool isList = false]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            NoteEditor(store: widget.store, note: note, isList: isList),
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save that change. Please try again.'),
          ),
        );
      }
    }
  }

  Future<void> _act(Note note, NoteAction action) async {
    if (action == NoteAction.delete) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete forever?'),
          content: const Text(
            'This removes the note and all of its earlier versions from this device. It cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep in trash'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete forever'),
            ),
          ],
        ),
      );
      if (yes == true) await _run(() => widget.store.delete(note));
      return;
    }
    final updated = switch (action) {
      NoteAction.pin => note.copyWith(pinned: !note.pinned),
      NoteAction.archive => note.copyWith(archived: !note.archived),
      NoteAction.trash => note.copyWith(trashed: true),
      NoteAction.restore => note.copyWith(trashed: false, archived: false),
      NoteAction.delete => note,
    };
    await _run(() async {
      final saved = await widget.store.save(updated);
      if (!mounted || action == NoteAction.pin) return;
      final message = switch (action) {
        NoteAction.archive =>
          note.archived ? 'Moved to notes' : 'Note archived',
        NoteAction.trash => 'Moved to trash',
        _ => 'Note restored',
      };
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _run(() async {
              // Only reverse this action; preserve any content edited since then.
              final current = widget.store.notes.firstWhere(
                (e) => e.id == saved.id,
              );
              await widget.store.save(
                current.copyWith(
                  archived: note.archived,
                  trashed: note.trashed,
                ),
              );
            }),
          ),
        ),
      );
    });
  }

  void _privacy() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.shield_outlined),
      title: const Text('A space that stays yours'),
      content: const SingleChildScrollView(
        child: Text(
          'Your notes and their earlier versions are stored only on this device. '
          'No account, analytics, advertising, or cloud sync. Even the font is included in the app.\n\n'
          'App data is excluded from automatic backups. Your device protects the files; '
          'the app does not add a separate encryption password.\n\n'
          'Deleting a note forever also removes its version history. '
          'Uninstalling the app removes your notes. There is no cloud copy to restore.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Got it'),
        ),
      ],
    ),
  );

  void _appearance() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Make yourself at home',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            for (final mode in [
              ('system', 'Follow device', Icons.brightness_auto_outlined),
              ('light', 'Light', Icons.light_mode_outlined),
              ('dark', 'Dark', Icons.dark_mode_outlined),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(mode.$3),
                title: Text(mode.$2),
                trailing: widget.store.appearance == mode.$1
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  _run(() => widget.store.setAppearance(mode.$1));
                },
              ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Privacy & storage'),
              onTap: () {
                Navigator.pop(context);
                _privacy();
              },
            ),
          ],
        ),
      ),
    ),
  );

  List<Note> _visibleNotes() {
    final query = _search.text.trim().toLowerCase();
    final notes = widget.store.notes
        .where(
          (note) =>
              (_destination == 2
                  ? note.trashed
                  : !note.trashed && note.archived == (_destination == 1)) &&
              (_filter == 0 || note.isList == (_filter == 2)) &&
              note.searchableText.contains(query),
        )
        .toList();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Row(
              children: [
                if (wide) _sidebar(),
                Expanded(
                  child: Column(
                    children: [
                      _topBar(wide),
                      Expanded(child: _collection()),
                      if (_destination != 2) _captureBar(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _destination,
                  onDestinationSelected: _navigate,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.notes_rounded),
                      selectedIcon: Icon(Icons.sticky_note_2_rounded),
                      label: 'Notes',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.archive_outlined),
                      selectedIcon: Icon(Icons.archive_rounded),
                      label: 'Archive',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.delete_outline_rounded),
                      selectedIcon: Icon(Icons.delete_rounded),
                      label: 'Trash',
                    ),
                  ],
                ),
        );
      },
    ),
  );

  void _navigate(int index) => setState(() {
    _destination = index;
    _search.clear();
    _filter = 0;
  });

  Widget _sidebar() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 224,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: colors.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
      child: Column(
        children: [
          const Row(
            children: [
              PaperMark(),
              SizedBox(width: 10),
              Text(
                'Chabarkhi',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 50),
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                selected: _destination == i,
                selectedTileColor: colors.primary.withValues(alpha: .09),
                leading: Icon(
                  [
                    Icons.notes_rounded,
                    Icons.archive_outlined,
                    Icons.delete_outline_rounded,
                  ][i],
                ),
                title: Text(i == 0 ? 'Notes' : _titles[i]),
                onTap: () => _navigate(i),
              ),
            ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.shield_outlined, size: 20),
            title: const Text(
              'Only on this device',
              style: TextStyle(fontSize: 12),
            ),
            onTap: _privacy,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ],
      ),
    );
  }

  Widget _topBar(bool wide) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 14, 16, 8),
    child: Row(
      children: [
        if (!wide) ...[
          const PaperMark(size: 30),
          const SizedBox(width: 10),
          const Text(
            'Chabarkhi',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -.5,
            ),
          ),
        ],
        const Spacer(),
        if (wide || MediaQuery.sizeOf(context).width > 375)
          IconButton(
            tooltip: 'Privacy & storage',
            onPressed: _privacy,
            icon: const Icon(Icons.shield_outlined, size: 21),
          ),
        IconButton(
          tooltip: 'Appearance',
          onPressed: _appearance,
          icon: const Icon(Icons.contrast_rounded, size: 22),
        ),
      ],
    ),
  );

  Widget _collection() => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = !widget.store.grid || scale > 1.4
          ? 1
          : math.max(1, math.min(4, (constraints.maxWidth / 185).floor()));
      final notes = _visibleNotes();
      final pinned = notes.where((e) => e.pinned).toList();
      final others = notes.where((e) => !e.pinned).toList();
      final groups = <(String, List<Note>)>[];
      void group(String title, List<Note> list) {
        if (list.isNotEmpty) groups.add((title, list));
      }

      if (_destination == 0 && pinned.isNotEmpty) {
        group('Pinned', pinned);
        group('Everything else', others);
      } else {
        group(
          _search.text.isNotEmpty
              ? 'Results'
              : _destination == 0
              ? 'All notes'
              : _titles[_destination],
          notes,
        );
      }
      final colors = Theme.of(context).colorScheme;
      return CustomScrollView(
        key: PageStorageKey('collection-$_destination'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _titles[_destination],
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _destination == 0
                        ? 'A little space for a busy mind.'
                        : _destination == 1
                        ? 'Out of the way. Still close by.'
                        : 'A second chance for your notes.',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search your notes',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => setState(_search.clear),
                            ),
                      filled: true,
                      fillColor: colors.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 17,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0; i < 3; i++)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(['All', 'Notes', 'Lists'][i]),
                                    selected: _filter == i,
                                    showCheckmark: false,
                                    onSelected: (_) =>
                                        setState(() => _filter = i),
                                    avatar: i == 2
                                        ? const Icon(
                                            Icons.checklist_rounded,
                                            size: 17,
                                          )
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: widget.store.grid ? 'List view' : 'Grid view',
                        onPressed: () => _run(widget.store.toggleLayout),
                        icon: Icon(
                          widget.store.grid
                              ? Icons.view_agenda_outlined
                              : Icons.grid_view_rounded,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                  if (_destination == 2)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Notes stay here until you delete them forever.',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          if (widget.store.error != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _message(
                Icons.folder_off_outlined,
                'Your notes couldn’t be opened',
                widget.store.error!,
                FilledButton(
                  onPressed: widget.store.initialize,
                  child: const Text('Try again'),
                ),
              ),
            )
          else if (!widget.store.loaded)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (notes.isEmpty)
            SliverFillRemaining(hasScrollBody: false, child: _empty())
          else
            for (final group in groups) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    group.$1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                sliver: SliverMasonryGrid.count(
                  crossAxisCount: columns,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childCount: group.$2.length,
                  itemBuilder: (context, index) {
                    final note = group.$2[index];
                    return NoteCard(
                      key: ValueKey(note.id),
                      note: note,
                      onOpen: () => _edit(note),
                      onAction: (action) => _act(note, action),
                      onToggle: (item) => _run(() async {
                        await widget.store.save(
                          note.copyWith(
                            items: note.items
                                .map(
                                  (e) => e.id == item.id
                                      ? e.copyWith(done: !e.done)
                                      : e,
                                )
                                .toList(),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
            ],
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      );
    },
  );

  Widget _empty() {
    final searching = _search.text.isNotEmpty || _filter != 0;
    if (searching) {
      return _message(
        Icons.search_off_rounded,
        'Nothing here just yet',
        'Try a different search or show all note types.',
        TextButton(
          onPressed: () => setState(() {
            _search.clear();
            _filter = 0;
          }),
          child: const Text('Clear filters'),
        ),
      );
    }
    if (_destination != 0) {
      return _message(
        _destination == 1
            ? Icons.archive_outlined
            : Icons.delete_outline_rounded,
        _destination == 1 ? 'A little breathing room' : 'Nothing in the bin',
        _destination == 1
            ? 'Archived notes will wait for you here.'
            : 'Notes you move to trash will appear here.',
        null,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const PaperIllustration(),
          const SizedBox(height: 8),
          Text(
            'Good things start\nwith a little note.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontSize: 27, height: 1.25),
          ),
          const SizedBox(height: 14),
          Text(
            'A thought, a plan, a list for later.\nGive it a home right here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Your first note'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _addingExamples
                ? null
                : () async {
                    setState(() => _addingExamples = true);
                    await _run(widget.store.addExamples);
                    if (mounted) setState(() => _addingExamples = false);
                  },
            child: Text(
              _addingExamples
                  ? 'Adding sample notes…'
                  : 'Explore with sample notes',
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(IconData icon, String title, String detail, Widget? action) =>
      Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      );

  Widget _captureBar() => SafeArea(
    top: false,
    bottom: MediaQuery.sizeOf(context).width >= 900,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _edit(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                const Icon(Icons.edit_note_rounded, size: 27),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Take a note…',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton.filled(
                  tooltip: 'New checklist',
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  onPressed: () => _edit(null, true),
                  icon: const Icon(Icons.checklist_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
