import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


import 'admin_pages/event_pdf_generator.dart';
import 'local_counts.dart';
import 'prenotazione_form_sheet.dart';
import 'common/scrolling_app_bar.dart';

// Design colors
const _bgColor = Color(0xFF121212);
const _cardColor = Color(0xFF1E1E1E);
const _surfaceColor = Color(0xFF252525);
const _accentColor = Color(0xFFEE8C2B);
const _textPrimary = Colors.white;
const _textSecondary = Color(0xFF9E9E9E);
const _dividerColor = Color(0xFF2C2C2C);

class EventDetailPage extends StatefulWidget {
  final DocumentSnapshot eventDoc;

  const EventDetailPage({super.key, required this.eventDoc});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late DateTime? _eventDate;

  @override
  void initState() {
    super.initState();
    final data = widget.eventDoc.data() as Map<String, dynamic>;
    _nameController = TextEditingController(text: data['title'] ?? '');
    _descriptionController = TextEditingController(text: data['description'] ?? '');
    final ts = data['eventDate'] as Timestamp?;
    _eventDate = ts?.toDate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _eventDate = picked;
      });
    }
  }

  Future<void> _saveEdits() async {
    final docRef = widget.eventDoc.reference;
    await docRef.update({
      'title': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'eventDate': _eventDate != null ? Timestamp.fromDate(_eventDate!) : null,
    });
    setState(() {
      _isEditing = false;
    });
    // Optionally show a snackbar or feedback
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.eventDoc.data() as Map<String, dynamic>;
    final location = data['location'] ?? '';
    final createdAt = data['createdAt'] as Timestamp?;
    final formattedCreated = createdAt != null
        ? DateFormat('dd/MM/yyyy').format(createdAt.toDate())
        : '-';
    final formattedDate = _eventDate != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(_eventDate!)
        : 'Data non disponibile';

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: ScrollingAppBar(
        isEditing: _isEditing,
        titleController: _nameController,
        onEdit: () => setState(() => _isEditing = true),
        onSave: () async => await _saveEdits(),
        backgroundColor: _cardColor,
        textColor: _textPrimary,
        accentColor: _accentColor,
        hintColor: _textSecondary,
        hintText: 'Nome evento',
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER INFO EVENTO ---
            Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              decoration: BoxDecoration(
                color: _cardColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(6),
                    bottomRight: Radius.circular(6),
                  )
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: _dividerColor, height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: _accentColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        location.isNotEmpty ? location : 'N/D',
                        style: const TextStyle(
                          color: _textPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        !_isEditing ? Icons.calendar_today_outlined : Icons.edit_calendar,
                        color: _accentColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      _isEditing
                          ? InkWell(
                              onTap: _pickDate,
                              child: Text(
                                    formattedDate,
                                    style: const TextStyle(
                                      color: _accentColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                            )
                          : Text(
                              formattedDate,
                              style: const TextStyle(
                                color: _textPrimary,
                                fontSize: 15,
                              ),
                            ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.history,
                        color: _textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Creato il $formattedCreated',
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  if (_isEditing || _descriptionController.text.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(color: _dividerColor, height: 1),
                    const SizedBox(height: 12),
                    _isEditing
                        ? TextField(
                            controller: _descriptionController,
                            maxLines: 4,
                            style: const TextStyle(
                              color: _textSecondary,
                              fontSize: 14,
                              height: 1.5,
                            ),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: 'Descrizione evento',
                              hintStyle: TextStyle(color: _textSecondary),
                            ),
                          )
                        : Text(
                            _descriptionController.text,
                            style: const TextStyle(
                              color: _textSecondary,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            // --- BODY SCROLLABILE ---
            StreamBuilder<QuerySnapshot>(
              stream: widget.eventDoc.reference.collection('prenotazioni').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _accentColor),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Errore: ${snapshot.error}',
                      style: const TextStyle(color: _textSecondary),
                    ),
                  );
                }
                final docs = snapshot.data?.docs ?? [];
                final attive = docs
                    .where((d) => (d['archiviata'] != true))
                    .toList();
                final archiviate = docs
                    .where((d) => (d['archiviata'] == true))
                    .toList();
                final tipi = ['Apericena', 'Cena', 'Dopocena', 'Altro'];
                final Map<String, int> riepilogo = {for (var t in tipi) t: 0};
                int totale = 0;
                for (final d in attive) {
                  final tipo = d['tipo'] ?? 'Altro';
                  int n = d['partecipanti'] is int
                      ? d['partecipanti']
                      : int.tryParse('${d['partecipanti']}') ?? 1;
                  riepilogo[tipo] = (riepilogo[tipo] ?? 0) + n;
                  totale += n;
                }

                return Container(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- RIEPILOGO ---
                      Container(
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _dividerColor),
                        ),
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.people_alt_outlined,
                                  color: _accentColor,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Riepilogo Partecipanti',
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...tipi.map(
                              (t) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: _tipoBadgeColor(t),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          t,
                                          style: const TextStyle(
                                            color: _textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${riepilogo[t]}',
                                      style: const TextStyle(
                                        color: _textPrimary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Divider(color: _dividerColor),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Totale Partecipanti',
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _accentColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _accentColor.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    '$totale',
                                    style: const TextStyle(
                                      color: _accentColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // --- LISTA ATTIVE ---
                      _sectionHeader('Prenotazioni Attive', attive.length),
                      const SizedBox(height: 12),
                      _buildPrenotazioniCards(
                        attive,
                        context,
                        action: (msg) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(msg)));
                        },
                      ),
                      const SizedBox(height: 24),
                      // --- LISTA ARCHIVIATE ---
                      _sectionHeader('Archiviate', archiviate.length),
                      const SizedBox(height: 12),
                      _buildPrenotazioniCards(
                        archiviate,
                        context,
                        action: (msg) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(msg)));
                        },
                      ),
                      const SizedBox(height: 100), // spazio per i bottoni fissi
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      // --- BOTTONI FISSI IN BASSO ---
      bottomNavigationBar: Container(
        color: _cardColor,
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bottone aggiungi prenotazione
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add, color: Colors.black),
                label: const Text(
                  'Aggiungi Prenotazione',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    backgroundColor: _surfaceColor,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    builder: (context) => ReservationFormSheet(
                      onSubmit: (prenotazione) async {
                        await widget.eventDoc.reference
                            .collection('prenotazioni')
                            .add({
                              ...prenotazione,
                              'archiviata': false,
                              'createdAt': FieldValue.serverTimestamp(),
                            });
                        // Increment local future people count
                        final n = prenotazione['partecipanti'] is int
                          ? prenotazione['partecipanti']
                          : int.tryParse('${prenotazione['partecipanti']}') ?? 1;
                        for (int i = 0; i < n; i++) {
                          await LocalCounts.incrementFuturePeople();
                        }
                      },),
                   );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Bottone salva/condividi PDF - logica invariata
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                icon: const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: _textSecondary,
                  size: 18,
                ),
                label: const Text(
                  'Salva e Condividi PDF',
                  style: TextStyle(color: _textSecondary, fontSize: 14),
                ),
                onPressed: () async {
                  final data2 = widget.eventDoc.data() as Map<String, dynamic>;
                  final title2 = data2['title'] ?? '';
                  final description2 = data2['description'] ?? '';
                  final location2 = data2['location'] ?? '';
                  final eventDate2 = data2['eventDate'] as Timestamp?;
                  final createdAt2 = data2['createdAt'] as Timestamp?;
                  final snapshot = await widget.eventDoc.reference
                      .collection('prenotazioni')
                      .get();
                  final docs2 = snapshot.docs;
                  final tipi2 = ['Apericena', 'Cena', 'Dopocena', 'Altro'];
                  final Map<String, int> riepilogo2 = {
                    for (var t in tipi2) t: 0,
                  };
                  int totale2 = 0;
                  for (final d in docs2.where(
                    (d) => (d['archiviata'] != true),
                  )) {
                    final tipo = d['tipo'] ?? 'Altro';
                    int n = d['partecipanti'] is int
                        ? d['partecipanti']
                        : int.tryParse('${d['partecipanti']}') ?? 1;
                    riepilogo2[tipo] = (riepilogo2[tipo] ?? 0) + n;
                    totale2 += n;
                  }
                  try {
                    await EventPdfGenerator.saveAndSharePdf(
                      title: title2,
                      description: description2,
                      location: location2,
                      eventDate: eventDate2?.toDate(),
                      createdAt: createdAt2?.toDate(),
                      riepilogo: riepilogo2,
                      totalePartecipanti: totale2,
                    );
                  } catch (error) {
                    print('Errore condivisione PDF: $error');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Errore PDF: $error')),
                      );
                    }
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _dividerColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String label, int count) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: const TextStyle(color: _textSecondary, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Color _tipoBadgeColor(String tipo) {
    switch (tipo) {
      case 'Apericena':
        return const Color(0xFF4FC3F7);
      case 'Cena':
        return const Color(0xFFCE93D8);
      case 'Dopocena':
        return const Color(0xFF80CBC4);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  Widget _buildPrenotazioniCards(
    List<QueryDocumentSnapshot> docs,
    BuildContext context, {
    required Function(String) action,
  }) {
    if (docs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Text(
            'Nessuna prenotazione',
            style: TextStyle(
              color: _textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }
    return Column(
      children: docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        final isArchived = data['archiviata'] == true;
        final tipo = data['tipo'] ?? '';
        final badgeColor = _tipoBadgeColor(tipo);
        final avatarLetter = (data['nominativo'] ?? '?').toString().isNotEmpty
            ? (data['nominativo'] ?? '?')
                  .toString()
                  .substring(0, 1)
                  .toUpperCase()
            : '?';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _dividerColor),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: badgeColor.withValues(alpha: 0.2),
                      child: Text(
                        avatarLetter,
                        style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        data['nominativo'] ?? '',
                        style: const TextStyle(
                          color: _textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isArchived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                        color: _textSecondary,
                        size: 20,
                      ),
                      tooltip: isArchived ? 'Ripristina' : 'Archivia',
                      onPressed: () async {
                        await d.reference.update({'archiviata': !isArchived});
                        action(
                          isArchived
                              ? 'Prenotazione ripristinata'
                              : 'Prenotazione archiviata',
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: isArchived ? Colors.red.shade300 : _dividerColor,
                        size: 20,
                      ),
                      tooltip: isArchived
                          ? 'Elimina prenotazione'
                          : 'Solo le prenotazioni archiviate possono essere eliminate',
                      onPressed: isArchived
                          ? () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: _cardColor,
                                  title: const Text(
                                    'Conferma eliminazione',
                                    style: TextStyle(color: _textPrimary),
                                  ),
                                  content: const Text(
                                    'Vuoi davvero eliminare questa prenotazione?',
                                    style: TextStyle(color: _textSecondary),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(false),
                                      child: const Text(
                                        'Annulla',
                                        style: TextStyle(color: _textSecondary),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(true),
                                      child: Text(
                                        'Elimina',
                                        style: TextStyle(
                                          color: Colors.red.shade300,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                try {
                                  await d.reference.delete();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Prenotazione eliminata'),
                                      ),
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
                            }
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    // Badge tipo
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: badgeColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        tipo,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Partecipanti
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 14,
                          color: _textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${data['partecipanti'] ?? ''}',
                          style: const TextStyle(
                            color: _textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    // Orario
                    if ((data['orario'] ?? '').toString().isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: _textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            data['orario'] ?? '',
                            style: const TextStyle(
                              color: _textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if ((data['contatto'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.contact_phone_outlined,
                        size: 14,
                        color: _textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        data['contatto'] ?? '',
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
                if ((data['note'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.note_outlined,
                        size: 14,
                        color: _textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          data['note'] ?? '',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
