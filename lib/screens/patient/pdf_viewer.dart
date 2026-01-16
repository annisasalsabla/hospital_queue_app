import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart'; // Tambahkan ini
import 'package:pdf/pdf.dart';

class PdfViewerScreen extends StatelessWidget {
  final int? patientId;
  final String patientName;
  final int? queueNumber;

  const PdfViewerScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.queueNumber,
  });

  // Fungsi mengambil data PDF dari Backend
  Future<Uint8List> _loadPdf() async {
    try {
      // Sesuaikan URL jika menggunakan emulator (10.0.2.2)
      final response = await http.get(
        Uri.parse('http://192.168.100.90:3002/download/$patientId'),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal terhubung ke server. Pastikan backend aktif.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Formulir: $patientName'),
        actions: [
          // Tombol Download & Print menggunakan library Printing
          FutureBuilder<Uint8List>(
            future: _loadPdf(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.print),
                onPressed: () async {
                  await Printing.layoutPdf(
                    onLayout: (PdfPageFormat format) async => snapshot.data!,
                    name: 'Formulir-$patientName',
                  );
                },
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Uint8List>(
        future: _loadPdf(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorUI(context, snapshot.error.toString());
          }

          final pdfData = snapshot.data!;

          return Column(
            children: [
              // Preview PDF Langsung di Aplikasi
              Expanded(
                child: PdfPreview(
                  build: (format) => pdfData,
                  useActions: false, // Kita buat tombol custom sendiri
                  canChangePageFormat: false,
                  canDebug: false,
                ),
              ),

              // Tombol Download di Bagian Bawah
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          // Fungsi Share juga bertindak sebagai 'Save to Files' di HP
                          await Printing.sharePdf(
                            bytes: pdfData,
                            filename: 'Formulir_Antrian_$patientName.pdf',
                          );
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('DOWNLOAD PDF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[900],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorUI(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}