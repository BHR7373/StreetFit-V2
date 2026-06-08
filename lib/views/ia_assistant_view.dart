import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ia_service.dart';

class IAAssistantView extends StatefulWidget {
  final int userId;
  final bool isDarkMode;
  
  const IAAssistantView({
    Key? key,
    required this.userId,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<IAAssistantView> createState() => _IAAssistantViewState();
}

class _IAAssistantViewState extends State<IAAssistantView> {
  final IAService _iaService = IAService();
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  bool _isTesting = true;  // Para la prueba inicial
  String _testResult = '';
  final ScrollController _scrollController = ScrollController();
  
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _softRed = const Color(0xFFFFE4E6);
  
  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
    _testApiKey();  // Probar la API key al iniciar
  }
  
  // Método para probar la API key
  Future<void> _testApiKey() async {
    setState(() {
      _isTesting = true;
      _testResult = 'Probando conexión con Gemini...';
    });
    
    final result = await _iaService.probarApiKey();
    
    setState(() {
      _isTesting = false;
      if (result) {
        _testResult = '✅ Conexión exitosa con Gemini AI';
        // Agregar mensaje de éxito al chat
        _messages.add({
          'texto': '✨ ¡Conexión establecida! El asistente IA está listo para ayudarte.',
          'esUsuario': false,
          'timestamp': DateTime.now(),
          'isSystem': true,
        });
      } else {
        _testResult = '❌ Error de conexión. La API key no es válida.';
        _messages.add({
          'texto': '⚠️ **Error de configuración**\n\nNo se pudo conectar con el servidor de IA. Por favor, contacta al administrador para verificar la API key.\n\n**Solución:** Genera una nueva API key en https://aistudio.google.com/',
          'esUsuario': false,
          'timestamp': DateTime.now(),
          'isSystem': true,
        });
      }
      _scrollToBottom();
    });
  }
  
  void _addWelcomeMessage() {
    _messages.add({
      'texto': '👋 ¡Hola! Soy StreetFit AI, tu asistente virtual.\n\nPuedo ayudarte con:\n• 💪 Rutinas de ejercicio\n• 🥗 Consejos de nutrición\n• 📅 Información del gimnasio\n• 🛍️ Productos de la tienda\n• ⭐ Motivación y consejos\n\n¿En qué puedo ayudarte hoy?',
      'esUsuario': false,
      'timestamp': DateTime.now(),
    });
  }
  
  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    
    final userMessage = _messageController.text.trim();
    
    setState(() {
      _messages.add({
        'texto': userMessage,
        'esUsuario': true,
        'timestamp': DateTime.now(),
      });
      _messageController.clear();
      _isLoading = true;
    });
    _scrollToBottom();
    
    final response = await _iaService.consultarAsistente(userMessage);
    
    setState(() {
      _messages.add({
        'texto': response,
        'esUsuario': false,
        'timestamp': DateTime.now(),
      });
      _isLoading = false;
    });
    _scrollToBottom();
  }
  
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  
  void _clearChat() {
    setState(() {
      _messages.clear();
      _addWelcomeMessage();
      if (_testResult.contains('✅')) {
        _messages.add({
          'texto': '✨ Conexión activa con Gemini AI',
          'esUsuario': false,
          'timestamp': DateTime.now(),
          'isSystem': true,
        });
      } else if (_testResult.contains('❌')) {
        _messages.add({
          'texto': '⚠️ La conexión con la IA no está disponible. Verifica la configuración.',
          'esUsuario': false,
          'timestamp': DateTime.now(),
          'isSystem': true,
        });
      }
    });
  }
  
  Color _getBackgroundColor() => widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
  Color _getCardColor() => widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFFB0B0B0) : const Color(0xFF6B7280);
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [_primaryRed, _secondaryRed]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.assistant, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              'StreetFit AI',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _testResult.contains('✅') 
                    ? Colors.green.withOpacity(0.2) 
                    : _primaryRed.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _testResult.contains('✅') ? 'ONLINE' : 'OFFLINE',
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: _testResult.contains('✅') ? Colors.green : _primaryRed,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: _getCardColor(),
        foregroundColor: _getTextPrimaryColor(),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: _primaryRed),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Botón para probar conexión manualmente
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _testApiKey,
            tooltip: 'Probar conexión',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: _clearChat,
            tooltip: 'Limpiar chat',
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner de estado de conexión (solo si hay error)
          if (_testResult.contains('❌') && !_isTesting)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _testResult,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          // Preguntas rápidas (solo si hay conexión)
          if (!_testResult.contains('❌'))
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _buildQuickQuestions(),
              ),
            ),
          
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isSystem = message['isSystem'] == true;
                
                if (isSystem) {
                  return _buildSystemMessage(message['texto']);
                }
                
                return _buildMessageBubble(
                  message['texto'],
                  message['esUsuario'],
                );
              },
            ),
          ),
          
          // Loading indicator
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(_primaryRed),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'StreetFit AI está pensando...',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: _getTextSecondaryColor(),
                    ),
                  ),
                ],
              ),
            ),
          
          // Input field
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getCardColor(),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, -2),
                  blurRadius: 8,
                  color: Colors.black.withOpacity(0.05),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getBackgroundColor(),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: _messageController,
                      enabled: !_testResult.contains('❌'), // Deshabilitar si no hay conexión
                      style: GoogleFonts.inter(color: _getTextPrimaryColor()),
                      decoration: InputDecoration(
                        hintText: _testResult.contains('❌') 
                            ? 'Conexión no disponible...' 
                            : 'Pregúntale a StreetFit AI...',
                        hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _testResult.contains('❌') ? null : _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: _testResult.contains('❌')
                          ? LinearGradient(
                              colors: [Colors.grey, Colors.grey],
                            )
                          : LinearGradient(
                              colors: [_primaryRed, _secondaryRed],
                            ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.send, 
                      color: _testResult.contains('❌') ? Colors.grey[400] : Colors.white, 
                      size: 20
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSystemMessage(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[700], size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.blue[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  List<Widget> _buildQuickQuestions() {
    final List<String> questions = [
      "💪 ¿Cómo empiezo en el gym?",
      "🥗 ¿Qué comer antes de entrenar?",
      "📅 ¿Qué horarios tienen?",
      "💰 Precios de membresías",
      "🛍️ Productos recomendados",
      "🎯 Tips para principiantes",
    ];
    
    return questions.map((question) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ActionChip(
          label: Text(
            question,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          onPressed: () {
            final cleanQuestion = question.replaceAll(RegExp(r'[💪🥗📅💰🛍️🎯] '), '');
            _messageController.text = cleanQuestion;
            _sendMessage();
          },
          backgroundColor: _softRed,
          side: BorderSide(color: _primaryRed.withOpacity(0.3)),
          labelStyle: TextStyle(color: _primaryRed),
        ),
      );
    }).toList();
  }
  
  Widget _buildMessageBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          gradient: isUser
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_primaryRed, _secondaryRed],
                )
              : null,
          color: isUser ? null : _getCardColor(),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 1),
              blurRadius: 3,
              color: Colors.black.withOpacity(0.1),
            ),
          ],
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            color: isUser ? Colors.white : _getTextPrimaryColor(),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}