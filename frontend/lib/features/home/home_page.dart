import 'package:asttro/core/layout/app_layout.dart';
import 'package:asttro/core/models/status.dart';
import 'package:asttro/core/models/task.dart';
import 'package:asttro/features/home/widgets/button_create_task.dart';
import 'package:asttro/features/home/widgets/task_home.dart';
import 'package:asttro/features/task/task_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:asttro/core/models/metrica.dart';
import 'package:asttro/features/home/widgets/metrica.dart';

import 'package:asttro/data/database.dart';

const double _taskItemSpacing = 16;

class HomePage extends StatefulWidget {
  final AppDatabase database;
  const HomePage({super.key, required this.database});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  late final Stream<List<Tarefa>> _tasksStream;
  List<int> _orderedTaskIds = [];
  String _searchQuery = '';

  void _onSearch(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  Future<bool> _confirmTaskDeletion(TaskModel task) async {
    final title = task.title.trim().isEmpty ? 'Sem título' : task.title.trim();
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Color(0xFFFFFFFF),
            titlePadding: const EdgeInsets.fromLTRB(24, 8, 8, 0),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Fechar',
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(LucideIcons.x),
                  ),
                ),
                const Text(
                  'Excluir tarefa?',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C28),
                  ),
                ),
              ],
            ),
            content: Text(
              'Deseja excluir "$title"? Esta ação não pode ser desfeita.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(
                    color: Color(0xFF1C1C28),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE44848),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Excluir'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _confirmTaskFinish(TaskModel task) async {
    final title = task.title.trim().isEmpty ? 'Sem título' : task.title.trim();
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Color(0xFFFFFFFF),
            titlePadding: const EdgeInsets.fromLTRB(24, 8, 8, 0),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Fechar',
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(LucideIcons.x),
                  ),
                ),
                const Text(
                  'Concluir tarefa?',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C28),
                  ),
                ),
              ],
            ),
            content: Text('Deseja concluir "$title"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(
                    color: Color(0xFF1C1C28),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1D61E7),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Concluir'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _finishTask(TaskModel task) async {
    if (!await _confirmTaskFinish(task)) {
      return false;
    }

    await widget.database.atualizarStatus(id: task.id, status: Status.concluido.name);
    return true;
  }

  Future<bool> _deleteTask(TaskModel task) async {
    if (!await _confirmTaskDeletion(task)) {
      return false;
    }

    await widget.database.excluirTask(id: task.id);
    return true;
  }

  @override
  void initState() {
    super.initState();
    _tasksStream = widget.database.listarTarefas();
  }

  List<TaskModel> _tasksInDisplayOrder(List<Tarefa> rows) {
    final tasksById = <int, TaskModel>{
      for (final row in rows)
        row.id: TaskModel(
          id: row.id,
          title: row.title,
          content: row.content,
          status: Status.values.byName(row.status),
          icon: row.iconKey == 'psychology' ? Icons.psychology : Icons.people,
          dateCreate: row.dateCreate,
          dateFinal: row.dateFinal,
        ),
    };

    final availableIds = tasksById.keys.toSet();
    final orderedIds = _orderedTaskIds.where(availableIds.contains).toList();
    final includedIds = orderedIds.toSet();

    for (final row in rows) {
      if (includedIds.add(row.id)) {
        orderedIds.add(row.id);
      }
    }

    _orderedTaskIds = orderedIds;
    return orderedIds.map((id) => tasksById[id]!).toList();
  }

  Future<void> _reorderTasks(int oldIndex, int newIndex) async {
    final orderedIds = List<int>.of(_orderedTaskIds);
    final taskId = orderedIds.removeAt(oldIndex);
    orderedIds.insert(newIndex, taskId);

    setState(() {
      _orderedTaskIds = orderedIds;
    });

    try {
      await widget.database.salvarOrdemTarefas(orderedIds);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _orderedTaskIds = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar a ordem das tarefas: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      breadcrumb: const Text('Domingo, 29 Novembro'),
      title: 'Olá Gustavo! 👋',
      currentIndex: 0,
      onSearch: _onSearch,
      child: StreamBuilder<List<Tarefa>>(
        stream: _tasksStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Erro ao carregar tarefas: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final displayTasks = _tasksInDisplayOrder(snapshot.data!);
          final filteredTasks = _searchQuery.isEmpty
              ? displayTasks
              : displayTasks
                    .where(
                      (task) => task.title.toLowerCase().contains(_searchQuery),
                    )
                    .toList();
          final inProgressCount = displayTasks
              .where((task) => task.status == Status.emAndamento)
              .length;
          final completedCount = displayTasks
              .where((task) => task.status == Status.concluido)
              .length;

          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Metrica(
                        metrica: MetricaModel(
                          status: "Pendente",
                          numero: inProgressCount,
                          icon: Icons.access_time_sharp,
                          cor: const Color(0xFF848484),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Metrica(
                        metrica: MetricaModel(
                          status: "Concluído",
                          numero: completedCount,
                          icon: Icons.check_circle_outline_rounded,
                          cor: const Color(0xFF21C694),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: displayTasks.isEmpty
                    ? const Center(child: Text('Ainda não há tarefas salvas'))
                    : filteredTasks.isEmpty
                    ? const Center(child: Text('Nenhuma tarefa encontrada'))
                    : DragBoundary(
                        child: ReorderableListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredTasks.length,
                          buildDefaultDragHandles: false,
                          dragBoundaryProvider: (context) =>
                              DragBoundary.forRectOf(context),
                          onReorderItem: _reorderTasks,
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
                              child: Slidable(
                                startActionPane: ActionPane(
                                  motion: const BehindMotion(), 
                                  extentRatio: 0.2,
                                  children: const [SizedBox.shrink()]
                                ),
                                endActionPane: ActionPane(
                                  motion: const BehindMotion(),
                                  extentRatio: 0.2,
                                  children: const [SizedBox.shrink()],
                                ),
                                child: _SwipeToDelete(
                                  onSwipeLeft: () => _deleteTask(task),
                                  onSwipeRight: () => _finishTask(task),
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: _taskItemSpacing,
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => TaskPage(
                                              task: task,
                                              database: widget.database,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Task(
                                        task: task,
                                        onStatusChanged: (newStatus) async {
                                          await widget.database.atualizarStatus(
                                            id: task.id,
                                            status: newStatus.name,
                                          );
                                        },
                                        dragHandle: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (_searchQuery.isEmpty)
                                              ReorderableDragStartListener(
                                                index: index,
                                                child: const Padding(
                                                  padding: EdgeInsets.all(8),
                                                  child: Icon(
                                                    LucideIcons.gripVertical,
                                                    color: Color(0xFF777782),
                                                    size: 20,
                                                  ),
                                                ),
                                              )
                                            else
                                              const Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Icon(
                                                  LucideIcons.gripVertical,
                                                  color: Color(0xFF777782),
                                                  size: 20,
                                                ),
                                              ),
                                            IconButton(
                                              tooltip: 'Excluir tarefa',
                                              onPressed: () async {
                                                await _deleteTask(task);
                                              },
                                              icon: const Icon(
                                                LucideIcons.trash2,
                                                color: Color(0xFFE44848),
                                                size: 24,
                                              ),
                                            ),
                                          ],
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
              ),
              const SizedBox.shrink(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ButtonCreateTask(database: widget.database),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SwipeToDelete extends StatefulWidget {
  final Future<bool> Function() onSwipeLeft;
  final Future<bool> Function() onSwipeRight;
  final Widget child;

  const _SwipeToDelete({
    required this.onSwipeLeft, 
    required this.onSwipeRight,
    required this.child});

  @override
  State<_SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<_SwipeToDelete> {
  Offset? _pointerDownPosition;

  Future<void> _onPointerUp(PointerUpEvent event, double swipeThreshold) async {
    final start = _pointerDownPosition;
    _pointerDownPosition = null;
    if (start == null) return;

    final delta = event.position - start;
    if (delta.dx.abs() <= swipeThreshold ||
    delta.dx.abs() <= delta.dy.abs()) {
      return;
    }

    final completed = delta.dx > 0
        ? await widget.onSwipeRight()
        : await widget.onSwipeLeft();

    if (!completed && mounted) {
      Slidable.of(context)?.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Listener(
          onPointerDown: (event) => _pointerDownPosition = event.position,
          onPointerUp: (event) =>
              _onPointerUp(event, constraints.maxWidth * 0.1),
          onPointerCancel: (_) => _pointerDownPosition = null,
          child: widget.child,
        );
      },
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
