import 'package:flutter/material.dart';
import 'admin_bottom_bar.dart';
import 'admin_users_list_page.dart';
import 'admin_user_activity_page.dart';

/// Wrappa la child e mostra la bottom bar admin solo se admin.
/// Quando si seleziona una voce admin, apre la pagina corrispondente sopra la child.
class AdminScaffold extends StatefulWidget {
  final Widget child;
  final bool isAdmin;
  const AdminScaffold({super.key, required this.child, required this.isAdmin});

  @override
  State<AdminScaffold> createState() => _AdminScaffoldState();
}

class _AdminScaffoldState extends State<AdminScaffold> {
  int? _adminTabIndex;

  void _openAdminPage(int index) {
    setState(() => _adminTabIndex = index);
  }

  void _closeAdminPage() {
    setState(() => _adminTabIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;
    // La bottom bar non supporta currentIndex -1, fallback a 0 se nessuna pagina admin è aperta
    final int bottomBarIndex = _adminTabIndex ?? 0;
    if (_adminTabIndex != null) {
      switch (_adminTabIndex) {
        case 0:
          content = AdminUsersListPage(onClose: _closeAdminPage);
          break;
        case 1:
          content = AdminUserActivityPage(userName: 'Mario Rossi', onClose: _closeAdminPage);
          break;
      }
    }
    return Scaffold(
      body: content,
      bottomNavigationBar: widget.isAdmin
          ? AdminBottomBar(
              currentIndex: bottomBarIndex,
              onTap: _openAdminPage,
            )
          : null,
    );
  }
}
