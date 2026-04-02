import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  int selectedCategoryId = 1;
  int selectedAccountId = 1;
  String type = "expense";
  DateTime selectedDate = DateTime.now();
  Future<void> saveTransaction() async {
    final amount = double.tryParse(amountController.text) ?? 0;

    if (amount <= 0) {
      print("Số tiền không hợp lệ");
      return;
    }

    await DatabaseHelper.instance.insertTransaction({
      'title': noteController.text,
      'amount': amount,
      'type': type, // expense / income
      'category_id': selectedCategoryId,
      'account_id': selectedAccountId,
      'date': selectedDate.toString(),
      'note': noteController.text,
    });

    print("ĐÃ LƯU THÀNH CÔNG");

    final data = await DatabaseHelper.instance.getAllTransactions();
    print("DATA DB: $data");
    Navigator.pop(context, true); // quay lại màn trước
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ghi chép GD"),
        backgroundColor: Colors.pink[200],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            /// CHI TIÊU / THU NHẬP
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => type = "expense"),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: type == "expense" ? Colors.pink[100] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text("Chi tiêu")),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => type = "income"),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: type == "income" ? Colors.green[100] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text("Thu nhập")),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            /// SỐ TIỀN
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Số tiền",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            /// CATEGORY (demo đơn giản)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _categoryBtn(1, "Ăn uống"),
                _categoryBtn(2, "Giải trí"),
                _categoryBtn(3, "Mua sắm"),
              ],
            ),

            SizedBox(height: 20),

            /// GHI CHÚ
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                labelText: "Ghi chú",
                border: OutlineInputBorder(),
              ),
            ),

            Spacer(),

            /// BUTTON
            ElevatedButton(
              onPressed: saveTransaction,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text("Thêm giao dịch"),
            )
          ],
        ),
      ),
    );
  }

  Widget _categoryBtn(int id, String name) {
    return GestureDetector(
      onTap: () => setState(() => selectedCategoryId = id),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selectedCategoryId == id ? Colors.pink[100] : Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(name),
      ),
    );
  }
}