import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/rutina_model.dart';

class GymViewModel extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  List<ProductModel> _productos = [];
  List<Map<String, dynamic>> _socios = [];
  List<Map<String, dynamic>> _membresiasPorVencer = [];
  List<Map<String, dynamic>> _asistenciasHoy = [];
  List<Map<String, dynamic>> _rutinas = [];
  int _totalSocios = 0;
  double _ingresosMes = 0;
  int _productosBajoStock = 0;
  bool _isLoading = false;

  List<ProductModel> get productos => _productos;
  List<Map<String, dynamic>> get socios => _socios;
  List<Map<String, dynamic>> get membresiasPorVencer => _membresiasPorVencer;
  List<Map<String, dynamic>> get asistenciasHoy => _asistenciasHoy;
  List<Map<String, dynamic>> get rutinas => _rutinas;
  int get totalSocios => _totalSocios;
  double get ingresosMes => _ingresosMes;
  int get productosBajoStock => _productosBajoStock;
  bool get isLoading => _isLoading;

  GymViewModel() {
    cargarDatosIniciales();
  }

  Future<void> cargarDatosIniciales() async {
    await Future.wait([
      cargarSocios(),
      cargarEstadisticas(),
      cargarProductos(),
      cargarAsistenciasHoy(),
    ]);
  }

  Future<void> cargarSocios() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      _socios = await _db.getSocios();
      _totalSocios = await _db.getTotalSocios();
      _membresiasPorVencer = await _db.getMembresiasPorVencer();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando socios: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cargarEstadisticas() async {
    try {
      _ingresosMes = await _db.getIngresosMes();
      _productosBajoStock = await _db.getProductosBajoStock();
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando estadísticas: $e');
    }
  }

  Future<void> cargarProductos() async {
    try {
      _productos = await _db.getProductos();
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando productos: $e');
    }
  }

  Future<void> cargarAsistenciasHoy() async {
    try {
      _asistenciasHoy = await _db.getAsistenciasHoy();
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando asistencias: $e');
    }
  }

  // ============ REGISTRO DE SOCIOS ============
  
  Future<bool> registrarSocio(Map<String, dynamic> socioData) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final sociosExistentes = await _db.buscarSocios(socioData['email']);
      if (sociosExistentes.isNotEmpty) {
        return false;
      }
      
      final user = UserModel(
        nombre: socioData['nombre'],
        email: socioData['email'],
        password: socioData['password'] ?? 'user123',
        rol: 'user',
        telefono: socioData['telefono'],
        membershipExpiry: socioData['membershipExpiry'] != null 
            ? DateTime.parse(socioData['membershipExpiry']) 
            : DateTime.now().add(const Duration(days: 30)),
        montoMensual: socioData['montoMensual']?.toDouble() ?? 1500,
        activo: true,
      );
      
      final success = await _db.registrarUsuario(user);
      if (success) {
        await cargarSocios();
        await cargarEstadisticas();
      }
      return success;
    } catch (e) {
      debugPrint('Error registrando socio: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarSocio(Map<String, dynamic> socioData) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final user = UserModel(
        id: socioData['id'],
        nombre: socioData['nombre'],
        email: socioData['email'],
        password: socioData['password'],
        rol: 'user',
        telefono: socioData['telefono'],
        membershipExpiry: socioData['membershipExpiry'] != null 
            ? DateTime.parse(socioData['membershipExpiry']) 
            : null,
        montoMensual: socioData['montoMensual']?.toDouble() ?? 1500,
        activo: socioData['activo'] == true,
      );
      
      final success = await _db.actualizarUsuario(user);
      if (success) {
        await cargarSocios();
      }
      return success;
    } catch (e) {
      debugPrint('Error actualizando socio: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> eliminarSocio(int userId) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final success = await _db.eliminarUsuario(userId);
      if (success) {
        await cargarSocios();
        await cargarEstadisticas();
      }
      return success;
    } catch (e) {
      debugPrint('Error eliminando socio: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> buscarSocios(String termino) async {
    try {
      return await _db.buscarSocios(termino);
    } catch (e) {
      debugPrint('Error buscando socios: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getEstadisticasSocios() async {
    try {
      return await _db.getEstadisticasSocios();
    } catch (e) {
      debugPrint('Error obteniendo estadísticas: $e');
      return {
        'totalActivos': 0,
        'totalInactivos': 0,
        'nuevosMes': 0,
        'promedioPago': 0,
      };
    }
  }

  Future<Map<String, dynamic>> getDetalleSocio(int userId) async {
    try {
      return await _db.getDetalleSocio(userId);
    } catch (e) {
      debugPrint('Error obteniendo detalle: $e');
      return {};
    }
  }

  // ============ QR Y ASISTENCIAS ============
  
  Future<bool> escanearQR(String qrData, int adminId) async {
    try {
      final usuario = await _db.getUsuarioByQR(qrData);
      if (usuario != null) {
        final success = await _db.registrarAsistencia(usuario.id!, 'entrada');
        if (success) {
          await cargarAsistenciasHoy();
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('Error escaneando QR: $e');
      return false;
    }
  }

  // 🔧 NUEVO: Obtener usuario por ID (para el escáner)
  Future<UserModel?> obtenerUsuarioPorId(int id) async {
    try {
      final usuarioData = await _db.getDetalleSocio(id);
      if (usuarioData.isNotEmpty) {
        return UserModel(
          id: usuarioData['id'],
          nombre: usuarioData['nombre'],
          email: usuarioData['email'],
          password: '',
          rol: 'user',
          telefono: usuarioData['telefono'],
          membershipExpiry: usuarioData['membershipExpiry'] != null 
              ? DateTime.parse(usuarioData['membershipExpiry']) 
              : null,
          montoMensual: (usuarioData['montoMensual'] ?? 1500).toDouble(),
          activo: usuarioData['activo'] == 1,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Error obteniendo usuario por ID: $e');
      return null;
    }
  }

  // 🔧 NUEVO: Registrar ingreso (asistencia)
  Future<bool> registrarIngreso(int userId) async {
    try {
      final success = await _db.registrarAsistencia(userId, 'entrada');
      if (success) {
        await cargarAsistenciasHoy();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error registrando ingreso: $e');
      return false;
    }
  }

  Future<String?> generarQRUsuario(int userId) async {
    return await _db.generarQRUsuario(userId);
  }

  // ============ PAGOS ============
  
  Future<List<Map<String, dynamic>>> getPagosUsuario(int userId) async {
    return await _db.getPagosUsuario(userId);
  }

  Future<bool> realizarPago(int userId, double monto, String metodo) async {
    try {
      final success = await _db.realizarPago(userId, monto, metodo);
      if (success) {
        await cargarEstadisticas();
      }
      return success;
    } catch (e) {
      debugPrint('Error realizando pago: $e');
      return false;
    }
  }

  Future<bool> comprarProducto(int productId, int cantidad, int userId) async {
    try {
      final success = await _db.comprarProducto(productId, cantidad, userId);
      if (success) {
        await cargarProductos();
        await cargarEstadisticas();
      }
      return success;
    } catch (e) {
      debugPrint('Error comprando producto: $e');
      return false;
    }
  }

  // ============ PRODUCTOS CRUD ============
  
  Future<bool> agregarProducto(Map<String, dynamic> productoData) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final success = await _db.agregarProducto(productoData);
      if (success) {
        await cargarProductos();
      }
      return success;
    } catch (e) {
      debugPrint('Error agregando producto: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarProducto(Map<String, dynamic> productoData) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final success = await _db.actualizarProducto(productoData);
      if (success) {
        await cargarProductos();
      }
      return success;
    } catch (e) {
      debugPrint('Error actualizando producto: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> eliminarProducto(int productId) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final success = await _db.eliminarProducto(productId);
      if (success) {
        await cargarProductos();
        await cargarEstadisticas();
      }
      return success;
    } catch (e) {
      debugPrint('Error eliminando producto: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ RUTINAS ============
  
  Future<void> agregarRutina(RutinaModel rutina, List<Map<String, dynamic>> ejercicios) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _db.agregarRutina(rutina, ejercicios);
    } catch (e) {
      debugPrint('Error agregando rutina: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> getRutinasDelSocio(int userId) async {
    try {
      return await _db.getRutinasCompletas(userId);
    } catch (e) {
      debugPrint('Error obteniendo rutinas: $e');
      return [];
    }
  }
}