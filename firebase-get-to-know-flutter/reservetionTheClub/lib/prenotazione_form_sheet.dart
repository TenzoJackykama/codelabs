import 'package:flutter/material.dart';
import 'user_app_bar.dart';

class PrenotazioneFormSheet extends StatefulWidget {
  final void Function(Map<String, dynamic>) onSubmit;
  const PrenotazioneFormSheet({super.key, required this.onSubmit});

  @override
  State<PrenotazioneFormSheet> createState() => _PrenotazioneFormSheetState();
}

class _PrenotazioneFormSheetState extends State<PrenotazioneFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nominativoController = TextEditingController();
  final _partecipantiController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  final _contattoController = TextEditingController();
  TimeOfDay? _selectedTime;
  String? _tipoPartecipazione;

  final List<String> _tipi = [
    'Apericena',
    'Cena',
    'Dopocena',
    'Altro',
  ];

  @override
  void dispose() {
    _nominativoController.dispose();
    _partecipantiController.dispose();
    _noteController.dispose();
    _contattoController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: now,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_tipoPartecipazione == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona un tipo di partecipazione')),
      );
      return;
    }
    widget.onSubmit({
      'nominativo': _nominativoController.text.trim(),
      'partecipanti': int.tryParse(_partecipantiController.text.trim()) ?? 1,
      'orario': _selectedTime?.format(context) ?? '',
      'tipo': _tipoPartecipazione,
      'note': _noteController.text.trim(),
      'contatto': _contattoController.text.trim(),
      'archiviata': false, // ogni nuova prenotazione nasce attiva
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: const UserAppBar(title: 'Nuova Prenotazione'),
      body: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.assignment_ind_outlined, color: theme.colorScheme.primary, size: 32),
                          const SizedBox(width: 12),
                          Text('Dati Prenotazione', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nominativoController,
                        decoration: InputDecoration(
                          labelText: 'Nominativo',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Inserisci il nominativo' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _partecipantiController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'N. Partecipanti',
                                prefixIcon: const Icon(Icons.people_outline),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              validator: (v) => (v == null || int.tryParse(v) == null || int.parse(v) < 1)
                                  ? 'Numero valido'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: _pickTime,
                              borderRadius: BorderRadius.circular(16),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Orario',
                                  prefixIcon: const Icon(Icons.access_time),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: Text(_selectedTime?.format(context) ?? '--:--'),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _tipoPartecipazione,
                        decoration: InputDecoration(
                          labelText: 'Tipo di Partecipazione',
                          prefixIcon: const Icon(Icons.event_seat_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Seleziona un tipo'),
                          ),
                          ..._tipi.map((tipo) => DropdownMenuItem(
                                value: tipo,
                                child: Text(tipo),
                              )),
                        ],
                        onChanged: (v) => setState(() => _tipoPartecipazione = v),
                        validator: (v) => v == null ? 'Seleziona un tipo' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _contattoController,
                        decoration: InputDecoration(
                          labelText: 'Contatto (opzionale)',
                          prefixIcon: const Icon(Icons.contact_phone_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _noteController,
                        minLines: 2,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Note',
                          hintText: 'Es: allergie, preferenze posto...',
                          prefixIcon: const Icon(Icons.note_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Aggiungi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
