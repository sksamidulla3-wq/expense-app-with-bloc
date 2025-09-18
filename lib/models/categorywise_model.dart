import 'expense_model.dart';

class CategoryWiseModel{
  String catName;
  String totalAmount;
  List<ExpenseModel> allTransactions;

  CategoryWiseModel({
    required this.catName,
    required this.totalAmount,
    required this.allTransactions,
  });
}