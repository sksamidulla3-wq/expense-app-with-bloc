import 'package:expense_app_bloc/db/db.dart';

class ExpenseModel {
  int expense_id;
  int expense_user_id;
  String expense_title;
  String expense_description;
  String expense_timestamp;
  num expense_amount;
  int expense_type;
  num expense_balance;
  int expense_cat_id;

  ExpenseModel({
    required this.expense_id,
    required this.expense_user_id,
    required this.expense_title,
    required this.expense_description,
    required this.expense_timestamp,
    required this.expense_amount,
    required this.expense_type,
    required this.expense_balance,
    required this.expense_cat_id,
  });

  factory ExpenseModel.fromMap(Map<String, dynamic> maps) {
    return ExpenseModel(
      expense_id: maps[AppDataBase.columnId],
      expense_user_id: maps[AppDataBase.columnUserId],
      expense_title: maps[AppDataBase.columnTitle],
      expense_description: maps[AppDataBase.columnDescription],
      expense_timestamp: maps[AppDataBase.timeStamp],
      expense_amount: maps[AppDataBase.columnAmount],
      expense_type: maps[AppDataBase.expense_columnType],
      expense_balance: maps[AppDataBase.expense_balance],
      expense_cat_id: maps[AppDataBase.expense_columnCategory],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppDataBase.columnUserId: expense_user_id,
      AppDataBase.columnTitle: expense_title,
      AppDataBase.columnDescription: expense_description,
      AppDataBase.timeStamp: expense_timestamp,
      AppDataBase.columnAmount: expense_amount,
      AppDataBase.expense_columnType: expense_type,
      AppDataBase.expense_balance: expense_balance,
      AppDataBase.expense_columnCategory: expense_cat_id,
    };
  }
}
