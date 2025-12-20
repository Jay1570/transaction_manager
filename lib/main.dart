import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'view/home_screen.dart';
import 'viewmodels/transaction_viewmodel.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TransactionViewModel()..loadTransactions(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
        themeMode: ThemeMode.system,
      ),
    ),
  );
}
