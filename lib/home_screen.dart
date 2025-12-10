import 'package:flutter/material.dart';
import 'db.dart';
import 'note.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    notes = await NotesDatabase.instance.readAllNotes();
    setState(() {});
  }

  Future<void> addNote() async {
    if (_formKey.currentState!.validate()) {
      final newNote = Note(
        text: noteController.text,
        date: DateTime.now().toString().substring(0, 16),
      );

      await NotesDatabase.instance.create(newNote);
      noteController.clear();
      await loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Нотатки SQLite")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: TextFormField(
                controller: noteController,
                decoration: const InputDecoration(
                  labelText: "Введіть нотатку",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Нотатка не може бути порожньою";
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: addNote,
              child: const Text("Добавити нотатку"),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, i) {
                  final note = notes[i];
                  return Card(
                    child: ListTile(
                      title: Text(note.text),
                      subtitle: Text(note.date),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
