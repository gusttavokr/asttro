import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SearchTask extends StatelessWidget {
  final Function(String)? onSearch;

  const SearchTask({super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onSearch,
      style: const TextStyle(color: Color(0xFF1C1C28)),
      cursorColor: Color(0xFF64748B),
      decoration: InputDecoration(
        hintText: 'Pesquisar tarefa...',

        hintStyle: TextStyle(color: Color(0xFF64748B)),

        prefixIcon: const Icon(LucideIcons.search, color: Color(0xFF64748B)),

        filled: true,

        fillColor: Color(0xFFE9E8EF),

        // contentPadding: const EdgeInsets.symmetric(
        //   horizontal: 16,
        // ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
