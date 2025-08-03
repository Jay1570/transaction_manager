import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../viewmodels/transaction_viewmodel.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _type = 'Credit';
  String _mode = 'Cash';

  void _submit() async {
    try {
      if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
        return;
      }
      final title = _titleController.text;
      final amount = double.tryParse(_amountController.text) ?? 0;

      await Provider.of<TransactionViewModel>(
        context,
        listen: false,
      ).addTransaction(title, amount, _type, _mode);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("$e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Transaction")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Amount"),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
            ),
            DropdownButton<String>(
              value: _type,
              items: [
                'Credit',
                'Debit',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _type = val!),
            ),
            DropdownButton<String>(
              value: _mode,
              items: [
                'Cash',
                'Bank',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _mode = val!),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _submit, child: Text("Add Transaction")),
          ],
        ),
      ),
    );
  }
}
