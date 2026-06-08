// models/rutina_model.dart
class RutinaModel {
  final int? id;
  final String nombre;
  final String descripcion;
  final String nivel;
  final int duracion;
  final String assignedToUserId; // 'general' o ID específico
  final DateTime fechaAsignacion;

  RutinaModel({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.nivel,
    required this.duracion,
    required this.assignedToUserId,
    required this.fechaAsignacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'nivel': nivel,
      'duracion': duracion,
      'assignedToUserId': assignedToUserId,
      'fechaAsignacion': fechaAsignacion.toIso8601String(),
    };
  }

  factory RutinaModel.fromMap(Map<String, dynamic> map) {
    return RutinaModel(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      nivel: map['nivel'],
      duracion: map['duracion'],
      assignedToUserId: map['assignedToUserId'],
      fechaAsignacion: DateTime.parse(map['fechaAsignacion']),
    );
  }
}