import 'package:flutter/material.dart';

class TodoItem extends StatelessWidget {
  final Map<String, dynamic> todo;
  final void Function(bool?) onChanged;
  final VoidCallback onDismissed;

  const TodoItem({
    super.key,
    required this.todo,
    required this.onChanged,
    required this.onDismissed,
  });

  String _formatDate(String isoString) {
    final dateTime = DateTime.parse(isoString);
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return "$day/$month/$year $hour:$minute";
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(todo['title']),
      direction: DismissDirection.endToStart,
      background: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
      ),
      onDismissed: (_) => onDismissed(),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          activeColor: Colors.blueAccent,
          value: todo['completed'],
          onChanged: onChanged,
          title: Text(todo['title']),
          subtitle: Text(_formatDate(todo['createdAt'])),
        ),
      ),
    );
  }
}
