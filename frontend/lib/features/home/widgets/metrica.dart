import 'package:asttro/core/models/metrica.dart';
import 'package:flutter/material.dart';

class Metrica extends StatelessWidget {
  final MetricaModel metrica;

  const Metrica({super.key, required this.metrica});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFc0c0c8)),
        // color: Color(0xFF1C1C28),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: metrica.cor,
            child: Icon(metrica.icon, color: Color(0xFFFFFFFF), size: 24),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metrica.numero.toString(),
                style: TextStyle(
                  color: Color(0xFF1C1C28),
                  fontSize: 20,
                  fontWeight: FontWeight.w700, 
                ),
              ),
              Text(
                metrica.status,
                style: TextStyle(
                  color: Color(0xFF1C1C28),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
