import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/api_service.dart';
import '../../models/poly.dart';

class PolyListScreen extends StatefulWidget {
  const PolyListScreen({super.key});

  @override
  _PolyListScreenState createState() => _PolyListScreenState();
}

class _PolyListScreenState extends State<PolyListScreen> {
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
      final data = await apiService.getPoly();

      setState(() {
        _polyList = data;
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

  Future<void> _deletePoly(int polyId, String polyName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Poli'),
        content: Text('Yakin ingin menghapus poli $polyName?'),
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
        await apiService.deletePoly(polyId);

        _showSuccess('Poli berhasil dihapus');
        await _loadData();
      } catch (e) {
        _showError('Failed to delete poly: $e');
      }
    }
  }

  void _showAddEditPolyDialog({Poly? poly}) {
    final isEdit = poly != null;
    final nameController = TextEditingController(text: poly?.name ?? '');
    final descController = TextEditingController(text: poly?.description ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Poli' : 'Tambah Poli'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Poli',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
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
              if (nameController.text.isEmpty) {
                _showError('Nama poli harus diisi');
                return;
              }

              final newPoly = Poly(
                id: poly?.id ?? 0,
                name: nameController.text,
                description: descController.text.isNotEmpty ? descController.text : null,
                createdAt: poly?.createdAt ?? DateTime.now(),
              );

              try {
                final apiService = Provider.of<ApiService>(context, listen: false);

                if (isEdit) {
                  await apiService.updatePoly(poly!.id, newPoly);
                  _showSuccess('Poli berhasil diupdate');
                } else {
                  await apiService.createPoly(newPoly);
                  _showSuccess('Poli berhasil ditambahkan');
                }

                Navigator.of(context).pop();
                await _loadData();
              } catch (e) {
                _showError('Failed to save poly: $e');
              }
            },
            child: Text(isEdit ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  List<Poly> _getFilteredPoly() {
    if (_searchController.text.isEmpty) {
      return _polyList;
    }

    final query = _searchController.text.toLowerCase();
    return _polyList.where((poly) {
      return poly.name.toLowerCase().contains(query) ||
          (poly.description?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Widget _buildPolyCard(Poly poly) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      elevation: 2,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.local_hospital, color: Colors.white),
        ),
        title: Text(
          poly.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(poly.description ?? 'Tidak ada deskripsi'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showAddEditPolyDialog(poly: poly),
              tooltip: 'Edit Poli',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deletePoly(poly.id, poly.name),
              tooltip: 'Hapus Poli',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPoly = _getFilteredPoly();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Poli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditPolyDialog(),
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
                labelText: 'Cari Poli',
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
                child: Center(
                  child: Text(
                    'Total Poli: ${filteredPoly.length}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Poly List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: filteredPoly.isEmpty
                  ? const Center(
                child: Text(
                  'Tidak ada data poli',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: filteredPoly.length,
                itemBuilder: (context, index) {
                  return _buildPolyCard(filteredPoly[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}