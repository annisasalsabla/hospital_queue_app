import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/patient.dart';
import '../../models/doctor.dart';
import '../../models/poly.dart';

class PatientFormScreen extends StatefulWidget {
  final List<Poly> polyList;
  final List<Doctor> doctorList;
  final Function(Patient) onSubmit;

  const PatientFormScreen({
    super.key,
    required this.polyList,
    required this.doctorList,
    required this.onSubmit,
  });

  @override
  _PatientFormScreenState createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _birthDateController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _identityController = TextEditingController();
  final TextEditingController _insuranceController = TextEditingController();
  final TextEditingController _complaintController = TextEditingController();

  String _selectedGender = 'Laki-laki';
  String? _selectedPoly;
  String? _selectedDoctor;

  List<Doctor> _filteredDoctors = [];

  @override
  void initState() {
    super.initState();
    _selectedPoly = widget.polyList.isNotEmpty ? widget.polyList.first.name : null;
    _updateFilteredDoctors();
  }

  void _updateFilteredDoctors() {
    if (_selectedPoly == null) {
      _filteredDoctors = widget.doctorList;
    } else {
      _filteredDoctors = widget.doctorList
          .where((doctor) => doctor.poly == _selectedPoly)
          .toList();
    }

    if (_filteredDoctors.isNotEmpty) {
      _selectedDoctor = _filteredDoctors.first.name;
    } else {
      _selectedDoctor = null;
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _birthDateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final patient = Patient(
        fullName: _fullNameController.text,
        birthDate: DateTime.parse(_birthDateController.text),
        gender: _selectedGender,
        address: _addressController.text,
        phone: _phoneController.text,
        email: _emailController.text.isNotEmpty ? _emailController.text : null,
        identityNumber: _identityController.text.isNotEmpty
            ? _identityController.text
            : null,
        insuranceNumber: _insuranceController.text.isNotEmpty
            ? _insuranceController.text
            : null,
        complaint: _complaintController.text,
        selectedPoly: _selectedPoly!,
        selectedDoctor: _selectedDoctor!,
      );

      widget.onSubmit(patient);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Formulir Pendaftaran Pasien',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Personal Information Section
                  const Text(
                    'Data Pribadi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nama lengkap harus diisi';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _birthDateController,
                    decoration: InputDecoration(
                      labelText: 'Tanggal Lahir',
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_month),
                        onPressed: () => _selectDate(context),
                      ),
                    ),
                    readOnly: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Tanggal lahir harus diisi';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // Gender Selection
                  const Text('Jenis Kelamin', style: TextStyle(fontSize: 14)),
                  Row(
                    children: [
                      Radio(
                        value: 'Laki-laki',
                        groupValue: _selectedGender,
                        onChanged: (value) {
                          setState(() {
                            _selectedGender = value.toString();
                          });
                        },
                      ),
                      const Text('Laki-laki'),

                      Radio(
                        value: 'Perempuan',
                        groupValue: _selectedGender,
                        onChanged: (value) {
                          setState(() {
                            _selectedGender = value.toString();
                          });
                        },
                      ),
                      const Text('Perempuan'),
                    ],
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Lengkap',
                      prefixIcon: Icon(Icons.home),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Alamat harus diisi';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Telepon/HP',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nomor telepon harus diisi';
                      }
                      if (value.length < 10) {
                        return 'Nomor telepon minimal 10 digit';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email (Opsional)',
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 20),

                  // Identity Information Section
                  const Text(
                    'Data Identitas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _identityController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor KTP (Opsional)',
                      prefixIcon: Icon(Icons.badge),
                    ),
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _insuranceController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor BPJS (Opsional)',
                      prefixIcon: Icon(Icons.medical_services),
                    ),
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 20),

                  // Medical Information Section
                  const Text(
                    'Data Medis',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _complaintController,
                    decoration: const InputDecoration(
                      labelText: 'Keluhan Utama',
                      prefixIcon: Icon(Icons.medical_information),
                      hintText: 'Deskripsikan keluhan Anda',
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Keluhan harus diisi';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // Poly Selection
                  DropdownButtonFormField<String>(
                    value: _selectedPoly,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Poli',
                      prefixIcon: Icon(Icons.local_hospital),
                    ),
                    items: widget.polyList
                        .map((poly) => DropdownMenuItem(
                      value: poly.name,
                      child: Text(poly.name),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPoly = value;
                        _updateFilteredDoctors();
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Poli harus dipilih';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // Doctor Selection
                  DropdownButtonFormField<String>(
                    value: _selectedDoctor,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Dokter',
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: _filteredDoctors
                        .map((doctor) => DropdownMenuItem(
                      value: doctor.name,
                      child: Text(doctor.name),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedDoctor = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Dokter harus dipilih';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 30),

                  // Submit Button
                  ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'DAFTAR SEKARANG',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}