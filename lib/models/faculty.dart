class Faculty {
  final int id;
  final String name;
  final int campusId;
  final Map<String, dynamic>? campus;

  Faculty({
    required this.id,
    required this.name,
    required this.campusId,
    this.campus,
  });

  factory Faculty.fromJson(Map<String, dynamic> json) {
    // Campus verisini işleme
    Map<String, dynamic>? campusData;
    if (json['campus'] != null) {
      if (json['campus'] is Map<String, dynamic>) {
        final campusMap = json['campus'] as Map<String, dynamic>;
        // Eğer campus bir referans ise ($ref varsa), referans edilen veriyi bul
        if (campusMap.containsKey('\$ref')) {
          // Referans işleme mantığı burada eklenmeli
          // Şimdilik null bırakıyoruz
          campusData = null;
        } else {
          campusData = campusMap;
        }
      }
    }

    return Faculty(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      campusId: json['campusId'] ?? 0,
      campus: campusData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'campusId': campusId,
      'campus': campus,
    };
  }

  String get campusName {
    if (campus != null && campus!['name'] != null) {
      return campus!['name'] as String;
    }
    return 'Yerleşke Bilgisi Bulunamadı'; // Varsayılan değeri değiştirdik
  }

  @override
  String toString() => 'Faculty(id: $id, name: $name, campusId: $campusId, campusName: $campusName)';
} 