class Campus {
  final int id;
  final String name;
  final String? address;
  final List<dynamic>? faculties;

  Campus({
    required this.id,
    required this.name,
    this.address,
    this.faculties,
  });

  factory Campus.fromJson(Map<String, dynamic> json) {
    List<dynamic>? facultiesData;
    if (json['faculties'] != null && json['faculties'] is Map<String, dynamic>) {
      final facultiesMap = json['faculties'] as Map<String, dynamic>;
      facultiesData = facultiesMap['\$values'] as List<dynamic>?;
    }

    return Campus(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'],
      faculties: facultiesData,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (address != null) 'address': address,
    if (faculties != null) 'faculties': {'\$values': faculties},
  };

  @override
  String toString() => 'Campus(id: $id, name: $name)';
} 