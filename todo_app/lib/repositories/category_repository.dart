import '../db/database_helper.dart';
import '../models/task_category.dart';

class CategoryRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<List<TaskCategory>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map(TaskCategory.fromMap).toList();
  }

  Future<dynamic> countPending() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT category_id, COUNT(*) AS jumlah
      FROM tasks
      WHERE is_completed = 0
      GROUP BY category_id''');
    return {
      for (final r in rows) r['category_id'] as int: r['jumlah'] as int,
    };
  }

  Future<void> deleteWithTasks(int categoryId) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('tasks', where: 'category_id = ?', whereArgs: [categoryId]);
      await txn.delete('categories', where: 'id = ?', whereArgs: [categoryId]);
    });
  }
}
