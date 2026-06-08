// lib/views/admin/admin_socios_view.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/gym_viewmodel.dart';
import 'asignar_rutina_view.dart';

class AdminSociosView extends StatefulWidget {
  final bool isDarkMode;
  
  const AdminSociosView({
    Key? key, 
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<AdminSociosView> createState() => _AdminSociosViewState();
}

class _AdminSociosViewState extends State<AdminSociosView> with SingleTickerProviderStateMixin {
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  final Color _darkBackground = const Color(0xFF0A0A0A);
  final Color _darkCardColor = const Color(0xFF1C1C1E);
  final Color _darkSurfaceColor = const Color(0xFF2C2C2E);
  
  String _searchQuery = '';
  late AnimationController _animationController;
  
  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => widget.isDarkMode ? _darkCardColor : Colors.white;
  Color _getBackgroundColor() => widget.isDarkMode ? _darkBackground : const Color(0xFFF8F9FA);
  Color _getSurfaceColor() => widget.isDarkMode ? _darkSurfaceColor : Colors.grey[50]!;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gymVM = context.watch<GymViewModel>();
    
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: Column(
        children: [
          _buildHeader(gymVM),
          Expanded(
            child: gymVM.isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFBE123C)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Cargando socios...',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: _getTextSecondaryColor(),
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () => gymVM.cargarSocios(),
                    color: _primaryRed,
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        _buildStatsRow(gymVM),
                        const SizedBox(height: 16),
                        _buildSearchBar(),
                        const SizedBox(height: 16),
                        _buildSectionTitle(),
                        const SizedBox(height: 12),
                        ..._getSociosFiltrados(gymVM).map((socio) => _buildSocioCard(socio)),
                        if (_getSociosFiltrados(gymVM).isEmpty) _buildEmptyState(),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(GymViewModel gymVM) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.isDarkMode 
              ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
              : [_primaryRed, _secondaryRed, _darkRed],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
            ),
            child: const Icon(Icons.people_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GESTIÓN DE SOCIOS',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Administrar miembros',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${gymVM.socios.length}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _primaryRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(GymViewModel gymVM) {
    final activos = gymVM.socios.where((s) => s['activo'] == true).length;
    final inactivos = gymVM.socios.where((s) => s['activo'] == false).length;
    
    final stats = [
      {'label': 'ACTIVOS', 'value': '$activos', 'color': Colors.green},
      {'label': 'INACTIVOS', 'value': '$inactivos', 'color': Colors.red},
      {'label': 'TOTAL', 'value': '${gymVM.socios.length}', 'color': _primaryRed},
    ];
    
    return Row(
      children: stats.map((s) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: widget.isDarkMode
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF1C1C1E), _primaryRed.withOpacity(0.1)],
                  )
                : null,
            color: widget.isDarkMode ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _primaryRed.withOpacity(widget.isDarkMode ? 0.1 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: widget.isDarkMode
                ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
                : null,
          ),
          child: Column(
            children: [
              Text(
                s['value'] as String,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _getTextPrimaryColor(),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s['label'] as String,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: s['color'] as Color,
                ),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(widget.isDarkMode ? 0.1 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: widget.isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        style: GoogleFonts.inter(fontSize: 13, color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          hintText: 'Buscar socio por nombre o email...',
          hintStyle: GoogleFonts.inter(fontSize: 12, color: _getTextSecondaryColor()),
          prefixIcon: Icon(Icons.search_rounded, color: _primaryRed, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
      children: [
        Container(
          width: 3,
          height: 20,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryRed, _secondaryRed],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.list_rounded, color: _primaryRed, size: 16),
        const SizedBox(width: 8),
        Text(
          'LISTA DE SOCIOS',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _getTextPrimaryColor(),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getSociosFiltrados(GymViewModel gymVM) {
    final socios = gymVM.socios;
    if (_searchQuery.isEmpty) return socios;
    return socios.where((s) => 
      (s['nombre']?.toString() ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
      (s['email']?.toString() ?? '').toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  void _asignarRutina(Map<String, dynamic> socio) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AsignarRutinaView(socio: socio),
      ),
    );
    
    if (result == true && mounted) {
      final gymVM = context.read<GymViewModel>();
      await gymVM.cargarSocios();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Rutina asignada correctamente'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildSocioCard(Map<String, dynamic> socio) {
    final String nombre = socio['nombre']?.toString() ?? 'Sin nombre';
    final String email = socio['email']?.toString() ?? 'Sin email';
    final bool activo = socio['activo'] == true;
    final String rutinaAsignada = socio['rutinaAsignada']?.toString() ?? 'Sin rutina';
    final String membresia = socio['montoMensual'] != null ? 'Premium' : 'Básico';
    
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: widget.isDarkMode
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF1C1C1E), _primaryRed.withOpacity(0.08)],
                )
              : null,
          color: widget.isDarkMode ? null : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withOpacity(widget.isDarkMode ? 0.15 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
          border: widget.isDarkMode
              ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_softRed, _softRed.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _primaryRed.withOpacity(0.2), width: 1),
              ),
              child: Icon(Icons.person_rounded, color: _primaryRed, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nombre,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _getTextPrimaryColor(),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: activo 
                              ? Colors.green.withOpacity(0.15) 
                              : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: activo ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          activo ? 'Activo' : 'Inactivo',
                          style: GoogleFonts.inter(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: activo ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: _getTextSecondaryColor(),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _buildInfoChip(Icons.monetization_on_rounded, membresia, _primaryRed),
                      _buildInfoChip(Icons.fitness_center_rounded, rutinaAsignada, Colors.blue),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_primaryRed, _secondaryRed],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _asignarRutina(socio),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.fitness_center_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9, color: color),
          const SizedBox(width: 3),
          Text(
            label.length > 15 ? '${label.substring(0, 12)}...' : label,
            style: GoogleFonts.inter(
              fontSize: 8,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: value,
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 50),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_softRed, _softRed.withOpacity(0.5)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline,
                size: 50,
                color: _primaryRed.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron socios',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _getTextPrimaryColor(),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Prueba con otro término de búsqueda',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _getTextSecondaryColor(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}