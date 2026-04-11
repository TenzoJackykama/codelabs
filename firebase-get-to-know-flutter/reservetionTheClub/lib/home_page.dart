// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'create_event_page.dart';
import 'events_list_page.dart';
import 'src/admin_root.dart';
import 'src/admin_scaffold.dart';
import 'src/admin_state.dart';
import 'user_app_bar.dart';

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
    // Wrappa tutta la home con AdminScaffold
    return AdminScaffold(
      isAdmin: isAdmin,
      child: Scaffold(
        appBar: const UserAppBar(title: 'Firebase Meetup'),
        body: ListView(
          children: <Widget>[
            Image.asset('assets/codelab.png'),
            const SizedBox(height: 8),
            const Divider(
              height: 38,
              thickness: 1,
              indent: 8,
              endIndent: 8,
              color: Colors.grey,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateEventPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Crea Nuovo Evento'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EventsListPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('Vedi Tutti gli Eventi'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
