import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';


class EventPdfGenerator {
  /// Genera il PDF e lo salva internamente, mostrando il path in console.
  static Future<String> generateAndSave({
    required String title,
    required String description,
    required String location,
    required DateTime? eventDate,
    required DateTime? createdAt,
    required Map<String, int> riepilogo,
    required int totalePartecipanti,
  }) async {
    final pdf = _buildPdf(
      title: title,
      description: description,
      location: location,
      eventDate: eventDate,
      createdAt: createdAt,
      riepilogo: riepilogo,
      totalePartecipanti: totalePartecipanti,
    );
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/evento_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(path);
    await file.writeAsBytes(await pdf.save(), flush: true);
    print('PDF salvato in: $path');
    return path;
  }

  /// Permette di condividere il PDF generato tramite share_plus, salvandolo prima internamente.
  static Future<void> saveAndSharePdf({
    required String title,
    required String description,
    required String location,
    required DateTime? eventDate,
    required DateTime? createdAt,
    required Map<String, int> riepilogo,
    required int totalePartecipanti,
  }) async {
    // Prima salva il PDF e ottieni il path
    final path = await generateAndSave(
      title: title,
      description: description,
      location: location,
      eventDate: eventDate,
      createdAt: createdAt,
      riepilogo: riepilogo,
      totalePartecipanti: totalePartecipanti,
    );
    // Poi condividi il file salvato
    await SharePlus.instance.share(ShareParams(
      files: [XFile(path)],
      text: 'Ecco il riepilogo dell\'evento "$title"',
    ));
  }

  static pw.Document _buildPdf({
    required String title,
    required String description,
    required String location,
    required DateTime? eventDate,
    required DateTime? createdAt,
    required Map<String, int> riepilogo,
    required int totalePartecipanti,
  }) {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    pdf.addPage(
      pw.Page(
        build: (pw.Context ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Text('Luogo: $location', style: pw.TextStyle(fontSize: 16)),
            pw.Text('Data evento: ${eventDate != null ? dateFormat.format(eventDate) : 'N/D'}', style: pw.TextStyle(fontSize: 16)),
            pw.Text('Creato il: ${createdAt != null ? dateFormat.format(createdAt) : '-'}', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
            pw.Divider(),
            pw.Text('Descrizione:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(description, style: pw.TextStyle(fontSize: 14)),
            pw.SizedBox(height: 16),
            pw.Text('Riepilogo Partecipanti', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                ...riepilogo.entries.map((e) => pw.TableRow(children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(e.key),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(e.value.toString()),
                  ),
                ])),
                pw.TableRow(children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('Totale', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(totalePartecipanti.toString(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
    return pdf;
  }
}
