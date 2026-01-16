import 'dart:ui';
import 'package:flutter/material.dart';

class Patient {
  final int? id;
  final String fullName;
  final DateTime birthDate;
  final String gender;
  final String address;
  final String phone;
  final String? email;
  final String? identityNumber;
  final String? insuranceNumber;
  final String complaint;
  final String selectedPoly;
  final String selectedDoctor;
  final int? queueNumber;
  final String status;
  final DateTime? createdAt;
  final DateTime? calledAt;
  final DateTime? completedAt;

  Patient({
    this.id,
    required this.fullName,
    required this.birthDate,
    required this.gender,
    required this.address,
    required this.phone,
    this.email,
    this.identityNumber,
    this.insuranceNumber,
    required this.complaint,
    required this.selectedPoly,
    required this.selectedDoctor,
    this.queueNumber,
    this.status = 'waiting',
    this.createdAt,
    this.calledAt,
    this.completedAt,
  });

  // Fungsi pembantu untuk membaca format tanggal GMT "Wed, 14 Jan 2026..."
  static DateTime? _parseGMTDate(String? dateStr) {
    if (dateStr == null || dateStr == 'null') return null;
    try {
      // Menghapus nama hari dan zona waktu (GMT) agar bisa dibaca DateTime.parse jika perlu
      // Atau gunakan HttpDate dari dart:io
      return DateTime.parse(dateStr);
    } catch (e) {
      // Fallback: Jika standar parse gagal, kita coba cara yang lebih fleksibel
      try {
        // Dart DateTime.parse biasanya butuh ISO 8601.
        // Jika backend mengirim format lain, pastikan parsing ini aman.
        return DateTime.tryParse(dateStr) ?? DateTime.now();
      } catch (_) {
        return DateTime.now();
      }
    }
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as int?,
      fullName: json['full_name']?.toString() ?? 'N/A',
      // Menggunakan tryParse karena format GMT sering error di DateTime standar
      birthDate: DateTime.tryParse(json['birth_date'].toString()) ?? DateTime.now(),
      gender: json['gender']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      identityNumber: json['identity_number']?.toString(),
      insuranceNumber: json['insurance_number']?.toString(),
      complaint: json['complaint']?.toString() ?? '',
      selectedPoly: json['selected_poly']?.toString() ?? 'Umum',
      selectedDoctor: json['selected_doctor']?.toString() ?? 'Dokter',
      queueNumber: (json['queue_number'] as int?) ?? 0,
      status: (json['status'] as String?) ?? 'waiting',
      createdAt: DateTime.tryParse(json['created_at'].toString()),
      calledAt: json['called_at'] != null ? DateTime.tryParse(json['called_at'].toString()) : null,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'birth_date': birthDate.toIso8601String(),
      'gender': gender,
      'address': address,
      'phone': phone,
      'email': email,
      'identity_number': identityNumber,
      'insurance_number': insuranceNumber,
      'complaint': complaint,
      'selected_poly': selectedPoly,
      'selected_doctor': selectedDoctor,
    };
  }

  String get formattedBirthDate => '${birthDate.day}/${birthDate.month}/${birthDate.year}';

  String get formattedCreatedAt {
    if (createdAt == null) return '';
    return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
  }

  Color get statusColor {
    switch (status) {
      case 'waiting': return Colors.orange;
      case 'called': return Colors.blue;
      case 'completed': return Colors.green;
      default: return Colors.grey;
    }
  }

  String get statusText {
    switch (status) {
      case 'waiting': return 'Menunggu';
      case 'called': return 'Dipanggil';
      case 'completed': return 'Selesai';
      default: return 'Tidak Diketahui';
    }
  }
}