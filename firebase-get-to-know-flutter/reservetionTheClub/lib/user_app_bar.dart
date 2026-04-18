import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QueenMotoClubAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  const QueenMotoClubAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? 'Utente';
    return AppBar(
      backgroundColor: const Color(0xFF181818),
      iconTheme: const IconThemeData(color: Color(0xFFE57C1E)),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
      actions: [
        ...?actions,
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Tooltip(
            message: displayName,
            child: Row(
              children: [
                const Icon(Icons.account_circle, size: 28),
                const SizedBox(width: 8),
                Text(
                  displayName,
                  style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

