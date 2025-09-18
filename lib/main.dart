import 'package:expense_app_bloc/bloc/expense_bloc.dart';
import 'package:expense_app_bloc/date_utils.dart';
import 'package:expense_app_bloc/db/db.dart';
import 'package:expense_app_bloc/screens/addexense_screen.dart';
import 'package:expense_app_bloc/screens/statspage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'Theme Provider/provider_dark_light.dart';
import 'app_constants/content_constants.dart';
import 'models/datewiseexpense_model.dart';
import 'models/expense_model.dart';
import 'models/monthwise_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (ctx) => ThemeProvider(),
      child: BlocProvider(
        create: (ctx) => ExpenseBloc(db: AppDataBase.instance),
        child: MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    context.read<ThemeProvider>().getThemeFromPrefs();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense App',
      themeMode: context.watch<ThemeProvider>().themeValue
          ? ThemeMode.dark
          : ThemeMode.light,
      darkTheme: ThemeData(brightness: Brightness.dark),
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Expense App'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

/// to show expense screen
class _MyHomePageState extends State<MyHomePage> {
  double mWidth = 0.0;
  double mHeight = 0.0;
  MediaQueryData? mq;
  num balance = 0.0;
  List<ExpenseModel> allExpenses = [];
  @override
  void initState() {
    super.initState();
    BlocProvider.of<ExpenseBloc>(context).add(FetchExpenseEvent());
  }

  @override
  Widget build(BuildContext context) {
    getWidthHeightWithMQ();
    var isDark = context.watch<ThemeProvider>().themeValue;
    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: isDark ? Colors.black : Colors.white,
      ),
      drawer: Drawer(
        backgroundColor: isDark ? Colors.black : Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(onPressed: () {}, icon: Icon(Icons.logout)),
            SwitchListTile(
              title: Text("Dark Mode"),
              secondary: Icon(Icons.dark_mode),
              value: isDark,
              onChanged: (value) {
                context.read<ThemeProvider>().themeValue = value;
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: BlocBuilder<ExpenseBloc, ExpenseState>(
        builder: (ctx, state) {
          if (state is ExpenseLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is ExpenseError) {
            return Center(child: Text(state.error));
          }
          if (state is ExpenseLoaded) {
            if (state.expenses.isEmpty) {
              return Center(
                child: Text("No Expense Found", style: TextStyle(fontSize: 20)),
              );
            }
            updatedBalance(state.expenses);
            allExpenses = state.expenses;
            var groupedExpenses = filterDayWiseExpenses(state.expenses);
            return mq!.orientation == Orientation.landscape
                ? landscapeLayout(groupedExpenses, isDark)
                : portraitLayout(groupedExpenses, isDark);

            /// second method both is good....
            // return mWidth > mHeight ? landscapeLayout(groupedExpenses) : portraitLayout(groupedExpenses);
          }
          return Container();
        },
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: FloatingActionButton(
              splashColor: Colors.white,
              backgroundColor: Colors.cyanAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) {
                      return AddExpenseScreen(
                        title: "Add Expense Screen",
                        balance: balance,
                      );
                    },
                  ),
                );
              },
              child: Icon(Icons.add),
            ),
          ),
          SizedBox(
            width: 50,
            height: 50,
            child: FloatingActionButton(
              splashColor: Colors.white,
              backgroundColor: Colors.cyanAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              onPressed: () {
                if( allExpenses.isNotEmpty){
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) {
                        return Statspage(expenses: allExpenses,);
                      },
                    ),
                  );
                }else{
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("No Expense Found"),
                    ),
                  );
                }
              },
              child: Icon(Icons.stacked_bar_chart_outlined),
            ),
          ),
        ],
      ),
    );
  }

  /// filter of expenses according to date

  List<DateWiseExpenseModel> filterDayWiseExpenses(
    List<ExpenseModel> expenses,
  ) {
    List<DateWiseExpenseModel> dateWiseList = [];
    var listUniqueDate = [];
    for (ExpenseModel each in expenses) {
      var mDate = DateTimeUtils.getFormattedDateFromMilli(
        int.parse(each.expense_timestamp),
      );
      if (!listUniqueDate.contains(mDate)) {
        listUniqueDate.add(mDate);
      }
    }

    for (String date in listUniqueDate) {
      List<ExpenseModel> eachDateExpense = [];
      var totalAmt = 0.0;

      for (ExpenseModel eachExpenseDates in expenses) {
        var mDate = DateTimeUtils.getFormattedDateFromMilli(
          int.parse(eachExpenseDates.expense_timestamp),
        );
        if (date == mDate) {
          eachDateExpense.add(eachExpenseDates);

          if (eachExpenseDates.expense_type == 0) {
            ///debit
            totalAmt -= eachExpenseDates.expense_amount;
          } else {
            ///credit
            totalAmt += eachExpenseDates.expense_amount;
          }
        }
      }

      /// for today date
      var formatedTodayDate = DateTimeUtils.getFormattedTimeFromDateTime(
        DateTime.now(),
      );
      if (formatedTodayDate == date) {
        date = "Today";
      }

      /// for yesterday date
      var yesterdayDate = DateTimeUtils.getFormattedTimeFromDateTime(
        DateTime.now().subtract(Duration(days: 1)),
      );
      if (yesterdayDate == date) {
        date = "Yesterday";
      }

      dateWiseList.add(
        DateWiseExpenseModel(
          date: date,
          totalAmount: totalAmt.toString(),
          allTransactions: eachDateExpense,
        ),
      );
    }
    return dateWiseList;
  }

  /// for month wise filter
  // List<MonthWiseExpenseModel> filterMonthWiseExpenses( List<ExpenseModel> allExpenses){
  //    List<MonthWiseExpenseModel> monthWiseList = [];
  //    var listUniqueMonth = [];
  //
  //    for (ExpenseModel each in allExpenses) {
  //      var mMonth = DateTimeUtils.getFormattedMonthFromMilli(
  //        int.parse(each.expense_timestamp));
  //
  //      if (!listUniqueMonth.contains(mMonth)) {
  //        listUniqueMonth.add(mMonth);
  //      }
  //    }
  //    for (String month in listUniqueMonth) {
  //      List<ExpenseModel> eachMonthExpense = [];
  //      var thisMonthBal = 0.0;
  //      for (ExpenseModel eachExpenseMonths in allExpenses) {
  //        var mMonth = DateTimeUtils.getFormattedMonthFromMilli(
  //          int.parse(eachExpenseMonths.expense_timestamp));
  //        if (month == mMonth) {
  //          eachMonthExpense.add(eachExpenseMonths);
  //          if (eachExpenseMonths.expense_type == 0) {
  //            thisMonthBal -= eachExpenseMonths.expense_amount;
  //          } else {
  //            thisMonthBal += eachExpenseMonths.expense_amount;
  //          }
  //        }
  //      }
  //      monthWiseList.add(
  //        MonthWiseExpenseModel(
  //          month: month,
  //          totalAmount: thisMonthBal.toString(),
  //          allTransactions: eachMonthExpense,
  //        ),
  //      );
  //    }
  //
  //    return monthWiseList;
  // }

  /// UI designs according to screen size and orientation

  Widget portraitLayout(
    List<DateWiseExpenseModel> groupedExpenses,
    bool isDark,
  ) {
    return Column(
      children: [
        Expanded(child: Center(child: balanceHeader())),
        Expanded(flex: 2, child: mainLayout(groupedExpenses, isDark)),
      ],
    );
  }

  Widget landscapeLayout(
    List<DateWiseExpenseModel> groupedExpenses,
    bool isDark,
  ) {
    return Row(
      children: [
        Expanded(flex: 2, child: Center(child: balanceHeader())),
        Expanded(
          flex: 4,
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              return mainLayout(
                groupedExpenses,
                isDark,
                isLandscape: constraints.maxWidth > 500 ? true : false,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget balanceHeader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Total Balance Till Now",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.brown,
            decoration: TextDecoration.underline,
          ),
        ),
        Text(
          "₹ $balance",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: balance >= 0 ? Colors.green : Colors.red,
          ),
        ),
      ],
    );
  }

  Widget mainLayout(
    List<DateWiseExpenseModel> groupedExpenses,
    bool isDark, {
    isLandscape = false,
  }) {
    return ListView.builder(
      itemCount: groupedExpenses.length,
      itemBuilder: (ctx, parentIndex) {
        var eachItem = groupedExpenses[parentIndex];
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(eachItem.date), Text(eachItem.totalAmount)],
              ),
              Divider(
                thickness: 2,
                color: isDark ? Colors.white : Colors.black,
              ),

              /// for large screen the icon allocation will be change according to screen size by this way with gridview and listview with using layout builder or orientation builder
              isLandscape == true
                  ? GridView.builder(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        maxCrossAxisExtent: 70,
                      ),
                      itemCount: eachItem.allTransactions.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (ctx, childIndex) {
                        var eachTrans = eachItem.allTransactions[childIndex];
                        return GridTile(
                          child: Image.asset(
                            AppConstants
                                .defaultCategory[eachTrans.expense_cat_id]
                                .catImgPath,
                            width: 70,
                            height: 70,
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: eachItem.allTransactions.length,
                      itemBuilder: (ctx, index) {
                        var eachExpense = eachItem.allTransactions[index];
                        return ListTile(
                          onLongPress: () {
                            showDialog(
                              context: ctx,
                              builder: (BuildContext context) {
                                return SizedBox(
                                  height: 100,
                                  child: AlertDialog(
                                    title: Text("Delete Expense"),
                                    content: Text(
                                      "Are you sure you want to delete this expense?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          BlocProvider.of<ExpenseBloc>(
                                            context,
                                          ).add(
                                            DeleteExpenseEvent(
                                              expense_id:
                                                  eachExpense.expense_id,
                                            ),
                                          );
                                          Navigator.pop(context);
                                        },
                                        child: Text("Delete"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          leading: Image.asset(
                            AppConstants
                                .defaultCategory[eachExpense.expense_cat_id]
                                .catImgPath,
                          ),
                          title: Text(eachExpense.expense_title),
                          subtitle: Text(eachExpense.expense_description),
                          trailing: Column(
                            children: [
                              Text(
                                eachExpense.expense_amount.toString(),
                                style: TextStyle(
                                  color: eachExpense.expense_type == 0
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),
                              /// balance amount here ..
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        );
      },
    );
  }

  updatedBalance(List<ExpenseModel> mData) {
    var lastTransaction = -1;
    for (ExpenseModel each in mData) {
      if (each.expense_id > lastTransaction) {
        lastTransaction = each.expense_id;
      }
    }
    var lastExpenseBalance = mData
        .firstWhere((element) => element.expense_id == lastTransaction)
        .expense_balance;

    balance = lastExpenseBalance;
  }

  void getWidthHeightWithMQ() {
    mq = MediaQuery.of(context);
    mWidth = mq!.size.width;
    mHeight = mq!.size.height;
  }
}
