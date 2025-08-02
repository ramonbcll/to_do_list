import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(MaterialApp(home: MyApp(), debugShowCheckedModeBanner: false));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final todoTextController = TextEditingController();
  List<Map<String, dynamic>> _todoList = [];

  late Map<String, dynamic> _lastRemoved;
  late int _lastRemovedPos;

  @override
  void initState() {
    super.initState();

    _readData().then((data) {
      setState(() {
        _todoList = List<Map<String, dynamic>>.from(json.decode(data!));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: _buildAppBar(),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildInputRow(),
              const SizedBox(height: 16.0),
              Expanded(child: _buildTodoList()),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        "Lista de tarefas",
        style: TextStyle(color: Colors.white),
      ),
      centerTitle: true,
      backgroundColor: Colors.blueAccent,
    );
  }

  Widget _buildInputRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildTextField()),
          const SizedBox(width: 8.0),
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: todoTextController,
      decoration: const InputDecoration(
        labelText: "Digite uma tarefa",
        hintText: "Ex: Estudar Flutter",
        labelStyle: TextStyle(color: Colors.grey),
        hintStyle: TextStyle(color: Colors.grey),
        floatingLabelStyle: TextStyle(color: Colors.blueAccent),
        border: OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueAccent),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return ElevatedButton(
      onPressed: _addTodo,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  void _addTodo() {
    final todoText = todoTextController.text;
    if (todoText.isNotEmpty) {
      setState(() {
        _todoList.add({
          'title': todoText,
          'completed': false,
          'createdAt': DateTime.now().toString(),
        });
        _saveData();
      });
      todoTextController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, digite uma tarefa.")),
      );
    }
  }

  Widget _buildTodoList() {
    if (_todoList.isEmpty) {
      return const Center(
        child: Text(
          "Nenhuma tarefa adicionada",
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      itemCount: _todoList.length,
      itemBuilder: (context, index) => _buildTodoItem(index),
    );
  }

  Widget _buildTodoItem(int index) {
    final todo = _todoList[index];

    return Dismissible(
      key: Key(todo['title']),
      direction: DismissDirection.endToStart,
      background: _buildDismissBackground(),
      onDismissed: (_) => _removeTodo(index),
      child: _buildTodoCard(index),
    );
  }

  Widget _buildTodoCard(int index) {
    final todo = _todoList[index];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        activeColor: Colors.blueAccent,
        value: todo['completed'],
        onChanged: (value) {
          setState(() {
            _todoList[index]['completed'] = value;
            _sortTodoList();
            _saveData();
          });
        },
        title: Text(todo['title']),
        subtitle: Text(_formatDate(todo['createdAt'])),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Padding(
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
    );
  }

  void _removeTodo(int index) {
    setState(() {
      _lastRemoved = Map.from(_todoList[index]);
      _lastRemovedPos = index;
      _todoList.removeAt(index);
      _saveData();
    });

    final snack = SnackBar(
      content: Text("Tarefa \"${_lastRemoved["title"]}\" removida!"),
      action: SnackBarAction(
        label: "Desfazer",
        onPressed: () {
          setState(() {
            _todoList.insert(_lastRemovedPos, _lastRemoved);
          });
        },
      ),
      duration: const Duration(seconds: 2),
    );

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(snack);
  }

  void _sortTodoList() {
    _todoList.sort((a, b) {
      if (a['completed'] != b['completed']) {
        return a['completed'] ? 1 : -1;
      }
      return a['createdAt'].compareTo(b['createdAt']);
    });
  }

  String _formatDate(String isoString) {
    final dateTime = DateTime.parse(isoString);
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return "$day/$month/$year $hour:$minute";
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
