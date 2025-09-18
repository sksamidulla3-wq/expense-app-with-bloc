part of 'expense_bloc.dart';

@immutable
abstract class ExpenseState {}

final class ExpenseInitial extends ExpenseState {}

final class ExpenseLoading extends ExpenseState {}

final class ExpenseLoaded extends ExpenseState {
  final List<ExpenseModel> expenses;

  ExpenseLoaded({required this.expenses});
}

final class ExpenseError extends ExpenseState {
  final String error;

  ExpenseError({required this.error});
}
