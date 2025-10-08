class ControlPoint {
  final int id;
  final String name;

  ControlPoint({required this.id, required this.name});

  factory ControlPoint.fromJson(Map<String, dynamic> json) => ControlPoint(
    id: json['id'],
    name: json['name'],
  );
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
} 