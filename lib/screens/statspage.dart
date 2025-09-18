import 'dart:math';

import 'package:d_chart/d_chart.dart';
import 'package:expense_app_bloc/models/category_model.dart';
import 'package:expense_app_bloc/models/categorywise_model.dart';
import 'package:flutter/material.dart';
import '../app_constants/content_constants.dart';
import '../models/expense_model.dart';

class Statspage extends StatefulWidget {
  List<ExpenseModel> expenses;

  Statspage({required this.expenses});

  @override
  State<Statspage> createState() => _StatspageState();
}

class _StatspageState extends State<Statspage> {
  List<CategoryWiseModel> catWiseData = [];
  List<OrdinalGroup> listOrdinalGrp = [];
  List<OrdinalData> listOrdinalData = [];

  @override
  void initState() {
    super.initState();
    filterCategoryWiseExpenses();
  }

  @override
  Widget build(BuildContext context) {
    var isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text("Stats Page"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 14 / 9,
              child: DChartBarO(
                fillColor: (_, __, index) {
                  if (index! % 2 == 0) {
                    return Colors.grey;
                  } else {
                    return Colors.blue;
                  }
                },
                groupList: listOrdinalGrp,
              ),
            ),
          ),
          Expanded(
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: DChartPieO(
                data: listOrdinalData,
                configRenderPie: const ConfigRenderPie(arcWidth: 30),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: catWiseData.length,
              itemBuilder: (_, parentIndex) {
                var eachItem = catWiseData[parentIndex];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(eachItem.catName),
                          Text(eachItem.totalAmount),
                        ],
                      ),
                      Divider(color: isDark ? Colors.white : Colors.black),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: eachItem.allTransactions.length,
                        itemBuilder: (_, childIndex) {
                          var eachTrans = eachItem.allTransactions[childIndex];
                          return ListTile(
                            leading: Image.asset(
                              AppConstants
                                  .defaultCategory[eachTrans.expense_type]
                                  .catImgPath,
                            ),
                            title: Text(eachTrans.expense_title),
                            subtitle: Text(eachTrans.expense_description),
                            trailing: Column(
                              children: [
                                Text(eachTrans.expense_amount.toString()),

                                ///balance will be added here
                                Text(eachTrans.expense_balance.toString()),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void filterCategoryWiseExpenses() {
    for (CategoryModel eachCategory in AppConstants.defaultCategory) {
      var catName = eachCategory.catTitle;
      var catTotalAmt = 0.0;
      List<ExpenseModel> eachCategoryExpense = [];

      for (ExpenseModel eachExpense in widget.expenses) {
        if (eachExpense.expense_cat_id  == eachCategory.catID) {
          eachCategoryExpense.add(eachExpense);
          if (eachExpense.expense_type == 0) {
            /// debit
            catTotalAmt -= eachExpense.expense_amount;
          } else {
            ///credit
            catTotalAmt += eachExpense.expense_amount;
          }
        }
      }
      if (eachCategoryExpense.isNotEmpty) {
        catWiseData.add(
          CategoryWiseModel(
            catName: catName,
            totalAmount: catTotalAmt.toString(),
            allTransactions: eachCategoryExpense,
          ),
        );
        listOrdinalData.add(
          OrdinalData(
            domain: catName,
            measure: catTotalAmt.isNegative ? catTotalAmt * -1 : catTotalAmt,
            color: Colors.primaries[Random().nextInt(Colors.primaries.length)]
          ),
        );
      }
    }
    listOrdinalGrp.add(OrdinalGroup(id: "1", data: listOrdinalData));
  }
}
