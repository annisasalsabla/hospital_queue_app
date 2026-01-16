import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/patient.dart';
import '../../models/doctor.dart';
import '../../models/poly.dart';
import 'patient_form.dart';
import 'pdf_viewer.dart';

class RegisterPatientScreen extends StatefulWidget {
  const RegisterPatientScreen({super.key});

  @override
  _RegisterPatientScreenState createState() => _RegisterPatientScreenState();
}

class _RegisterPatientScreenState extends State<RegisterPatientScreen> {
  List<Poly> polyList = [];
  List<Doctor> doctorList = [];
  bool isLoading = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      final polyData = await apiService.getPoly();
      final doctorData = await apiService.getDoctors();

      setState(() {
        polyList = polyData;
        doctorList = doctorData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorDialog('Failed to load data: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitPatientForm(Patient patient) async {
    setState(() {
      isSubmitting = true;
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final response = await apiService.registerPatient(patient);

      // Show success dialog with queue number
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Pendaftaran Berhasil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nama: ${patient.fullName}'),
              Text('Poli: ${patient.selectedPoly}'),
              Text('Dokter: ${patient.selectedDoctor}'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: Center(
                  child: Text(
                    'Nomor Antrian: ${response['queue_number'] ?? 'N/A'}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Close form
              },
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Open PDF viewer
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PdfViewerScreen(
                      patientId: patient.id ?? response['patient']['id'],
                      patientName: patient.fullName,
                      queueNumber: response['queue_number'],
                    ),
                  ),
                );
              },
              child: const Text('Cetak Formulir'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showErrorDialog('Failed to register patient: $e');
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  void _openPatientForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => PatientFormScreen(
        polyList: polyList,
        doctorList: doctorList,
        onSubmit: _submitPatientForm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendaftaran Pasien'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.local_hospital,
                      size: 60,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Rumah Sakit Umum',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Sistem Antrian Digital',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: isSubmitting ? null : _openPatientForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isSubmitting
                          ? const CircularProgressIndicator()
                          : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_circle_outline),
                          SizedBox(width: 10),
                          Text(
                            'Daftar Pasien Baru',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Poly List Section
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Poli yang Tersedia',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: polyList.map((poly) {
                          return Chip(
                            label: Text(poly.name),
                            backgroundColor: Colors.blue[50],
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Doctor List Section
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dokter yang Tersedia',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...doctorList.map((doctor) {
                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(doctor.name),
                          subtitle: Text(
                              '${doctor.specialty} - ${doctor.poly}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.phone),
                            onPressed: doctor.phone != null
                                ? () {
                              // Show phone dialog
                            }
                                : null,
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Information Section
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Penting',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const ListTile(
                        leading: Icon(Icons.info, color: Colors.blue),
                        title: Text('Bawa KTP/KK'),
                        subtitle: Text(
                            'Dokumen identitas diperlukan untuk pendaftaran'),
                      ),
                      const ListTile(
                        leading: Icon(Icons.info, color: Colors.blue),
                        title: Text('Bawa Kartu BPJS (jika ada)'),
                        subtitle: Text(
                            'Untuk pasien dengan asuransi BPJS'),
                      ),
                      const ListTile(
                        leading: Icon(Icons.info, color: Colors.blue),
                        title: Text('Datang 15 Menit Sebelum Waktu'),
                        subtitle: Text(
                            'Agar proses pendaftaran lebih lancar'),
                      ),
                      const ListTile(
                        leading: Icon(Icons.info, color: Colors.blue),
                        title: Text('Cetak Formulir Setelah Daftar'),
                        subtitle: Text(
                            'Bawa formulir saat pemeriksaan'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Admin Access Button
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/admin/login');
                },
                child: const Text(
                  'Akses Admin →',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}