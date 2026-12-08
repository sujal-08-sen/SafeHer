import 'package:flutter/material.dart';

import '../providers/sos_provider.dart';
import '../theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, required this.label});

  final SosStatus status;
  final String label;

  Color get _color {
    switch (status) {
      case SosStatus.idle:
        return AppColors.muted;
      case SosStatus.countdown:
        return AppColors.warning;
      case SosStatus.activating:
        return AppColors.warning;
      case SosStatus.active:
        return AppColors.red;
      case SosStatus.stopping:
        return AppColors.deepRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: _color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
