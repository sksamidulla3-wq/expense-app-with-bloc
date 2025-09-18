

import 'expense_model.dart';

class DateWiseExpenseModel {
  String date;
  String totalAmount;
  List<ExpenseModel> allTransactions;

  DateWiseExpenseModel({
    required this.date,
    required this.totalAmount,
    required this.allTransactions,
  });
}