import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 1)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String paidBy; // ID of the person who paid

  @HiveField(4)
  List<String> sharedBy; // IDs of people sharing this

  @HiveField(5)
  DateTime date;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.sharedBy,
    required this.date,
  });
}
