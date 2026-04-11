import 'package:flutter/material.dart';

class AdminUsersListPage extends StatelessWidget {
  final VoidCallback? onClose;
  const AdminUsersListPage({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    // MOCK: Replace with real user list from Firestore or API
    final users = [
      {'name': 'Mario Rossi', 'email': 'mario.rossi@email.com'},
      {'name': 'Giulia Bianchi', 'email': 'giulia.bianchi@email.com'},
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista Utenti'),
        leading: onClose != null
            ? IconButton(icon: const Icon(Icons.close), onPressed: onClose)
            : null,
      ),
      body: ListView.separated(
        itemCount: users.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) {
          final user = users[i];
          return ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(user['name']!),
            subtitle: Text(user['email']!),
          );
        },
      ),
    );
  }
}
