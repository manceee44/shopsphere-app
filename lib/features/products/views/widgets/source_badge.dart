import 'package:flutter/material.dart';

import '../../model/data_source_type.dart';

class SourceBadge extends StatelessWidget {
  final DataSourceType source;

  const SourceBadge({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    final isServer = source == DataSourceType.server;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isServer
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.orange.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isServer ? Colors.green : Colors.orange,
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isServer ? Icons.cloud_done_outlined : Icons.offline_bolt_outlined,
            size: 14,
            color: isServer ? Colors.green.shade700 : Colors.orange.shade800,
          ),
          const SizedBox(width: 4),
          Text(
            source.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isServer ? Colors.green.shade700 : Colors.orange.shade800,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
