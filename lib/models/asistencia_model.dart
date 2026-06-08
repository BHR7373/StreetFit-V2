// models/asistencia_model.dart
class AsistenciaModel {
  final int? id;
  final int userId;
  final DateTime fecha;
  final String tipo; // 'entrada' o 'salida'
  final bool verified;

  AsistenciaModel({
    this.id,
    required this.userId,
    required this.fecha,
    required this.tipo,
    required this.verified,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'fecha': fecha.toIso8601String(),
      'tipo': tipo,
      'verified': verified ? 1 : 0,
    };
  }

  factory AsistenciaModel.fromMap(Map<String, dynamic> map) {
    return AsistenciaModel(
      id: map['id'],
      userId: map['userId'],
      fecha: DateTime.parse(map['fecha']),
      tipo: map['tipo'],
      verified: map['verified'] == 1,
    );
  }
}