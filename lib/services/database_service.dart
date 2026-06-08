import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/rutina_model.dart';
import '../models/ejercicio_model.dart';
import '../models/pago_model.dart';
import '../models/asistencia_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'street_fit.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE usuarios ADD COLUMN fechaRegistro TEXT DEFAULT CURRENT_TIMESTAMP');
      } catch (e) {
        print('Error en upgrade a version 2: $e');
      }
    }
    if (oldVersion < 3) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS ejercicios(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            rutinaId INTEGER NOT NULL,
            nombre TEXT NOT NULL,
            series INTEGER NOT NULL,
            repeticiones INTEGER NOT NULL,
            descanso TEXT,
            FOREIGN KEY (rutinaId) REFERENCES rutinas(id) ON DELETE CASCADE
          )
        ''');
      } catch (e) {
        print('Error en upgrade a version 3: $e');
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        rol TEXT NOT NULL CHECK(rol IN ('admin', 'user')),
        telefono TEXT,
        membershipExpiry TEXT,
        montoMensual REAL DEFAULT 1500,
        activo INTEGER DEFAULT 1,
        qrCode TEXT UNIQUE,
        fechaRegistro TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE productos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        precio REAL NOT NULL,
        stock INTEGER NOT NULL,
        categoria TEXT NOT NULL,
        imagenUrl TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE rutinas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        nivel TEXT NOT NULL,
        duracion INTEGER NOT NULL,
        assignedToUserId TEXT NOT NULL,
        fechaAsignacion TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ejercicios(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        rutinaId INTEGER NOT NULL,
        nombre TEXT NOT NULL,
        series INTEGER NOT NULL,
        repeticiones INTEGER NOT NULL,
        descanso TEXT,
        FOREIGN KEY (rutinaId) REFERENCES rutinas(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE pagos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        monto REAL NOT NULL,
        metodo TEXT NOT NULL,
        fecha TEXT NOT NULL,
        estado TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES usuarios(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE asistencias(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        fecha TEXT NOT NULL,
        tipo TEXT NOT NULL CHECK(tipo IN ('entrada', 'salida')),
        verified INTEGER DEFAULT 1,
        FOREIGN KEY (userId) REFERENCES usuarios(id) ON DELETE CASCADE
      )
    ''');

    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    await db.insert('usuarios', {
      'nombre': 'Admin Street Fit',
      'email': 'admin@streetfit.com',
      'password': 'admin123',
      'rol': 'admin',
      'telefono': '5551234567',
      'activo': 1,
    });

    await db.insert('usuarios', {
      'nombre': 'Carlos López',
      'email': 'carlos@email.com',
      'password': 'user123',
      'rol': 'user',
      'telefono': '5559876543',
      'membershipExpiry': DateTime.now().add(const Duration(days: 25)).toIso8601String(),
      'montoMensual': 1500,
      'activo': 1,
    });

    await db.insert('productos', {
      'nombre': 'Proteína Whey Gold Standard',
      'precio': 899.99,
      'stock': 50,
      'categoria': 'Suplementos',
      'imagenUrl': 'https://via.placeholder.com/150',
    });

    await db.insert('productos', {
      'nombre': 'Shaker Street Fit',
      'precio': 149.99,
      'stock': 100,
      'categoria': 'Accesorios',
      'imagenUrl': 'https://via.placeholder.com/150',
    });

    await db.insert('productos', {
      'nombre': 'Playera Deportiva',
      'precio': 349.99,
      'stock': 30,
      'categoria': 'Ropa',
      'imagenUrl': 'https://via.placeholder.com/150',
    });
    
    await db.insert('productos', {
      'nombre': 'Creatina Monohidratada',
      'precio': 549.99,
      'stock': 25,
      'categoria': 'Suplementos',
      'imagenUrl': 'https://via.placeholder.com/150',
    });
    
    await db.insert('productos', {
      'nombre': 'Guantes Entrenamiento',
      'precio': 399.99,
      'stock': 40,
      'categoria': 'Accesorios',
      'imagenUrl': 'https://via.placeholder.com/150',
    });
  }

  // ============ MÉTODOS DE USUARIOS CORREGIDOS ============
  
  Future<UserModel?> login(String email, String password) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> results = await db.query(
        'usuarios',
        where: 'email = ? AND password = ? AND activo = 1',
        whereArgs: [email, password],
      );
      
      if (results.isNotEmpty) {
        // ✅ Usar el método fromMap que vamos a crear
        return UserModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      print('Error en login: $e');
      return null;
    }
  }

  // ✅ NUEVO: Obtener usuario por ID con manejo de NULL
  Future<UserModel?> getUserById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> results = await db.query(
        'usuarios',
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (results.isNotEmpty) {
        return UserModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      print('Error obteniendo usuario por ID: $e');
      return null;
    }
  }

  Future<bool> registrarUsuario(UserModel user) async {
    final db = await database;
    try {
      await db.insert('usuarios', user.toMap());
      return true;
    } catch (e) {
      print('Error registrando usuario: $e');
      return false;
    }
  }

  Future<bool> actualizarUsuario(UserModel user) async {
    final db = await database;
    try {
      await db.update(
        'usuarios',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return true;
    } catch (e) {
      print('Error actualizando usuario: $e');
      return false;
    }
  }

  Future<bool> eliminarUsuario(int userId) async {
    final db = await database;
    try {
      await db.update(
        'usuarios',
        {'activo': 0},
        where: 'id = ?',
        whereArgs: [userId],
      );
      return true;
    } catch (e) {
      print('Error eliminando usuario: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getSocios() async {
    final db = await database;
    return await db.query(
      'usuarios',
      where: 'rol = ?',
      whereArgs: ['user'],
      orderBy: 'fechaRegistro DESC',
    );
  }

  Future<int> getTotalSocios() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM usuarios WHERE rol = "user" AND activo = 1'
    );
    return result.first['total'] as int;
  }

  Future<Map<String, dynamic>> getEstadisticasSocios() async {
    final db = await database;
    
    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as total FROM usuarios WHERE rol = "user" AND activo = 1'
    );
    final totalActivos = totalResult.first['total'] as int;
    
    final inactivosResult = await db.rawQuery(
      'SELECT COUNT(*) as total FROM usuarios WHERE rol = "user" AND activo = 0'
    );
    final totalInactivos = inactivosResult.first['total'] as int;
    
    final inicioMes = DateTime(DateTime.now().year, DateTime.now().month, 1);
    final nuevosResult = await db.rawQuery(
      'SELECT COUNT(*) as total FROM usuarios WHERE rol = "user" AND fechaRegistro >= ?',
      [inicioMes.toIso8601String()]
    );
    final nuevosMes = nuevosResult.first['total'] as int;
    
    final pagosResult = await db.rawQuery(
      'SELECT AVG(monto) as promedio FROM pagos WHERE estado = "completado"'
    );
    final promedioPago = pagosResult.first['promedio'] as double? ?? 0.0;
    
    return {
      'totalActivos': totalActivos,
      'totalInactivos': totalInactivos,
      'nuevosMes': nuevosMes,
      'promedioPago': promedioPago,
    };
  }

  Future<List<Map<String, dynamic>>> buscarSocios(String termino) async {
    final db = await database;
    return await db.query(
      'usuarios',
      where: 'rol = "user" AND (nombre LIKE ? OR email LIKE ?) AND activo = 1',
      whereArgs: ['%$termino%', '%$termino%'],
    );
  }

  Future<Map<String, dynamic>> getDetalleSocio(int userId) async {
    final db = await database;
    
    final socioResult = await db.query(
      'usuarios',
      where: 'id = ?',
      whereArgs: [userId],
    );
    
    if (socioResult.isEmpty) return {};
    
    final socio = socioResult.first;
    
    final pagos = await db.query(
      'pagos',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'fecha DESC',
      limit: 5,
    );
    
    final inicioMes = DateTime(DateTime.now().year, DateTime.now().month, 1);
    final asistencias = await db.query(
      'asistencias',
      where: 'userId = ? AND fecha >= ?',
      whereArgs: [userId, inicioMes.toIso8601String()],
    );
    
    return {
      'socio': socio,
      'ultimosPagos': pagos,
      'asistenciasMes': asistencias.length,
    };
  }

  Future<String?> generarQRUsuario(int userId) async {
    final db = await database;
    final qrCode = 'user_${userId}_${DateTime.now().millisecondsSinceEpoch}';
    
    await db.update(
      'usuarios',
      {'qrCode': qrCode},
      where: 'id = ?',
      whereArgs: [userId],
    );
    
    return qrCode;
  }

  Future<UserModel?> getUsuarioByQR(String qrCode) async {
    final db = await database;
    final results = await db.query(
      'usuarios',
      where: 'qrCode = ? AND activo = 1',
      whereArgs: [qrCode],
    );
    
    if (results.isNotEmpty) {
      return UserModel.fromMap(results.first);
    }
    return null;
  }

  // ============ MÉTODOS DE PRODUCTOS ============
  
  Future<List<ProductModel>> getProductos() async {
    final db = await database;
    final results = await db.query('productos');
    return results.map((map) => ProductModel.fromMap(map)).toList();
  }

  Future<int> getProductosBajoStock() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM productos WHERE stock < 10'
    );
    return result.first['total'] as int;
  }

  Future<bool> agregarProducto(Map<String, dynamic> productoData) async {
    final db = await database;
    try {
      await db.insert('productos', {
        'nombre': productoData['nombre'],
        'precio': productoData['precio'],
        'stock': productoData['stock'],
        'categoria': productoData['categoria'],
        'imagenUrl': productoData['imagenUrl'],
      });
      return true;
    } catch (e) {
      print('Error agregando producto: $e');
      return false;
    }
  }

  Future<bool> actualizarProducto(Map<String, dynamic> productoData) async {
    final db = await database;
    try {
      await db.update(
        'productos',
        {
          'nombre': productoData['nombre'],
          'precio': productoData['precio'],
          'stock': productoData['stock'],
          'categoria': productoData['categoria'],
          'imagenUrl': productoData['imagenUrl'],
        },
        where: 'id = ?',
        whereArgs: [productoData['id']],
      );
      return true;
    } catch (e) {
      print('Error actualizando producto: $e');
      return false;
    }
  }

  Future<bool> eliminarProducto(int productId) async {
    final db = await database;
    try {
      await db.delete(
        'productos',
        where: 'id = ?',
        whereArgs: [productId],
      );
      return true;
    } catch (e) {
      print('Error eliminando producto: $e');
      return false;
    }
  }

  Future<bool> comprarProducto(int productId, int cantidad, int userId) async {
    final db = await database;
    
    try {
      await db.transaction((txn) async {
        final product = await txn.query(
          'productos',
          where: 'id = ?',
          whereArgs: [productId],
        );
        
        if (product.isEmpty) throw Exception('Producto no encontrado');
        
        final stockActual = product.first['stock'] as int;
        if (stockActual < cantidad) throw Exception('Stock insuficiente');
        
        await txn.update(
          'productos',
          {'stock': stockActual - cantidad},
          where: 'id = ?',
          whereArgs: [productId],
        );
        
        final precio = product.first['precio'] as double;
        await txn.insert('pagos', {
          'userId': userId,
          'monto': precio * cantidad,
          'metodo': 'Producto',
          'fecha': DateTime.now().toIso8601String(),
          'estado': 'completado',
        });
      });
      return true;
    } catch (e) {
      print('Error comprando producto: $e');
      return false;
    }
  }

  // ============ MÉTODOS DE PAGOS ============
  
  Future<double> getIngresosMes() async {
    final db = await database;
    final inicioMes = DateTime(DateTime.now().year, DateTime.now().month, 1);
    
    final result = await db.rawQuery('''
      SELECT SUM(monto) as total 
      FROM pagos 
      WHERE fecha >= ? AND estado = 'completado'
    ''', [inicioMes.toIso8601String()]);
    
    return result.first['total'] as double? ?? 0.0;
  }

  Future<List<Map<String, dynamic>>> getPagosUsuario(int userId) async {
    final db = await database;
    return await db.query(
      'pagos',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'fecha DESC',
    );
  }

  Future<bool> realizarPago(int userId, double monto, String metodo) async {
    final db = await database;
    
    try {
      await db.insert('pagos', {
        'userId': userId,
        'monto': monto,
        'metodo': metodo,
        'fecha': DateTime.now().toIso8601String(),
        'estado': 'completado',
      });
      return true;
    } catch (e) {
      print('Error realizando pago: $e');
      return false;
    }
  }

  // ============ MÉTODOS DE ASISTENCIAS ============
  
  Future<bool> registrarAsistencia(int userId, String tipo) async {
    final db = await database;
    
    try {
      await db.insert('asistencias', {
        'userId': userId,
        'fecha': DateTime.now().toIso8601String(),
        'tipo': tipo,
        'verified': 1,
      });
      return true;
    } catch (e) {
      print('Error registrando asistencia: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAsistenciasHoy() async {
    final db = await database;
    final hoy = DateTime.now();
    final inicioDia = DateTime(hoy.year, hoy.month, hoy.day);
    final finDia = inicioDia.add(const Duration(days: 1));
    
    return await db.rawQuery('''
      SELECT a.*, u.nombre 
      FROM asistencias a
      JOIN usuarios u ON a.userId = u.id
      WHERE a.fecha BETWEEN ? AND ?
      ORDER BY a.fecha DESC
    ''', [inicioDia.toIso8601String(), finDia.toIso8601String()]);
  }

  Future<List<Map<String, dynamic>>> getMembresiasPorVencer() async {
    final db = await database;
    final hoy = DateTime.now();
    final proximos7Dias = hoy.add(const Duration(days: 7));
    
    return await db.query(
      'usuarios',
      where: 'rol = "user" AND membershipExpiry BETWEEN ? AND ? AND activo = 1',
      whereArgs: [hoy.toIso8601String(), proximos7Dias.toIso8601String()],
    );
  }

  // ============ MÉTODOS DE RUTINAS ============
  
  Future<void> agregarRutina(RutinaModel rutina, List<Map<String, dynamic>> ejercicios) async {
    final db = await database;
    
    await db.transaction((txn) async {
      final rutinaId = await txn.insert('rutinas', rutina.toMap());
      
      for (var ejercicio in ejercicios) {
        await txn.insert('ejercicios', {
          'rutinaId': rutinaId,
          'nombre': ejercicio['nombre'],
          'series': ejercicio['series'],
          'repeticiones': ejercicio['repeticiones'],
          'descanso': ejercicio['descanso'],
        });
      }
    });
  }

  Future<List<Map<String, dynamic>>> getRutinasCompletas(int userId) async {
    final db = await database;
    
    final results = await db.rawQuery('''
      SELECT r.*, 
             GROUP_CONCAT(e.id || '|' || e.nombre || '|' || e.series || '|' || e.repeticiones || '|' || COALESCE(e.descanso, ''), ';;') as ejercicios_raw
      FROM rutinas r
      LEFT JOIN ejercicios e ON r.id = e.rutinaId
      WHERE r.assignedToUserId = ? OR r.assignedToUserId = 'general'
      GROUP BY r.id
      ORDER BY r.fechaAsignacion DESC
    ''', [userId.toString()]);
    
    final List<Map<String, dynamic>> rutinasProcesadas = [];
    for (var row in results) {
      final ejerciciosRaw = row['ejercicios_raw'] as String?;
      List<Map<String, dynamic>> ejercicios = [];
      
      if (ejerciciosRaw != null && ejerciciosRaw.isNotEmpty && ejerciciosRaw != 'null') {
        final ejerciciosList = ejerciciosRaw.split(';;');
        for (var ej in ejerciciosList) {
          if (ej.isNotEmpty && ej != 'null') {
            final partes = ej.split('|');
            if (partes.length >= 5 && partes[0] != 'null') {
              ejercicios.add({
                'id': int.tryParse(partes[0]) ?? 0,
                'nombre': partes[1],
                'series': int.tryParse(partes[2]) ?? 0,
                'repeticiones': int.tryParse(partes[3]) ?? 0,
                'descanso': partes[4].isEmpty ? null : partes[4],
              });
            }
          }
        }
      }
      
      rutinasProcesadas.add({
        'id': row['id'],
        'nombre': row['nombre'],
        'descripcion': row['descripcion'],
        'nivel': row['nivel'],
        'duracion': row['duracion'],
        'assignedToUserId': row['assignedToUserId'],
        'fechaAsignacion': row['fechaAsignacion'],
        'ejercicios': ejercicios,
      });
    }
    
    return rutinasProcesadas;
  }
  
  // ✅ MÉTODO PARA BORRAR Y RECREAR LA BASE DE DATOS (SOLO PARA PRUEBAS)
  Future<void> resetDatabase() async {
    final dbPath = join(await getDatabasesPath(), 'street_fit.db');
    await deleteDatabase(dbPath);
    _database = null;
    print('✅ Base de datos reiniciada correctamente');
  }
}