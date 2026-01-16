import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../patient/register_patient.dart';
import '../admin/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  Map<String, bool> _servicesStatus = {};

  @override
  void initState() {
    super.initState();
    _checkServices();
  }

  Future<void> _checkServices() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final status = await apiService.checkServicesHealth();

      setState(() {
        _servicesStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildServiceStatus(String service, bool isActive) {
    return ListTile(
      leading: Icon(
        isActive ? Icons.check_circle : Icons.error,
        color: isActive ? Colors.green : Colors.red,
      ),
      title: Text(
        service.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isActive ? Colors.green : Colors.red,
        ),
      ),
      subtitle: Text(isActive ? 'Online' : 'Offline'),
    );
  }

  Widget _buildActionButton(String title, String subtitle, IconData icon,
      Color color, VoidCallback onPressed) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 30,
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allServicesActive = _servicesStatus.values.every((status) => status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospital Queue System'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _checkServices,
            tooltip: 'Refresh Services',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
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
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Sistem Antrian Digital Terintegrasi',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: allServicesActive
                          ? Colors.green.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          allServicesActive
                              ? Icons.check_circle
                              : Icons.error,
                          color: allServicesActive
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          allServicesActive
                              ? 'Semua Sistem Online'
                              : 'Beberapa Sistem Offline',
                          style: TextStyle(
                            color: allServicesActive
                                ? Colors.green
                                : Colors.red,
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

            // Main Actions
            const Text(
              'Pilih Menu',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.8,
              children: [
                _buildActionButton(
                  'Pasien Baru',
                  'Daftar sebagai pasien baru',
                  Icons.person_add,
                  Colors.blue,
                      () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterPatientScreen(),
                      ),
                    );
                  },
                ),
                _buildActionButton(
                  'Admin',
                  'Login sebagai admin',
                  Icons.admin_panel_settings,
                  Colors.purple,
                      () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminLoginScreen(),
                      ),
                    );
                  },
                ),
                _buildActionButton(
                  'Info Poli',
                  'Lihat poli yang tersedia',
                  Icons.local_hospital,
                  Colors.green,
                      () {
                    _showPolyInfo();
                  },
                ),
                _buildActionButton(
                  'Info Dokter',
                  'Lihat dokter yang tersedia',
                  Icons.medical_services,
                  Colors.orange,
                      () {
                    _showDoctorInfo();
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Service Status
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Layanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._servicesStatus.entries.map(
                          (entry) => _buildServiceStatus(
                        entry.key,
                        entry.value,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Information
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
                      leading: Icon(Icons.access_time, color: Colors.blue),
                      title: Text('Jam Operasional'),
                      subtitle: Text('Senin - Jumat: 08:00 - 16:00'),
                    ),
                    const ListTile(
                      leading: Icon(Icons.phone, color: Colors.blue),
                      title: Text('Kontak Darurat'),
                      subtitle: Text('(021) 123-4567'),
                    ),
                    const ListTile(
                      leading: Icon(Icons.location_on, color: Colors.blue),
                      title: Text('Lokasi'),
                      subtitle:
                      Text('Jl. Kesehatan No. 123, Jakarta Pusat'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info, color: Colors.blue),
                      title: const Text('Persyaratan'),
                      subtitle: const Text('Bawa KTP dan kartu BPJS (jika ada)'),
                      onTap: () {
                        _showRequirements();
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Quick Stats
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistik Cepat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FutureBuilder(
                      future: _getQuickStats(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError || snapshot.data == null) {
                          return const Center(
                              child: Text('Tidak dapat memuat statistik'));
                        }

                        final stats = snapshot.data as Map<String, int>;

                        return Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  stats['doctors'].toString(),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                                const Text('Dokter'),
                              ],
                            ),
                            Column(
                              children: [
                                Text(
                                  stats['poly'].toString(),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const Text('Poli'),
                              ],
                            ),
                            Column(
                              children: [
                                Text(
                                  stats['patients'].toString(),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                                const Text('Pasien Hari Ini'),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Footer
            const Text(
              '© 2024 Hospital Queue System v1.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, int>> _getQuickStats() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      final [doctors, poly, patients] = await Future.wait([
        apiService.getDoctors(),
        apiService.getPoly(),
        apiService.getPatients(),
      ]);

      return {
        'doctors': doctors.length,
        'poly': poly.length,
        'patients': patients.length,
      };
    } catch (e) {
      return {'doctors': 0, 'poly': 0, 'patients': 0};
    }
  }

  void _showPolyInfo() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final polyList = await apiService.getPoly();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Daftar Poli'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: polyList.length,
              itemBuilder: (context, index) {
                final poly = polyList[index];
                return ListTile(
                  leading: const Icon(Icons.local_hospital, color: Colors.green),
                  title: Text(poly.name),
                  subtitle: Text(poly.description ?? 'Tidak ada deskripsi'),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Tidak dapat memuat data poli'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _showDoctorInfo() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final doctors = await apiService.getDoctors();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Daftar Dokter'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: doctors.length,
              itemBuilder: (context, index) {
                final doctor = doctors[index];
                return ListTile(
                  leading: const Icon(Icons.person, color: Colors.blue),
                  title: Text(doctor.name),
                  subtitle: Text('${doctor.specialty} - ${doctor.poly}'),
                  trailing: doctor.phone != null
                      ? IconButton(
                    icon: const Icon(Icons.phone, size: 20),
                    onPressed: () {
                      // Show phone dialog
                    },
                  )
                      : null,
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Tidak dapat memuat data dokter'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _showRequirements() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Persyaratan Pendaftaran'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRequirementItem(
                'Dokumen Wajib',
                'KTP/Kartu Keluarga asli dan fotokopi',
              ),
              _buildRequirementItem(
                'BPJS (Jika Ada)',
                'Kartu BPJS aktif dan fotokopi',
              ),
              _buildRequirementItem(
                'Dokumen Rujukan',
                'Surat rujukan dari dokter/RS lain (jika ada)',
              ),
              _buildRequirementItem(
                'Rekam Medis',
                'Catatan medis sebelumnya (jika ada)',
              ),
              _buildRequirementItem(
                'Persiapan',
                'Datang 15 menit sebelum waktu yang ditentukan',
              ),
              _buildRequirementItem(
                'Pembayaran',
                'Siapkan metode pembayaran (tunai/kartu)',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}