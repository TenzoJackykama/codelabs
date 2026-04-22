import 'package:flutter/material.dart';

class ScrollingAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isEditing;
  final TextEditingController titleController;
  final VoidCallback onEdit;
  final VoidCallback onSave;
  final VoidCallback? onBack;
  final Color backgroundColor;
  final Color textColor;
  final Color accentColor;
  final Color hintColor;
  final String hintText;
  final List<Widget>? actions;

  const ScrollingAppBar({
    super.key,
    required this.isEditing,
    required this.titleController,
    required this.onEdit,
    required this.onSave,
    this.onBack,
    required this.backgroundColor,
    required this.textColor,
    required this.accentColor,
    required this.hintColor,
    this.hintText = 'Event name',
    this.actions,

  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onBack ?? () => Navigator.of(context).pop(),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(6),
            child: Icon(
              Icons.arrow_back_rounded,
              color: accentColor,
              size: 28,
            ),
          ),
        ),
      ),
      title: isEditing
          ? TextField(
              controller: titleController,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: TextStyle(color: hintColor),
              ),
            )
          : Text(
              titleController.text,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
      centerTitle: false,
      actions: actions
    );
  }
}

