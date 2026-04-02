import 'package:app_quan_ly_tai_chinh/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'db/database_helper.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  void initState() {
    super.initState();
    testDB();
  }

  void testDB() async {
    await DatabaseHelper.instance.insertTransaction({
      'title': 'Ăn sáng',
      'amount': 30000,
      'type': 'expense',
      'category_id': 1,
      'account_id': 1,
      'date': DateTime.now().toString()
    });

    final data = await DatabaseHelper.instance.getAllTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Test SQLite")),
      body: Center(child: Text("Check console đi ông nội")),
    );
  }
}