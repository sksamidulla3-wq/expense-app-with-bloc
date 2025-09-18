part of 'expense_bloc.dart';

@immutable
abstract class ExpenseEvent {}

class AddExpenseEvent extends ExpenseEvent {
  ExpenseModel newExpense;

  AddExpenseEvent({required this.newExpense});
}

class FetchExpenseEvent extends ExpenseEvent {}

class DeleteExpenseEvent extends ExpenseEvent {
  int expense_id;

  DeleteExpenseEvent({required this.expense_id});
}

class UpdateExpenseEvent extends ExpenseEvent {
  ExpenseModel updatedExpense;

  UpdateExpenseEvent({required this.updatedExpense});
}
