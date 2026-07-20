import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/transaction_item.dart';
import '../models/savings_goal.dart';
import '../models/budget.dart';
import '../models/alert.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smartsaving.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';
      const realType = 'REAL NOT NULL';

      await db.execute('''
      CREATE TABLE budgets (
        budgetId $idType,
        userId $integerType,
        monthlyLimit $realType,
        month $textType,
        FOREIGN KEY (userId) REFERENCES users (userId) ON DELETE CASCADE
      )
      ''');

      await db.execute('''
      CREATE TABLE alerts (
        alertId $idType,
        userId $integerType,
        message $textType,
        date $textType,
        FOREIGN KEY (userId) REFERENCES users (userId) ON DELETE CASCADE
      )
      ''');
    }
    
    if (oldVersion < 3) {
      await db.execute("ALTER TABLE users ADD COLUMN employmentStatus TEXT DEFAULT 'Employed'");
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
CREATE TABLE users (
  userId $idType,
  name $textType,
  email $textType,
  password $textType,
  employmentStatus $textType
)
''');

    await db.execute('''
CREATE TABLE transactions (
  transactionId $idType,
  userId $integerType,
  title $textType,
  amount $realType,
  category $textType,
  transactionType $textType,
  date $textType,
  FOREIGN KEY (userId) REFERENCES users (userId) ON DELETE CASCADE
)
''');

    await db.execute('''
CREATE TABLE savings_goals (
  goalId $idType,
  userId $integerType,
  title $textType,
  targetAmount $realType,
  savedAmount $realType,
  deadline $textType,
  FOREIGN KEY (userId) REFERENCES users (userId) ON DELETE CASCADE
)
''');

    await db.execute('''
CREATE TABLE budgets (
  budgetId $idType,
  userId $integerType,
  monthlyLimit $realType,
  month $textType,
  FOREIGN KEY (userId) REFERENCES users (userId) ON DELETE CASCADE
)
''');

    await db.execute('''
CREATE TABLE alerts (
  alertId $idType,
  userId $integerType,
  message $textType,
  date $textType,
  FOREIGN KEY (userId) REFERENCES users (userId) ON DELETE CASCADE
)
''');
  }

  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // User Methods
  Future<User> createUser(User user) async {
    final db = await instance.database;
    
    // Hash password before saving
    final hashedPassword = _hashPassword(user.password);
    final userMap = user.toMap();
    userMap['password'] = hashedPassword;
    
    final id = await db.insert('users', userMap);
    return User(
      userId: id,
      name: user.name,
      email: user.email,
      password: hashedPassword,
      employmentStatus: user.employmentStatus,
    );
  }

  Future<User?> getUser(String email, String password) async {
    final db = await instance.database;
    final hashedPassword = _hashPassword(password);
    final maps = await db.query(
      'users',
      columns: ['userId', 'name', 'email', 'password', 'employmentStatus'],
      where: 'email = ? AND password = ?',
      whereArgs: [email, hashedPassword],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // Transaction Methods
  Future<TransactionItem> createTransaction(TransactionItem item) async {
    final db = await instance.database;
    final id = await db.insert('transactions', item.toMap());
    return TransactionItem(
      transactionId: id,
      userId: item.userId,
      title: item.title,
      amount: item.amount,
      category: item.category,
      transactionType: item.transactionType,
      date: item.date,
    );
  }

  Future<List<TransactionItem>> getTransactions(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return result.map((json) => TransactionItem.fromMap(json)).toList();
  }
  
  Future<List<TransactionItem>> searchTransactions(int userId, String query) async {
    final db = await instance.database;
    final searchTerm = '%$query%';
    final result = await db.query(
      'transactions',
      where: 'userId = ? AND (title LIKE ? OR category LIKE ?)',
      whereArgs: [userId, searchTerm, searchTerm],
      orderBy: 'date DESC',
    );
    return result.map((json) => TransactionItem.fromMap(json)).toList();
  }

  Future<int> updateTransaction(TransactionItem item) async {
    final db = await instance.database;
    return db.update(
      'transactions',
      item.toMap(),
      where: 'transactionId = ?',
      whereArgs: [item.transactionId],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transactions',
      where: 'transactionId = ?',
      whereArgs: [id],
    );
  }

  // Savings Goals Methods
  Future<SavingsGoal> createSavingsGoal(SavingsGoal goal) async {
    final db = await instance.database;
    final id = await db.insert('savings_goals', goal.toMap());
    return SavingsGoal(
      goalId: id,
      userId: goal.userId,
      title: goal.title,
      targetAmount: goal.targetAmount,
      savedAmount: goal.savedAmount,
      deadline: goal.deadline,
    );
  }

  Future<List<SavingsGoal>> getSavingsGoals(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'savings_goals',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'deadline ASC',
    );
    return result.map((json) => SavingsGoal.fromMap(json)).toList();
  }

  Future<int> updateSavingsGoal(SavingsGoal goal) async {
    final db = await instance.database;
    return db.update(
      'savings_goals',
      goal.toMap(),
      where: 'goalId = ?',
      whereArgs: [goal.goalId],
    );
  }
  
  Future<int> deleteSavingsGoal(int id) async {
    final db = await instance.database;
    return await db.delete(
      'savings_goals',
      where: 'goalId = ?',
      whereArgs: [id],
    );
  }

  // Budget Methods
  Future<Budget> createBudget(Budget budget) async {
    final db = await instance.database;
    final id = await db.insert('budgets', budget.toMap());
    return Budget(
      budgetId: id,
      userId: budget.userId,
      monthlyLimit: budget.monthlyLimit,
      month: budget.month,
    );
  }

  Future<Budget?> getBudget(int userId, String month) async {
    final db = await instance.database;
    final result = await db.query(
      'budgets',
      where: 'userId = ? AND month = ?',
      whereArgs: [userId, month],
    );
    if (result.isNotEmpty) {
      return Budget.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateBudget(Budget budget) async {
    final db = await instance.database;
    return await db.update(
      'budgets',
      budget.toMap(),
      where: 'budgetId = ?',
      whereArgs: [budget.budgetId],
    );
  }

  // Alert Methods
  Future<AppAlert> createAlert(AppAlert alert) async {
    final db = await instance.database;
    final id = await db.insert('alerts', alert.toMap());
    return AppAlert(
      alertId: id,
      userId: alert.userId,
      message: alert.message,
      date: alert.date,
    );
  }

  Future<List<AppAlert>> getAlerts(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'alerts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return result.map((json) => AppAlert.fromMap(json)).toList();
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
