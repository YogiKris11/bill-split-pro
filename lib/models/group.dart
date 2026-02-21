import 'package:hive/hive.dart';

part 'group.g.dart';

@HiveType(typeId: 2)
class Group extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<String> memberIds;

  @HiveField(3)
  List<String> expenseIds;

  Group({
    required this.id,
    required this.name,
    required this.memberIds,
    required this.expenseIds,
  });
}
