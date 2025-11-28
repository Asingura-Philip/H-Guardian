import 'package:flutter/material.dart';

class StatusIndicator extends StatelessWidget {
  final String status;
  final String connectionStatus;

  const StatusIndicator({
    super.key,
    required this.status,
    required this.connectionStatus,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'calm':
        return Colors.green;
      case 'stress':
        return Colors.red;
      case 'movement':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Status: ${status.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              connectionStatus,
              style: TextStyle(
                color: connectionStatus.contains('Connected')
                    ? Colors.green
                    : Colors.grey,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 