import 'package:flutter/material.dart';
import 'todo_controller.dart';
import 'todo_item.dart';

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
  final TodoController controller = TodoController();

  @override
  void initState() {
    super.initState();
    controller.loadData().then((_) => setState(() {}));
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
      onPressed: () {
        final todoText = todoTextController.text;
        if (todoText.isNotEmpty) {
          setState(() {
            controller.addTodo(todoText);
            todoTextController.clear();
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Por favor, digite uma tarefa.")),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  Widget _buildTodoList() {
    if (controller.todoList.isEmpty) {
      return const Center(
        child: Text(
          "Nenhuma tarefa adicionada",
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      itemCount: controller.todoList.length,
      itemBuilder: (context, index) {
        return TodoItem(
          todo: controller.todoList[index],
          onChanged: (value) {
            setState(() {
              controller.toggleCompleted(index, value);
            });
          },
          onDismissed: () {
            setState(() {
              controller.removeTodo(index, context);
            });
          },
        );
      },
    );
  }
}
