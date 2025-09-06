import 'package:my_new_app/pages/Withdrows.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('mydata.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Handle schema changes here
        await db.execute('DROP TABLE IF EXISTS users');
        await db.execute('DROP TABLE IF EXISTS task');
        await _createTables(db);
      },
    );
  }

  Future _createTables(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS users(
      id INTEGER PRIMARY KEY,
      username TEXT NOT NULL
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS task(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      amount REAL NOT NULL,
      days INTEGER NOT NULL,
      moneyspend REAL NOT NULL,
      remaining_money REAL NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users(id)
    )
  ''');
  }

  Future<void> insertUser(int id, String username) async {
    final db = await database;
    await db.insert('users', {
      'id': id,
      'username': username,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await database;
    final users = await db.query('users');
    print(users);
    return users;
  }

  Future<bool> insertTask(int userId, double amount, int days) async {
    final db = await database;
    if (amount > 0 && days > 0) {
      double dailySpending = amount / days;
      await db.insert('task', {
        'user_id': userId,
        'amount': amount,
        'days': days,
        'moneyspend': dailySpending,
        'remaining_money': amount, // initial balance
      });
      return true;
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> gettask(int id) async {
    final db = await database;

    final task = await db.query(
      'task',
      columns: ['moneyspend'],
      where: 'user_id = ?',
      whereArgs: [id],
    );
    return task;
  }

  Future<double?> withdrawMoney(int userId, double money) async {
  final db = await database;

  await db.execute('PRAGMA foreign_keys = ON');

  // Fetch user's tasks
  final tasks = await db.query(
    'task',
    where: 'user_id = ?',
    whereArgs: [userId],
    limit: 1, // get the first task for now
  );

  if (tasks.isNotEmpty) {
    // Convert safely
    double currentRemaining = (tasks.first['amount'] as num).toDouble();

    if (money <= currentRemaining) {
      double newRemaining = currentRemaining - money;

      await db.update(
        'task',
        {
          'amount': newRemaining,
        },
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      return newRemaining; // return updated balance
    } else {
      throw Exception("Not enough balance to withdraw");
    }
  } else {
    throw Exception("No task found for user");
  }
}


  Future<List<Map<String, dynamic>>> get_history(int userId) async {
    final db = await database;
    final history = await db.query(
      'task',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return history;
  }

  Future<bool> delete_item(id, user_id) async {
    final db = await database;
    final delettion = await db.delete(
      'task',
      where: 'id = ? and user_id = ?',
      whereArgs: [id, user_id],
    );
    return true;
  }

  



}
