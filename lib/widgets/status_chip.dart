import 'package:flutter/material.dart';
import '../models/project.dart';

class StatusChip extends StatelessWidget {
  final ProjectStatus status;
  final bool small;

  const StatusChip({super.key, required this.status, this.small = false});

  Color _color(BuildContext context) {
    switch (status) {
      case ProjectStatus.planning:
        return Colors.blueGrey;
      case ProjectStatus.inProgress:
        return Colors.orange;
      case ProjectStatus.completed:
        return Colors.green;
      case ProjectStatus.onHold:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 10,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: small ? 11 : 12,
        ),
      ),
    );
  }
}
