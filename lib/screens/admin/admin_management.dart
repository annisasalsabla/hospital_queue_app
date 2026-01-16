import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/api_service.dart';
import '../../models/admin.dart';

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key});

  @override
  _AdminManagementScreenState createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  List<Admin> _admins = [];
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
      final data = await apiService.getAdmins();

      setState(() {
        _admins = data;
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

  Future<void> _deleteAdmin(String adminId, String adminName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Admin'),
        content: Text('Yakin ingin menghapus admin $adminName?'),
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
        await apiService.deleteAdmin(adminId);

        _showSuccess('Admin berhasil dihapus');
        await _loadData();
      } catch (e) {
        _showError('Failed to delete admin: $e');
      }
    }
  }

  void _showAddEditAdminDialog({Admin? admin}) {
    final isEdit = admin != null;
    final nameController = TextEditingController(text: admin?.name ?? '');
    final emailController = TextEditingController(text: admin?.email ?? '');
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          bool showPassword = false;

          return AlertDialog(
            title: Text(isEdit ? 'Edit Admin' : 'Tambah Admin'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      border: OutlineInputBorder(),
                    ),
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
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: isEdit ? 'Password (kosongkan jika tidak diubah)' : 'Password',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            showPassword = !showPassword;
                          });
                        },
                      ),
                    ),
                    obscureText: !showPassword,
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
                  if (nameController.text.isEmpty || emailController.text.isEmpty) {
                    _showError('Nama dan email harus diisi');
                    return;
                  }

                  if (!isEdit && passwordController.text.isEmpty) {
                    _showError('Password harus diisi untuk admin baru');
                    return;
                  }

                  try {
                    final apiService = Provider.of<ApiService>(context, listen: false);

                    if (isEdit) {
                      await apiService.updateAdmin(
                        admin!.id,
                        emailController.text,
                        nameController.text,
                      );
                      _showSuccess('Admin berhasil diupdate');
                    } else {
                      await apiService.createAdmin(
                        emailController.text,
                        passwordController.text,
                        nameController.text,
                      );
                      _showSuccess('Admin berhasil ditambahkan');
                    }

                    Navigator.of(context).pop();
                    await _loadData();
                  } catch (e) {
                    _showError('Failed to save admin: $e');
                  }
                },
                child: Text(isEdit ? 'Update' : 'Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Admin> _getFilteredAdmins() {
    if (_searchController.text.isEmpty) {
      return _admins;
    }

    final query = _searchController.text.toLowerCase();
    return _admins.where((admin) {
      return admin.name.toLowerCase().contains(query) ||
          admin.email.toLowerCase().contains(query) ||
          (admin.role?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Widget _buildAdminCard(Admin admin) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: admin.role == 'super_admin' ? Colors.red : Colors.purple,
          child: Icon(
            admin.role == 'super_admin' ? Icons.security : Icons.admin_panel_settings,
            color: Colors.white,
          ),
        ),
        title: Text(
          admin.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${admin.email}'),
            if (admin.role != null) Text('Role: ${admin.role}'),
            Text('Bergabung: ${_formatDate(admin.createdAt)}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showAddEditAdminDialog(admin: admin),
              tooltip: 'Edit Admin',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteAdmin(admin.id, admin.name),
              tooltip: 'Hapus Admin',
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final filteredAdmins = _getFilteredAdmins();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditAdminDialog(),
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
                labelText: 'Cari Admin',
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
                    'Total Admin: ${filteredAdmins.length}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Admins List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: filteredAdmins.isEmpty
                  ? const Center(
                child: Text(
                  'Tidak ada data admin',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: filteredAdmins.length,
                itemBuilder: (context, index) {
                  return _buildAdminCard(filteredAdmins[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}