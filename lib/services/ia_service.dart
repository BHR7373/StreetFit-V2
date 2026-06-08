import 'dart:convert';
import 'package:http/http.dart' as http;

class IAService {
  static final IAService _instance = IAService._internal();
  factory IAService() => _instance;
  IAService._internal();
  
  // TU API KEY
  final String _apiKey = "AQ.Ab8RN6KMz4T6zZKaFQXY3An8oysEz_Eez2ZMpPmExRvhXL4vXg";
  
  Future<String> consultarAsistente(String pregunta) async {
    try {
      print('📤 Enviando pregunta: $pregunta');
      
      // Probar con diferentes modelos
      final modelos = [
        "gemini-1.5-pro",
        "gemini-1.5-flash", 
        "gemini-1.0-pro",
      ];
      
      for (var modelo in modelos) {
        try {
          final url = Uri.parse(
            "https://generativelanguage.googleapis.com/v1beta/models/$modelo:generateContent?key=${_apiKey}"
          );
          
          final body = {
            "contents": [
              {
                "parts": [
                  {"text": "Eres StreetFit AI, asistente de fitness. Responde en español breve: $pregunta"}
                ]
              }
            ]
          };
          
          final response = await http.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          );
          
          print('📥 Modelo $modelo - Status: ${response.statusCode}');
          
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            return data['candidates'][0]['content']['parts'][0]['text'];
          }
        } catch (e) {
          print('❌ Modelo $modelo falló: $e');
        }
      }
      
      // Si todos los modelos fallan, usar respuestas offline
      return _respuestaOffline(pregunta);
      
    } catch (e) {
      print('❌ Error general: $e');
      return _respuestaOffline(pregunta);
    }
  }
  
  String _respuestaOffline(String pregunta) {
    final p = pregunta.toLowerCase();
    
    if (p.contains('hola') || p.contains('buenas')) {
      return "👋 ¡Hola! Bienvenido a StreetFit V. ¿En qué puedo ayudarte? 💪";
    }
    
    if (p.contains('empiezo') || p.contains('comenzar')) {
      return "💪 **Para empezar en StreetFit V:**\n\n1️⃣ Visita gratis (primer día)\n2️⃣ Elige tu membresía\n3️⃣ Descarga la app\n4️⃣ Clase de inducción\n\n¿Te ayudo con los precios?";
    }
    
    if (p.contains('rutina') || p.contains('entrenamiento')) {
      if (p.contains('principiante')) {
        return "🏋️ **Rutina Principiante:**\n• Sentadillas: 3x10\n• Lagartijas: 3x8\n• Plancha: 3x20seg\n• 3 días por semana";
      }
      return "💪 **Rutinas:** Principiante, Intermedio o Avanzado. ¿Cuál es tu nivel?";
    }
    
    if (p.contains('precio') || p.contains('costo') || p.contains('membresía')) {
      return "💰 **Precios StreetFit V:**\n• Mensual: \$1,500\n• Trimestral: \$4,000\n• Anual: \$14,000\n• Estudiante: \$1,200\n\n¿Te interesa algún plan?";
    }
    
    if (p.contains('horario')) {
      return "📅 **Horarios:**\n• L-V: 6am - 10pm\n• Sáb: 8am - 8pm\n• Dom: 8am - 2pm\n• 24/7 con QR (Premium)";
    }
    
    if (p.contains('qr')) {
      return "📱 **Tu QR:** Menú → MI QR → Muestra en entrada → ¡Acceso registrado!";
    }
    
    if (p.contains('pago')) {
      return "💳 **Pagos:** Efectivo, Tarjeta, Transferencia, PayPal. Vence día 15 de cada mes.";
    }
    
    if (p.contains('comer') || p.contains('nutrición')) {
      return "🥗 **Nutrición:**\n• Antes: Plátano + avena\n• Después: Pollo + arroz\n• Hidratación: 2-3L agua";
    }
    
    if (p.contains('gracias')) {
      return "🎉 ¡De nada! ¿Necesitas algo más? Estoy aquí para ayudarte.";
    }
    
    return "👋 **StreetFit AI - Tu asistente virtual**\n\nPregúntame sobre:\n• 💪 Cómo empezar\n• 🏋️ Rutinas\n• 🥗 Nutrición\n• 💰 Precios\n• 📅 Horarios\n• 📱 Mi QR\n• 💳 Pagos\n\n¿En qué te ayudo hoy?";
  }
  
  Future<bool> probarApiKey() async {
    try {
      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models?key=${_apiKey}"
      );
      final response = await http.get(url);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}