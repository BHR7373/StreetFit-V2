// models/ejercicio_model.dart
class EjercicioModel {
  final int? id;
  final int rutinaId;
  final String nombre;
  final int series;
  final int repeticiones;
  final String? descanso;

  EjercicioModel({
    this.id,
    required this.rutinaId,
    required this.nombre,
    required this.series,
    required this.repeticiones,
    this.descanso,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rutinaId': rutinaId,
      'nombre': nombre,
      'series': series,
      'repeticiones': repeticiones,
      'descanso': descanso,
    };
  }

  factory EjercicioModel.fromMap(Map<String, dynamic> map) {
    return EjercicioModel(
      id: map['id'],
      rutinaId: map['rutinaId'],
      nombre: map['nombre'],
      series: map['series'],
      repeticiones: map['repeticiones'],
      descanso: map['descanso'],
    );
  }
}