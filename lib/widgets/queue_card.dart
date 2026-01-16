import 'package:flutter/material.dart';
import '../models/queue.dart';

class QueueCard extends StatelessWidget {
  final QueueItem queueItem;
  final VoidCallback? onComplete;
  final bool isActive;

  const QueueCard({
    super.key,
    required this.queueItem,
    this.onComplete,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      color: isActive ? Colors.blue[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            // Queue Number
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isActive ? Colors.blue[100] : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive ? Colors.blue : Colors.grey,
                ),
              ),
              child: Center(
                child: Text(
                  queueItem.queueNumber.toString(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.blue : Colors.grey[700],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 15),

            // Patient Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    queueItem.patientName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${queueItem.polyName} - ${queueItem.doctorName}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (queueItem.calledAt != null)
                    Text(
                      'Dipanggil: ${_formatTime(queueItem.calledAt!)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),

            // Action Button
            if (onComplete != null && isActive)
              IconButton(
                icon: const Icon(Icons.check_circle, color: Colors.green),
                onPressed: onComplete,
                tooltip: 'Selesaikan Panggilan',
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}