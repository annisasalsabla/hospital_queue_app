import 'package:flutter/material.dart';
import '../models/doctor.dart';

class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const DoctorCard({
    super.key,
    required this.doctor,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.blue,
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          doctor.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Spesialis: ${doctor.specialty}'),
            Text('Poli: ${doctor.poly}'),
            if (doctor.phone != null) Text('Telp: ${doctor.phone}'),
            if (doctor.email != null) Text('Email: ${doctor.email}'),
          ],
        ),
        trailing: onEdit != null || onDelete != null
            ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: onEdit,
                tooltip: 'Edit Dokter',
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: onDelete,
                tooltip: 'Hapus Dokter',
              ),
          ],
        )
            : null,
      ),
    );
  }
}