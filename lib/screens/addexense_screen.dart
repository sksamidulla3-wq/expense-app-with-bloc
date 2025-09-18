import 'package:expense_app_bloc/app_constants/content_constants.dart';
import 'package:expense_app_bloc/app_constants/custmbottons.dart';
import 'package:expense_app_bloc/models/expense_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/expense_bloc.dart';

/// to add expense here
class AddExpenseScreen extends StatefulWidget {
  final String title;
  num balance;

  AddExpenseScreen({super.key, required this.title, required this.balance});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  TextEditingController titleController = TextEditingController();

  TextEditingController descriptionController = TextEditingController();

  TextEditingController amountController = TextEditingController();

  var selectedTransactionType = "Debit";

  var categoryIndex = -1;

  DateTime selectedDate = DateTime.now();

  /// for default date

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000, 2, 15),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Expense")),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Title",
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.cyanAccent),
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.cyanAccent),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: "Description",
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.cyanAccent),
                  borderRadius: BorderRadius.circular(15),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.cyanAccent),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Amount",
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.cyanAccent),
                  borderRadius: BorderRadius.circular(15),
                ),

                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.cyanAccent),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: DropdownButton(
                value: selectedTransactionType,
                onChanged: (value) {
                  selectedTransactionType = value!;
                  setState(() {});
                },
                items: ["Debit", "Credit"].map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
              ),
            ),
            SizedBox(height: 10),
            CustomButtons(
              mWidget: categoryIndex != -1
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AppConstants
                              .defaultCategory[categoryIndex]
                              .catImgPath,
                          width: 20,
                          height: 20,
                        ),
                        SizedBox(width: 10),
                        Text(
                          "${AppConstants.defaultCategory[categoryIndex].catTitle}",
                        ),
                      ],
                    )
                  : null,
              onPressed: () {
                showModalBottomSheet(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  context: context,
                  builder: (ctx) {
                    return SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          crossAxisCount: 4,
                        ),
                        itemCount: AppConstants.defaultCategory.length,
                        itemBuilder: (ctx, index) {
                          var category = AppConstants.defaultCategory[index];
                          return InkWell(
                            onTap: () {
                              categoryIndex = category.catID;
                              setState(() {});
                              Navigator.pop(context);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: GridTile(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(category.catImgPath),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              child: Text("Choose Expense"),
            ),
            SizedBox(height: 10),
            CustomButtons(
              onPressed: () {
                _selectDate(context);
              },
              child: Text(DateFormat.yMMMMd().format(selectedDate)),
            ),
            SizedBox(height: 10),
            CustomButtons(
              onPressed: () {
                if (selectedTransactionType == "Debit") {
                  widget.balance -= int.parse(amountController.text.toString());
                } else {
                  widget.balance += int.parse(amountController.text.toString());
                }

                var newExpense = ExpenseModel(
                  expense_id: 0,
                  expense_user_id: 0,
                  expense_title: titleController.text.toString(),
                  expense_description: descriptionController.text.toString(),
                  expense_timestamp: selectedDate.microsecondsSinceEpoch
                      .toString(),
                  expense_amount: int.parse(amountController.text.toString()),
                  expense_type: selectedTransactionType == "Debit" ? 0 : 1,
                  expense_balance: widget.balance,
                  expense_cat_id: categoryIndex                                ,
                );

                BlocProvider.of<ExpenseBloc>(
                  context,
                ).add(AddExpenseEvent(newExpense: newExpense));
                Navigator.pop(context);
              },
              child: Text("Add Expense"),
            ),
          ],
        ),
      ),
    );
  }
}
