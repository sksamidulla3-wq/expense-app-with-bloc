

import 'expense_model.dart';

class MonthWiseExpenseModel {
  String month;
  String totalAmount;
  List<ExpenseModel> allTransactions;

  MonthWiseExpenseModel({
    required this.month,
    required this.totalAmount,
    required this.allTransactions,
  });
}