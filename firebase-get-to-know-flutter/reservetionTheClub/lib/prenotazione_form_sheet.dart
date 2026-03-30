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
    return Scaffold(
      appBar: const UserAppBar(title: 'Nuova Prenotazione'),
      body: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nominativoController,
                    decoration: const InputDecoration(
                      labelText: 'Nominativo',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Inserisci il nominativo' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _partecipantiController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'N. Partecipanti',
                            prefixIcon: Icon(Icons.people_outline),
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
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Orario',
                              prefixIcon: Icon(Icons.access_time),
                            ),
                            child: Text(_selectedTime?.format(context) ?? '--:--'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _tipoPartecipazione,
                    decoration: const InputDecoration(
                      labelText: 'Tipo di Partecipazione',
                      prefixIcon: Icon(Icons.event_seat_outlined),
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contattoController,
                    decoration: const InputDecoration(
                      labelText: 'Contatto (opzionale)',
                      prefixIcon: Icon(Icons.contact_phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _noteController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      hintText: 'Es: allergie, preferenze posto...',
                      prefixIcon: Icon(Icons.note_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Aggiungi'),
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
}
