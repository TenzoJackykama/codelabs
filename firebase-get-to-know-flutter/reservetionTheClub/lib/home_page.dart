// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'admin_pages/admin_state.dart';
import 'admin_pages/admin_scaffold.dart';
import 'create_event_page.dart';
import 'events_list_page.dart';
import 'local_counts.dart';
import 'admin_pages/admin_state.dart';
import 'admin_pages/admin_scaffold.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _futureEvents = 0;
  int _futurePeople = 0;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _loadCounts();
    adminState.addListener(_onAdminChanged);
  }

  @override
  void dispose() {
    adminState.removeListener(_onAdminChanged);
    super.dispose();
  }

  void _onAdminChanged() => setState(() {});

  Future<void> _loadCounts() async {
    final events = await LocalCounts.getFutureEventsCount();
    final people = await LocalCounts.getFuturePeopleCount();
    setState(() {
      _futureEvents = events;
      _futurePeople = people;
    });
  }

  Future<void> _syncCounts() async {
    setState(() => _syncing = true);
    try {
      final now = DateTime.now();
      final firestore = FirebaseFirestore.instance;

      final eventsSnap = await firestore.collection('events').get();

      final futureEventDocs = eventsSnap.docs.where((doc) {
        final data = doc.data();
        final dateStr = data['date'] as String?;
        if (dateStr == null) return false;
        final date = DateTime.tryParse(dateStr);
        return date != null && date.isAfter(now);
      }).toList();

      int totalPeople = 0;
      for (final eventDoc in futureEventDocs) {
        final reservations = await firestore
            .collection('events')
            .doc(eventDoc.id)
            .collection('prenotazioni')
            .get();
        for (final res in reservations.docs) {
          final data = res.data();
          totalPeople += 1;
          totalPeople += (data['ospiti'] as int? ?? 0);
        }
      }

      await LocalCounts.setFutureEventsCount(futureEventDocs.length);
      await LocalCounts.setFuturePeopleCount(totalPeople);

      setState(() {
        _futureEvents = futureEventDocs.length;
        _futurePeople = totalPeople;
        _syncing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dati aggiornati'),
            backgroundColor: Color(0xFFE57C1E),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() => _syncing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Errore: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = adminState.value == true;
    return AdminScaffold(
      isAdmin: isAdmin,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2C2321),
              Color(0xFF1A1616),
              Color(0xFF0D0B0B),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
            const SizedBox(height: 24),
            // Logo
            Image.asset('assets/club_icon.png', height: 90),
            const SizedBox(height: 16),
            // Welcome text
            const Text(
              'BENVENUTO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Gestisci i tuoi eventi Club, Party e Moto Run con facilità.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 28),
            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateEventPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE57C1E),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.only(left: 25.0),
                              child: Text(
                                'CREA NUOVO EVENTO',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Icon(Icons.add, size: 28, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EventsListPage(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFF23201D),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        side: const BorderSide(color: Color(0xFFE57C1E), width: 2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.only(left: 25.0),
                              child: Text(
                                'VEDI TUTTI GLI EVENTI',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFE57C1E)),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Icon(Icons.folder_open_rounded, size: 26, color: Color(0xFFE57C1E)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Counters card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Card(
                color: Colors.black.withAlpha((0.3 * 255).toInt()),
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'PROSSIMI EVENTI',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$_futureEvents',
                              style: const TextStyle(
                                color: Color(0xFFE57C1E),
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1.5,
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        color: Colors.white24,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'PARTECIPANTI',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$_futurePeople',
                              style: const TextStyle(
                                color: Color(0xFFE57C1E),
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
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
            const SizedBox(height: 12),
            // Elegant sync button
            GestureDetector(
              onTap: _syncing ? null : _syncCounts,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha((0.3 * 255).toInt()),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _syncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE57C1E)),
                            ),
                          )
                        : const Icon(Icons.sync, color: Color(0xFFE57C1E), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _syncing ? 'Sincronizzo...' : 'Aggiorna dati',
                      style: const TextStyle(
                        color: Color(0xFFE57C1E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                await FirebaseAuth.instance.signOut();
              },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha((0.3 * 255).toInt()),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // const SizedBox(
                      //   width: 20,
                      //   height: 20,
                      //   child: CircularProgressIndicator(
                      //     strokeWidth: 2.5,
                      //     valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE57C1E)),
                      //   ),
                      // )
                      //     : 
                      const Icon(Icons.logout, color: Color(0xFFE57C1E), size: 20),
                      const SizedBox(width: 8),
                      Text(
                       'Logout',
                        style: const TextStyle(
                          color: Color(0xFFE57C1E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(
                'THE CLUB © 2025 - RIDE & PARTY',
                style: TextStyle(color: Colors.white38, fontSize: 13, letterSpacing: 1.1),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      ),
      ),   // closes child: Scaffold
    );     // closes AdminScaffold
  }
}
