import 'package:asttro/core/models/status.dart';
import 'package:flutter/material.dart';

class TaskModel {
  final int id;
  final String title;
  final IconData icon;
  final String content;
  final Status status;
  final DateTime dateCreate;
  final DateTime? dateFinal;

  TaskModel({
    required this.id,
    required this.title,
    required this.icon,
    required this.content,
    required this.status,
    required this.dateCreate,
    this.dateFinal,
  });

  TaskModel copyWith({
    int? id,
    String? title,
    IconData? icon,
    String? content,
    Status? status,
    DateTime? dateCreate,
    DateTime? dateFinal,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      content: content ?? this.content,
      status: status ?? this.status,
      dateCreate: dateCreate ?? this.dateCreate,
      dateFinal: dateFinal ?? this.dateFinal,
    );
  }
}

final List<TaskModel> tasks = [
  TaskModel(
    id: 1,
    title: "Protótipo Mobile",
    content:
        "Preciso entregar 10 protótipos para o trabalho de Desenvolvimento de dispositivos móveis",
    dateCreate: DateTime(2026, 12, 25),
    status: Status.emAndamento,
    icon: Icons.people,
  ),

  TaskModel(
    id: 2,
    title: "Teste de Software",
    content: "Preciso estudar.",
    dateCreate: DateTime(2026, 12, 25),
    status: Status.emAndamento,
    icon: Icons.psychology,
  ),

  TaskModel(
    id: 3,
    title: "Árvore AVL",
    content: "Preciso implementar o balanceamento da árvore AVL",
    dateCreate: DateTime(2026, 12, 25),
    status: Status.emAndamento,
    icon: Icons.people,
  ),

  TaskModel(
    id: 4,
    title: "Doar sangue",
    content: "Preciso doar sangue na terça feira.",
    dateCreate: DateTime(2026, 12, 25),
    status: Status.emAndamento,
    icon: Icons.psychology,
  ),
];
