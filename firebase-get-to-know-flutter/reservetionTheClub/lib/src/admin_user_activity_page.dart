import 'package:flutter/material.dart';

class AdminUserActivityPage extends StatelessWidget {
  final String userName;
  final VoidCallback? onClose;
  const AdminUserActivityPage({super.key, required this.userName, this.onClose});

  @override
  Widget build(BuildContext context) {
    // MOCK: Replace with real activity list from Firestore or API
    final activities = [
      {'type': 'Prenotazione', 'desc': 'Prenotato evento "Aperitivo"', 'date': '2024-03-01'},
      {'type': 'Archiviazione', 'desc': 'Archiviato evento "Cena Sociale"', 'date': '2024-02-15'},
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text('Attività di $userName'),
        leading: onClose != null
            ? IconButton(icon: const Icon(Icons.close), onPressed: onClose)
            : null,
      ),
      body: ListView.separated(
        itemCount: activities.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) {
          final act = activities[i];
          return ListTile(
            leading: Icon(act['type'] == 'Prenotazione' ? Icons.event_available : Icons.archive_outlined),
            title: Text(act['desc']!),
            subtitle: Text('Data: ${act['date']}'),
          );
        },
      ),
    );
  }
}
