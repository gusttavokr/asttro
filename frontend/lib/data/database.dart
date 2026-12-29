import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

@DataClassName('Tarefa')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get status => text()();
  TextColumn get iconKey => text()();
  DateTimeColumn get dateCreate => dateTime()();
  DateTimeColumn get dateFinal => dateTime().nullable()();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
}

@DriftDatabase(tables: [Tasks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'asttro.sqlite'));

  Stream<List<Tarefa>> listarTarefas() {
    return (select(tasks)
          ..orderBy([
            (t) => OrderingTerm.asc(t.orderIndex),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Future<int> adicionarTask({
    required String title,
    required String content,
    required String status,
    required String iconKey,
    required DateTime dateCreate,
    DateTime? dateFinal,
  }) {
    return transaction(() async {
      final lastTask =
          await (select(tasks)
                ..orderBy([
                  (t) => OrderingTerm.desc(t.orderIndex),
                  (t) => OrderingTerm.desc(t.id),
                ])
                ..limit(1))
              .getSingleOrNull();

      return into(tasks).insert(
        TasksCompanion.insert(
          title: title,
          content: content,
          status: status,
          iconKey: iconKey,
          dateCreate: dateCreate,
          dateFinal: Value(dateFinal),
          orderIndex: Value((lastTask?.orderIndex ?? -1) + 1),
        ),
      );
    });
  }

  Future<void> salvarOrdemTarefas(List<int> taskIds) {
    return transaction(() async {
      for (var index = 0; index < taskIds.length; index++) {
        await (update(tasks)..where((t) => t.id.equals(taskIds[index]))).write(
          TasksCompanion(orderIndex: Value(index)),
        );
      }
    });
  }

  Future<int> atualizarTask({
    required int id,
    required String titulo,
    required String conteudo,
  }) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(title: Value(titulo), content: Value(conteudo)),
    );
  }

  Future<int> atualizarStatus({
    required int id,
    required String status,
  }) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(status: Value(status)),
    );
  }

  Future<int> excluirTask({required int id}) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(tasks, tasks.orderIndex);
        await customStatement('UPDATE tasks SET order_index = id');
      }
    },
  );
}
