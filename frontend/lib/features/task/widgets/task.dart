import 'package:asttro/core/models/task.dart';
import 'package:flutter/material.dart';

class Task extends StatefulWidget {
  final TaskModel task;
  final ValueChanged<String>? onContentChanged;

  const Task({
    super.key,
    required this.task,
    this.onContentChanged,
  });

  @override
  State<Task> createState() => TaskState();
}

class TaskState extends State<Task> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.task.content);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_focusNode);
      },
      child: Container(
        height: 120, // altura fixa do card
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E8EF),
          borderRadius: BorderRadius.circular(24),
        ),
        child: TextField(
          onChanged: widget.onContentChanged,
          focusNode: _focusNode,
          controller: _controller,
          cursorColor: Color(0xFF64748B),
          expands: true, // ocupa toda a altura disponível
          minLines: null,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          style: const TextStyle(
            color: Color(0xFF1C1C28),
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            hintText: 'Descreva sua tarefa...',
            hintStyle: TextStyle(color: Color(0xFF64748B)),
            contentPadding: EdgeInsets.all(16),
          ),
        ),
      ),
    );
  }
}
