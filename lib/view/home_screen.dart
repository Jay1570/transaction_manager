import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../viewmodels/transaction_viewmodel.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TransactionViewModel _transactionProvider;

  @override
  void initState() {
    super.initState();
    _transactionProvider = Provider.of<TransactionViewModel>(
      context,
      listen: false,
    );
    _transactionProvider.loadTransactions();
    _transactionProvider.loadBalances();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TransactionViewModel>(context);
    return Scaffold(
      appBar: AppBar(title: const Text("Transactions")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddTransactionScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            "Cash Balance: ₹${vm.cashBalance}",
            style: const TextStyle(fontSize: 18),
          ),
          Text(
            "Bank Balance: ₹${vm.bankBalance}",
            style: const TextStyle(fontSize: 18),
          ),
          const Divider(),
          ElevatedButton(
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );

              if (range != null) {
                await _transactionProvider.loadTransactionsBetween(
                  range.start,
                  range.end,
                );
              }
            },
            child: Text("Filter by Date"),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: vm.transactions.length,
              itemBuilder: (context, index) {
                final tx = vm.transactions[index];
                return ListTile(
                  leading: Icon(
                    tx.type == 'Credit'
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: tx.type == 'Credit' ? Colors.green : Colors.red,
                  ),
                  title: Text(tx.title),
                  subtitle: Text(
                    "${tx.type} • ₹${tx.amount} from ${tx.mode}\n"
                    "Balance after: ₹${tx.balanceAfter} (${tx.mode})\n"
                    "Date: ${DateFormat('dd-MM-yyyy HH:mm').format(tx.timestamp)}",
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
