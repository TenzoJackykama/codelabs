import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  const UserAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? 'Utente';
    return AppBar(
      title: Text(title),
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
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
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

