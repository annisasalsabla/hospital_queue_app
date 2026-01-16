class QueueItem {
  final String id;
  final int patientId;
  final int queueNumber;
  final String polyName;
  final String doctorName;
  final String patientName;
  final String status;
  final DateTime createdAt;
  final DateTime? calledAt;
  final DateTime? completedAt;

  QueueItem({
    required this.id,
    required this.patientId,
    required this.queueNumber,
    required this.polyName,
    required this.doctorName,
    required this.patientName,
    required this.status,
    required this.createdAt,
    this.calledAt,
    this.completedAt,
  });

  factory QueueItem.fromJson(Map<String, dynamic> json) {
    return QueueItem(
      id: json['id'] ?? '',
      patientId: json['patient_id'] as int? ?? 0,
      queueNumber: json['queue_number'] as int? ?? 0,
      polyName: json['poly_name'] ?? '',
      doctorName: json['doctor_name'] ?? '',
      patientName: json['patient_name'] ?? '',
      status: json['status'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      calledAt: json['called_at'] != null
          ? DateTime.parse(json['called_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
    );
  }
}

class QueueStats {
  final int totalPatients;
  final int waiting;
  final int called;
  final int completed;
  final int activeCalls;
  final int? currentQueue;

  QueueStats({
    required this.totalPatients,
    required this.waiting,
    required this.called,
    required this.completed,
    required this.activeCalls,
    this.currentQueue,
  });

  factory QueueStats.fromJson(Map<String, dynamic> json) {
    return QueueStats(
      totalPatients: json['total_patients'] as int? ?? 0,
      waiting: json['waiting'] as int? ?? 0,
      called: json['called'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      activeCalls: json['active_calls'] as int? ?? 0,
      currentQueue: json['current_queue'] as int?,
    );
  }
}