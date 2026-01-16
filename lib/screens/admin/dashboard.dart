import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../models/patient.dart';
import '../../models/queue.dart'; // Pastikan QueueStats terimport
import 'queue_management.dart';
import 'doctors_list.dart';
import 'poly_list.dart';
import 'admin_management.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;
  List<Patient> _patients = [];
  bool _isLoading = true;

  // Data statistik terpisah untuk akurasi
  Map<String, dynamic>? _patientStats;
  QueueStats? _realtimeQueueStats;

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startRealtimeUpdate();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startRealtimeUpdate() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentIndex == 0 && !_isLoading) {
        _silentLoadData();
      }
    });
  }

  Future<void> _silentLoadData() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Mengambil data dari 3 sumber sekaligus agar sinkron
      final results = await Future.wait([
        apiService.getPatients(),         // List pasien terbaru
        apiService.getQueueStats(),      // Statistik dari Patient Service
        apiService.getQueueStatistics(), // Statistik dari Queue Service (Port 3004)
      ]);

      if (mounted) {
        setState(() {
          _patients = results[0] as List<Patient>;
          _patientStats = results[1] as Map<String, dynamic>;
          _realtimeQueueStats = results[2] as QueueStats;
        });
      }
    } catch (e) {
      debugPrint('Silent refresh error: $e');
    }
  }

  Future<void> _loadData() async {
    try {
      if (!mounted) return;
      setState(() {
        _isLoading = true;
      });

      final apiService = Provider.of<ApiService>(context, listen: false);

      final results = await Future.wait([
        apiService.getPatients(),
        apiService.getQueueStats(),
        apiService.getQueueStatistics(),
      ]);

      if (mounted) {
        setState(() {
          _patients = results[0] as List<Patient>;
          _patientStats = results[1] as Map<String, dynamic>;
          _realtimeQueueStats = results[2] as QueueStats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showError('Failed to load data: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildDashboard() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Ambil data dari realtimeQueueStats (Port 3004)
    final waiting = _realtimeQueueStats?.waiting ?? 0;
    final called = _realtimeQueueStats?.called ?? 0;
    final completed = _realtimeQueueStats?.completed ?? 0;

    // PERBAIKAN LOGIKA: Total Antrian HANYA yang Menunggu + Dipanggil
    // Pasien Selesai tidak dihitung sebagai "Antrian Aktif"
    final activeQueueTotal = waiting + called;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'Live Updates Active',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Stats Cards
            Row(
              children: [
                _buildStatCard(
                  title: 'Antrian Aktif',
                  value: activeQueueTotal.toString(),
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  title: 'Menunggu',
                  value: waiting.toString(),
                  icon: Icons.access_time,
                  color: Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                _buildStatCard(
                  title: 'Dipanggil',
                  value: called.toString(),
                  icon: Icons.call,
                  color: Colors.purple,
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  title: 'Selesai Periksa',
                  value: completed.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ActionChip(
                  label: const Text('Kelola Antrian'),
                  avatar: const Icon(Icons.queue, size: 18),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const QueueManagementScreen(),
                      ),
                    ).then((_) => _loadData());
                  },
                ),
                ActionChip(
                  label: const Text('Data Dokter'),
                  avatar: const Icon(Icons.person, size: 18),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DoctorsListScreen(),
                      ),
                    );
                  },
                ),
                ActionChip(
                  label: const Text('Data Poli'),
                  avatar: const Icon(Icons.local_hospital, size: 18),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PolyListScreen(),
                      ),
                    );
                  },
                ),
                ActionChip(
                  label: const Text('Kelola Admin'),
                  avatar: const Icon(Icons.admin_panel_settings, size: 18),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminManagementScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pasien Terbaru',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _currentIndex = 1;
                            });
                          },
                          child: const Text('Lihat Semua →'),
                        ),
                      ],
                    ),

                    if (_patients.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text('Tidak ada data pasien')),
                      )
                    else
                      ..._patients.take(5).map((patient) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: (patient.statusColor).withOpacity(0.2),
                            child: Icon(
                              Icons.person,
                              color: patient.statusColor,
                            ),
                          ),
                          title: Text(
                            patient.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                              'Antrian #${patient.queueNumber} - ${patient.selectedPoly}'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: (patient.statusColor).withOpacity(0.1),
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
                        );
                      }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDashboard(),
          const QueueManagementScreen(),
          const DoctorsListScreen(),
          const PolyListScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue[800],
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.queue),
            label: 'Antrian',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Dokter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_hospital),
            label: 'Poli',
          ),
        ],
      ),
    );
  }
}