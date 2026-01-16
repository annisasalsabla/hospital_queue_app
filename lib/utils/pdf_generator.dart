import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/patient.dart';

class PdfGenerator {
  static Future<Uint8List> generateRegistrationForm(Patient patient) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'RUMAH SAKIT UMUM',
                        style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('Jl. Kesehatan No. 123, Jakarta'),
                      pw.Text('Telp: (021) 1234567'),
                    ],
                  ),
                  // Placeholder kotak logo jika bytes kosong
                  pw.Container(
                    width: 60,
                    height: 60,
                    color: PdfColors.grey300,
                    child: pw.Center(child: pw.Text('LOGO', style: const pw.TextStyle(fontSize: 8))),
                  ),
                ],
              ),

              pw.Divider(thickness: 2, height: 30),

              // Title
              pw.Center(
                child: pw.Text(
                  'FORMULIR PENDAFTARAN PASIEN',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
              ),

              pw.SizedBox(height: 20),

              // Kartu Nomor Antrian
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.blue, width: 2),
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text('NOMOR ANTRIAN', style: const pw.TextStyle(fontSize: 14)),
                      pw.Text(
                        patient.queueNumber?.toString().padLeft(3, '0') ?? '---',
                        style: pw.TextStyle(fontSize: 50, fontWeight: pw.FontWeight.bold, color: PdfColors.blue),
                      ),
                    ],
                  ),
                ),
              ),

              pw.SizedBox(height: 30),

              _buildSectionTitle('DATA PASIEN'),
              _buildInfoRow('Nama Lengkap', patient.fullName),
              _buildInfoRow('Poli Tujuan', patient.selectedPoly),
              _buildInfoRow('Dokter', patient.selectedDoctor),
              _buildInfoRow('Keluhan', patient.complaint),
              _buildInfoRow('No. HP', patient.phone),
              _buildInfoRow('Status', patient.status.toUpperCase()),

              pw.Spacer(),

              // Footer & Catatan
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(color: PdfColors.grey100),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('PENTING:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    pw.Text('1. Harap datang 15 menit sebelum waktu pemanggilan.', style: const pw.TextStyle(fontSize: 9)),
                    pw.Text('2. Tunjukkan PDF ini kepada petugas pendaftaran.', style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text('Dicetak secara otomatis oleh Sistem Antrian RS', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 120, child: pw.Text('$label', style: const pw.TextStyle(fontSize: 11))),
          pw.Text(': ', style: const pw.TextStyle(fontSize: 11)),
          pw.Expanded(child: pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))),
        ],
      ),
    );
  }
}