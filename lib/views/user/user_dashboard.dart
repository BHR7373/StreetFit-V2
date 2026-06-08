import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/gym_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'user_pagos_view.dart';
import 'user_tienda_view.dart';
import 'user_rutinas_view.dart';
import 'user_mi_qr_view.dart';
import 'ia_assistant_view.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({Key? key}) : super(key: key);

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _isDarkMode = false;
  bool _isLoading = true;
  String? _errorMessage;
  
  late AnimationController _splashController;
  late Animation<double> _fadeOutAnimation;
  
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  final Color _lightGray = const Color(0xFFF8F9FA);
  
  final Color _darkBackground = const Color(0xFF121212);
  final Color _darkCardColor = const Color(0xFF1E1E1E);
  final Color _darkHeaderStart = const Color(0xFF1A1A2E);
  final Color _darkHeaderEnd = const Color(0xFF16213E);
  final Color _darkTextPrimary = const Color(0xFFFFFFFF);
  final Color _darkTextSecondary = const Color(0xFFB0B0B0);

  List<Map<String, dynamic>> _notificaciones = [
    {
      'id': 1,
      'titulo': '¡Nuevo entrenamiento disponible!',
      'mensaje': 'Se ha añadido una nueva rutina para ti',
      'tiempo': 'Hace 2 horas',
      'leida': false,
      'icono': Icons.fitness_center_rounded,
    },
    {
      'id': 2,
      'titulo': 'Pago exitoso',
      'mensaje': 'Tu mensualidad ha sido registrada',
      'tiempo': 'Hace 3 días',
      'leida': true,
      'icono': Icons.payment_rounded,
    },
    {
      'id': 3,
      'titulo': 'Recordatorio',
      'mensaje': 'Tu próxima clase es mañana a las 8am',
      'tiempo': 'Hace 5 días',
      'leida': true,
      'icono': Icons.alarm_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _splashController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeOutAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _splashController, curve: Curves.easeOut),
    );
    
    _splashController.forward().then((_) {
      if (mounted) setState(() => _showSplash = false);
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _verificarYRecargarUsuario();
    });
  }
  
  Future<void> _verificarYRecargarUsuario() async {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    
    if (authVM.currentUser == null) {
      try {
        await authVM.cargarUsuarioDesdeStorage();
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage = "Error al cargar usuario: ${e.toString()}";
            _isLoading = false;
          });
        }
        return;
      }
    }
    
    if (authVM.currentUser == null) {
      if (mounted) {
        setState(() {
          _errorMessage = "No se encontró el usuario. Por favor, inicia sesión nuevamente.";
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _splashController.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() => _isDarkMode ? _darkBackground : _lightGray;
  Color _getCardColor() => _isDarkMode ? _darkCardColor : Colors.white;
  Color _getTextPrimaryColor() => _isDarkMode ? _darkTextPrimary : const Color(0xFF111827);
  Color _getTextSecondaryColor() => _isDarkMode ? _darkTextSecondary : const Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    
    if (_errorMessage != null) {
      return _buildErrorScreen();
    }
    
    if (_isLoading) {
      return Scaffold(
        backgroundColor: _getBackgroundColor(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_primaryRed),
              ),
              const SizedBox(height: 20),
              Text(
                "Cargando tus datos...",
                style: GoogleFonts.inter(
                  color: _getTextSecondaryColor(),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    if (authVM.currentUser == null || authVM.currentUser!.id == null) {
      return _buildErrorScreen();
    }
    
    final userId = authVM.currentUser!.id!;
    final userName = authVM.currentUser!.nombre ?? 'Usuario';
    
    return Material(
      color: _getBackgroundColor(),
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: _getBackgroundColor(),
            body: Column(
              children: [
                _buildHeader(userName),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      UserHomeScreen(
                        userId: userId,
                        isDarkMode: _isDarkMode,
                      ),
                      UserRutinasView(
                        userId: userId,
                        isDarkMode: _isDarkMode,
                      ),
                      UserTiendaView(
                        userId: userId,
                        isDarkMode: _isDarkMode,
                      ),
                      UserMiQRView(
                        userId: userId,
                        isDarkMode: _isDarkMode,
                      ),
                      UserPagosView(
                        userId: userId,
                        isDarkMode: _isDarkMode,
                      ),
                    ],
                  ),
                ),
                _buildBottomNavBar(),
              ],
            ),
          ),
          if (_showSplash) _buildSplashScreen(),
        ],
      ),
    );
  }
  
  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: _primaryRed,
                size: 80,
              ),
              const SizedBox(height: 24),
              Text(
                "Error de Autenticación",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _getTextPrimaryColor(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage ?? "No se encontró el usuario. Por favor, inicia sesión nuevamente.",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: _getTextSecondaryColor(),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final authVM = Provider.of<AuthViewModel>(context, listen: false);
                    authVM.logout();
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "VOLVER AL LOGIN",
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSplashScreen() {
    return FadeTransition(
      opacity: _fadeOutAnimation,
      child: Material(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primaryRed, _secondaryRed],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withOpacity(0.3),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                "STREET FIT",
                style: GoogleFonts.orbitron(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: _primaryRed,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(_primaryRed),
                  strokeWidth: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String nombre) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isDarkMode 
              ? [_darkHeaderStart, _darkHeaderEnd]
              : [_primaryRed, _secondaryRed, _darkRed],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: _isDarkMode 
                ? Colors.black.withOpacity(0.3)
                : _primaryRed.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hola,",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        nombre.split(' ')[0],
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  _buildHeaderIcon(Icons.notifications_none_outlined, () => _showNotificationsDialog(context), _getNotificacionesNoLeidas()),
                  const SizedBox(width: 8),
                  _buildHeaderIcon(Icons.settings_outlined, () => _showSettingsBottomSheet(context), null),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Membresía", "Activa", Icons.badge_outlined, Colors.green),
                Container(width: 1, height: 30, color: _isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                _buildStatItem("Días", "25", Icons.calendar_today_outlined, _primaryRed),
                Container(width: 1, height: 30, color: _isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                _buildStatItem("Racha", "7", Icons.local_fire_department, Colors.orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getNotificacionesNoLeidas() {
    return _notificaciones.where((n) => n['leida'] == false).length;
  }

  Widget _buildHeaderIcon(IconData icon, VoidCallback onTap, int? badgeCount) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 20),
            onPressed: onTap,
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ),
        if (badgeCount != null && badgeCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _getTextPrimaryColor(),
              ),
            ),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _getTextSecondaryColor(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        border: Border(
          top: BorderSide(color: _isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _primaryRed,
        unselectedItemColor: _getTextSecondaryColor(),
        backgroundColor: Colors.transparent,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded, size: 24), label: 'INICIO'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center_rounded, size: 24), label: 'RUTINA'),
          BottomNavigationBarItem(icon: Icon(Icons.store_rounded, size: 24), label: 'TIENDA'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_rounded, size: 24), label: 'MI QR'),
          BottomNavigationBarItem(icon: Icon(Icons.payment_rounded, size: 24), label: 'PAGOS'),
        ],
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _getCardColor(),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          return Container(
            padding: const EdgeInsets.all(20),
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Notificaciones",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: _primaryRed,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        for (var i = 0; i < _notificaciones.length; i++) {
                          _notificaciones[i]['leida'] = true;
                        }
                        setStateModal(() {});
                        setState(() {});
                      },
                      child: Text(
                        "Marcar todo",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: _primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: _notificaciones.length,
                    itemBuilder: (context, index) {
                      final notif = _notificaciones[index];
                      return _buildNotificationItem(
                        notif['titulo'],
                        notif['mensaje'],
                        notif['tiempo'],
                        notif['icono'],
                        notif['leida'],
                        () {
                          setState(() {
                            _notificaciones[index]['leida'] = !_notificaciones[index]['leida'];
                          });
                          setStateModal(() {});
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(String title, String subtitle, String time, IconData icon, bool isRead, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: !isRead 
              ? (_isDarkMode ? _primaryRed.withOpacity(0.1) : _softRed)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _softRed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _primaryRed, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _getTextPrimaryColor(),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: _getTextSecondaryColor(),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: _getTextSecondaryColor(),
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFBE123C),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          return Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Configuración",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: _primaryRed,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: _getTextSecondaryColor(), size: 24),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                _buildSettingsOption(
                  icon: Icons.person_outline_rounded,
                  title: "Mi Perfil",
                  subtitle: "Ver y editar tu información",
                  onTap: () {
                    Navigator.pop(context);
                    _showProfileDialog(context);
                  },
                ),
                
                const SizedBox(height: 8),
                
                _buildSettingsOption(
                  icon: Icons.notifications_outlined,
                  title: "Notificaciones",
                  subtitle: "Configurar alertas",
                  onTap: () {
                    Navigator.pop(context);
                    _showComingSoon(context);
                  },
                ),
                
                const SizedBox(height: 8),
                
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isDarkMode ? Colors.white.withOpacity(0.05) : _softRed,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getCardColor(),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                          color: _primaryRed,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Modo Oscuro",
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _getTextPrimaryColor(),
                              ),
                            ),
                            Text(
                              _isDarkMode ? "Tema oscuro activado" : "Cambiar a tema oscuro",
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _getTextSecondaryColor(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isDarkMode,
                        onChanged: (value) {
                          setState(() {
                            _isDarkMode = value;
                          });
                          setStateModal(() {});
                        },
                        activeColor: _primaryRed,
                        activeTrackColor: _primaryRed.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 8),
                
                _buildSettingsOption(
                  icon: Icons.logout_rounded,
                  title: "Cerrar Sesión",
                  subtitle: "Salir de la aplicación",
                  iconColor: Colors.red,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Salir",
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showLogoutDialog(context, authVM);
                  },
                ),
                
                const SizedBox(height: 12),
                
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: _primaryRed.withOpacity(0.3)),
                      ),
                    ),
                    child: Text(
                      "CERRAR",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _getTextSecondaryColor(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsOption({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? iconColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.white.withOpacity(0.05) : _softRed,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getCardColor(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor ?? _primaryRed, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _getTextPrimaryColor(),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _getTextSecondaryColor(),
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded, color: _getTextSecondaryColor(), size: 20),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final user = authVM.currentUser;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        backgroundColor: _getCardColor(),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_primaryRed, _secondaryRed]),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                user?.nombre ?? 'Usuario',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _getTextPrimaryColor(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user?.email ?? '',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: _getTextSecondaryColor(),
                ),
              ),
              const SizedBox(height: 20),
              Divider(color: _getTextSecondaryColor().withOpacity(0.2)),
              const SizedBox(height: 16),
              _buildProfileInfoRow("Teléfono", user?.telefono ?? "No registrado"),
              const SizedBox(height: 12),
              _buildProfileInfoRow("Membresía", "Premium"),
              const SizedBox(height: 12),
              _buildProfileInfoRow("Vencimiento", "15/12/2025"),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  minimumSize: const Size(double.infinity, 45),
                  elevation: 0,
                ),
                child: const Text("CERRAR"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: _getTextSecondaryColor())),
        Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: _getTextPrimaryColor())),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, AuthViewModel authVM) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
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
                child: const Icon(Icons.logout_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                "Cerrar Sesión",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _getTextPrimaryColor(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "¿Estás seguro de que quieres salir?",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: _getTextSecondaryColor(),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: _primaryRed.withOpacity(0.3)),
                        ),
                      ),
                      child: Text(
                        "Cancelar",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _getTextSecondaryColor(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await authVM.logout();
                        if (context.mounted) {
                          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Salir",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _getCardColor(),
        title: Text(
          "Próximamente",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: _getTextPrimaryColor(),
          ),
        ),
        content: Text(
          "Esta función estará disponible pronto",
          style: GoogleFonts.inter(fontSize: 13, color: _getTextSecondaryColor()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "OK",
              style: GoogleFonts.inter(color: _primaryRed, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// Pantalla de inicio del Usuario
class UserHomeScreen extends StatelessWidget {
  final int userId;
  final bool isDarkMode;
  
  const UserHomeScreen({
    Key? key, 
    required this.userId, 
    required this.isDarkMode,
  }) : super(key: key);

  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _softRed = const Color(0xFFFFE4E6);
  final Color _darkRed = const Color(0xFF881337);

  Color _getTextPrimaryColor() => isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => isDarkMode ? const Color(0xFFB0B0B0) : const Color(0xFF6B7280);
  Color _getCardColor() => isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

  @override
  Widget build(BuildContext context) {
    if (userId <= 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: _primaryRed,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              "Error: Usuario no válido",
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _getTextPrimaryColor(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "ID de usuario: $userId",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _getTextSecondaryColor(),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                final authVM = Provider.of<AuthViewModel>(context, listen: false);
                authVM.logout();
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
              child: Text(
                "Cerrar sesión",
                style: GoogleFonts.inter(
                  color: _primaryRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _buildSectionTitle("MI PROGRESO", Icons.trending_up_rounded),
          const SizedBox(height: 12),
          _buildProgressCard(),
          const SizedBox(height: 24),
          _buildSectionTitle("ACCIONES RÁPIDAS", Icons.flash_on_rounded),
          const SizedBox(height: 12),
          _buildQuickActions(context),
          const SizedBox(height: 24),
          _buildSectionTitle("PRÓXIMO PAGO", Icons.payment_rounded),
          const SizedBox(height: 12),
          _buildProximoPagoCard(),
          const SizedBox(height: 16),
          _buildMotivationalQuote(),
          const SizedBox(height: 20),
        ],
      ),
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

  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFF1E1E1E), _primaryRed.withOpacity(0.1)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, _softRed],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(isDarkMode ? 0.1 : 0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDarkMode ? const Color(0xFF2C2C2C) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildProgressItem(Icons.calendar_today_rounded, "Días", "15"),
          _buildProgressItem(Icons.fitness_center_rounded, "Entrenos", "28"),
          _buildProgressItem(Icons.local_fire_department_rounded, "Racha", "7"),
        ],
      ),
    );
  }

  Widget _buildProgressItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDarkMode ? _primaryRed.withOpacity(0.15) : _softRed,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: _primaryRed, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _getTextPrimaryColor(),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _getTextSecondaryColor(),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {'icon': Icons.qr_code_scanner_rounded, 'label': 'MI QR'},
      {'icon': Icons.payment_rounded, 'label': 'PAGAR'},
      {'icon': Icons.store_rounded, 'label': 'TIENDA'},
      {'icon': Icons.assistant_rounded, 'label': 'ASISTENTE'},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: actions.map((action) {
        return GestureDetector(
          onTap: () {
            switch(action['label']) {
              case 'MI QR':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserMiQRView(userId: userId, isDarkMode: isDarkMode)),
                );
                break;
              case 'PAGAR':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserPagosView(userId: userId, isDarkMode: isDarkMode)),
                );
                break;
              case 'TIENDA':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserTiendaView(userId: userId, isDarkMode: isDarkMode)),
                );
                break;
              case 'ASISTENTE':
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => IAAssistantView(userId: userId, isDarkMode: isDarkMode)),
                );
                break;
            }
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: isDarkMode
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_primaryRed.withOpacity(0.2), const Color(0xFF1E1E1E)],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_softRed, Colors.white],
                        ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withOpacity(isDarkMode ? 0.2 : 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(action['icon'] as IconData, color: _primaryRed, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                action['label'] as String,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _getTextSecondaryColor(),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProximoPagoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFF1E1E1E), _primaryRed.withOpacity(0.15), const Color(0xFF1E1E1E)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, _softRed, Colors.white],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(isDarkMode ? 0.15 : 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: isDarkMode ? _primaryRed.withOpacity(0.2) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_primaryRed, _secondaryRed],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.receipt_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Mensualidad',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _getTextPrimaryColor(),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'PRÓXIMO',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: _getTextSecondaryColor().withOpacity(0.2), height: 1),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPaymentDetail(Icons.attach_money_rounded, "Monto", "\$1,500"),
              _buildPaymentDetail(Icons.calendar_today_rounded, "Vence", "15/05"),
              _buildPaymentDetail(Icons.receipt_rounded, "Factura", "INV-001"),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(
                "PAGAR AHORA",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDetail(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: _primaryRed, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: _getTextSecondaryColor(),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _getTextPrimaryColor(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalQuote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDarkMode
              ? [_primaryRed, _secondaryRed, _darkRed]
              : [_primaryRed, _secondaryRed, _darkRed],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "¡Sigue así!",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "La constancia es el camino al éxito",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}