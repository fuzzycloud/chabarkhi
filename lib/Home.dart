// ignore_for_file: file_names
import 'package:material_ui/material_ui.dart';

import 'note_type_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> _notes = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final provider = TodoProvider();
    try {
      await provider.open();
      try {
        final notes = await provider.getTodos();
        if (mounted) {
          setState(() {
            _notes = notes;
            _error = null;
          });
        }
      } finally {
        await provider.close();
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load your notes.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Chabarkhi'),
      centerTitle: true,
      actions: [
        IconButton(
          tooltip: 'Refresh notes',
          icon: const Icon(Icons.refresh),
          onPressed: _fetchData,
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () async {
        await Navigator.of(context).pushNamed('/NewNotes');
        if (mounted) await _fetchData();
      },
      child: const Icon(Icons.add),
    ),
    body: _error != null
        ? Center(child: Text(_error!))
        : ListView.builder(
            itemCount: _notes.length,
            itemBuilder: (context, index) =>
                ListTile(title: Text(_notes[index].title)),
          ),
  );
}
