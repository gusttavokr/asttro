import 'package:asttro/core/models/status.dart';
import 'package:asttro/core/models/task.dart';
import 'package:flutter/material.dart';

class Task extends StatelessWidget {
  final TaskModel task;
  final ValueChanged<Status>? onStatusChanged;
  final Widget? dragHandle;

  const Task({
    super.key,
    required this.task,
    this.onStatusChanged,
    this.dragHandle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDone = task.status == Status.concluido;
    final dragHandle = this.dragHandle;
    final title = task.title.trim().isEmpty ? 'Sem título' : task.title;

    return Container(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFFc0c0c8), width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            activeColor: const Color(0xFF1D61E7),
            checkColor: const Color(0xFFFFFFFF),
            value: isDone,
            onChanged: (bool? value) {
              if (onStatusChanged != null) {
                final newStatus = (value ?? false)
                    ? Status.concluido
                    : Status.emAndamento;
                onStatusChanged!(newStatus);
              }
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: const Color(0xFF1C1C28),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                decoration: isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (dragHandle != null) ...[const SizedBox(width: 8), dragHandle],
        ],
      ),
    );
  }
}
