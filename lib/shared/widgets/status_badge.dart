import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool small;

  const StatusBadge({
    super.key,
    required this.status,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label = status.toLowerCase();

    if (label.contains('pendiente') || label.contains('espera')) {
      color = AppColors.pending;
    } else if (label.contains('progreso') || label.contains('camino') || label.contains('proceso')) {
      color = AppColors.inProgress;
    } else if (label.contains('completado') || label.contains('confirmado') || label.contains('terminado') || label.contains('finalizado')) {
      color = AppColors.completed;
    } else if (label.contains('error') || label.contains('rechazado') || label.contains('cancelado')) {
      color = AppColors.error;
    } else {
      color = AppColors.blocked;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
