import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/api_service.dart';
import '../../models/doctor.dart';
import '../../models/poly.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  _DoctorsListScreenState createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  List<Doctor> _doctors = [];
  List<Poly> _polyList = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      final doctorsData = await apiService.getDoctors();
      final polyData = await apiService.getPoly();

      setState(() {
        _doctors = doctorsData;
        _polyList = polyData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('Failed to load data: $e');
    }
  }

  void _showError(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void _showSuccess(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  Future<void> _deleteDoctor(int doctorId, String doctorName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Dokter'),
        content: Text('Yakin ingin menghapus dokter $doctorName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final apiService = Provider.of<ApiService>(context, listen: false);
        await apiService.deleteDoctor(doctorId);

        _showSuccess('Dokter berhasil dihapus');
        await _loadData();
      } catch (e) {
        _showError('Failed to delete doctor: $e');
      }
    }
  }

  void _showAddEditDoctorDialog({Doctor? doctor}) {
    final isEdit = doctor != null;
    final nameController = TextEditingController(text: doctor?.name ?? '');
    final specialtyController = TextEditingController(text: doctor?.specialty ?? '');
    final phoneController = TextEditingController(text: doctor?.phone ?? '');
    final emailController = TextEditingController(text: doctor?.email ?? '');

    // Inisialisasi awal nilai dropdown
    String? selectedPoly = doctor?.poly;

    // Jika tambah baru dan list poli tersedia, set ke yang pertama jika selectedPoly null
    if (!isEdit && _polyList.isNotEmpty) {
      selectedPoly = _polyList.first.name;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder( // PENTING: Agar dropdown bisa update state di dalam dialog
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Dokter' : 'Tambah Dokter'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Dokter',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: specialtyController,
                      decoration: const InputDecoration(
                        labelText: 'Spesialisasi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedPoly,
                      isExpanded: true, // Agar teks tidak terpotong
                      decoration: const InputDecoration(
                        labelText: 'Poli',
                        border: OutlineInputBorder(),
                      ),
                      // Menampilkan data poli dari API ke dropdown
                      items: _polyList.map((poly) {
                        return DropdownMenuItem<String>(
                          value: poly.name,
                          child: Text(poly.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        // Menggunakan setDialogState agar UI dropdown di dalam dialog berubah
                        setDialogState(() {
                          selectedPoly = value;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty ||
                        specialtyController.text.isEmpty ||
                        selectedPoly == null) {
                      _showError('Nama, spesialisasi, dan poli harus diisi');
                      return;
                    }

                    final newDoctor = Doctor(
                      id: doctor?.id ?? 0,
                      name: nameController.text,
                      specialty: specialtyController.text,
                      poly: selectedPoly!,
                      phone: phoneController.text.isNotEmpty ? phoneController.text : null,
                      email: emailController.text.isNotEmpty ? emailController.text : null,
                      createdAt: doctor?.createdAt ?? DateTime.now(),
                    );

                    try {
                      final apiService = Provider.of<ApiService>(context, listen: false);

                      if (isEdit) {
                        await apiService.updateDoctor(doctor!.id, newDoctor);
                        _showSuccess('Dokter berhasil diupdate');
                      } else {
                        await apiService.createDoctor(newDoctor);
                        _showSuccess('Dokter berhasil ditambahkan');
                      }

                      Navigator.of(context).pop();
                      await _loadData();
                    } catch (e) {
                      _showError('Failed to save doctor: $e');
                    }
                  },
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                ),
              ],
            );
          }
      ),
    );
  }

  List<Doctor> _getFilteredDoctors() {
    if (_searchController.text.isEmpty) {
      return _doctors;
    }

    final query = _searchController.text.toLowerCase();
    return _doctors.where((doctor) {
      return doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query) ||
          doctor.poly.toLowerCase().contains(query) ||
          (doctor.email?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Widget _buildDoctorCard(Doctor doctor) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      elevation: 2,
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showAddEditDoctorDialog(doctor: doctor),
              tooltip: 'Edit Dokter',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteDoctor(doctor.id, doctor.name),
              tooltip: 'Hapus Dokter',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredDoctors = _getFilteredDoctors();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Dokter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDoctorDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Cari Dokter',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
                    : null,
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          // Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                          filteredDoctors.length.toString(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const Text('Total Dokter'),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          _polyList.length.toString(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const Text('Total Poli'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Doctors List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: filteredDoctors.isEmpty
                  ? const Center(
                child: Text(
                  'Tidak ada data dokter',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: filteredDoctors.length,
                itemBuilder: (context, index) {
                  return _buildDoctorCard(filteredDoctors[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}