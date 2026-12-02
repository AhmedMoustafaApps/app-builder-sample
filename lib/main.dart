import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final raw = await rootBundle.loadString('assets/app.json');
  runApp(BuiltApp(app: jsonDecode(raw) as Map<String, dynamic>));
}

Color hex(String? h, Color d) {
  if (h == null || !h.startsWith('#') || h.length != 7) return d;
  return Color(int.parse('FF${h.substring(1)}', radix: 16));
}

class BuiltApp extends StatelessWidget {
  const BuiltApp({super.key, required this.app});
  final Map<String, dynamic> app;

  @override
  Widget build(BuildContext context) {
    final brand = hex(app['color'] as String?, const Color(0xFF3B2A20));
    return MaterialApp(
      title: app['name'] as String,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: brand, useMaterial3: true),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Root(app: app),
    );
  }
}

class Root extends StatefulWidget {
  const Root({super.key, required this.app});
  final Map<String, dynamic> app;
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  late String cur;

  List<dynamic> get screens => widget.app['screens'] as List<dynamic>;
  List<dynamic> get tabs => (widget.app['tabs'] as List<dynamic>?) ?? [];

  @override
  void initState() {
    super.initState();
    cur = (screens.first as Map<String, dynamic>)['id'] as String;
  }

  void go(String? id) {
    if (id == null) return;
    if (screens.any((s) => (s as Map<String, dynamic>)['id'] == id)) {
      setState(() => cur = id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = screens.firstWhere(
      (s) => (s as Map<String, dynamic>)['id'] == cur,
      orElse: () => screens.first,
    ) as Map<String, dynamic>;
    final brand = hex(widget.app['color'] as String?, const Color(0xFF3B2A20));
    final showTabs = screen['tabs'] == true && tabs.length >= 2;
    int index = 0;
    for (var i = 0; i < tabs.length; i++) {
      if ((tabs[i] as Map<String, dynamic>)['screen'] == cur) {
        index = i;
        break;
      }
    }
    final elements = (screen['elements'] as List<dynamic>);
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F3),
      appBar: AppBar(
        title: Text(screen['name'] as String),
        backgroundColor: brand,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          for (final e in elements)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: buildElement(e as Map<String, dynamic>, brand),
            ),
        ],
      ),
      bottomNavigationBar: showTabs
          ? BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: index,
              selectedItemColor: brand,
              onTap: (i) => go((tabs[i] as Map<String, dynamic>)['screen'] as String?),
              items: [
                for (final t in tabs)
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.circle_outlined),
                    activeIcon: const Icon(Icons.circle),
                    label: (t as Map<String, dynamic>)['label'] as String,
                  ),
              ],
            )
          : null,
    );
  }

  VoidCallback? action(Map<String, dynamic> e) {
    if (e['action'] == 'screen') {
      return () => go(e['target'] as String?);
    }
    return null;
  }

  Widget buildElement(Map<String, dynamic> e, Color brand) {
    final type = e['type'] as String;
    final title = (e['title'] ?? '') as String;
    final subtitle = (e['subtitle'] ?? '') as String;
    final items = ((e['items'] ?? []) as List<dynamic>).map((x) => x.toString()).toList();
    final bg = hex(e['bg'] as String?, Colors.transparent);
    final radius = ((e['radius'] ?? 12) as num).toDouble();
    final pad = ((e['padding'] ?? 16) as num).toDouble();
    switch (type) {
      case 'text':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(color: Colors.black54)),
          ],
        );
      case 'button':
        return Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: bg == Colors.transparent ? brand : bg),
            onPressed: action(e) ?? () {},
            child: Text(title),
          ),
        );
      case 'search':
        return TextField(
          decoration: InputDecoration(
            hintText: title,
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white,
          ),
        );
      case 'banner':
        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: bg == Colors.transparent ? brand : bg,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.white70)),
              if (action(e) != null) ...[
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC58443)),
                  onPressed: action(e),
                  child: const Text('اطلب الآن'),
                ),
              ],
            ],
          ),
        );
      case 'chips':
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final i in items) Chip(label: Text(i), backgroundColor: Colors.white)],
        );
      case 'grid':
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.05,
          children: [
            for (final i in items)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEEE5D8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8DCCB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(i.split('|').first, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(i.contains('|') ? i.split('|').last : '', style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
          ],
        );
      case 'list':
        return Column(
          children: [
            for (final i in items)
              Card(
                color: Colors.white,
                child: ListTile(title: Text(i), trailing: const Icon(Icons.chevron_left)),
              ),
          ],
        );
      case 'card':
        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: bg == Colors.transparent ? Colors.white : bg,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: const Color(0xFFEEE5D8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(subtitle),
            ],
          ),
        );
      case 'image':
        return Container(
          height: 140,
          decoration: BoxDecoration(
            color: bg == Colors.transparent ? const Color(0xFFE8DCCB) : bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Icon(Icons.image_outlined, size: 40)),
        );
      default:
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC9BFAE)),
          ),
          child: Center(child: Text(title)),
        );
    }
  }
}
