import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../add_screen/add_transaction_screen.dart';
import '../db/database_helper.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  Map<String, double> expenseData = {};
  double totalExpense = 0;
  double totalIncome = 0;

  final List<Color> chartColors = [
    Colors.orange,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.grey,
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  /// LOAD DATA CHUẨN
  Future<void> loadData() async {
    final db = await DatabaseHelper.instance.database;

    final data = await db.rawQuery('''
      SELECT t.amount, c.name as category_name, c.type as category_type
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
    ''');

    Map<String, double> tempExpense = {};
    double expense = 0;
    double income = 0;

    for (var item in data) {
      double amount = (item['amount'] as num?)?.toDouble() ?? 0;

      String category = item['category_name']?.toString() ?? "Khác";
      String type = item['category_type']?.toString() ?? "expense";

      if (type == 'expense') {
        expense += amount;
        tempExpense[category] = (tempExpense[category] ?? 0) + amount;
      } else {
        income += amount;
      }
    }

    /// SORT cho đẹp
    final sorted = Map.fromEntries(
      tempExpense.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)),
    );

    setState(() {
      expenseData = sorted;
      totalExpense = expense;
      totalIncome = income;
    });
  }

  /// BUILD CHART
  List<PieChartSectionData> buildChart() {
    if (expenseData.isEmpty || totalExpense == 0) return [];

    int index = 0;

    return expenseData.entries.map((e) {
      final percent = (e.value / totalExpense) * 100;

      final section = PieChartSectionData(
        value: percent,
        title: "${percent.toStringAsFixed(0)}%",
        radius: 60,
        color: chartColors[index % chartColors.length],
      );

      index++;
      return section;
    }).toList();
  }

  /// LEGEND
  Widget buildLegend() {
    int index = 0;

    return Wrap(
      spacing: 20,
      runSpacing: 10,
      children: expenseData.entries.map((e) {
        final percent = (e.value / totalExpense) * 100;
        final color = chartColors[index % chartColors.length];

        index++;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 6),
            Text("${percent.toStringAsFixed(0)}%"),
            SizedBox(width: 4),
            Text(e.key),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff5f5f5),

      appBar: AppBar(
        title: Text("Quản lý chi tiêu"),
        backgroundColor: Colors.pink[200],
        elevation: 0,
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            /// GRID MENU
            Container(
              margin: EdgeInsets.all(12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  _menuItem(Icons.add, "Nhập", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AddTransactionScreen()),
                    ).then((value) {
                      if (value == true) loadData();
                    });
                  }),
                  _menuItem(Icons.show_chart, "Biến động", () {}),
                  _menuItem(Icons.account_balance_wallet, "Ngân sách", () {}),
                  _menuItem(Icons.grid_view, "Khác", () {}),
                ],
              ),
            ),

            /// CARD TỔNG
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text("Tổng quan"),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _moneyBox("Chi tiêu", "${totalExpense.toStringAsFixed(0)}đ", Colors.red),
                      _moneyBox("Thu nhập", "${totalIncome.toStringAsFixed(0)}đ", Colors.green),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 12),

            /// CHART
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: buildChart(),
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  buildLegend(),
                ],
              ),
            ),

            SizedBox(height: 12),

            /// LIST
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: expenseData.entries.map((e) {
                  return ListTile(
                    leading: Icon(Icons.category),
                    title: Text(e.key),
                    trailing: Text("${e.value.toStringAsFixed(0)}đ"),
                  );
                }).toList(),
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.pink,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Tổng quan"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Lịch"),
          BottomNavigationBarItem(icon: Icon(Icons.repeat), label: "Chu kỳ"),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: "Menu"),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.pink),
          SizedBox(height: 6),
          Text(text, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _moneyBox(String title, String value, Color color) {
    return Column(
      children: [
        Text(title),
        SizedBox(height: 5),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}