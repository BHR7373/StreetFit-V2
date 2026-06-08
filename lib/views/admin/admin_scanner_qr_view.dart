// admin_scanner_qr_view.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/gym_viewmodel.dart';

class AdminScannerQRView extends StatefulWidget {
  final bool isDarkMode;
  
  const AdminScannerQRView({
    Key? key, 
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<AdminScannerQRView> createState() => _AdminScannerQRViewState();
}

class _AdminScannerQRViewState extends State<AdminScannerQRView> with SingleTickerProviderStateMixin {
  bool _isScanning = false;
  bool _isFlashOn = false;
  String? _scannedData;
  List<Map<String, dynamic>> _ultimosRegistros = [];
  MobileScannerController? _scannerController;
  
  late AnimationController _animationController;
  late Animation<double> _scanAnimation;
  
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _softRed = const Color(0xFFFFE4E6);
  
  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => widget.isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
  Color _getBackgroundColor() => widget.isDarkMode ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _scanAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  void _startScanning() {
    setState(() {
      _isScanning = true;
      _scannedData = null;
      _scannerController = MobileScannerController(
        torchEnabled: _isFlashOn,
      );
    });
    _animationController.repeat();
  }

  void _stopScanning() {
    _animationController.stop();
    setState(() {
      _isScanning = false;
      _scannerController?.dispose();
      _scannerController = null;
    });
  }

  void _onQRDetected(BarcodeCapture capture) {
    if (!_isScanning) return;
    
    final String? code = capture.barcodes.first.rawValue;
    if (code != null && code.isNotEmpty && _scannedData != code) {
      _stopScanning();
      setState(() {
        _scannedData = code;
      });
      _procesarQR(code);
    }
  }

  // Función para obtener el nombre del usuario desde el QR
  Future<String> _getUserNameFromQR(String qrData) async {
    print('========== QR ESCANEADO ==========');
    print('Contenido del QR: $qrData');
    
    try {
      // Intentar parsear como JSON
      final Map<String, dynamic> data = jsonDecode(qrData);
      print('✅ Parseado como JSON exitosamente');
      print('Datos: $data');
      
      // Buscar el nombre en diferentes campos posibles
      if (data.containsKey('nombre')) {
        final String nombre = data['nombre'] as String;
        print('✅ Nombre encontrado directamente en JSON: "$nombre"');
        return nombre;
      }
      
      if (data.containsKey('name')) {
        final String nombre = data['name'] as String;
        print('✅ Nombre encontrado en campo "name": "$nombre"');
        return nombre;
      }
      
      // Si tiene campo 'id', buscar el nombre en la base de datos
      if (data.containsKey('id')) {
        final int userId = data['id'] as int;
        print('📱 Buscando usuario por ID: $userId');
        final gymVM = Provider.of<GymViewModel>(context, listen: false);
        final user = await gymVM.obtenerUsuarioPorId(userId);
        if (user != null) {
          print('✅ Usuario encontrado: ${user.nombre}');
          return user.nombre;
        } else {
          print('❌ Usuario NO encontrado para ID: $userId');
          return 'Usuario no encontrado';
        }
      }
      
      print('❌ No se encontró nombre ni ID en el JSON');
      return 'Usuario no identificado';
    } catch (e) {
      print('⚠️ No es un JSON válido: $e');
      
      // Si no es JSON, asumir que es solo el ID
      try {
        final int userId = int.parse(qrData.trim());
        print('📱 QR es solo un número: $userId, buscando usuario...');
        final gymVM = Provider.of<GymViewModel>(context, listen: false);
        final user = await gymVM.obtenerUsuarioPorId(userId);
        if (user != null) {
          print('✅ Usuario encontrado: ${user.nombre}');
          return user.nombre;
        } else {
          print('❌ Usuario NO encontrado para ID: $userId');
          return 'Usuario no encontrado';
        }
      } catch (e2) {
        print('❌ Error fatal: No se pudo extraer el ID del QR');
        print('Error: $e2');
        return 'Usuario desconocido';
      }
    }
  }

  Future<void> _procesarQR(String qrData) async {
    print('========== PROCESANDO QR ==========');
    
    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _getCardColor(),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFBE123C)),
              ),
              const SizedBox(height: 16),
              Text(
                'Verificando acceso...',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: _getTextPrimaryColor(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    
    // Obtener el nombre del usuario
    final String nombreUsuario = await _getUserNameFromQR(qrData);
    print('📛 Nombre final del usuario: "$nombreUsuario"');
    
    // Cerrar el diálogo de carga
    if (mounted) {
      Navigator.pop(context);
    }
    
    // Extraer el ID del usuario (si está disponible)
    int userId = 0;
    try {
      final Map<String, dynamic> data = jsonDecode(qrData);
      userId = data['id'] as int? ?? 0;
    } catch (e) {
      userId = int.tryParse(qrData) ?? 0;
    }
    
    final nuevoRegistro = {
      'nombre': nombreUsuario,
      'hora': _getCurrentTime(),
      'estado': 'Ingresó',
      'tipo': 'Membresía',
      'qrData': qrData,
      'userId': userId,
    };
    
    if (mounted) {
      setState(() {
        _ultimosRegistros.insert(0, nuevoRegistro);
        if (_ultimosRegistros.length > 10) {
          _ultimosRegistros.removeLast();
        }
      });
    }
    
    // Mostrar diálogo con el nombre del usuario
    if (mounted) {
      _showSuccessDialog(context, nombreUsuario);
    }
    
    print('========== FIN PROCESAMIENTO ==========');
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';
  }

  void _toggleFlash() async {
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    if (_scannerController != null) {
      await _scannerController!.toggleTorch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: _isScanning
          ? _buildScannerFullScreen()
          : SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildStartScannerButton(),
                    const SizedBox(height: 24),
                    if (_scannedData != null)
                      _buildScannedInfo(),
                    const SizedBox(height: 24),
                    _buildUltimosRegistros(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.isDarkMode 
              ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
              : [_primaryRed, _secondaryRed],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ESCANEAR QR",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Registro de ingresos",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartScannerButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: widget.isDarkMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFF1C1C1E), _primaryRed.withOpacity(0.1)],
              )
            : null,
        color: widget.isDarkMode ? null : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(widget.isDarkMode ? 0.2 : 0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: widget.isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _softRed,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.qr_code_scanner_rounded,
              size: 60,
              color: _primaryRed,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Escanear QR de socio",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _getTextPrimaryColor(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Registra el ingreso de los socios escaneando su código QR personal",
            style: GoogleFonts.inter(
              fontSize: 13,
              color: _getTextSecondaryColor(),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [_primaryRed, _secondaryRed],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _primaryRed.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _startScanning,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 12),
                  Text(
                    "INICIAR ESCÁNER",
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerFullScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            onDetect: _onQRDetected,
            controller: _scannerController,
          ),
          
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width - 60,
              height: 280,
              decoration: BoxDecoration(
                border: Border.all(color: _primaryRed, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: _scanAnimation,
                    builder: (context, child) {
                      return Positioned(
                        left: 0,
                        right: 0,
                        top: _scanAnimation.value * 260,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [_primaryRed, _secondaryRed],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _primaryRed,
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          
          _buildCorner(Rect.fromLTWH(20, 0, 30, 30), Alignment.topLeft),
          _buildCorner(Rect.fromLTWH(0, 0, 30, 30), Alignment.topRight),
          _buildCorner(Rect.fromLTWH(20, 0, 30, 30), Alignment.bottomLeft),
          _buildCorner(Rect.fromLTWH(0, 0, 30, 30), Alignment.bottomRight),
          
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 28),
                    onPressed: _stopScanning,
                  ),
                ),
                Text(
                  "Escanear QR",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isFlashOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: _toggleFlash,
                  ),
                ),
              ],
            ),
          ),
          
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                "Coloca el código QR dentro del marco",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(Rect rect, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: _primaryRed, width: 4),
            left: alignment == Alignment.topLeft || alignment == Alignment.bottomLeft
                ? BorderSide(color: _primaryRed, width: 4)
                : BorderSide.none,
            right: alignment == Alignment.topRight || alignment == Alignment.bottomRight
                ? BorderSide(color: _primaryRed, width: 4)
                : BorderSide.none,
            bottom: alignment == Alignment.bottomLeft || alignment == Alignment.bottomRight
                ? BorderSide(color: _primaryRed, width: 4)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildScannedInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: widget.isDarkMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFF1C1C1E), Colors.green.withOpacity(0.1)],
              )
            : null,
        color: widget.isDarkMode ? null : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Último QR Escaneado",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _getTextSecondaryColor(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _scannedData ?? '',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _getTextPrimaryColor(),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUltimosRegistros() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("ÚLTIMOS REGISTROS", Icons.history_rounded),
        const SizedBox(height: 12),
        if (_ultimosRegistros.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(20),
              border: widget.isDarkMode
                  ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                  : null,
            ),
            child: Column(
              children: [
                Icon(Icons.qr_code_scanner_rounded, size: 50, color: _getTextSecondaryColor().withOpacity(0.5)),
                const SizedBox(height: 12),
                Text(
                  'No hay registros recientes',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: _getTextSecondaryColor(),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _ultimosRegistros.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final registro = _ultimosRegistros[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: widget.isDarkMode
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [const Color(0xFF1C1C1E), _primaryRed.withOpacity(0.05)],
                        )
                      : null,
                  color: widget.isDarkMode ? null : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withOpacity(widget.isDarkMode ? 0.1 : 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: widget.isDarkMode
                      ? Border.all(color: _primaryRed.withOpacity(0.15), width: 1)
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.person_rounded, color: Colors.green, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            registro['nombre'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _getTextPrimaryColor(),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            registro['tipo'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: _getTextSecondaryColor(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          registro['hora'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            registro['estado'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryRed, _secondaryRed],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: _primaryRed, size: 20),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _getTextPrimaryColor(),
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  void _showSuccessDialog(BuildContext context, String nombreUsuario) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: _getCardColor(),
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_primaryRed, _secondaryRed],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                "¡Bienvenido!",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _getTextPrimaryColor(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                nombreUsuario,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _primaryRed,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "ha registrado su ingreso exitosamente",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: _getTextSecondaryColor(),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _startScanning();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: _primaryRed.withOpacity(0.3)),
                        ),
                      ),
                      child: Text(
                        "ESCANEAR OTRO",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _getTextSecondaryColor(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "CERRAR",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}