import 'package:flutter/material.dart';

class AdminBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const AdminBottomBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          label: 'Utenti',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'Attività',
        ),
      ],
    );
  }
}

