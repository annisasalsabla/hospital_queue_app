import 'dart:ui';

class AppConstants {
  // API URLs
  static const String authBaseUrl = 'http://localhost:3001';
  static const String patientBaseUrl = 'http://192.168.100.90:3002';
  static const String adminBaseUrl = 'http://localhost:3003';
  static const String queueBaseUrl = 'http://localhost:3004';

  // For Android emulator
  static const String androidAuthBaseUrl = 'http://10.0.2.2:3001';
  static const String androidPatientBaseUrl = 'http://10.0.2.2:3002';
  static const String androidAdminBaseUrl = 'http://10.0.2.2:3003';
  static const String androidQueueBaseUrl = 'http://10.0.2.2:3004';

  // App Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color accentColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFF44336);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color infoColor = Color(0xFF2196F3);

  static const Color waitingColor = Color(0xFFFF9800);
  static const Color calledColor = Color(0xFF2196F3);
  static const Color completedColor = Color(0xFF4CAF50);

  // App Strings
  static const String appName = 'Hospital Queue System';
  static const String appTagline = 'Sistem Antrian Digital';

  static const String patientRegistration = 'Pendaftaran Pasien';
  static const String adminLogin = 'Login Admin';
  static const String dashboard = 'Dashboard';
  static const String queueManagement = 'Kelola Antrian';
  static const String doctorManagement = 'Data Dokter';
  static const String polyManagement = 'Data Poli';
  static const String adminManagement = 'Kelola Admin';

  // Status Text
  static const String statusWaiting = 'Menunggu';
  static const String statusCalled = 'Dipanggil';
  static const String statusCompleted = 'Selesai';

  // Form Labels
  static const String labelFullName = 'Nama Lengkap';
  static const String labelBirthDate = 'Tanggal Lahir';
  static const String labelGender = 'Jenis Kelamin';
  static const String labelAddress = 'Alamat';
  static const String labelPhone = 'Nomor Telepon';
  static const String labelEmail = 'Email';
  static const String labelIdentity = 'Nomor KTP';
  static const String labelInsurance = 'Nomor BPJS';
  static const String labelComplaint = 'Keluhan';
  static const String labelPoly = 'Poli Tujuan';
  static const String labelDoctor = 'Dokter';
  static const String labelQueueNumber = 'Nomor Antrian';

  // Button Text
  static const String btnRegister = 'DAFTAR SEKARANG';
  static const String btnLogin = 'LOGIN';
  static const String btnSave = 'SIMPAN';
  static const String btnUpdate = 'UPDATE';
  static const String btnDelete = 'HAPUS';
  static const String btnCancel = 'BATAL';
  static const String btnCall = 'PANGGIL';
  static const String btnComplete = 'SELESAI';
  static const String btnPrint = 'CETAK FORMULIR';
  static const String btnDownload = 'UNDUH PDF';

  // Messages
  static const String msgRegistrationSuccess = 'Pendaftaran Berhasil';
  static const String msgCallSuccess = 'Pasien dipanggil';
  static const String msgCompleteSuccess = 'Pasien selesai diperiksa';
  static const String msgDeleteConfirm = 'Yakin ingin menghapus?';
  static const String msgNoData = 'Tidak ada data';
  static const String msgLoading = 'Memuat data...';
  static const String msgError = 'Terjadi kesalahan';
  static const String msgSuccess = 'Berhasil';
  static const String msgWarning = 'Peringatan';

  // Validations
  static const String valRequired = 'Field ini harus diisi';
  static const String valEmail = 'Email tidak valid';
  static const String valPhone = 'Nomor telepon minimal 10 digit';
  static const String valMinLength = 'Minimal {length} karakter';

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  // Local Storage Keys
  static const String keySelectedLanguage = 'selected_language';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLastUpdate = 'last_update';

  // Animation Durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration toastDuration = Duration(seconds: 2);
  static const Duration refreshDuration = Duration(seconds: 2);
}

class ApiEndpoints {
  // Auth Service Endpoints
  static const String admins = '/admins';
  static const String register = '/register';
  static const String login = '/login';
  static const String health = '/health';

  // Patient Service Endpoints
  static const String patients = '/patients';
  static const String patientStatus = '/patients/{id}/status';
  static const String downloadPdf = '/download/{id}';
  static const String queueStats = '/queue/stats';
  static const String queueToday = '/queue/today';
  static const String queueNext = '/queue/next';

  // Admin Service Endpoints
  static const String doctors = '/doctors';
  static const String poly = '/poly';

  // Queue Service Endpoints
  static const String callPatient = '/call';
  static const String completePatient = '/complete';
  static const String activeCalls = '/active';
  static const String allQueueItems = '/all';
  static const String queueStatistics = '/stats';
  static const String clearQueue = '/clear';
}