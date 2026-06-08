// models/pago_model.dart
class PagoModel {
  final int? id;
  final int userId;
  final double monto;
  final String metodo;
  final DateTime fecha;
  final String estado;

  PagoModel({
    this.id,
    required this.userId,
    required this.monto,
    required this.metodo,
    required this.fecha,
    required this.estado,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'monto': monto,
      'metodo': metodo,
      'fecha': fecha.toIso8601String(),
      'estado': estado,
    };
  }

  factory PagoModel.fromMap(Map<String, dynamic> map) {
    return PagoModel(
      id: map['id'],
      userId: map['userId'],
      monto: map['monto']?.toDouble() ?? 0,
      metodo: map['metodo'],
      fecha: DateTime.parse(map['fecha']),
      estado: map['estado'],
    );
  }
}