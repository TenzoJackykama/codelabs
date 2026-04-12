// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'admin_pages/admin_bottom_bar.dart';
import 'admin_pages/admin_state.dart';
import 'admin_pages/admin_user_activity_page.dart';
import 'admin_pages/admin_users_list_page.dart';
import 'event_detail_page.dart';
import 'user_app_bar.dart';
class EventsListPage extends StatefulWidget {
  const EventsListPage({super.key});

  @override
  State<EventsListPage> createState() => _EventsListPageState();
}

class _EventsListPageState extends State<EventsListPage> {
  int _adminTabIndex = 0;

  @override
  void initState() {
    super.initState();
    adminState.addListener(_onAdminChanged);
  }

  @override
  void dispose() {
    adminState.removeListener(_onAdminChanged);
    super.dispose();
  }

  void _onAdminChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = adminState.value;
    if (isAdmin == true) {
      return Scaffold(
        appBar: const UserAppBar(title: 'Lista Eventi'),
        body: _adminTabIndex == 0
            ? _buildEventsListBody(context)
            : _adminTabIndex == 1
                ? const AdminUsersListPage()
                : const AdminUserActivityPage(userName: 'Mario Rossi'),
        bottomNavigationBar: AdminBottomBar(
          currentIndex: _adminTabIndex,
          onTap: (i) => setState(() => _adminTabIndex = i),
        ),
      );
    }

    return Scaffold(
      appBar: const UserAppBar(title: 'Lista Eventi'),
      body: _buildEventsListBody(context),
    );
  }

  Widget _buildEventsListBody(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .orderBy('eventDate', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Errore: ${snapshot.error}'),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 48, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Nessun evento trovato',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Crea il primo evento!',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final docs = snapshot.data!.docs;
        final activeEvents = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['archived'] != true;
        }).toList();
        final archivedEvents = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['archived'] == true;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(8),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Eventi Attivi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ...activeEvents.map((doc) => _buildEventTile(context, doc, archived: false)),
            const Divider(height: 32, thickness: 2),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Eventi Archiviati', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ...archivedEvents.map((doc) => _buildEventTile(context, doc, archived: true)),
          ],
        );
      },
    );
  }

  Widget _buildEventTile(BuildContext context, QueryDocumentSnapshot doc, {required bool archived}) {
    final data = doc.data() as Map<String, dynamic>;
    final title = data['title'] ?? 'Senza titolo';
    final description = data['description'] ?? '';
    final location = data['location'] ?? '';
    final eventDate = data['eventDate'] as Timestamp?;
    String formattedDate = 'Data non disponibile';
    if (eventDate != null) {
      final date = eventDate.toDate();
      formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            archived ? Icons.archive : Icons.event,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (description.isNotEmpty)
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14),
                const SizedBox(width: 4),
                Text(location),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14),
                const SizedBox(width: 4),
                Text(formattedDate),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(archived ? Icons.unarchive : Icons.archive_outlined),
              tooltip: archived ? 'Ripristina evento' : 'Archivia evento',
              onPressed: () => _toggleArchive(context, doc.id, archived),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: archived ? 'Elimina evento' : 'Solo eventi archiviati possono essere eliminati',
              onPressed: archived
                  ? () => _confirmDelete(context, doc.id)
                  : null,
              color: archived ? null : Colors.grey,
            ),
          ],
        ),
        onTap: archived
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailPage(eventDoc: doc),
                  ),
                );
              },
      ),
    );
  }

  Future<void> _toggleArchive(BuildContext context, String docId, bool archived) async {
    try {
      await FirebaseFirestore.instance.collection('events').doc(docId).update({
        'archived': !archived,
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(archived ? 'Evento ripristinato' : 'Evento archiviato')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, String docId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Conferma eliminazione'),
        content: const Text('Vuoi davvero eliminare questo evento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance.collection('events').doc(docId).delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Evento eliminato')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Errore eliminazione: $e')),
          );
        }
      }
    }
  }
}
