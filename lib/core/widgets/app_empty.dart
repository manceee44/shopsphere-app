import 'package:flutter/material.dart';

import 'empty_state_widget.dart';

class AppEmpty extends StatelessWidget {
  final String message;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionLabel;
  final String? subtitle;
  final bool compact;

  const AppEmpty({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.onAction,
    this.actionLabel,
    this.subtitle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: icon,
      title: message,
      subtitle: subtitle,
      actionLabel: actionLabel,
      onAction: onAction,
      compact: compact,
    );
  }
}
