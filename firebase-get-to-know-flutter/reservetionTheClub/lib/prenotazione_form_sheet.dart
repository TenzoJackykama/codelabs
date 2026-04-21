import 'package:flutter/material.dart';
import 'package:gtk_flutter/utils/InputTextUtils.dart';

class ReservationFormSheet extends StatefulWidget {
  final void Function(Map<String, dynamic>) onSubmit;
  const ReservationFormSheet({super.key, required this.onSubmit});

  @override
  State<ReservationFormSheet> createState() => _ReservationFormSheetState();
}

class _ReservationFormSheetState extends State<ReservationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nominativoController = TextEditingController();
  final _partecipantiController = TextEditingController();
  final _contattoController = TextEditingController();
  final _noteController = TextEditingController();
  TimeOfDay? _selectedTime;
  String? _tipoPartecipazione;

  static const _fieldColor = Color(0xFF3A3535);
  static const _orange = Color(0xFFE57C1E);
  static const _labelStyle = TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2);
  static const _hintStyle = TextStyle(color: Colors.white38, fontSize: 15);
  static const _inputStyle = TextStyle(color: Colors.white, fontSize: 15);

  final List<String> _tipi = ['Aperitivo', 'Cena', 'Dopo Cena', 'Altro'];

  @override
  void dispose() {
    _nominativoController.dispose();
    _partecipantiController.dispose();
    _contattoController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _reset() {
    _nominativoController.clear();
    _partecipantiController.clear();
    _contattoController.clear();
    _noteController.clear();
    setState(() { _selectedTime = null; _tipoPartecipazione = null; });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit({
      'nominativo': _nominativoController.text.trim(),
      'partecipanti': int.tryParse(_partecipantiController.text.trim()) ?? 1,
      'orario': _selectedTime?.format(context) ?? '',
      'tipo': _tipoPartecipazione ?? '',
      'note': _noteController.text.trim(),
      'contatto': _contattoController.text.trim(),
      'archiviata': false,
    });
    Navigator.pop(context);
  }

  InputDecoration _dec({required String hint, IconData? icon}) => InputDecoration(
    hintText: hint,
    hintStyle: _hintStyle,
    suffixIcon: icon != null ? Icon(icon, color: Colors.white38, size: 20) : null,
    filled: true,
    fillColor: _fieldColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _orange, width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.white70, size: 22),
                    ),
                    const Expanded(
                      child: Text('Nuova Prenotazione', textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                    ),
                    GestureDetector(
                      onTap: _reset,
                      child: const Text('Reset', style: TextStyle(color: _orange, fontWeight: FontWeight.w600, fontSize: 15)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // Calendar icon
              Container(
                width: 56, height: 56,
                decoration: const BoxDecoration(color: _fieldColor, shape: BoxShape.circle),
                child: const Icon(Icons.calendar_month_rounded, color: _orange, size: 28),
              ),
              const SizedBox(height: 20),
              // Scrollable fields
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('NOMINATIVO', style: _labelStyle),
                      const SizedBox(height: 6),
                      TextFormField(
                        inputFormatters: [UpperCaseTextFormatter()],
                        controller: _nominativoController,
                        style: _inputStyle,
                        decoration: _dec(hint: 'Inserisci nome e cognome', icon: Icons.person_outline),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('N. PARTECIPANTI', style: _labelStyle),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _partecipantiController,
                                  style: _inputStyle,
                                  keyboardType: TextInputType.number,
                                  decoration: _dec(hint: 'E.g. 4', icon: Icons.group_outlined),
                                  validator: (v) => (v == null || int.tryParse(v) == null || int.parse(v) < 1) ? 'N. valido' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('ORARIO', style: _labelStyle),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () async {
                                    final p = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                                    if (p != null) setState(() => _selectedTime = p);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(color: _fieldColor, borderRadius: BorderRadius.circular(12)),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(_selectedTime?.format(context) ?? '--:-- --',
                                          style: _selectedTime != null ? _inputStyle : _hintStyle),
                                        const Icon(Icons.access_time, color: Colors.white38, size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('TIPO DI PARTECIPAZIONE', style: _labelStyle),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(color: _fieldColor, borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _tipoPartecipazione,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF2A2320),
                            style: _inputStyle,
                            hint: const Text('Seleziona opzione', style: _hintStyle),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                            items: _tipi.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                            onChanged: (v) => setState(() => _tipoPartecipazione = v),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(children: const [
                        Text('CONTATTO', style: _labelStyle),
                        SizedBox(width: 6),
                        Text('(Opzionale)', style: TextStyle(color: Colors.white38, fontSize: 11)),
                      ]),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _contattoController,
                        style: _inputStyle,
                        decoration: _dec(hint: 'Telefono o Instagram', icon: Icons.perm_contact_cal_outlined),
                      ),
                      const SizedBox(height: 16),
                      const Text('NOTE / RICHIESTE', style: _labelStyle),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _noteController,
                        style: _inputStyle,
                        minLines: 3,
                        maxLines: 5,
                        decoration: _dec(hint: 'Allergie, preferenza tavolo...', icon: Icons.notes),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Aggiungi', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }
}
