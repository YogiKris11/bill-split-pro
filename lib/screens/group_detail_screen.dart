import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/group.dart';
import '../models/expense.dart';
import '../models/person.dart';
import 'settle_up_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final Group group;

  const GroupDetailScreen({super.key, required this.group});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late Box<Person> personBox;
  late Box<Expense> expenseBox;
  late Group group;

  @override
  void initState() {
    super.initState();
    personBox = Hive.box<Person>('people');
    expenseBox = Hive.box<Expense>('expenses');
    group = widget.group;
  }

  // Add Expense
  void _addExpenseDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String? selectedPayerId;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedPayerId,
              hint: const Text("Paid by"),
              items: group.memberIds.map((id) {
                final person = personBox.get(int.tryParse(id));
                return DropdownMenuItem(
                  value: id,
                  child: Text(person?.name ?? "Unknown"),
                );
              }).toList(),
              onChanged: (v) => setState(() => selectedPayerId = v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final amount =
                  double.tryParse(amountController.text.trim()) ?? 0.0;
              if (title.isNotEmpty && amount > 0 && selectedPayerId != null) {
                final newExpense = Expense(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: title,
                  amount: amount,
                  paidBy: selectedPayerId!,
                  sharedBy: List.from(group.memberIds),
                  date: DateTime.now(),
                );
                final key = await expenseBox.add(newExpense);
                setState(() {
                  group.expenseIds.add(key.toString());
                  group.save();
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // Add Member
  void _addMemberDialog() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Member"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: "Member Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                final newPerson = Person(name: name);
                final key = await personBox.add(newPerson);
                setState(() {
                  group.memberIds.add(key.toString());
                  group.save();
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // Calculate each person's balance
  double _getBalance(String personId) {
    double paid = 0, share = 0;
    for (var eid in group.expenseIds) {
      final e = expenseBox.get(int.parse(eid));
      if (e != null) {
        if (e.paidBy == personId) paid += e.amount;
        if (e.sharedBy.contains(personId))
          share += e.amount / e.sharedBy.length;
      }
    }
    return paid - share;
  }

  @override
  Widget build(BuildContext context) {
    final members = group.memberIds
        .map((id) => personBox.get(int.parse(id)))
        .whereType<Person>()
        .toList();
    final expenses = group.expenseIds
        .map((eid) => expenseBox.get(int.parse(eid)))
        .whereType<Expense>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: "Settle Up",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettleUpScreen(group: group)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Expense",
            onPressed: _addExpenseDialog,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Members",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...members.map((m) {
            final balance = _getBalance(m.key.toString());
            return ListTile(
              title: Text(m.name),
              subtitle: Text("Balance: ₹${balance.toStringAsFixed(2)}"),
              onLongPress: () async {
                bool? ok = await showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Remove Member?"),
                    content: Text("Delete ${m.name} from this group?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  setState(() {
                    group.memberIds.remove(m.key.toString());
                    group.save();
                  });
                }
              },
            );
          }),
          const Divider(),
          const Text(
            "Expenses",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...expenses.map((e) {
            final payer = personBox.get(int.parse(e.paidBy));
            return ListTile(
              title: Text(e.title),
              subtitle: Text(
                "₹${e.amount} paid by ${payer?.name ?? 'Unknown'}",
              ),
              onLongPress: () async {
                bool? ok = await showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Remove Expense?"),
                    content: Text("Delete \"${e.title}\"?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await expenseBox.delete(int.parse(e.key.toString()));
                  setState(() {
                    group.expenseIds.remove(e.key.toString());
                    group.save();
                  });
                }
              },
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text("Add Member"),
        onPressed: _addMemberDialog,
      ),
    );
  }
}
