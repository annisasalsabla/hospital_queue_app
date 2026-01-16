import 'package:flutter/material.dart';
import '../models/patient.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onComplete;

  const PatientCard({
    super.key,
    required this.patient,
    this.onTap,
    this.onCall,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      patient.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: patient.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      patient.statusText,
                      style: TextStyle(
                        color: patient.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Queue Number
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: patient.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: patient.statusColor),
                ),
                child: Center(
                  child: Text(
                    patient.queueNumber?.toString() ?? '?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: patient.statusColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Details
              Text(
                'Poli: ${patient.selectedPoly}',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                'Dokter: ${patient.selectedDoctor}',
                style: const TextStyle(color: Colors.grey),
              ),

              if (patient.complaint.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  'Keluhan: ${patient.complaint}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 10),

              // Action Buttons
              if (patient.status == 'waiting' || patient.status == 'called')
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (patient.status == 'waiting')
                      ElevatedButton.icon(
                        onPressed: onCall,
                        icon: const Icon(Icons.call, size: 18),
                        label: const Text('Panggil'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                        ),
                      ),
                    if (patient.status == 'called')
                      ElevatedButton.icon(
                        onPressed: onComplete,
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('Selesai'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}