import 'package:flutter/material.dart';
import '../../core/services/storage_service.dart';

class CategoriesScreen extends StatefulWidget {
  final List<String> categories;
  final StorageService storage;
  final Function(List<String>) onUpdate;

  const CategoriesScreen({
    super.key,
    required this.categories,
    required this.storage,
    required this.onUpdate,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _controller = TextEditingController();
  late List<String> cats;

  @override
  void initState() {
    super.initState();
    cats = [...widget.categories];
  }

  void addCategory() {
    final cat = _controller.text.trim();
    if (cat.isNotEmpty && !cats.contains(cat)) {
      setState(() => cats.add(cat));
      widget.storage.saveCategories(cats);
      widget.onUpdate(cats);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(labelText: "New Category"),
                ),
              ),
            ),
            IconButton(icon: const Icon(Icons.add), onPressed: addCategory),
          ],
        ),
        Expanded(
          child: ListView.builder(
            itemCount: cats.length,
            itemBuilder: (_, i) => ListTile(title: Text(cats[i])),
          ),
        ),
      ],
    );
  }
}
