import 'package:flutter/material.dart';
import 'admin_bottom_bar.dart';
import 'admin_users_list_page.dart';
import 'admin_user_activity_page.dart';

class AdminRoot extends StatefulWidget {
  const AdminRoot({super.key});

  @override
  State<AdminRoot> createState() => _AdminRootState();
}

class _AdminRootState extends State<AdminRoot> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_tabIndex) {
      case 0:
        body = const AdminUsersListPage();
        break;
      case 1:
        body = const AdminUserActivityPage(userName: 'Mario Rossi'); // mock
        break;
      default:
        body = const SizedBox.shrink();
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
      ),
    );
  }
}

