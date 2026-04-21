import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../common/scrolling_app_bar.dart';

class AdminUserActivityPage extends StatefulWidget {
  final String userName;
  final VoidCallback? onClose;
  const AdminUserActivityPage({super.key, required this.userName, this.onClose});

  @override
  State<AdminUserActivityPage> createState() => _AdminUserActivityPageState();
}

class _AdminUserActivityPageState extends State<AdminUserActivityPage> {
  static const int _pageSize = 10;
  static const _bg = Color(0xFF1A1616);
  static const _cardColor = Color(0xFF2A2320);
  static const _orange = Color(0xFFE57C1E);
  static const _labelStyle = TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2);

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
    setState(() { _isLoading = true; _error = null; });
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('activity_logs')
          .orderBy('timestamp', descending: true)
          .limit(_pageSize);
      if (_lastDoc != null) query = query.startAfterDocument(_lastDoc!);
      final snapshot = await query.get();
      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
        _activities.addAll(snapshot.docs);
        if (snapshot.docs.length < _pageSize) _hasMore = false;
      } else {
        _hasMore = false;
      }
    } catch (e) {
      _error = e.toString();
    }
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController _appBarTitleController = TextEditingController(text: 'ATTIVITÀ');
    bool _isEditingTitle = false;
    return Scaffold(
      backgroundColor: _bg,
      appBar: ScrollingAppBar(
        isEditing: _isEditingTitle,
        titleController: _appBarTitleController,
        onEdit: () {},
        onSave: () {},
        backgroundColor: _bg,
        textColor: Colors.white,
        accentColor: _orange,
        hintColor: Colors.white54,
        hintText: 'ATTIVITÀ',
        onBack: widget.onClose ?? () => Navigator.of(context).pop(),
        actions: [],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text('LOG ATTIVITÀ UTENTI', style: _labelStyle),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(child: Text('Errore: $_error', style: const TextStyle(color: Colors.white54)));
    }
    if (_activities.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator(color: _orange));
    }
    if (_activities.isEmpty) {
      return const Center(child: Text('Nessuna attività trovata', style: TextStyle(color: Colors.white38)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      itemCount: _activities.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i >= _activities.length) {
          return _isLoading
              ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator(color: _orange)))
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: GestureDetector(
                      onTap: _fetchActivities,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Color.fromRGBO(_orange.red, _orange.green, _orange.blue, (0.4 * 255))),
                        ),
                        child: const Text('Carica altri', style: TextStyle(color: _orange, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                );
        }

        final act = _activities[i].data();
        final type = act['action'] ?? '';
        final entity = act['entity'] ?? '';
        final date = (act['timestamp'] as Timestamp?)?.toDate();
        final userId = act['userId'] ?? '';
        final entityId = act['entityId'] ?? '';
        final title = act['title'] ?? '';
        final bookingName = act['bookingName'] ?? '';
        final userDisplay = act['userDisplayName'] ?? act['userName'] ?? userId;
        final description = _activityDescription(type, entity, act, title: title, bookingName: bookingName);
        final icon = _iconForType(type, entity);
        final iconColor = _iconColor(type);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon badge
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(iconColor.red, iconColor.green, iconColor.blue, (0.12 * 255)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(description, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(userDisplay, style: const TextStyle(color: Colors.white54, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (date != null) ...[
                        const SizedBox(height: 2),
                        Text(_formatDate(date), style: TextStyle(color: Color.fromRGBO(_orange.red, _orange.green, _orange.blue, (0.7 * 255)), fontSize: 11)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _iconColor(String type) {
    switch (type) {
      case 'create': return Colors.greenAccent;
      case 'archive': return _orange;
      case 'delete': return Colors.redAccent;
      default: return Colors.white54;
    }
  }

  IconData _iconForType(String type, String entity) {
    if (entity == 'event') {
      switch (type) {
        case 'create': return Icons.event_available;
        case 'archive': return Icons.archive_outlined;
        case 'delete': return Icons.delete_outline;
      }
    } else if (entity == 'booking') {
      switch (type) {
        case 'create': return Icons.book_online;
        case 'archive': return Icons.archive_outlined;
        case 'delete': return Icons.delete_outline;
      }
    }
    return Icons.info_outline;
  }

  String _activityDescription(String type, String entity, Map<String, dynamic> act, {String title = '', String bookingName = ''}) {
    final entityId = act['entityId'] ?? '';
    switch (type) {
      case 'create':
        return entity == 'event' ? 'Evento creato: ${title.isNotEmpty ? title : entityId}' : 'Prenotazione creata: ${bookingName.isNotEmpty ? bookingName : entityId}';
      case 'archive':
        return entity == 'event' ? 'Evento archiviato: ${title.isNotEmpty ? title : entityId}' : 'Prenotazione archiviata: ${bookingName.isNotEmpty ? bookingName : entityId}';
      case 'delete':
        return entity == 'event' ? 'Evento eliminato: ${title.isNotEmpty ? title : entityId}' : 'Prenotazione eliminata: ${bookingName.isNotEmpty ? bookingName : entityId}';
      default:
        return 'Azione: $type su $entity';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
