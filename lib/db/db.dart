import 'package:expense_app_bloc/models/usermodel.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/expense_model.dart';

class AppDataBase {
  AppDataBase._();

  static final AppDataBase instance = AppDataBase._();
  Database? database;

  static final String tableExpense = "expense";
  static final String columnId = "id";
  static final String columnTitle = "title";
  static final String columnDescription = "description";
  static final String timeStamp = "timestamp";
  static final String columnAmount = "amount";
  static final String expense_balance = "balance";
  static final String expense_columnType =
      "type"; // 0 for debit and 1 for credit
  static final String expense_columnCategory = "category";

  /// user table
  static final String tableUser = "user";
  static final String columnUserId = "uID";
  static final String columnUserName = "name";
  static final String columnUserEmail = "email";
  static final String columnUserPassword = "password";

  Future<Database> initDb() async {
    var docDirectory = await getApplicationDocumentsDirectory();
    var dbPath = join(docDirectory.path, "expenso.Db");
    return openDatabase(
      version: 1,
      dbPath,
      onCreate: (db, version) {
        db.execute(
          " CREATE TABLE $tableUser ( $columnUserId INTEGER PRIMARY KEY AUTOINCREMENT, $columnUserName TEXT, $columnUserEmail TEXT, $columnUserPassword TEXT )",
        );
        db.execute(
          " CREATE TABLE $tableExpense ( $columnId INTEGER PRIMARY KEY AUTOINCREMENT, $columnUserId INTEGER, $columnTitle TEXT, $columnDescription TEXT, $timeStamp TEXT, $columnAmount REAL, $expense_columnType INTEGER, $expense_balance REAL, $expense_columnCategory INTEGER )",
        );
      },
    );
  }

  Future<Database> getDb() async {
    if (database != null) {
      return database!;
    } else {
      database = await initDb();
      return database!;
    }
  }

  /// credential operations for login signup
  Future<int> getUID() async {
    var prefs = await SharedPreferences.getInstance();
    var uid = prefs.getInt("uid");
    return uid ?? 0;
  }

  Future<bool> createAccount(UserModel newUser) async {
    var check = await checkuserExisted(newUser.user_email);
    if (!check) {
      var db = await getDb();
      db.insert(tableUser, newUser.toMap());
      return true;
    } else {
      return false;
    }
  }

  Future<bool> checkuserExisted(String email) async {
    var db = await getDb();
    var data = await db.query(
      tableUser,
      where: "$columnUserEmail = ?",
      whereArgs: [email],
    );
    return data.isNotEmpty;
  }

  Future<bool> login(String email, String password) async {
    var db = await getDb();
    var data = await db.query(
      tableUser,
      where: "$columnUserEmail = ? AND $columnUserPassword = ?",
      whereArgs: [email, password],
    );
    if (data.isNotEmpty) {
      var prefs = await SharedPreferences.getInstance();
      prefs.setInt("uid", UserModel.fromMap(data[0]).user_id);
    }
    return data.isNotEmpty;
  }

  /// expense operations

  Future<bool> addExpense(ExpenseModel newExpense) async {
    var db = await getDb();
    int rowEffected = await db.insert(tableExpense, newExpense.toMap());
    return rowEffected > 0;
  }

  Future<bool> deleteExpense(int expenseId) async {
    var db = await getDb();
    int rowEffected = await db.delete(
      tableExpense,
      where: "$columnId = ?",
      whereArgs: [expenseId],
    );
    return rowEffected > 0;
  }

  Future<List<ExpenseModel>> fetchExpense() async {
    var db = await getDb();
    var data = await db.query(tableExpense, orderBy: "$timeStamp DESC");
    List<ExpenseModel> arrayList = [];
    for (Map<String, dynamic> each in data) {
      var newExpense = ExpenseModel.fromMap(each);
      arrayList.add(newExpense);
    }
    return arrayList;
  }
}
