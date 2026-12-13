import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/note_store.dart';
import 'event_sourcing/event_store.dart';
import 'models/note.dart';
import 'theme.dart';

class NoteEditor extends StatefulWidget {
  const NoteEditor({
    super.key,
    required this.store,
    this.note,
    this.isList = false,
  });
  final NoteStore store;
  final Note? note;
  final bool isList;
  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> with WidgetsBindingObserver {
  late Note _note;
  late final TextEditingController _title;
  late final TextEditingController _body;
  Timer? _debounce;
  Future<bool>? _flushing;
  int _revision = 0, _savedRevision = 0;
  bool _saving = false, _allowPop = false, _restoring = false;
  String? _error;
  bool _closing = false;
  String? _focusItemId;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _note = widget.note ?? Note(isList: widget.isList);
    _title = TextEditingController(text: _note.title)..addListener(_changed);
    _body = TextEditingController(text: _note.body)..addListener(_changed);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_flush());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _scroll.dispose();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _changed() {
    if (_restoring) return;
    _debounce?.cancel();
    setState(() {
      _revision++;
      _error = null;
    });
    _debounce = Timer(
      const Duration(milliseconds: 750),
      () => unawaited(_flush()),
    );
  }

  Note _draft() => _note.copyWith(title: _title.text, body: _body.text);

  Future<bool> _flush() {
    _debounce?.cancel();
    if (_flushing != null) return _flushing!;
    final completer = Completer<bool>();
    _flushing = completer.future;
    () async {
      var success = true;
      if (mounted) setState(() => _saving = true);
      try {
        while (_savedRevision < _revision) {
          final revision = _revision;
          final draft = _draft();
          if (draft.isEmpty && draft.id == null) {
            _savedRevision = revision;
            break;
          }
          final saved = await widget.store.save(draft);
          // Keep edits made during the write, while accepting the new ID/version.
          _note = _note.copyWith(
            id: saved.id,
            version: saved.version,
            updatedAt: saved.updatedAt,
          );
          _savedRevision = revision;
        }
        _error = null;
      } catch (error) {
        success = false;
        _error = error is VersionConflict
            ? 'This note changed elsewhere. Keep this screen open and copy your text before reopening it.'
            : 'Could not save to this device. Your changes are still here. Try again.';
      } finally {
        _flushing = null;
        if (mounted) setState(() => _saving = false);
        completer.complete(success);
      }
    }();
    return completer.future;
  }

  Future<void> _finish() async {
    if (_closing) return;
    _closing = true;
    if (!await _flush() || !mounted) {
      _closing = false;
      return;
    }
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.pop(context);
  }

  void _addItem() {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _focusItemId = id;
    setState(
      () => _note = _note.copyWith(
        items: [
          ..._note.items,
          CheckItem(id: id, text: ''),
        ],
      ),
    );
    _changed();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = _scroll.position.maxScrollExtent;
      final duration = motionDuration(context);
      if (duration == Duration.zero) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _changeItem(CheckItem item) {
    setState(
      () => _note = _note.copyWith(
        items: _note.items.map((e) => e.id == item.id ? item : e).toList(),
      ),
    );
    _changed();
  }

  Future<void> _colors() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A color for this thought',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < paperNames.length; i++)
                    Tooltip(
                      message: paperNames[i],
                      child: Semantics(
                        button: true,
                        selected: _note.color == i,
                        label: paperNames[i],
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context, i),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: paperColor(context, i),
                              border: Border.all(
                                width: _note.color == i ? 2 : 1,
                                color: _note.color == i
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                          .colorScheme
                                          .outlineVariant,
                              ),
                            ),
                            child: _note.color == i
                                ? const Icon(Icons.check_rounded, size: 21)
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _note = _note.copyWith(color: selected));
      _changed();
    }
  }

  Future<void> _history() async {
    if (!await _flush() || !mounted || _note.id == null) return;
    final history = widget.store.repository.history(_note.id!);
    final restored = await showModalBottomSheet<Note>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        minChildSize: .4,
        maxChildSize: .9,
        builder: (context, scroll) => FutureBuilder<List<Note>>(
          future: history,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Could not open earlier versions. Please try again.',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final versions = snapshot.data!;
            return ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              itemCount: versions.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Earlier versions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'A little peace of mind. Tap a version to preview it.',
                        ),
                      ],
                    ),
                  );
                }
                final past = versions[index - 1];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: paperColor(context, past.color),
                    child: Icon(
                      index == 1 ? Icons.check_rounded : Icons.history_rounded,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    index == 1 ? 'Current version' : 'Version ${past.version}',
                  ),
                  subtitle: Text(
                    '${_timestamp(past.updatedAt)}\n${past.displayTitle}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: index == 1
                      ? null
                      : () async {
                          final yes = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(past.displayTitle),
                              content: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (past.body.isNotEmpty) Text(past.body),
                                    for (final item in past.items)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          '${item.done ? '☑' : '☐'} ${item.text}',
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Restore version'),
                                ),
                              ],
                            ),
                          );
                          if (yes == true && context.mounted) {
                            Navigator.pop(context, past);
                          }
                        },
                );
              },
            );
          },
        ),
      ),
    );
    if (restored != null && mounted) {
      _restoring = true;
      _note = _note.copyWith(
        title: restored.title,
        body: restored.body,
        isList: restored.isList,
        items: restored.items,
        color: restored.color,
      );
      _title.text = restored.title;
      _body.text = restored.body;
      _restoring = false;
      _changed();
      await _flush();
    }
  }

  String _timestamp(DateTime date) =>
      '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final readOnly = _note.trashed;
    final color = paperColor(context, _note.color);
    final colors = Theme.of(context).colorScheme;
    return PopScope<void>(
      canPop: _allowPop || (_savedRevision == _revision && !_saving),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_finish());
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: HeroMode(
              enabled: !MediaQuery.disableAnimationsOf(context),
              child: Hero(
                tag: 'note-${_note.id ?? 'draft'}',
                child: Material(color: color),
              ),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: color,
              leading: IconButton(
                tooltip: 'Save and go back',
                onPressed: _finish,
                icon: Icon(
                  Theme.of(context).platform == TargetPlatform.iOS
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.arrow_back_rounded,
                ),
              ),
              title: Text(
                readOnly
                    ? 'In trash'
                    : _note.isList
                    ? 'Checklist'
                    : 'Note',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              actions: [
                if (!readOnly)
                  IconButton(
                    tooltip: _note.pinned ? 'Unpin' : 'Pin to top',
                    icon: Icon(
                      _note.pinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 22,
                    ),
                    onPressed: () {
                      setState(
                        () => _note = _note.copyWith(pinned: !_note.pinned),
                      );
                      _changed();
                    },
                  ),
                TextButton(onPressed: _finish, child: const Text('Done')),
                const SizedBox(width: 8),
              ],
            ),
            body: Column(
              children: [
                if (_error != null)
                  MaterialBanner(
                    content: Text(_error!),
                    actions: [
                      TextButton(onPressed: _flush, child: const Text('Retry')),
                    ],
                  ),
                if (readOnly)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Restore this note from Trash to edit it.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: CustomScrollView(
                        controller: _scroll,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(28, 20, 28, 12),
                            sliver: SliverToBoxAdapter(
                              child: TextField(
                                controller: _title,
                                readOnly: readOnly,
                                autofocus: widget.note == null,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                maxLines: null,
                                style: Theme.of(context).textTheme.headlineLarge
                                    ?.copyWith(
                                      fontSize: 30,
                                      letterSpacing: -.9,
                                    ),
                                decoration: InputDecoration(
                                  hintText: 'Title',
                                  hintStyle: TextStyle(
                                    color: colors.onSurfaceVariant.withValues(
                                      alpha: .6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            sliver: SliverToBoxAdapter(
                              child: TextField(
                                controller: _body,
                                readOnly: readOnly,
                                maxLines: null,
                                minLines: _note.isList ? 1 : 10,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                style: TextStyle(
                                  fontSize: 17,
                                  height: 1.75,
                                  color: colors.onSurface,
                                ),
                                decoration: InputDecoration(
                                  hintText: _note.isList
                                      ? 'A little context, if you like…'
                                      : 'Let your thoughts land here…',
                                  hintStyle: TextStyle(
                                    color: colors.onSurfaceVariant.withValues(
                                      alpha: .7,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_note.isList)
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                16,
                                12,
                                16,
                              ),
                              sliver: SliverList.builder(
                                itemCount: _note.items.length,
                                itemBuilder: (context, index) {
                                  final item = _note.items[index];
                                  return _ChecklistInput(
                                    key: ValueKey(item.id),
                                    autofocus: item.id == _focusItemId,
                                    item: item,
                                    readOnly: readOnly,
                                    onChanged: _changeItem,
                                    onSubmit: _addItem,
                                    onRemove: () {
                                      setState(
                                        () => _note = _note.copyWith(
                                          items: _note.items
                                              .where((e) => e.id != item.id)
                                              .toList(),
                                        ),
                                      );
                                      _changed();
                                    },
                                  );
                                },
                              ),
                            ),
                          if (_note.isList && !readOnly)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: _addItem,
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Add an item'),
                                  ),
                                ),
                              ),
                            ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                28,
                                28,
                                28,
                                80,
                              ),
                              child: Text(
                                _note.id == null
                                    ? 'Just for you. Only on this device.'
                                    : 'Edited ${_timestamp(_note.updatedAt)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Container(
                color: color,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    if (!readOnly) ...[
                      IconButton(
                        tooltip: 'Note color',
                        onPressed: _colors,
                        icon: const Icon(Icons.palette_outlined),
                      ),
                      IconButton(
                        tooltip: _note.isList
                            ? 'Hide checklist'
                            : 'Add checklist',
                        onPressed: () {
                          setState(
                            () => _note = _note.copyWith(isList: !_note.isList),
                          );
                          _changed();
                        },
                        icon: Icon(
                          _note.isList
                              ? Icons.notes_rounded
                              : Icons.checklist_rounded,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Earlier versions',
                        onPressed: _note.id == null ? null : _history,
                        icon: const Icon(Icons.history_rounded),
                      ),
                    ],
                    const Spacer(),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: motionDuration(context, 160),
                        child: Text(
                          _error != null
                              ? 'Not saved'
                              : _saving
                              ? 'Saving…'
                              : _savedRevision < _revision
                              ? 'Editing…'
                              : _note.id == null
                              ? 'Private draft'
                              : 'Saved on device',
                          key: ValueKey(
                            '$_saving-$_savedRevision-$_revision-$_error',
                          ),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 11,
                            color: _error != null
                                ? colors.error
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _error != null
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 16,
                      color: _error != null ? colors.error : colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistInput extends StatefulWidget {
  const _ChecklistInput({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onSubmit,
    required this.onRemove,
    required this.readOnly,
    this.autofocus = false,
  });
  final CheckItem item;
  final ValueChanged<CheckItem> onChanged;
  final VoidCallback onSubmit, onRemove;
  final bool readOnly;
  final bool autofocus;
  @override
  State<_ChecklistInput> createState() => _ChecklistInputState();
}

class _ChecklistInputState extends State<_ChecklistInput> {
  final _focus = FocusNode();
  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  late final _controller = TextEditingController(text: widget.item.text);
  @override
  void didUpdateWidget(covariant _ChecklistInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.item.text) {
      _controller.text = widget.item.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        label: 'Complete ${widget.item.text}',
        child: Checkbox(
          value: widget.item.done,
          onChanged: widget.readOnly
              ? null
              : (value) {
                  HapticFeedback.selectionClick();
                  widget.onChanged(widget.item.copyWith(done: value));
                },
        ),
      ),
      Expanded(
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          readOnly: widget.readOnly,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => widget.onSubmit(),
          onChanged: (value) =>
              widget.onChanged(widget.item.copyWith(text: value)),
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: widget.item.done
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : null,
            decoration: widget.item.done ? TextDecoration.lineThrough : null,
          ),
          decoration: const InputDecoration(
            hintText: 'List item',
            contentPadding: EdgeInsets.symmetric(vertical: 13),
          ),
        ),
      ),
      if (!widget.readOnly)
        IconButton(
          tooltip: 'Remove item',
          onPressed: widget.onRemove,
          icon: const Icon(Icons.close_rounded, size: 18),
        ),
    ],
  );
}
