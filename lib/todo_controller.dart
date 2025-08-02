import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class TodoController {
  List<Map<String, dynamic>> _todoList = [];
  List<Map<String, dynamic>> get todoList => _todoList;

  late Map<String, dynamic> _lastRemoved;
  late int _lastRemovedPos;

  void addTodo(String text) {
    _todoList.add({
      'title': text,
      'completed': false,
      'createdAt': DateTime.now().toString(),
    });
    _sortTodoList();
    _saveData();
  }

  void toggleCompleted(int index, bool? value) {
    _todoList[index]['completed'] = value;
    _sortTodoList();
    _saveData();
  }

  void removeTodo(int index, BuildContext context) {
    _lastRemoved = Map.from(_todoList[index]);
    _lastRemovedPos = index;
    _todoList.removeAt(index);
    _saveData();

    final snack = SnackBar(
      content: Text("Tarefa \"${_lastRemoved["title"]}\" removida!"),
      action: SnackBarAction(
        label: "Desfazer",
        onPressed: () {
          _todoList.insert(_lastRemovedPos, _lastRemoved);
        },
      ),
      duration: const Duration(seconds: 2),
    );

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(snack);
  }

  Future<void> loadData() async {
    final data = await _readData();
    if (data != null) {
      _todoList = List<Map<String, dynamic>>.from(json.decode(data));
      _sortTodoList();
    }
  }

  void _sortTodoList() {
    _todoList.sort((a, b) {
      if (a['completed'] != b['completed']) {
        return a['completed'] ? 1 : -1;
      }
      return a['createdAt'].compareTo(b['createdAt']);
    });
  }

  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/data.json');
  }

  Future<File> _saveData() async {
    String data = json.encode(_todoList);
    final file = await _getFile();
    return file.writeAsString(data);
  }

  Future<String?> _readData() async {
    try {
      final file = await _getFile();
      return await file.readAsString();
    } catch (e) {
      return null;
    }
  }
}
