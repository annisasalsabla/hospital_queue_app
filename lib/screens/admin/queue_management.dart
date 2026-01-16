import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/api_service.dart';
import '../../models/patient.dart';
import '../../models/queue.dart';

class QueueManagementScreen extends StatefulWidget {
  const QueueManagementScreen({super.key});

  @override
  _QueueManagementScreenState createState() => _QueueManagementScreenState();
}

class _QueueManagementScreenState extends State<QueueManagementScreen> {
  List<Patient> _patients = [];
  List<QueueItem> _activeCalls = [];
  QueueStats? _queueStats;
  bool _isLoading = true;

  String _selectedFilter = 'all';
  String? _selectedPoly;
  String? _selectedDoctor;
  List<String> _polyList = [];
  List<String> _doctorList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  // --- LOGIKA UTAMA: LOAD DATA ---
  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      final results = await Future.wait([
        apiService.getPatients(),
        apiService.getActiveCalls(),
        apiService.getQueueStatistics(),
      ]);

      if (mounted) {
        setState(() {
          _patients = (results[0] as List<Patient>?) ?? [];
          _activeCalls = (results[1] as List<QueueItem>?) ?? [];
          _queueStats = results[2] as QueueStats?;
          _updateFilterOptions(_patients);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Koneksi Gagal: $e');
      }
    }
  }

  // --- LOGIKA: PANGGIL PASIEN ---
  Future<void> _handleCallPatient(Patient p) async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      // 1. Kirim perintah panggil ke Queue Service
      await apiService.callPatient(
        patientId: p.id!,
        queueNumber: p.queueNumber!,
        patientName: p.fullName,
        polyName: p.selectedPoly,
        doctorName: p.selectedDoctor,
      );

      _showSuccess('Memanggil ${p.fullName}...');

      // 2. Refresh data agar status berubah otomatis
      _loadData();
    } catch (e) {
      _showError('Gagal memanggil: $e');
    }
  }

  // --- LOGIKA: SELESAIKAN PASIEN ---
  Future<void> _handleCompletePatient(Patient p) async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      // 1. Kirim perintah selesai ke Queue Service
      await apiService.completePatient(p.id!);

      _showSuccess('Pelayanan ${p.fullName} Selesai');

      // 2. Refresh data
      _loadData();
    } catch (e) {
      _showError('Gagal menyelesaikan: $e');
    }
  }

  void _updateFilterOptions(List<Patient> patients) {
    final polySet = <String>{};
    final doctorSet = <String>{};
    for (final p in patients) {
      if (p.selectedPoly.isNotEmpty) polySet.add(p.selectedPoly);
      if (p.selectedDoctor.isNotEmpty) doctorSet.add(p.selectedDoctor);
    }
    setState(() {
      _polyList = polySet.toList()..sort();
      _doctorList = doctorSet.toList()..sort();
    });
  }

  List<Patient> _getFilteredPatients() {
    if (_patients.isEmpty) return [];

    List<Patient> filtered = _patients.where((p) {
      final matchStatus = _selectedFilter == 'all' || p.status == _selectedFilter;
      final matchPoly = _selectedPoly == null || p.selectedPoly == _selectedPoly;
      final matchDoctor = _selectedDoctor == null || p.selectedDoctor == _selectedDoctor;
      return matchStatus && matchPoly && matchDoctor;
    }).toList();

    filtered.sort((a, b) {
      final order = {'called': 0, 'waiting': 1, 'completed': 2};
      return (order[a.status] ?? 3).compareTo(order[b.status] ?? 3);
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _getFilteredPatients();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Manajemen Antrian Admin'),
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildStatsCard()),
            SliverToBoxAdapter(child: _buildFiltersUI()),

            // Section Sedang Dipanggil (Running Text Style)
            if (_activeCalls.isNotEmpty) _buildActiveCallsSection(),

            // Section List Pasien
            SliverPadding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              sliver: _isLoading && _patients.isEmpty
                  ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
                  : filtered.isEmpty
                  ? _buildEmptyState()
                  : SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildPatientCard(filtered[index]),
                  childCount: filtered.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI WIDGETS ---

  Widget _buildPatientCard(Patient p) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: p.statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${p.queueNumber ?? "0"}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: p.statusColor),
                  ),
                ),
              ),
              title: Text(p.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${p.selectedPoly} • ${p.selectedDoctor}\nKeluhan: ${p.complaint}'),
              trailing: Chip(
                label: Text(p.statusText, style: const TextStyle(fontSize: 10, color: Colors.white)),
                backgroundColor: p.statusColor,
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // TOMBOL PANGGIL: Hanya muncul jika status 'waiting' atau 'called' (untuk panggil ulang)
                if (p.status != 'completed')
                  TextButton.icon(
                    onPressed: () => _handleCallPatient(p),
                    icon: const Icon(Icons.volume_up, size: 20),
                    label: Text(p.status == 'called' ? 'Panggil Ulang' : 'Panggil'),
                    style: TextButton.styleFrom(foregroundColor: Colors.blue),
                  ),

                // TOMBOL SELESAI: Hanya muncul jika status sedang 'called'
                if (p.status == 'called')
                  ElevatedButton.icon(
                    onPressed: () => _handleCompletePatient(p),
                    icon: const Icon(Icons.check_circle_outline, size: 20),
                    label: const Text('Selesai'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    if (_queueStats == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue[900]!, Colors.blue[600]!]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('Total', _queueStats!.totalPatients, Colors.white),
          _statItem('Menunggu', _queueStats!.waiting, Colors.orangeAccent),
          _statItem('Dipanggil', _queueStats!.called, Colors.lightBlueAccent),
          _statItem('Selesai', _queueStats!.completed, Colors.greenAccent),
        ],
      ),
    );
  }

  Widget _statItem(String label, int value, Color color) => Column(
    children: [
      Text('$value', style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ],
  );

  Widget _buildFiltersUI() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('Semua', 'all'),
                    _filterChip('Menunggu', 'waiting'),
                    _filterChip('Dipanggil', 'called'),
                    _filterChip('Selesai', 'completed'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _dropdownPoli()),
                  const SizedBox(width: 8),
                  Expanded(child: _dropdownDokter()),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    bool isSelected = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedFilter = value),
        selectedColor: Colors.blue[100],
        labelStyle: TextStyle(color: isSelected ? Colors.blue[900] : Colors.black87),
      ),
    );
  }

  Widget _dropdownPoli() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _selectedPoly,
      hint: const Text('Poli'),
      items: [
        const DropdownMenuItem(value: null, child: Text('Semua Poli')),
        ..._polyList.map((p) => DropdownMenuItem(value: p, child: Text(p))),
      ],
      onChanged: (v) => setState(() => _selectedPoly = v),
      decoration: _inputDeco('Poli'),
    );
  }

  Widget _dropdownDokter() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _selectedDoctor,
      hint: const Text('Dokter'),
      items: [
        const DropdownMenuItem(value: null, child: Text('Semua Dokter')),
        ..._doctorList.map((d) => DropdownMenuItem(value: d, child: Text(d))),
      ],
      onChanged: (v) => setState(() => _selectedDoctor = v),
      decoration: _inputDeco('Dokter'),
    );
  }

  InputDecoration _inputDeco(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
  );

  Widget _buildActiveCallsSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 15, 20, 8),
            child: Row(
              children: [
                Icon(Icons.campaign, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Text('AKTIF DI RUANG TUNGGU', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ],
            ),
          ),
          ..._activeCalls.map((item) => _buildActiveCallCard(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildActiveCallCard(QueueItem qi) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.blue[50],
      border: Border.all(color: Colors.blue[200]!),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        const Icon(Icons.volume_up, color: Colors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(qi.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Antrian #${qi.queueNumber} • ${qi.polyName}', style: TextStyle(fontSize: 12, color: Colors.blue[700])),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              _patients.isEmpty ? 'Belum ada pasien yang mendaftar' : 'Tidak ada pasien sesuai filter',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String m) => Fluttertoast.showToast(msg: m, backgroundColor: Colors.red, gravity: ToastGravity.BOTTOM);
  void _showSuccess(String m) => Fluttertoast.showToast(msg: m, backgroundColor: Colors.green, gravity: ToastGravity.BOTTOM);
}