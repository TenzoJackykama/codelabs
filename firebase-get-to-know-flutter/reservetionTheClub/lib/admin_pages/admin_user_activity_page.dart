import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminUserActivityPage extends StatefulWidget {
  final String userName;
  final VoidCallback? onClose;
  const AdminUserActivityPage({super.key, required this.userName, this.onClose});

  @override
  State<AdminUserActivityPage> createState() => _AdminUserActivityPageState();
}

class _AdminUserActivityPageState extends State<AdminUserActivityPage> {
  static const int pageSize = 10;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> _activities = [];
  DocumentSnapshot? _lastDoc;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchActivities();
  }

  Future<void> _fetchActivities() async {
    if (_isLoading || !_hasMore) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('activity_logs')
          .orderBy('timestamp', descending: true)
          .limit(pageSize);
      if (_lastDoc != null) {
        query = query.startAfterDocument(_lastDoc!);
      }
      final snapshot = await query.get();
      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
        _activities.addAll(snapshot.docs);
        if (snapshot.docs.length < pageSize) _hasMore = false;
      } else {
        _hasMore = false;
      }
    } catch (e) {
      _error = e.toString();
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Attività di ${widget.userName}'),
        leading: widget.onClose != null
            ? IconButton(icon: const Icon(Icons.close), onPressed: widget.onClose)
            : null,
      ),
      body: _error != null
          ? Center(child: Text('Errore: $_error'))
          : _activities.isEmpty && _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _activities.isEmpty
                  ? const Center(child: Text('Nessuna attività trovata.'))
                  : ListView.separated(
                      itemCount: _activities.length + (_hasMore ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) {
                        if (i < _activities.length) {
                          final act = _activities[i].data();
                          final type = act['action'] ?? '';
                          final entity = act['entity'] ?? '';
                          final date = (act['timestamp'] as Timestamp?)?.toDate();
                          final userId = act['userId'] ?? '';
                          final entityId = act['entityId'] ?? '';
                          final title = act['title'] ?? '';
                          final bookingName = act['bookingName'] ?? '';
                          final userDisplay = act['userName'] ?? '';
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade300)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(_iconForType(type, entity), size: 32),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          _activityDescription(type, entity, act, title: title, bookingName: bookingName),
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (userDisplay.isNotEmpty || userId.isNotEmpty)
                                    Text(
                                      userDisplay.isNotEmpty
                                          ? 'Utente: ' + userDisplay + ' (ID utente: ' + userId + ')'
                                          : 'ID utente: ' + userId,
                                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                                    ),
                                  if (entityId.isNotEmpty)
                                    Text(
                                      entity == 'event'
                                          ? 'ID evento: ' + entityId
                                          : entity == 'booking'
                                              ? 'ID prenotazione: ' + entityId
                                              : 'ID: ' + entityId,
                                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                                    ),
                                  if (date != null)
                                    Text('Data: ${_formatDate(date)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                ],
                              ),
                            ),
                          );
                        } else {
                          // Load more button
                          if (_isLoading) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: ElevatedButton(
                              onPressed: _fetchActivities,
                              child: const Text('Carica altri'),
                            ),
                          );
                        }
                      },
                    ),
    );
  }

  IconData _iconForType(String type, String entity) {
    if (entity == 'event') {
      switch (type) {
        case 'create':
          return Icons.event_available;
        case 'archive':
          return Icons.archive_outlined;
        case 'delete':
          return Icons.delete_outline;
      }
    } else if (entity == 'booking') {
      switch (type) {
        case 'create':
          return Icons.book_online;
        case 'archive':
          return Icons.archive_outlined;
        case 'delete':
          return Icons.delete_outline;
      }
    }
    return Icons.info_outline;
  }

  String _activityDescription(String type, String entity, Map<String, dynamic> act, {String title = '', String bookingName = ''}) {
    final entityId = act['entityId'] ?? '';
    switch (type) {
      case 'create':
        return entity == 'event'
            ? 'Evento creato: ${title.isNotEmpty ? title : entityId}'
            : 'Prenotazione creata: ${bookingName.isNotEmpty ? bookingName : entityId}';
      case 'archive':
        return entity == 'event'
            ? 'Evento archiviato: ${title.isNotEmpty ? title : entityId}'
            : 'Prenotazione archiviata: ${bookingName.isNotEmpty ? bookingName : entityId}';
      case 'delete':
        return entity == 'event'
            ? 'Evento eliminato: ${title.isNotEmpty ? title : entityId}'
            : 'Prenotazione eliminata: ${bookingName.isNotEmpty ? bookingName : entityId}';
      default:
        return 'Azione: $type su $entity';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
