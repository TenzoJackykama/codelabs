// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'admin_pages/admin_state.dart';
import 'event_detail_page.dart';
import 'user_app_bar.dart';

class EventsListPage extends StatefulWidget {
  const EventsListPage({super.key});

  @override
  State<EventsListPage> createState() => _EventsListPageState();
}

class _EventsListPageState extends State<EventsListPage> {
  static const Color _bg = Color(0xFF181818); // Dark background
  static const Color _cardBg = Color(0xFF232323); // Dark card
  static const Color _orange = Color(0xFFE87722);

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

  void _onAdminChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: const QueenMotoClubAppBar(title: 'Lista Eventi'),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .orderBy('eventDate', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _orange));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Errore: ${snapshot.error}',
                style: const TextStyle(color: Colors.white70)),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.event_busy, size: 56, color: Colors.grey),
              SizedBox(height: 14),
              Text('Nessun evento trovato',
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
            ]),
          );
        }

        final docs = snapshot.data!.docs;
        final active =
            docs.where((d) => (d.data() as Map)['archived'] != true).toList();
        final archived =
            docs.where((d) => (d.data() as Map)['archived'] == true).toList();

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            _sectionHeader('Eventi Attivi'),
            ...active.map((doc) => _buildCard(context, doc, archived: false)),
            const SizedBox(height: 6),
            _sectionHeader('Eventi Archiviati'),
            ...archived.reversed.map((doc) => _buildCard(context, doc, archived: true)),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _sectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, QueryDocumentSnapshot doc,
      {required bool archived}) {
    final data = doc.data() as Map<String, dynamic>;
    final title = (data['title'] ?? 'Senza titolo') as String;
    final description = (data['description'] ?? '') as String;
    final location = (data['location'] ?? '') as String;
    final eventDate = data['eventDate'] as Timestamp?;
    final formattedDate = eventDate != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(eventDate.toDate())
        : '--/--/---- --:--';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EventDetailPage(eventDoc: doc)),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF232323), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: Calendar icon evidenziatore
                  Container(
                    margin: const EdgeInsets.only(right: 14),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                       color: archived
                           ? const Color(0xFF353535)
                           : _orange.withAlpha((0.18 * 255).toInt()), // evidenziatore
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.event,
                      color: archived ? Colors.grey[500] : _orange,
                      size: 28,
                    ),
                  ),
                  // Main info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: archived ? Colors.grey[400] : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 14, color: Colors.grey[700]),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                location.isEmpty ? '-' : location,
                                style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 13, color: Colors.grey[700]),
                            const SizedBox(width: 3),
                            Text(
                              formattedDate,
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                   // Actions: colonna verticale a destra
                   Padding(
                     padding: const EdgeInsets.only(left: 10, right: 2),
                     child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         IconButton(
                           icon: Icon(
                             archived ? Icons.unarchive : Icons.archive,
                             color: const Color(0xFFE0E0E0),
                             size: 22,
                           ),
                           onPressed: () => _toggleArchive(context, doc.id, archived),
                           tooltip: archived ? 'Ripristina' : 'Archivia',
                           padding: EdgeInsets.zero,
                           constraints: const BoxConstraints(),
                         ),
                         if (archived)
                           Padding(
                             padding: const EdgeInsets.only(top: 6),
                             child: IconButton(
                               icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                               onPressed: () => _confirmDelete(context, doc.id),
                               tooltip: 'Elimina',
                               padding: EdgeInsets.zero,
                               constraints: const BoxConstraints(),
                             ),
                           ),
                       ],
                     ),
                   ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // _actionBtn removed as it's no longer used in the new design

  Future<void> _toggleArchive(
      BuildContext context, String docId, bool archived) async {
    try {
      await FirebaseFirestore.instance
          .collection('events')
          .doc(docId)
          .update({'archived': !archived});
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                archived ? 'Evento ripristinato' : 'Evento archiviato')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Errore: $e')));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, String docId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardBg,
        title:
            const Text('Elimina evento', style: TextStyle(color: Colors.white)),
        content: const Text(
            'Vuoi davvero eliminare questo evento? L\'azione è irreversibile.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child:
                  const Text('Annulla', style: TextStyle(color: Colors.grey))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Elimina',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('events')
            .doc(docId)
            .delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Evento eliminato')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Errore: $e')));
        }
      }
    }
  }
}
