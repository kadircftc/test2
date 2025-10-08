class Building {
  final int id;
  final String name;
  final String createdAt;
  final int facultyId;
  final Map<String, dynamic>? faculty;
  final List<dynamic>? floors;
  final List<dynamic>? buildings;

  Building({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.facultyId,
    this.faculty,
    this.floors,
    this.buildings,
  });

  factory Building.fromJson(Map<String, dynamic> json) {
    // Handle potential $ref case for faculty
    Map<String, dynamic>? facultyData;
    if (json['faculty'] != null) {
      if (json['faculty'] is Map<String, dynamic>) {
        final facultyMap = json['faculty'] as Map<String, dynamic>;
        if (facultyMap.containsKey('\$ref')) {
          // If it's a $ref, we'll leave faculty as null and rely on facultyId
          facultyData = null;
        } else {
          facultyData = facultyMap;
        }
      }
    }

    // Handle floors array
    List<dynamic>? floorsData;
    if (json['floors'] != null && json['floors'] is Map<String, dynamic>) {
      final floorsMap = json['floors'] as Map<String, dynamic>;
      floorsData = floorsMap['\$values'] as List<dynamic>?;
    }

    // Handle buildings array
    List<dynamic>? buildingsData;
    if (json['buildings'] != null && json['buildings'] is Map<String, dynamic>) {
      final buildingsMap = json['buildings'] as Map<String, dynamic>;
      buildingsData = buildingsMap['\$values'] as List<dynamic>?;
    }

    return Building(
      id: json['id'] is int ? json['id'] : 0,
      name: json['name'] is String ? json['name'] : '',
      createdAt: json['createdAt'] is String ? json['createdAt'] : DateTime.now().toIso8601String(),
      facultyId: json['facultyId'] is int ? json['facultyId'] : 
                (facultyData?['id'] is int ? facultyData!['id'] : 0),
      faculty: facultyData,
      floors: floorsData,
      buildings: buildingsData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt,
      'facultyId': facultyId,
      if (faculty != null) 'faculty': faculty,
      if (floors != null) 'floors': {'\$values': floors},
      if (buildings != null) 'buildings': {'\$values': buildings},
    };
  }

  Building copyWith({
    int? id,
    String? name,
    String? createdAt,
    int? facultyId,
    Map<String, dynamic>? faculty,
    List<dynamic>? floors,
    List<dynamic>? buildings,
  }) {
    return Building(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      facultyId: facultyId ?? this.facultyId,
      faculty: faculty ?? this.faculty,
      floors: floors ?? this.floors,
      buildings: buildings ?? this.buildings,
    );
  }

  @override
  String toString() {
    return 'Building(id: $id, name: $name, facultyId: $facultyId${faculty != null ? ", faculty: $faculty" : ""}${floors != null ? ", floors: $floors" : ""}${buildings != null ? ", buildings: $buildings" : ""})';
  }
} 