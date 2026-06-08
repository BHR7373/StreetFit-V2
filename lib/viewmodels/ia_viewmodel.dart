import 'package:flutter/material.dart';
import '../services/ia_service.dart';

class IAViewModel extends ChangeNotifier {
  final IAService _iaService = IAService();
  
  List<Map<String, dynamic>> _mensajes = [];
  bool _isLoading = false;
  
  List<Map<String, dynamic>> get mensajes => _mensajes;
  bool get isLoading => _isLoading;
  
  void agregarMensaje(String texto, bool esUsuario) {
    _mensajes.add({
      'texto': texto,
      'esUsuario': esUsuario,
      'timestamp': DateTime.now(),
    });
    notifyListeners();
  }
  
  Future<void> enviarMensaje(String pregunta) async {
    if (pregunta.trim().isEmpty) return;
    
    // Agregar mensaje del usuario
    agregarMensaje(pregunta, true);
    
    _isLoading = true;
    notifyListeners();
    
    // Obtener respuesta de la IA
    final respuesta = await _iaService.consultarAsistente(pregunta);
    
    _isLoading = false;
    agregarMensaje(respuesta, false);
  }
  
  void limpiarChat() {
    _mensajes.clear();
    agregarMensajeBienvenida();
    notifyListeners();
  }
  
  void agregarMensajeBienvenida() {
    _mensajes.add({
      'texto': '👋 ¡Hola! Soy StreetFit AI, tu asistente virtual.\n\nPuedo ayudarte con:\n• 💪 Rutinas de ejercicio\n• 🥗 Consejos de nutrición\n• 📅 Información del gimnasio\n• 🛍️ Productos de la tienda\n• ⭐ Motivación\n\n¿En qué puedo ayudarte hoy?',
      'esUsuario': false,
      'timestamp': DateTime.now(),
    });
  }
  
  // Consultas rápidas predefinidas
  List<String> get preguntasRapidas => [
    "💪 ¿Cómo empiezo en el gym?",
    "🍎 ¿Qué comer antes de entrenar?",
    "📅 ¿Cuál es el horario?",
    "💰 Precios de membresías",
    "🛍️ Productos recomendados",
    "🎯 Tips para principiantes",
  ];
}