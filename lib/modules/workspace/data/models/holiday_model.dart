/// Holiday entity
class Holiday {
  final String id;
  final String? workspaceId;
  final String name;
  final String? nameLocal;
  final DateTime date;
  final String type;
  final String? stateCode;
  final bool isRecurring;
  final DateTime createdAt;

  Holiday({
    required this.id,
    this.workspaceId,
    required this.name,
    this.nameLocal,
    required this.date,
    this.type = 'public',
    this.stateCode,
    this.isRecurring = true,
    required this.createdAt,
  });

  factory Holiday.fromJson(Map<String, dynamic> json) {
    return Holiday(
      id: json['id'] as String,
      workspaceId: json['workspace_id'] as String?,
      name: json['name'] as String,
      nameLocal: json['name_local'] as String?,
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String? ?? 'public',
      stateCode: json['state_code'] as String?,
      isRecurring: json['is_recurring'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'name': name,
      'name_local': nameLocal,
      'date': date.toIso8601String().split('T')[0],
      'type': type,
      'state_code': stateCode,
      'is_recurring': isRecurring,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Holiday copyWith({
    String? id,
    String? workspaceId,
    String? name,
    String? nameLocal,
    DateTime? date,
    String? type,
    String? stateCode,
    bool? isRecurring,
    DateTime? createdAt,
  }) {
    return Holiday(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      nameLocal: nameLocal ?? this.nameLocal,
      date: date ?? this.date,
      type: type ?? this.type,
      stateCode: stateCode ?? this.stateCode,
      isRecurring: isRecurring ?? this.isRecurring,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Holiday type constants
class HolidayTypes {
  HolidayTypes._();

  static const String public = 'public';
  static const String state = 'state';
  static const String company = 'company';

  static const Map<String, String> labels = {
    public: 'Public Holiday',
    state: 'State Holiday',
    company: 'Company Holiday',
  };
}

/// Malaysian states
class MalaysianStates {
  MalaysianStates._();

  static const Map<String, String> states = {
    'MY-01': 'Johor',
    'MY-02': 'Kedah',
    'MY-03': 'Kelantan',
    'MY-04': 'Melaka',
    'MY-05': 'Negeri Sembilan',
    'MY-06': 'Pahang',
    'MY-07': 'Penang',
    'MY-08': 'Perak',
    'MY-09': 'Perlis',
    'MY-10': 'Selangor',
    'MY-11': 'Terengganu',
    'MY-12': 'Sabah',
    'MY-13': 'Sarawak',
    'MY-14': 'Kuala Lumpur',
    'MY-15': 'Labuan',
    'MY-16': 'Putrajaya',
  };

  static String? getStateName(String code) => states[code];
}

/// Default Malaysia public holidays for 2024
List<Holiday> getDefaultMalaysiaHolidays(int year) {
  return [
    Holiday(
      id: 'my-new-year-$year',
      name: 'New Year\'s Day',
      date: DateTime(year, 1, 1),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-thaipusam-$year',
      name: 'Thaipusam',
      date: DateTime(year, 1, 25),
      type: HolidayTypes.state,
      stateCode: 'MY-14', // KL, Selangor, Johor, Penang, Perak, Negeri Sembilan
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-lunar-new-year-$year',
      name: 'Chinese New Year',
      date: DateTime(year, 2, 10),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-lunar-new-year-2-$year',
      name: 'Chinese New Year (2nd Day)',
      date: DateTime(year, 2, 11),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-nuzul-quran-$year',
      name: 'Nuzul Al-Quran',
      date: DateTime(year, 3, 28),
      type: HolidayTypes.state,
      stateCode: 'MY-02', // Kedah
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-good-friday-$year',
      name: 'Good Friday',
      date: DateTime(year, 3, 29),
      type: HolidayTypes.state,
      stateCode: 'MY-12', // Sabah, Sarawak
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-hari-raya-aidilfitri-$year',
      name: 'Hari Raya Aidilfitri',
      date: DateTime(year, 4, 10),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-hari-raya-aidilfitri-2-$year',
      name: 'Hari Raya Aidilfitri (2nd Day)',
      date: DateTime(year, 4, 11),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-labour-day-$year',
      name: 'Labour Day',
      date: DateTime(year, 5, 1),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-vesak-day-$year',
      name: 'Wesak Day',
      date: DateTime(year, 5, 22),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-agong-birthday-$year',
      name: 'Agong\'s Birthday',
      date: DateTime(year, 6, 3),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-hari-raya-haji-$year',
      name: 'Hari Raya Haji',
      date: DateTime(year, 6, 17),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-awal-muharram-$year',
      name: 'Awal Muharram',
      date: DateTime(year, 7, 7),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-merdeka-day-$year',
      name: 'Merdeka Day',
      date: DateTime(year, 8, 31),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-malaysia-day-$year',
      name: 'Malaysia Day',
      date: DateTime(year, 9, 16),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-prophet-muhammad-birthday-$year',
      name: 'Prophet Muhammad\'s Birthday',
      date: DateTime(year, 9, 16),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-deepavali-$year',
      name: 'Deepavali',
      date: DateTime(year, 10, 31),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
    Holiday(
      id: 'my-christmas-$year',
      name: 'Christmas Day',
      date: DateTime(year, 12, 25),
      type: HolidayTypes.public,
      createdAt: DateTime.now(),
    ),
  ];
}
