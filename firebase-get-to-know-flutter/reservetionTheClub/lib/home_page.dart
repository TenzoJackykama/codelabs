// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'admin_pages/admin_scaffold.dart';
import 'admin_pages/admin_state.dart';
import 'create_event_page.dart';
import 'events_list_page.dart';
// import 'user_app_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _checkAdmin();
    adminState.addListener(_onAdminChanged);
  }

  @override
  void dispose() {
    adminState.removeListener(_onAdminChanged);
    super.dispose();
  }

  void _onAdminChanged() {
    setState(() {});
  }

  Future<void> _checkAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final token = await user.getIdTokenResult(true);
      debugPrint('Firebase claims: \\${token.claims}');
      adminState.value = token.claims?['admin'] == true;
      if (adminState.value != true) {
        debugPrint('Utente NON admin o claim non presente. Claims: \\${token.claims}');
      }
    } else {
      adminState.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = adminState.value;
    if (isAdmin == null) {
      return const Center(child: CircularProgressIndicator());
    }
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/club_icon.png',
                    height: 90,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'BENVENUTO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                    fontFamily: 'Roboto', // Use Montserrat if available
                  ),
                  textAlign: TextAlign.center,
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
                            backgroundColor: Color(0xFFE57C1E), // darker orange
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 2,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              SizedBox(),
                              Text(
                                'CREA NUOVO EVENTO',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                              Icon(Icons.add, size: 28, color: Colors.black),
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              SizedBox(),
                              Text(
                                'VEDI TUTTI GLI EVENTI',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFE57C1E)),
                              ),
                              Icon(Icons.folder_open_rounded, size: 26, color: Color(0xFFE57C1E)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha((0.3 * 255).toInt()),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: const [
                              Text(
                                'PROSSIMI EVENTI',
                                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                              SizedBox(height: 6),
                              Text(
                                '4',
                                style: TextStyle(color: Color(0xFFE57C1E), fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha((0.3 * 255).toInt()),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: const [
                              Text(
                                'PARTECIPANTI',
                                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                              SizedBox(height: 6),
                              Text(
                                '128',
                                style: TextStyle(color: Color(0xFFE57C1E), fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
      ),
    );
  }
}
