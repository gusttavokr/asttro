import 'package:asttro/core/layout/app_layout.dart';
import 'package:asttro/core/models/task.dart';
import 'package:asttro/data/database.dart';
import 'package:asttro/features/task/widgets/task.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';

class TaskPage extends StatefulWidget {
  final TaskModel task;
  final AppDatabase database;

  const TaskPage({super.key, required this.task, required this.database});

  @override
  State<TaskPage> createState() => TaskPageState();
}

class TaskPageState extends State<TaskPage>
    with SingleTickerProviderStateMixin {
  Timer? _saveTimer;
  int? _databaseTaskId;
  String _content = '';

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late TextEditingController _titleController;
  late TextEditingController _dateController;
  late TextEditingController _statusController;

  void _agendarSalvamento() {
    _saveTimer?.cancel();

    if (_titleController.text.trim().isEmpty && _content.trim().isEmpty) {
      return;
    }

    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      unawaited(_salvarTarefa());
    });
  }

  Future<void> _salvarTarefa() async {
    final id = _databaseTaskId;

    if (id == null) {
      _databaseTaskId = await widget.database.adicionarTask(
        title: _titleController.text,
        content: _content,
        status: widget.task.status.name,
        iconKey: 'people',
        dateCreate: widget.task.dateCreate,
        dateFinal: widget.task.dateFinal,
      );
    } else {
      await widget.database.atualizarTask(
        id: id,
        titulo: _titleController.text,
        conteudo: _content,
      );
    }
  }

  @override
  void initState() {
    super.initState();

    _content = widget.task.content;
    _databaseTaskId = widget.task.id == 0 ? null : widget.task.id;
    _titleController = TextEditingController(text: widget.task.title);
    _dateController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(widget.task.dateCreate),
    );
    _statusController = TextEditingController(
      text: widget.task.status.toString(),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    // 3. Limpeza dos controladores para evitar vazamento de memória
    _titleController.dispose();
    _dateController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      // breadcrumb: 'Início > Tarefa',
      breadcrumb: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.zero,
            tooltip: 'Voltar',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(LucideIcons.arrowLeft),
          ),
        ],
      ),
      title: '',
      titleWidget: TextField(
        onChanged: (_) => _agendarSalvamento(),
        keyboardType: TextInputType.visiblePassword,
        controller: _titleController,
        style: AppLayout.titleStyle,
        decoration: const InputDecoration(
          isCollapsed: true,
          hintText: 'Título da Tarefa',
          hintStyle: TextStyle(color: Color(0xFF64748B)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
      // currentIndex: 1,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Padding(
              //   padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              //   child: Row(
              //     children: [
              //       Expanded(
              //         child: TextField(
              //           controller: _dateController,
              //           style: const TextStyle(color: Color(0xFF1C1C28)),
              //           readOnly: true,

              //           // atualizando data selecionada
              //           onTap: () async {
              //             final DateTime? dataSelecionada =
              //                 await showDatePicker(
              //                   context: context,
              //                   initialDate: widget.task.dateCreate,
              //                   firstDate: DateTime(2020),
              //                   lastDate: DateTime(2030),
              //                   locale: const Locale(
              //                     'pt',
              //                     'BR',
              //                   ), // 💡 Deixa o calendário em português
              //                 );

              //             if (dataSelecionada != null) {
              //               setState(() {
              //                 _dateController.text = DateFormat(
              //                   'dd/MM/yyyy',
              //                 ).format(dataSelecionada);
              //               });
              //             }
              //           },

              //           decoration: const InputDecoration(
              //             labelText: 'Data de Criação',
              //             labelStyle: TextStyle(color: Color(0xFF1C1C28)),
              //             enabledBorder: UnderlineInputBorder(
              //               borderSide: BorderSide(color: Color(0xFF1C1C28)),
              //             ),
              //             focusedBorder: UnderlineInputBorder(
              //               borderSide: BorderSide(color: Color(0xFF1C1C28)),
              //             ),
              //           ),
              //         ),
              //       ),
              //       const SizedBox(width: 16),

              //       // status selectbox
              //       Expanded(
              //         child: DropdownButtonFormField<String>(
              //           initialValue: widget.task.status
              //               .toString()
              //               .split('.')
              //               .last,

              //           dropdownColor: Color(0xFF1C1C28),

              //           borderRadius: BorderRadius.circular(12),

              //           items: const [
              //             DropdownMenuItem(
              //               value: 'pendente',
              //               child: Text(
              //                 'Pendente',
              //                 style: TextStyle(color: Colors.black),
              //               ),
              //             ),
              //             DropdownMenuItem(
              //               value: 'emAndamento',
              //               child: Text(
              //                 'Em Andamento',
              //                 style: TextStyle(color: Colors.black),
              //               ),
              //             ),
              //             DropdownMenuItem(
              //               value: 'concluido',
              //               child: Text(
              //                 'Concluído',
              //                 style: TextStyle(color: Colors.black),
              //               ),
              //             ),
              //           ],

              //           selectedItemBuilder: (BuildContext context) {
              //             return [
              //               'Pendente',
              //               'Em Andamento',
              //               'Concluído',
              //             ].map<Widget>((String item) {
              //               return Text(
              //                 item,
              //                 style: const TextStyle(
              //                   color: Color(0xFF1C1C28),
              //                   fontWeight: FontWeight.w400
              //                 ),
              //               );
              //             }).toList();
              //           },

              //           onChanged: (newValue) {
              //             if (newValue != null) {
              //               setState(() {
              //                 _statusController.text = newValue;
              //               });
              //             }
              //           },

              //           decoration: InputDecoration(
              //             labelText: 'Status',
              //             labelStyle: TextStyle(color: Color(0xFF1C1C28)),
              //             enabledBorder: UnderlineInputBorder(
              //               borderSide: BorderSide(color: Color(0xFF1C1C28)),
              //             ),
              //             focusedBorder: UnderlineInputBorder(
              //               borderSide: BorderSide(color: Color(0xFF1C1C28)),
              //             ),
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),

              // Bloco da Task ocupando o restante do espaço
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 32,
                  ),
                  child: Task(
                    task: widget.task,
                    onContentChanged: (content) {
                      _content = content;
                      _agendarSalvamento();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
