import '../models/floor.dart';

class ControlPoint {
  final int id;
  final String label;
  final String qrUid;
  final String nfcUid;
  final double latitude;
  final double longitude;
  final int floorId;
  final Floor? floor;
  final List<dynamic> checkIns;

  ControlPoint({
    required this.id,
    required this.label,
    required this.qrUid,
    required this.nfcUid,
    required this.latitude,
    required this.longitude,
    required this.floorId,
    this.floor,
    required this.checkIns,
  });

  factory ControlPoint.fromJson(Map<String, dynamic> json) {
    try {
      print('Creating ControlPoint from JSON: $json');

      final checkInsData = json['checkIns'] as Map<String, dynamic>?;
      final List<dynamic> checkInsList = checkInsData?['\$values'] ?? [];

      final controlPoint = ControlPoint(
        id: json['id'] ?? 0,
        label: json['label'] ?? '',
        qrUid: json['qrUid'] ?? '',
        nfcUid: json['nfcUid'] ?? '',
        latitude: (json['latitude'] ?? 0.0).toDouble(),
        longitude: (json['longitude'] ?? 0.0).toDouble(),
        floorId: json['floorId'] ?? 0,
        floor: json['floor'] != null ? Floor.fromJson(json['floor']) : null,
        checkIns: checkInsList,
      );

      print('Successfully created ControlPoint object: $controlPoint');
      return controlPoint;
    } catch (e, stackTrace) {
      print('Error creating ControlPoint from JSON: $e');
      print('Stack trace: $stackTrace');
      print('Problematic JSON: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'qrUid': qrUid,
    'nfcUid': nfcUid,
    'latitude': latitude,
    'longitude': longitude,
    'floorId': floorId,
    'floor': floor?.toJson(),
  };

  @override
  String toString() {
    return 'ControlPoint(id: $id, label: $label, qrUid: $qrUid, nfcUid: $nfcUid, latitude: $latitude, longitude: $longitude, floorId: $floorId)';
  }
}

class ControlPointCampus {
  final int id;
  final String name;

  ControlPointCampus({
    required this.id,
    required this.name,
  });

  factory ControlPointCampus.fromJson(Map<String, dynamic> json) {
    return ControlPointCampus(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };
}

class ControlPointFaculty {
  final int id;
  final String name;
  final int campusId;

  ControlPointFaculty({
    required this.id,
    required this.name,
    required this.campusId,
  });

  factory ControlPointFaculty.fromJson(Map<String, dynamic> json) {
    return ControlPointFaculty(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      campusId: json['campusId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'campusId': campusId,
  };
}

class ControlPointBuilding {
  final int id;
  final String name;
  final int facultyId;

  ControlPointBuilding({
    required this.id,
    required this.name,
    required this.facultyId,
  });

  factory ControlPointBuilding.fromJson(Map<String, dynamic> json) {
    return ControlPointBuilding(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      facultyId: json['facultyId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'facultyId': facultyId,
  };
}

class ControlPointFloor {
  final int id;
  final String name;
  final int level;
  final int buildingId;

  ControlPointFloor({
    required this.id,
    required this.name,
    required this.level,
    required this.buildingId,
  });

  factory ControlPointFloor.fromJson(Map<String, dynamic> json) {
    final int level = json['level'] ?? 0;
    String floorName = '';
    
    if (level == 0) {
      floorName = 'Zemin Kat';
    } else if (level < 0) {
      floorName = '${level.abs()}. Bodrum Kat';
    } else {
      floorName = '$level. Kat';
    }

    return ControlPointFloor(
      id: json['id'] ?? 0,
      name: floorName,
      level: level,
      buildingId: json['buildingId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'level': level,
    'buildingId': buildingId,
  };
} 