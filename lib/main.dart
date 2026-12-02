import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final raw = await rootBundle.loadString('assets/app.config.json');
  final cfg = jsonDecode(raw) as Map<String, dynamic>;
  runApp(BuiltApp(cfg: cfg));
}

class BuiltApp extends StatelessWidget {
  const BuiltApp({super.key, required this.cfg});
  final Map<String, dynamic> cfg;

  @override
  Widget build(BuildContext context) {
    final hex = (cfg['color'] as String).replaceFirst('#', '');
    final color = Color(int.parse('FF$hex', radix: 16));
    final template = cfg['template'] as String;
    Widget body;
    if (template == 'todo') {
      body = const TodoPage();
    } else if (template == 'notes') {
      body = const NotesPage();
    } else {
      body = const CounterPage();
    }
    final name = cfg['name'] as String;
    final icon = cfg['icon'] as String;
    final welcome = cfg['welcome'] as String;
    return MaterialApp(
      title: name,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: color, useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(
          title: Text('$icon $name'),
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(welcome),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});
  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int n = 0;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$n', style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(onPressed: () => setState(() => n--), child: const Text('-')),
              const SizedBox(width: 12),
              FilledButton(onPressed: () => setState(() => n++), child: const Text('+')),
            ],
          ),
        ],
      ),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});
  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final controller = TextEditingController();
  List<String> items = [];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      setState(() => items = p.getStringList('todo') ?? []);
    });
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('todo', items);
  }

  void add() {
    final t = controller.text.trim();
    if (t.isEmpty) return;
    setState(() => items.add(t));
    controller.clear();
    save();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'New task'),
                  onSubmitted: (_) => add(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: add, child: const Text('Add')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(items[i]),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  setState(() => items.removeAt(i));
                  save();
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      controller.text = p.getString('note') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: controller,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        decoration: const InputDecoration(hintText: 'Write here...', border: OutlineInputBorder()),
        onChanged: (v) async {
          final p = await SharedPreferences.getInstance();
          await p.setString('note', v);
        },
      ),
    );
  }
}
