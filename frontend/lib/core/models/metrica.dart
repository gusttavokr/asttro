import 'package:flutter/material.dart';

class MetricaModel {
  final String status;
  final num numero;
  final IconData icon;
  final Color cor;

  MetricaModel({
    required this.status,
    required this.numero,
    required this.icon,
    required this.cor,
  });
}

final metricas = [
  MetricaModel(
    status: "Pendente", 
    numero: 3, 
    icon: Icons.access_time_sharp, 
    // cor: Color(0xFFFF6600)
    cor: Color(0xFFff9000)
  ),

  MetricaModel(
    status: "Concluído",
    numero: 1,
    icon: Icons.check_circle_outline_rounded,
    cor: Color(0xFF13DF3F)
  ),
];
