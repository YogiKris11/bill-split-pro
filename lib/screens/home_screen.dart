import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/group.dart';
import '../models/person.dart';
import 'group_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box<Group> groupBox;
  late Box<Person> personBox;

  @override
  void initState() {
    super.initState();
    groupBox = Hive.box<Group>('groups');
    personBox = Hive.box<Person>('people');
  }

  void _addGroupDialog() {
    final TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Create New Group"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: "Group Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final groupName = nameController.text.trim();
              if (groupName.isNotEmpty) {
                final newGroup = Group(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: groupName,
                  memberIds: [],
                  expenseIds: [],
                );
                await groupBox.add(newGroup);
              }
              Navigator.pop(context);
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupCard(Group group) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(group.name),
        subtitle: Text(
          "${group.memberIds.length} members • ${group.expenseIds.length} expenses",
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => GroupDetailScreen(group: group)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BillSplit Pro"),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _addGroupDialog),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: groupBox.listenable(),
        builder: (context, Box<Group> box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text("No groups yet. Tap + to create one."),
            );
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final group = box.getAt(index);
              return group == null ? const SizedBox() : _buildGroupCard(group);
            },
          );
        },
      ),
    );
  }
}
