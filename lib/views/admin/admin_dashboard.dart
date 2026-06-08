// views/admin/admin_dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/gym_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'admin_rutinas_view.dart';
import 'admin_scanner_qr_view.dart';
import 'admin_ventas_view.dart';
import 'admin_socios_view.dart'; 
 // ✅ Asegúrate de tener esta línea

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _isDarkMode = false;
  
  late AnimationController _splashController;
  late Animation<double> _fadeOutAnimation;
  
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  
  final Color _darkBackground = const Color(0xFF0A0A0A);
  final Color _darkCardColor = const Color(0xFF1C1C1E);
  final Color _darkSurfaceColor = const Color(0xFF2C2C2E);
  final Color _darkHeaderStart = const Color(0xFF1A1A2E);
  final Color _darkHeaderEnd = const Color(0xFF16213E);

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
  }

  @override
  void dispose() {
    _splashController.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() => _isDarkMode ? _darkBackground : const Color(0xFFF8F9FA);
  Color _getCardColor() => _isDarkMode ? _darkCardColor : Colors.white;
  Color _getTextPrimaryColor() => _isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => _isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    
    return Material(
      color: _getBackgroundColor(),
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: _getBackgroundColor(),
            body: Column(
              children: [
                _buildHeader(authVM.currentUser?.nombre ?? 'Admin'),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      AdminHomeScreen(isDarkMode: _isDarkMode),
                      AdminVentasView(isDarkMode: _isDarkMode),
                      AdminScannerQRView(isDarkMode: _isDarkMode),
                      AdminSociosView(isDarkMode: _isDarkMode),  // ✅ Aquí está el AdminSociosView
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
                child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 40),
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
              const SizedBox(height: 8),
              Text(
                "PANEL ADMIN",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _getTextSecondaryColor(),
                  letterSpacing: 1,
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
                    child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bienvenido,",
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
                  _buildHeaderIcon(Icons.notifications_none_outlined, () => _showNotificationsDialog(context)),
                  const SizedBox(width: 8),
                  _buildHeaderIcon(Icons.settings_outlined, () => _showSettingsBottomSheet(context)),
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
                _buildStatItem("Socios", "0", Icons.people_rounded, _primaryRed),
                Container(width: 1, height: 30, color: _isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                _buildStatItem("Ingresos", "\$0", Icons.attach_money_rounded, Colors.green),
                Container(width: 1, height: 30, color: _isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                _buildStatItem("Productos", "0", Icons.inventory_rounded, Colors.orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon, VoidCallback onTap) {
    return Container(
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
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded, size: 24), label: 'INICIO'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_rounded, size: 24), label: 'TIENDA'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner_rounded, size: 24), label: 'ESCANEAR'),
          BottomNavigationBarItem(icon: Icon(Icons.people_rounded, size: 24), label: 'SOCIOS'),
        ],
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _getCardColor(),
        title: Text("Notificaciones", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
        content: Text("No hay notificaciones nuevas", style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cerrar", style: GoogleFonts.inter(color: _primaryRed)),
          ),
        ],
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
                      onPressed: () {
                        authVM.logout();
                        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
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
}

// Pantalla de inicio del Administrador
class AdminHomeScreen extends StatefulWidget {
  final bool isDarkMode;
  
  const AdminHomeScreen({Key? key, required this.isDarkMode}) : super(key: key);

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _softRed = const Color(0xFFFFE4E6);

  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => widget.isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GymViewModel>().cargarDatosIniciales();
    });
  }

  @override
  Widget build(BuildContext context) {
    final gymVM = context.watch<GymViewModel>();
    
    return RefreshIndicator(
      onRefresh: () => gymVM.cargarDatosIniciales(),
      color: _primaryRed,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildSectionTitle("ESTADÍSTICAS", Icons.trending_up_rounded),
            const SizedBox(height: 12),
            _buildStatsGrid(gymVM),
            const SizedBox(height: 24),
            _buildSectionTitle("ACCIONES RÁPIDAS", Icons.flash_on_rounded),
            const SizedBox(height: 12),
            _buildQuickActions(context),
            const SizedBox(height: 24),
            _buildSectionTitle("ASISTENCIAS HOY", Icons.qr_code_scanner_rounded),
            const SizedBox(height: 12),
            _buildAsistenciasHoy(gymVM),
            const SizedBox(height: 24),
            _buildSectionTitle("PRÓXIMO A VENCER", Icons.warning_rounded),
            const SizedBox(height: 12),
            _buildMembresiasPorVencer(gymVM),
            const SizedBox(height: 20),
          ],
        ),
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

  Widget _buildStatsGrid(GymViewModel gymVM) {
    final stats = [
      {'label': 'SOCIOS ACTIVOS', 'value': gymVM.totalSocios.toString(), 'icon': Icons.people_rounded},
      {'label': 'INGRESOS MES', 'value': '\$${gymVM.ingresosMes.toStringAsFixed(0)}', 'icon': Icons.attach_money_rounded},
      {'label': 'PRODUCTOS', 'value': gymVM.productos.length.toString(), 'icon': Icons.inventory_rounded},
      {'label': 'STOCK BAJO', 'value': gymVM.productosBajoStock.toString(), 'icon': Icons.warning_rounded},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: widget.isDarkMode
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF1C1C1E), const Color(0xFFBE123C).withOpacity(0.1)],
                  )
                : null,
            color: widget.isDarkMode ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _primaryRed.withOpacity(widget.isDarkMode ? 0.1 : 0.05),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
            border: widget.isDarkMode
                ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(stat['icon'] as IconData, color: _primaryRed, size: 28),
              const SizedBox(height: 10),
              Text(
                stat['value'] as String,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _getTextPrimaryColor(),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  stat['label'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: _getTextSecondaryColor(),
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {'icon': Icons.qr_code_scanner_rounded, 'label': 'ESCANEAR QR', 'page': 2},
      {'icon': Icons.people_rounded, 'label': 'SOCIOS', 'page': 3},
      {'icon': Icons.shopping_cart_rounded, 'label': 'TIENDA', 'page': 1},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: actions.map((action) {
        return GestureDetector(
          onTap: () {
            final dashboardState = context.findAncestorStateOfType<_AdminDashboardState>();
            if (dashboardState != null && mounted) {
              dashboardState._selectedIndex = action['page'] as int;
              dashboardState.setState(() {});
            }
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: widget.isDarkMode
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_primaryRed.withOpacity(0.2), const Color(0xFF1C1C1E)],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_softRed, Colors.white],
                        ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withOpacity(widget.isDarkMode ? 0.2 : 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                  border: widget.isDarkMode
                      ? Border.all(color: _primaryRed.withOpacity(0.3), width: 1)
                      : null,
                ),
                child: Icon(action['icon'] as IconData, color: _primaryRed, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                action['label'] as String,
                style: GoogleFonts.inter(
                  fontSize: 11,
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

  Widget _buildAsistenciasHoy(GymViewModel gymVM) {
    if (gymVM.asistenciasHoy.isEmpty) {
      return Container(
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
              'No hay asistencias registradas hoy',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: _getTextSecondaryColor(),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gymVM.asistenciasHoy.length,
      itemBuilder: (context, index) {
        final asistencia = gymVM.asistenciasHoy[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: widget.isDarkMode
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF1C1C1E), _primaryRed.withOpacity(0.05)],
                  )
                : null,
            color: widget.isDarkMode ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _primaryRed.withOpacity(widget.isDarkMode ? 0.1 : 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: widget.isDarkMode
                ? Border.all(color: _primaryRed.withOpacity(0.15), width: 1)
                : null,
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: _softRed,
                radius: 18,
                child: Icon(Icons.person_rounded, color: _primaryRed, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asistencia['nombre']?.toString() ?? 'Usuario',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _getTextPrimaryColor(),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      asistencia['tipo']?.toString() ?? 'Membresía',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: _getTextSecondaryColor(),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _formatTime(asistencia['fecha']),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMembresiasPorVencer(GymViewModel gymVM) {
    if (gymVM.membresiasPorVencer.isEmpty) {
      return Container(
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
            Icon(Icons.celebration_rounded, size: 50, color: Colors.green.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text(
              'No hay membresías por vencer',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: _getTextSecondaryColor(),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: gymVM.membresiasPorVencer.length,
      itemBuilder: (context, index) {
        final socio = gymVM.membresiasPorVencer[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: widget.isDarkMode
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF1C1C1E), Colors.orange.withOpacity(0.05)],
                  )
                : null,
            color: widget.isDarkMode ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(widget.isDarkMode ? 0.1 : 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: widget.isDarkMode
                ? Border.all(color: Colors.orange.withOpacity(0.2), width: 1)
                : null,
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.orange.withOpacity(0.15),
                radius: 18,
                child: Icon(Icons.warning_rounded, color: Colors.orange, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      socio['nombre']?.toString() ?? 'Socio',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _getTextPrimaryColor(),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      socio['email']?.toString() ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 10,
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
                    'Vence:',
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      color: _getTextSecondaryColor(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _formatDate(socio['membershipExpiry']),
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  String _formatDate(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.day}/${dateTime.month}';
    } catch (e) {
      return dateTimeStr;
    }
  }
}