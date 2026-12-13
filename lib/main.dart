import 'package:material_ui/material_ui.dart';

import 'Home.dart';
import 'new_note.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Chabarkhi());
}

class Chabarkhi extends StatelessWidget {
  const Chabarkhi({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Chabarkhi',
    routes: {
      '/NewNotes': (context) => const NewNotes(),
      '/Home': (context) => const HomeScreen(),
    },
    home: const HomeScreen(),
  );
}
