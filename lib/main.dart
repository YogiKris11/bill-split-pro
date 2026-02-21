import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/person.dart';
import 'models/expense.dart';
import 'models/group.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // ✅ Optional reset: clean corrupted or outdated test data
  // 🚨 WARNING: Uncomment this only once to clear bad data
  // await Hive.deleteBoxFromDisk('people');
  // await Hive.deleteBoxFromDisk('expenses');
  // await Hive.deleteBoxFromDisk('groups');

  // ✅ Register adapters
  Hive.registerAdapter(PersonAdapter());
  Hive.registerAdapter(ExpenseAdapter());
  Hive.registerAdapter(GroupAdapter());

  // ✅ Open boxes (safe & required)
  await Hive.openBox<Person>('people');
  await Hive.openBox<Expense>('expenses');
  await Hive.openBox<Group>('groups');

  runApp(const BillSplitApp());
}

class BillSplitApp extends StatelessWidget {
  const BillSplitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BillSplit Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
