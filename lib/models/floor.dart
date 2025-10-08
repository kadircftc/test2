class Floor {
  final int id;
  final String name;
  final int level;
  final int buildingId;
  final Map<String, dynamic>? building;
  final List<dynamic>? controlPoints;
  final String buildingName;

  Floor({
    required this.id,
    required this.name,
    required this.level,
    required this.buildingId,
    this.building,
    this.controlPoints,
    this.buildingName = 'Bilinmeyen Bina',
  });

  factory Floor.fromJson(Map<String, dynamic> json) {
    try {
      print('Creating Floor from JSON: $json');
      
      // ID kontrolü
      final int floorId = json['id'] ?? 0;
      if (floorId == 0) {
        print('Warning: Floor ID is 0 or null');
      }

      // Level kontrolü
      final dynamic levelValue = json['level'];
      final int floorLevel = levelValue is int ? levelValue : 
                           levelValue is String ? int.tryParse(levelValue) ?? 0 : 0;
      
      // BuildingId kontrolü
      final dynamic buildingIdValue = json['buildingId'];
      final int floorBuildingId = buildingIdValue is int ? buildingIdValue :
                                 buildingIdValue is String ? int.tryParse(buildingIdValue) ?? 0 : 0;

      // Name oluşturma
      String floorName = '';
      if (floorLevel == 0) {
        floorName = 'Zemin Kat';
      } else if (floorLevel < 0) {
        floorName = '${floorLevel.abs()}. Bodrum Kat';
      } else {
        floorName = '$floorLevel. Kat';
      }

      // Building verisi işleme
      Map<String, dynamic>? buildingData;
      String buildingName = 'Bilinmeyen Bina';
      final dynamic buildingValue = json['building'];
      if (buildingValue != null) {
        if (buildingValue is Map<String, dynamic>) {
          buildingData = buildingValue;
          // Referans kontrolü
          if (buildingData['\$ref'] != null) {
            final String ref = buildingData['\$ref'].toString();
            buildingData = _findReference(json, ref);
          }
          // Bina adını al
          if (buildingData != null && buildingData['name'] != null) {
            buildingName = buildingData['name'].toString();
          }
        } else {
          print('Warning: Building data is not a Map: $buildingValue');
        }
      }

      // ControlPoints verisi işleme
      List<dynamic>? controlPointsList;
      final dynamic controlPointsValue = json['controlPoints'];
      if (controlPointsValue != null) {
        if (controlPointsValue is Map<String, dynamic> && 
            controlPointsValue['\$values'] != null) {
          controlPointsList = controlPointsValue['\$values'] as List<dynamic>;
        } else if (controlPointsValue is List) {
          controlPointsList = controlPointsValue;
        } else {
          print('Warning: ControlPoints data is in unexpected format: $controlPointsValue');
        }
      }

      final floor = Floor(
        id: floorId,
        name: floorName,
        level: floorLevel,
        buildingId: floorBuildingId,
        building: buildingData,
        controlPoints: controlPointsList,
        buildingName: buildingName,
      );

      print('Successfully created Floor object: $floor');
      return floor;
    } catch (e, stackTrace) {
      print('Error creating Floor from JSON: $e');
      print('Stack trace: $stackTrace');
      print('Problematic JSON: $json');
      rethrow;
    }
  }

  static Map<String, dynamic>? _findReference(Map<String, dynamic> root, String ref) {
    try {
      print('Finding reference: $ref in root: $root');
      
      if (root['\$id']?.toString() == ref) return root;
      
      for (var value in root.values) {
        if (value is Map<String, dynamic>) {
          final result = _findReference(value, ref);
          if (result != null) return result;
        } else if (value is List) {
          for (var item in value) {
            if (item is Map<String, dynamic>) {
              final result = _findReference(item, ref);
              if (result != null) return result;
            }
          }
        }
      }
      return null;
    } catch (e, stackTrace) {
      print('Error finding reference: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  @override
  String toString() {
    return 'Floor(id: $id, name: $name, level: $level, buildingId: $buildingId, buildingName: $buildingName)';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'level': level,
    'buildingId': buildingId,
  };
} 