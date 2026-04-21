// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gtk_flutter/utils/InputTextUtils.dart';
import 'FirebaseTracking/firebase_event_tracker.dart';
import 'local_counts.dart';
import 'common/scrolling_app_bar.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final TextEditingController _appBarTitleController = TextEditingController(text: 'Crea Evento');

  DateTime? _selectedDate;
  bool _isSaving = false;
  bool _isEditingTitle = false;

  final tracker = FirebaseEventTracker();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _appBarTitleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      locale: const Locale('it', 'IT'),
      // Flutter non ha un parametro diretto per il primo giorno della settimana,
      // ma segue la localizzazione. Per l'Italia, il calendario parte da lunedì.
    );
    if (date == null) return;
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
    });
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona data e ora evento')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('events').add({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'eventDate': Timestamp.fromDate(_selectedDate!),
        'createdAt': FieldValue.serverTimestamp(),
        'archived': false, // nuovo campo per distinguere eventi attivi/archiviati
      }).then((docRef) {
        tracker.trackCreateEvent(
          docRef.id,
          extraData: {
            'title': _titleController.text.trim(),
            'description': _descriptionController.text.trim(),
            'eventDate': _selectedDate?.toIso8601String() ?? '',
            'userName': FirebaseAuth.instance.currentUser?.displayName ?? FirebaseAuth.instance.currentUser?.email ?? 'Unknown',
          },
        );
        print('Evento creato con ID: \\${docRef.id}');
      });

      // Increment local future events count
      await LocalCounts.incrementFutureEvents();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Evento creato con successo')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Errore: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedDateText = _selectedDate == null
        ? 'Nessuna data selezionata'
        : '${_selectedDate!.day.toString().padLeft(2, '0')}/'
          '${_selectedDate!.month.toString().padLeft(2, '0')}/'
          '${_selectedDate!.year}';
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF181818),
      appBar: ScrollingAppBar(
        isEditing: _isEditingTitle,
        titleController: _appBarTitleController,
        onEdit: () => setState(() => _isEditingTitle = true),
        onSave: () => setState(() => _isEditingTitle = false),
        backgroundColor: const Color(0xFF181818),
        textColor: Colors.white,
        accentColor: Colors.white,
        hintColor: Colors.white54,
        hintText: 'Crea Evento',
        onBack: () => Navigator.of(context).pop(),
        actions: [],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Titolo evento',
                    labelStyle: const TextStyle(color: Color(0xFFB0B3B8)),
                    filled: true,
                    fillColor: const Color(0xFF232323),
                    prefixIcon: const Icon(Icons.event, color: Color(0xFFEE8C2B)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF232323)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF232323)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFEE8C2B), width: 1.5),
                    ),
                  ),
                  inputFormatters: [UpperCaseTextFormatter()],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Inserisci il titolo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: Colors.white),
                  minLines: 1,
                  maxLines: null,
                  decoration: InputDecoration(
                    labelText: 'Descrizione',
                    labelStyle: const TextStyle(color: Color(0xFFB0B3B8)),
                    filled: true,
                    fillColor: const Color(0xFF232323),
                    prefixIcon: const Icon(Icons.description, color: Color(0xFFEE8C2B)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF232323)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF232323)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFEE8C2B), width: 1.5),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Inserisci la descrizione';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                // Campo data/ora con evidenza
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF232323),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Color(0xFFEE8C2B), width: 1.2),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today, color: Color(0xFFEE8C2B)),
                    title: Text(
                      selectedDateText,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                    trailing: TextButton(
                      onPressed: _pickDate,
                      child: const Text('Seleziona Data', style: TextStyle(color: Color(0xFFEE8C2B))),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveEvent,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save, color: Colors.white),
                    label: Text(_isSaving ? 'Salvataggio...' : 'Salva Evento',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEE8C2B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
