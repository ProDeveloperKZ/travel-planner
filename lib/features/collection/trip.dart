enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  completed('Completed');

  const TripStatus(this.label);

  final String label;

  static TripStatus fromJson(String raw) {
    for (final status in values) {
      if (status.name == raw) return status;
    }
    throw FormatException('Unknown TripStatus: $raw');
  }
}

class Trip {
  const Trip({
    required this.id,
    required this.title,
    required this.country,
    required this.countryCode,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.status,
    required this.rating,
    required this.notes,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: (json['id'] ?? '').toString(),
      title: json['title'] as String,
      country: json['country'] as String,
      countryCode: json['countryCode'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      budget: (json['budget'] as num).toDouble(),
      status: TripStatus.fromJson(json['status'] as String),
      rating: (json['rating'] as num).toInt(),
      notes: json['notes'] as String? ?? '',
    );
  }

  final String id;
  final String title;
  final String country;
  final String countryCode;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final TripStatus status;
  final int rating;
  final String notes;

  int get durationDays => endDate.difference(startDate).inDays + 1;

  int daysUntilStart({DateTime? from}) {
    final now = from ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    return start.difference(today).inDays;
  }

  double get dailyBudget {
    final days = durationDays;
    return days <= 0 ? budget : budget / days;
  }

  String timelineLabel({DateTime? from}) {
    if (status == TripStatus.completed) return 'Completed';
    final remaining = daysUntilStart(from: from);
    if (remaining < 0) return 'In progress or past';
    if (remaining == 0) return 'Starts today';
    return 'In $remaining days';
  }

  Trip copyWith({
    String? id,
    String? title,
    String? country,
    String? countryCode,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    TripStatus? status,
    int? rating,
    String? notes,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      country: country ?? this.country,
      countryCode: countryCode ?? this.countryCode,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
    );
  }

  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, dynamic> toJson({bool includeId = true}) => {
    if (includeId && id.isNotEmpty) 'id': id,
    'title': title,
    'country': country,
    'countryCode': countryCode,
    'startDate': formatIsoDate(startDate),
    'endDate': formatIsoDate(endDate),
    'budget': budget,
    'status': status.name,
    'rating': rating,
    'notes': notes,
  };
}
