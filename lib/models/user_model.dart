class UserModel {
  final int? id;
  final String nombre;
  final String email;
  final String password;
  final String rol;
  final String? telefono;
  final DateTime? membershipExpiry;
  final double montoMensual;
  final bool activo;
  final String? qrCode;
  final DateTime? fechaRegistro;

  UserModel({
    this.id,
    required this.nombre,
    required this.email,
    required this.password,
    required this.rol,
    this.telefono,
    this.membershipExpiry,
    this.montoMensual = 1500,
    this.activo = true,
    this.qrCode,
    this.fechaRegistro,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'password': password,
      'rol': rol,
      'telefono': telefono,
      'membershipExpiry': membershipExpiry?.toIso8601String(),
      'montoMensual': montoMensual,
      'activo': activo ? 1 : 0,
      'qrCode': qrCode,
      'fechaRegistro': fechaRegistro?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nombre: map['nombre'],
      email: map['email'],
      password: map['password'],
      rol: map['rol'],
      telefono: map['telefono'],
      membershipExpiry: map['membershipExpiry'] != null 
          ? DateTime.parse(map['membershipExpiry']) 
          : null,
      montoMensual: map['montoMensual']?.toDouble() ?? 1500,
      activo: map['activo'] == 1,
      qrCode: map['qrCode'],
      fechaRegistro: map['fechaRegistro'] != null 
          ? DateTime.parse(map['fechaRegistro']) 
          : null,
    );
  }

  bool get isAdmin => rol == 'admin';
  bool get isUser => rol == 'user';
}