import 'package:asttro/core/models/status.dart';
import 'package:asttro/core/models/task.dart';
import 'package:flutter/material.dart';

class Task extends StatelessWidget {
  final TaskModel task;
  final ValueChanged<Status>? onStatusChanged;

  const Task({
    super.key,
    required this.task,
    this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Ajuste 'Status.concluido' para o nome exato do seu enum Status
    final bool isDone = task.status == Status.concluido;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFc0c0c8),
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          
          Checkbox(
            value: isDone,
            onChanged: (bool? value) {
              if (onStatusChanged != null) {
                final newStatus = (value ?? false)
                    ? Status.concluido // <-- Ajuste o nome do enum aqui
                    : Status.emAndamento;
                onStatusChanged!(newStatus);
              }
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                color: const Color(0xFF1C1C28),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                decoration: isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
