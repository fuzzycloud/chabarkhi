import 'package:flutter/foundation.dart';

import '../models/note.dart';
import 'note_repository.dart';

class NoteStore extends ChangeNotifier {
  NoteStore(this.repository);
  final NoteRepository repository;
  List<Note> _notes = [];
  List<Note> get notes => List.unmodifiable(_notes);
  bool loaded = false;
  String? error;
  String appearance = 'system';
  bool grid = true;

  Future<void> initialize() async {
    error = null;
    try {
      await repository.open();
      _notes = await repository.load();
      final settings = await repository.settings();
      appearance = settings['appearance'] ?? 'system';
      grid = settings['grid'] != 'false';
      loaded = true;
    } catch (_) {
      error = 'Your notes could not be opened. Try again.';
    }
    notifyListeners();
  }

  Future<Note> save(Note note) async {
    final saved = await repository.save(note);
    _notes = [..._notes.where((e) => e.id != saved.id), saved];
    notifyListeners();
    return saved;
  }

  Future<void> delete(Note note) async {
    await repository.delete(note);
    _notes = _notes.where((e) => e.id != note.id).toList();
    notifyListeners();
  }

  Future<void> setAppearance(String value) async {
    await repository.setSetting('appearance', value);
    appearance = value;
    notifyListeners();
  }

  Future<void> toggleLayout() async {
    await repository.setSetting('grid', (!grid).toString());
    grid = !grid;
    notifyListeners();
  }

  Future<void> addExamples() async {
    final examples = [
      Note(
        title: 'A little room for everything',
        color: 1,
        pinned: true,
        body: 'The big ideas. The small reminders. The things you don’t want to forget.\n\nMake a note, give it a color, and make it yours.',
      ),
      Note(
        title: 'A slower Sunday',
        color: 2,
        isList: true,
        pinned: true,
        items: [
          const CheckItem(
            id: 's1',
            text: 'Coffee without a screen',
            done: true,
          ),
          const CheckItem(id: 's2', text: 'A walk somewhere green'),
          const CheckItem(id: 's3', text: 'Pick up fresh flowers'),
        ],
      ),
      Note(
        title: 'Something to remember',
        color: 3,
        body: 'You don’t have to do it all today. Just the next small thing.',
      ),
      Note(
        title: 'Ideas for a rainy day',
        color: 4,
        body: 'Try a new soup recipe\nRearrange the bookshelf\nWrite a letter to an old friend\nFind a film with a good ending',
      ),
      Note(
        title: 'For the kitchen',
        color: 5,
        isList: true,
        items: [
          const CheckItem(id: 'k1', text: 'Oat milk'),
          const CheckItem(id: 'k2', text: 'Sourdough bread'),
          const CheckItem(id: 'k3', text: 'Something seasonal', done: true),
        ],
      ),
      Note(
        title: 'Entirely yours',
        body: 'No accounts. No cloud. No tracking.\n\nYour notes stay on this device, even when the internet doesn’t. These sample notes are yours to edit or delete.',
      ),
    ];
    for (final note in examples) {
      await save(note);
    }
  }
}
