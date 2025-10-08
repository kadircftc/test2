class User {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final bool isStudent;
  final String role;
  final List<dynamic> checkIns;
  final List<dynamic> shifts;
  final List<dynamic> sessions;
  final List<dynamic> securityTasks;
  final List<dynamic> securityTaskControlPoints;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.isStudent,
    required this.role,
    this.checkIns = const [],
    this.shifts = const [],
    this.sessions = const [],
    this.securityTasks = const [],
    this.securityTaskControlPoints = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      username: json['username'] ?? '',
      isStudent: json['isStudent'] ?? false,
      role: json['role'] ?? 'User',
      checkIns: json['checkIns']?['\$values'] ?? [],
      shifts: json['shifts']?['\$values'] ?? [],
      sessions: json['sessions']?['\$values'] ?? [],
      securityTasks: json['securityTasks']?['\$values'] ?? [],
      securityTaskControlPoints: json['securityTaskControlPoints']?['\$values'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'isStudent': isStudent,
      'role': role,
    };
  }

  User copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? username,
    bool? isStudent,
    String? role,
    List<dynamic>? checkIns,
    List<dynamic>? shifts,
    List<dynamic>? sessions,
    List<dynamic>? securityTasks,
    List<dynamic>? securityTaskControlPoints,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      isStudent: isStudent ?? this.isStudent,
      role: role ?? this.role,
      checkIns: checkIns ?? this.checkIns,
      shifts: shifts ?? this.shifts,
      sessions: sessions ?? this.sessions,
      securityTasks: securityTasks ?? this.securityTasks,
      securityTaskControlPoints: securityTaskControlPoints ?? this.securityTaskControlPoints,
    );
  }
} 