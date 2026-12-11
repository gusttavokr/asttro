import 'package:asttro/core/layout/app_layout.dart';
import 'package:asttro/core/models/status.dart';
import 'package:asttro/core/models/task.dart';
import 'package:asttro/features/home/widgets/button_create_task.dart';
import 'package:asttro/features/home/widgets/task_home.dart';
import 'package:asttro/features/task/task_page.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:asttro/core/models/metrica.dart';
import 'package:asttro/features/home/widgets/metrica.dart';

const double _taskItemSpacing = 16;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  List<TaskModel> filteredTasks = [];

  List<TaskModel> get tasksEmAndamento => filteredTasks
    .where((task) => task.status == Status.emAndamento)
    .toList();

  List<TaskModel> get tasksConcluidas => filteredTasks
    .where((task) => task.status == Status.concluido)
    .toList();

  @override
  void initState() {
    super.initState();

    filteredTasks = List.from(tasks);
  }

  void searchTasks(String value) {
    final results = tasks.where((task) {
      return task.title.toLowerCase().contains(value.toLowerCase());
    }).toList();

    setState(() {
      filteredTasks = results;
    });
  }

  void toggleTaskStatus(TaskModel oldTask, Status newStatus) {
    final updatedTask = oldTask.copyWith(status: newStatus);

    setState(() {
      // 1. Atualiza na lista original (global)
      final mainIndex = tasks.indexOf(oldTask);
      if (mainIndex != -1) {
        tasks[mainIndex] = updatedTask;
      }

      // 2. Atualiza na lista exibida na tela (filteredTasks)
      final filteredIndex = filteredTasks.indexOf(oldTask);
      if (filteredIndex != -1) {
        filteredTasks[filteredIndex] = updatedTask;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      breadcrumb: 'Domingo, 29 Novembro',
      title: 'Olá Gustavo! 👋',
      currentIndex: 0,
      // onSearch: searchTasks,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  // child: Metrica(metrica: metricas[0])),
                  child: Metrica(
                    metrica: MetricaModel(
                      status: "Pendente",
                      numero: tasksEmAndamento.length,
                      icon: Icons.access_time_sharp, 
                      cor: Color(0xFF848484),
                      ))),
                const SizedBox(width: 12),
                Expanded(
                  child: Metrica(
                    metrica: MetricaModel(
                      status: "Concluído",
                      numero: tasksConcluidas.length,
                      icon: Icons.check_circle_outline_rounded,
                      cor: Color(0xFF21C694)
                    ))),
              ],
            ),
          ),
          Expanded(
            child: filteredTasks.isEmpty
                ? const Center(child: Text('Nenhuma tarefa encontrada'))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTasks.length,
                    buildDefaultDragHandles: false,

                    // calculo de re-ordenar
                    onReorderItem: (int antigo, int novo) {
                      setState(() {
                        final TaskModel item = filteredTasks.removeAt(antigo);
                        filteredTasks.insert(novo, item);
                      });
                    },

                    proxyDecorator:
                        (Widget child, int index, Animation<double> _) {
                          return Material(
                            type: MaterialType.card,
                            elevation: 0,
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              fit: StackFit.passthrough,
                              children: [
                                child,
                                const Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: _taskItemSpacing,
                                  child: SizedBox(
                                    height: 1,
                                    child: ColoredBox(
                                      color: Color(0xFF1D61E7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },

                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];

                      return _AnimatedTaskItem(
                        key: ValueKey(task.id),
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: _taskItemSpacing,
                          ),
                          child: GestureDetector(
                            onDoubleTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TaskPage(task: task),
                                ),
                              );
                            },
                            child: Task(
                              task: task,
                              onStatusChanged: (newStatus) {
                                toggleTaskStatus(task, newStatus);
                              },
                              dragHandle: ReorderableDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(
                                    LucideIcons.gripVertical,
                                    color: Color(0xFF777782),
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox.shrink(),
          Padding(padding: const EdgeInsets.all(16), child: ButtonCreateTask()),
        ],
      ),
    );
  }
}

class _AnimatedTaskItem extends StatefulWidget {
  final Widget child;
  final int index;

  const _AnimatedTaskItem({
    super.key,
    required this.child,
    required this.index,
  });

  @override
  State<_AnimatedTaskItem> createState() => _AnimatedTaskItemState();
}

class _AnimatedTaskItemState extends State<_AnimatedTaskItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAnimation();
    });
  }

  void _startAnimation() async {
    int delayIndex = widget.index > 10 ? 10 : widget.index;
    await Future.delayed(Duration(milliseconds: 150 * delayIndex));
    if (mounted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}
