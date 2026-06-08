import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  // Obtener la instancia de la base de datos
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  // Inicialización simplificada para Android (Emulador)
  Future<Database> initDb() async {
    // Obtenemos la ruta de bases de datos del sistema Android
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'streetfit_v_final.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Creamos la tabla de usuarios
        await db.execute(
          'CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, email TEXT, password TEXT)'
        );
      },
    );
  }

  // Método para registrar un nuevo usuario
  Future<int> register(String name, String email, String password) async {
    final dbClient = await db;
    return await dbClient.insert('users', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  // Método para validar el inicio de sesión
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final dbClient = await db;
    List<Map<String, dynamic>> res = await dbClient.query(
      "users",
      where: "email = ? AND password = ?",
      whereArgs: [email, password],
    );
    
    return res.isNotEmpty ? res.first : null;
  }
}