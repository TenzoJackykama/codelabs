import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'admin_pages/event_pdf_generator.dart';
import 'prenotazione_form_sheet.dart';
import 'user_app_bar.dart';

class EventDetailPage extends StatelessWidget {
  final DocumentSnapshot eventDoc;
  const EventDetailPage({super.key, required this.eventDoc});

  @override
  Widget build(BuildContext context) {
    final data = eventDoc.data() as Map<String, dynamic>;
    final title = data['title'] ?? '';
    final description = data['description'] ?? '';
    final location = data['location'] ?? '';
    final eventDate = data['eventDate'] as Timestamp?;
    final formattedDate = eventDate != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(eventDate.toDate())
        : 'Data non disponibile';
    final createdAt = data['createdAt'] as Timestamp?;
    final formattedCreated = createdAt != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(createdAt.toDate())
        : '-';

    return Scaffold(
      appBar: UserAppBar(title: title),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Luogo: $location', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            Text('Data evento: $formattedDate', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            Text('Creato il: $formattedCreated', style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const Divider(height: 32),
            Text('Descrizione:', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            // --- RIEPILOGO PARTECIPANTI E TABELLE ---
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: eventDoc.reference.collection('prenotazioni').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Errore: ${snapshot.error}'));
                  }
                  final docs = snapshot.data?.docs ?? [];
                  // Divisione attive/archiviate
                  final attive = docs.where((d) => (d['archiviata'] != true)).toList();
                  final archiviate = docs.where((d) => (d['archiviata'] == true)).toList();
                  // Riepilogo per tipo
                  final tipi = ['Apericena', 'Cena', 'Dopocena', 'Altro'];
                  final Map<String, int> riepilogo = {for (var t in tipi) t: 0};
                  int totale = 0;
                  for (final d in attive) {
                    final tipo = d['tipo'] ?? 'Altro';
                    int n = d['partecipanti'] is int ? d['partecipanti'] : int.tryParse('${d['partecipanti']}') ?? 1;
                    riepilogo[tipo] = (riepilogo[tipo] ?? 0) + n;
                    totale += n;
                  }
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- RIEPILOGO ---
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400, width: 1.2),
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Riepilogo Partecipanti (Attivi)', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                ...tipi.map((t) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(t, style: const TextStyle(fontSize: 16)),
                                      Text('${riepilogo[t]}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    ],
                                  ),
                                )),
                                const Divider(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: const [
                                    Text('Totale Partecipanti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    // Il valore viene dopo
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text('$totale', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        // --- LISTA ATTIVE ---
                        const Text('Lista Prenotazioni Attive', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildPrenotazioniCards(attive, context, action: (String isArchived) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(isArchived)),
                          );
                        }),
                        const SizedBox(height: 24),
                        // --- LISTA ARCHIVIATE ---
                        const Text('Prenotazioni Archiviate', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildPrenotazioniCards(archiviate, context, action: (String isArchived) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(isArchived)),
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
            // --- BOTTONE ESPORTA PDF ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Condividi PDF'),
                onPressed: () async {
                  final eventDateDT = eventDate?.toDate();
                  final createdAtDT = createdAt?.toDate();
                  final snapshot = await eventDoc.reference.collection('prenotazioni').get();
                  final docs = snapshot.docs;
                  final tipi = ['Apericena', 'Cena', 'Dopocena', 'Altro'];
                  final Map<String, int> riepilogo = {for (var t in tipi) t: 0};
                  int totale = 0;
                  for (final d in docs.where((d) => (d['archiviata'] != true))) {
                    final tipo = d['tipo'] ?? 'Altro';
                    int n = d['partecipanti'] is int ? d['partecipanti'] : int.tryParse('${d['partecipanti']}') ?? 1;
                    riepilogo[tipo] = (riepilogo[tipo] ?? 0) + n;
                    totale += n;
                  }
                  try {
                     await EventPdfGenerator.generateAndSave(
                      title: title,
                      description: description,
                      location: location,
                      eventDate: eventDateDT,
                      createdAt: createdAtDT,
                      riepilogo: riepilogo,
                      totalePartecipanti: totale,
                    );
                  } catch (error) {
                    print('Errore condivisione PDF: $error');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Errore condivisione PDF: $error')),
                      );
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            // --- BOTTONE AGGIUNGI PRENOTAZIONE ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Aggiungi Prenotazione'),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => PrenotazioneFormSheet(
                      onSubmit: (prenotazione) async {
                        // Salva la prenotazione nella subcollection
                        await eventDoc.reference.collection('prenotazioni').add({
                          ...prenotazione,
                          'archiviata': false,
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrenotazioniCards(List<QueryDocumentSnapshot> docs,  BuildContext context, {required Function(String) action}) {
    if (docs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('Nessuna prenotazione'),
      );
    }
    return Column(
      children: docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        final isArchived = data['archiviata'] == true;
        final tipo = data['tipo'] ?? '';
        Color chipColor;
        switch (tipo) {
          case 'Apericena': chipColor = Colors.blue.shade100; break;
          case 'Cena': chipColor = Colors.purple.shade100; break;
          case 'Dopocena': chipColor = Colors.green.shade100; break;
          case 'Altro': chipColor = Colors.grey.shade200; break;
          default: chipColor = Colors.grey.shade200;
        }
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400, width: 1.2),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08), // fallback to withOpacity for compatibility
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: chipColor,
                      child: Text((data['nominativo'] ?? '?').toString().substring(0, 1).toUpperCase()),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        data['nominativo'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(isArchived ? Icons.unarchive : Icons.archive_outlined),
                      tooltip: isArchived ? 'Ripristina prenotazione' : 'Archivia prenotazione',
                      onPressed: () async {
                        await d.reference.update({'archiviata': !isArchived});
                        action(isArchived ? 'ripristinata' : 'archiviata');
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: isArchived ? 'Elimina prenotazione' : 'Solo prenotazioni archiviate possono essere eliminate',
                      onPressed: isArchived
                          ? () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Conferma eliminazione'),
                                  content: const Text('Vuoi davvero eliminare questa prenotazione?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(false),
                                      child: const Text('Annulla'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(true),
                                      child: const Text('Elimina'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                try {
                                  await d.reference.delete();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Prenotazione eliminata')),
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
                          : null,
                      color: isArchived ? null : Colors.grey,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: chipColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(tipo, style: const TextStyle(fontSize: 14)),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.people_outline, size: 16),
                    const SizedBox(width: 4),
                    Text('N. ${data['partecipanti'] ?? ''}'),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 16),
                    const SizedBox(width: 4),
                    Text(data['orario'] ?? ''),
                  ],
                ),
                if ((data['contatto'] ?? '').toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.contact_phone_outlined, size: 16),
                        const SizedBox(width: 4),
                        Text(data['contatto'] ?? ''),
                      ],
                    ),
                  ),
                if ((data['note'] ?? '').toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.note_outlined, size: 16),
                        const SizedBox(width: 4),
                        Flexible(child: Text(data['note'] ?? "", maxLines: 3, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

