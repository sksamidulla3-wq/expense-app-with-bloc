import 'package:bloc/bloc.dart';
import 'package:expense_app_bloc/db/db.dart';
import 'package:meta/meta.dart';

import '../models/expense_model.dart';

part 'expense_event.dart';

part 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  AppDataBase db;

  ExpenseBloc({required this.db}) : super(ExpenseInitial()) {
    on<AddExpenseEvent>((event, emit) async {
      emit(ExpenseLoading());
      var check = await db.addExpense(event.newExpense);
      if (check) {
        emit(ExpenseLoaded(expenses: await db.fetchExpense()));
      } else {
        emit(ExpenseError(error: "Something went wrong"));
      }
    });

    on<DeleteExpenseEvent>((event, emit) async{
      emit(ExpenseLoading());
      var check = await db.deleteExpense(event.expense_id);
      if (check) {
        emit(ExpenseLoaded(expenses: await db.fetchExpense()));
      }
      else{
        emit(ExpenseError(error: "Something went wrong"));
      }
    });

    on<FetchExpenseEvent>((event, emit) async{
      emit(ExpenseLoading());
      emit(ExpenseLoaded(expenses: await db.fetchExpense()));
    });
  }
}
