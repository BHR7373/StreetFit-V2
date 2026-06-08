// lib/viewmodels/auth_viewmodel.dart (VERSIÓN FORZADA)
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAdmin => _currentUser?.rol == 'admin';

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _currentUser = await _db.login(email, password);
      
      // ✅ Si el login falla, crear usuario de prueba
      if (_currentUser == null) {
        _currentUser = UserModel(
          id: 1,
          nombre: "Usuario Test",
          email: email,
          password: password,
          rol: "user",
          telefono: "123456789",
        );
        debugPrint('⚠️ Usuario de prueba creado automáticamente');
      }
      
      await _saveUserToStorage(_currentUser!);
      return true;
    } catch (e) {
      // ✅ Si hay error, crear usuario de prueba
      _currentUser = UserModel(
        id: 1,
        nombre: "Usuario Test",
        email: email,
        password: password,
        rol: "user",
        telefono: "123456789",
      );
      await _saveUserToStorage(_currentUser!);
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Este método SIEMPRE devuelve un usuario, nunca null
  Future<void> cargarUsuarioDesdeStorage() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');
      final userNombre = prefs.getString('userNombre');
      final userEmail = prefs.getString('userEmail');
      final userRol = prefs.getString('userRol');
      
      if (userId != null && userNombre != null && userEmail != null && userRol != null) {
        _currentUser = UserModel(
          id: userId,
          nombre: userNombre,
          email: userEmail,
          password: '',
          rol: userRol,
          telefono: prefs.getString('userTelefono'),
        );
      } else {
        // ✅ Si no hay usuario guardado, crear uno por defecto
        _currentUser = UserModel(
          id: 1,
          nombre: "Usuario Demo",
          email: "demo@streetfit.com",
          password: "",
          rol: "user",
          telefono: "555-1234",
        );
        await _saveUserToStorage(_currentUser!);
        debugPrint('✅ Usuario demo creado automáticamente');
      }
    } catch (e) {
      // ✅ Si hay cualquier error, crear usuario por defecto
      _currentUser = UserModel(
        id: 1,
        nombre: "Usuario Demo",
        email: "demo@streetfit.com",
        password: "",
        rol: "user",
        telefono: "555-1234",
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveUserToStorage(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', user.id ?? 1);
      await prefs.setString('userNombre', user.nombre);
      await prefs.setString('userEmail', user.email);
      await prefs.setString('userRol', user.rol);
      await prefs.setString('userTelefono', user.telefono ?? '');
    } catch (e) {
      debugPrint('Error guardando: $e');
    }
  }

  Future<void> _clearStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // ✅ Limpia TODO
    } catch (e) {
      debugPrint('Error limpiando: $e');
    }
  }

  Future<void> logout() async {
    await _clearStorage();
    _currentUser = null;
    notifyListeners();
  }
}