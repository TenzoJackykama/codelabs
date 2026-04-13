import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUsersListPage extends StatelessWidget {
  final VoidCallback? onClose;
  const AdminUsersListPage({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista Utenti'),
        leading: onClose != null
            ? IconButton(icon: const Icon(Icons.close), onPressed: onClose)
            : null,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Errore nel caricamento utenti'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Nessun utente trovato'));
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final user = docs[i].data();
              final userId = docs[i].id;
              return ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(user['name'] ?? '—', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(user['email'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Elimina utente',
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Conferma eliminazione'),
                        content: Text('Vuoi eliminare l\'utente "${user['name'] ?? ''}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Annulla'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Elimina', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      try {
                        await FirebaseFirestore.instance.collection('users').doc(userId).delete();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Utente eliminato')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Errore durante l\'eliminazione')),
                        );
                      }
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
