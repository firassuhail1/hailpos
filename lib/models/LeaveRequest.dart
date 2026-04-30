class LeaveRequest {
  final int id;
  final int userId;
  final int outletId;
  final String type;
  final String typeLabel;
  final String startDate;
  final String endDate;
  final int totalDays;
  final String reason;
  final String? attachment;
  final String? attachmentUrl;
  final String status;
  final String statusLabel;
  // final int? approvedBy;
  final String? approvedByName;
  final String? approvedAt;
  final String? rejectionReason;
  final String createdAt;

  LeaveRequest({
    required this.id,
    required this.userId,
    required this.outletId,
    required this.type,
    required this.typeLabel,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    this.attachment,
    this.attachmentUrl,
    required this.status,
    required this.statusLabel,
    // this.approvedBy,
    this.approvedByName,
    this.approvedAt,
    this.rejectionReason,
    required this.createdAt,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['id'],
      userId: json['user_id'],
      outletId: json['outlet_id'],
      type: json['type'],
      typeLabel: json['type_label'] ?? json['type'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      totalDays: json['total_days'],
      reason: json['reason'],
      attachment: json['attachment'],
      attachmentUrl: json['attachment_url'],
      status: json['status'],
      statusLabel: json['status_label'] ?? json['status'],
      // approvedBy: json['approved_by'],
      approvedByName: json['approved_by']?['name'],
      approvedAt: json['approved_at'],
      rejectionReason: json['rejection_reason'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'outlet_id': outletId,
      'type': type,
      'start_date': startDate,
      'end_date': endDate,
      'total_days': totalDays,
      'reason': reason,
      'attachment': attachment,
      'status': status,
      // 'approved_by': approvedBy,
      'approved_at': approvedAt,
      'rejection_reason': rejectionReason,
      'created_at': createdAt,
    };
  }
}

class LeaveRequestStatistics {
  final int totalRequests;
  final int approved;
  final int pending;
  final int rejected;
  final int totalDaysTaken;

  LeaveRequestStatistics({
    required this.totalRequests,
    required this.approved,
    required this.pending,
    required this.rejected,
    required this.totalDaysTaken,
  });

  factory LeaveRequestStatistics.fromJson(Map<String, dynamic> json) {
    print('melakukan parsing leave request statistics...');

    try {
      return LeaveRequestStatistics(
        totalRequests: json['total_requests'] ?? 0,
        approved: json['approved'] ?? 0,
        pending: json['pending'] ?? 0,
        rejected: json['rejected'] ?? 0,
        totalDaysTaken:
            int.tryParse(json['total_days_taken']?.toString() ?? '') ?? 0,
      );
    } catch (e) {
      print('❌ Error parsing LeaveRequestStatistics: $e');
      throw Exception(e);
    }
  }
}
