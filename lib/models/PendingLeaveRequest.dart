class PendingLeaveRequest {
  final int id;
  final int userId;
  final String userName;
  final String userPhone;
  final DateTime startDate;
  final DateTime endDate;
  final String leaveType;
  final String reason;
  final String status;
  final DateTime createdAt;

  PendingLeaveRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.startDate,
    required this.endDate,
    required this.leaveType,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory PendingLeaveRequest.fromJson(Map<String, dynamic> json) {
    return PendingLeaveRequest(
      id: json['id'],
      userId: json['user_id'],
      userName: json['user']['name'] ?? 'N/A',
      userPhone: json['user']['phone'] ?? 'N/A',
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      leaveType: json['type'] ?? 'N/A',
      reason: json['reason'] ?? 'N/A',
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  int get duration => endDate.difference(startDate).inDays + 1;
}
