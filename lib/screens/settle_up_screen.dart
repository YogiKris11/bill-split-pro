import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/group.dart';
import '../models/person.dart';
import '../models/expense.dart';

class SettleUpScreen extends StatelessWidget {
  final Group group;

  const SettleUpScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final personBox = Hive.box<Person>('people');
    final expenseBox = Hive.box<Expense>('expenses');

    // Step 1: Calculate net balances
    final Map<String, double> netBalances = {};

    for (final id in group.memberIds) {
      netBalances[id] = 0.0;
    }

    for (final eid in group.expenseIds) {
      final expense = expenseBox.get(int.tryParse(eid));
      if (expense != null) {
        final paidBy = expense.paidBy;
        final sharedBy = expense.sharedBy;
        final amount = expense.amount;

        netBalances[paidBy] = (netBalances[paidBy] ?? 0) + amount;

        final share = amount / sharedBy.length;
        for (final id in sharedBy) {
          netBalances[id] = (netBalances[id] ?? 0) - share;
        }
      }
    }

    // Step 2: Split into givers and receivers
    final List<_Balance> creditors = [];
    final List<_Balance> debtors = [];

    netBalances.forEach((id, amount) {
      if (amount > 0.01) {
        creditors.add(_Balance(id, amount));
      } else if (amount < -0.01) {
        debtors.add(_Balance(id, amount));
      }
    });

    creditors.sort((a, b) => b.amount.compareTo(a.amount));
    debtors.sort((a, b) => a.amount.compareTo(b.amount)); // most negative first

    // Step 3: Build transactions
    final List<String> settlements = [];

    int i = 0, j = 0;
    while (i < debtors.length && j < creditors.length) {
      final debtor = debtors[i];
      final creditor = creditors[j];

      final settleAmount = [
        -debtor.amount,
        creditor.amount,
      ].reduce((a, b) => a < b ? a : b);

      settlements.add(
        "${personBox.get(debtor.id)?.name ?? 'Unknown'} owes ${personBox.get(creditor.id)?.name ?? 'Unknown'} ₹${settleAmount.toStringAsFixed(2)}",
      );

      debtor.amount += settleAmount;
      creditor.amount -= settleAmount;

      if (debtor.amount.abs() < 0.01) i++;
      if (creditor.amount.abs() < 0.01) j++;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Settle Up")),
      body: settlements.isEmpty
          ? const Center(child: Text("Everyone is settled up 🎉"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: settlements.length,
              itemBuilder: (_, index) => ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(settlements[index]),
              ),
            ),
    );
  }
}

class _Balance {
  final String id;
  double amount;

  _Balance(this.id, this.amount);
}
