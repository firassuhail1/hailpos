class OutletActivity {
  final int id;
  final String activityType;
  final String title;
  final String description;
  final String icon;
  final String color;
  final String? causerName;
  final Map<String, dynamic>? properties;
  final String createdAt;
  final String timeAgo;

  OutletActivity({
    required this.id,
    required this.activityType,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.causerName,
    this.properties,
    required this.createdAt,
    required this.timeAgo,
  });

  factory OutletActivity.fromJson(Map<String, dynamic> json) {
    return OutletActivity(
      id: json['id'] ?? 0,
      activityType: json['activity_type'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? 'activity',
      color: json['color'] ?? 'blue',
      causerName: json['causer_name'],
      properties:
          json['properties'] != null
              ? Map<String, dynamic>.from(json['properties'])
              : null,
      createdAt: json['created_at'] ?? '',
      timeAgo: json['time_ago'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activity_type': activityType,
      'title': title,
      'description': description,
      'icon': icon,
      'color': color,
      'causer_name': causerName,
      'properties': properties,
      'created_at': createdAt,
      'time_ago': timeAgo,
    };
  }
}

class ActivityResponse {
  final bool success;
  final String message;
  final List<OutletActivity> data;
  final ActivityMeta? meta;

  ActivityResponse({
    required this.success,
    required this.message,
    required this.data,
    this.meta,
  });

  factory ActivityResponse.fromJson(Map<String, dynamic> json) {
    return ActivityResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          json['data'] != null
              ? (json['data'] as List)
                  .map((item) => OutletActivity.fromJson(item))
                  .toList()
              : [],
      meta: json['meta'] != null ? ActivityMeta.fromJson(json['meta']) : null,
    );
  }
}

class ActivityMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  ActivityMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from,
    this.to,
  });

  factory ActivityMeta.fromJson(Map<String, dynamic> json) {
    return ActivityMeta(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 20,
      total: json['total'] ?? 0,
      from: json['from'],
      to: json['to'],
    );
  }
}
