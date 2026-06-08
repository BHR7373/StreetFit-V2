// lib/views/admin/admin_ventas_view.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/gym_viewmodel.dart';
import 'agregar_producto_view.dart';

class AdminVentasView extends StatefulWidget {
  final bool isDarkMode;
  
  const AdminVentasView({
    Key? key, 
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<AdminVentasView> createState() => _AdminVentasViewState();
}

class _AdminVentasViewState extends State<AdminVentasView> with SingleTickerProviderStateMixin {
  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  final Color _darkBackground = const Color(0xFF0A0A0A);
  final Color _darkCardColor = const Color(0xFF1C1C1E);
  
  List<Map<String, dynamic>> _productos = [];
  List<Map<String, dynamic>> _ventas = [];
  int _selectedTab = 0;
  late AnimationController _animationController;
  
  Color _getTextPrimaryColor() => widget.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => widget.isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => widget.isDarkMode ? _darkCardColor : Colors.white;
  Color _getBackgroundColor() => widget.isDarkMode ? _darkBackground : const Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _cargarProductos();
    _cargarVentas();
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

  Future<void> _cargarProductos() async {
    final gymVM = Provider.of<GymViewModel>(context, listen: false);
    await gymVM.cargarProductos();
    setState(() {
      // ✅ gymVM.productos YA ES una lista de Map<String, dynamic>
      _productos = List<Map<String, dynamic>>.from(gymVM.productos);
    });
  }

  void _cargarVentas() {
    _ventas = [
      {'producto': 'Mensualidad Premium', 'cliente': 'Carlos López', 'monto': 1500, 'fecha': 'Hoy', 'estado': 'Completado'},
      {'producto': 'Proteína Whey', 'cliente': 'Ana García', 'monto': 850, 'fecha': 'Ayer', 'estado': 'Completado'},
      {'producto': 'Mensualidad Básica', 'cliente': 'Pedro Ramírez', 'monto': 1200, 'fecha': 'Ayer', 'estado': 'Pendiente'},
    ];
  }

  void _agregarProducto() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AgregarProductoView()),
    );
    if (result == true) {
      await _cargarProductos();
      _mostrarMensaje('Producto agregado exitosamente');
    }
  }

  void _editarProducto(Map<String, dynamic> producto) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgregarProductoView(productoParaEditar: producto),
      ),
    );
    if (result == true) {
      await _cargarProductos();
      _mostrarMensaje('Producto actualizado exitosamente');
    }
  }

  void _eliminarProducto(Map<String, dynamic> producto) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: _getCardColor(),
        title: Text(
          'Eliminar Producto',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            color: _getTextPrimaryColor(),
          ),
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${producto['nombre']}"?',
          style: GoogleFonts.inter(color: _getTextSecondaryColor()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar', style: GoogleFonts.inter(color: _getTextSecondaryColor())),
          ),
          ElevatedButton(
            onPressed: () async {
              final gymVM = Provider.of<GymViewModel>(context, listen: false);
              final success = await gymVM.eliminarProducto(producto['id']);
              Navigator.pop(context);
              if (success) {
                await _cargarProductos();
                _mostrarMensaje('Producto eliminado exitosamente');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Eliminar', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            Expanded(
              child: _selectedTab == 0
                  ? _buildProductosList()
                  : _buildVentasList(),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton(
              onPressed: _agregarProducto,
              backgroundColor: _primaryRed,
              elevation: 4,
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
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
            child: const Icon(Icons.store_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TIENDA",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Gestión de productos",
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

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryRed.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: widget.isDarkMode
            ? Border.all(color: _primaryRed.withOpacity(0.2), width: 1)
            : null,
      ),
      child: Row(
        children: [
          _buildTabItem('PRODUCTOS', 0),
          _buildTabItem('VENTAS', 1),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_primaryRed, _secondaryRed],
                  )
                : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : _getTextSecondaryColor(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductosList() {
    if (_productos.isEmpty) {
      return Center(
        child: TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 400),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.scale(scale: value, child: child),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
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
                  Icons.inventory_rounded,
                  size: 50,
                  color: _primaryRed.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No hay productos agregados',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _getTextPrimaryColor(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Toca el botón + para agregar',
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

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _productos.length,
      itemBuilder: (context, index) {
        final producto = _productos[index];
        final bool bajoStock = (producto['stock'] ?? 0) < 5;
        
        return FadeTransition(
          opacity: _animationController,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_softRed, _softRed.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _primaryRed.withOpacity(0.2), width: 1),
                  ),
                  child: Icon(
                    Icons.inventory_rounded,
                    color: _primaryRed,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto['nombre'] ?? 'Sin nombre',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _getTextPrimaryColor(),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        producto['descripcion'] ?? 'Sin descripción',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: _getTextSecondaryColor(),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.attach_money_rounded,
                            '\$${producto['precio']}',
                            _primaryRed,
                          ),
                          const SizedBox(width: 8),
                          _buildInfoChip(
                            Icons.inventory_rounded,
                            'Stock: ${producto['stock']}',
                            bajoStock ? Colors.orange : Colors.green,
                          ),
                          if (producto['categoria'] != null) ...[
                            const SizedBox(width: 8),
                            _buildInfoChip(
                              Icons.category_rounded,
                              producto['categoria'],
                              Colors.blue,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: _primaryRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        onPressed: () => _editarProducto(producto),
                        icon: Icon(Icons.edit_rounded, color: _primaryRed, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        onPressed: () => _eliminarProducto(producto),
                        icon: Icon(Icons.delete_rounded, color: Colors.red, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVentasList() {
    if (_ventas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
                Icons.history_rounded,
                size: 50,
                color: _primaryRed.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No hay ventas registradas',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _getTextPrimaryColor(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Las ventas aparecerán aquí',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _getTextSecondaryColor(),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _ventas.length,
      itemBuilder: (context, index) {
        final venta = _ventas[index];
        final isCompleted = venta['estado'] == 'Completado';
        
        return FadeTransition(
          opacity: _animationController,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_softRed, _softRed.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _primaryRed.withOpacity(0.2), width: 1),
                  ),
                  child: Icon(
                    Icons.receipt_rounded,
                    color: _primaryRed,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venta['producto'],
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _getTextPrimaryColor(),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${venta['cliente']} • ${venta['fecha']}',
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
                      '\$${venta['monto']}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getTextPrimaryColor(),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (isCompleted ? Colors.green : Colors.orange).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        venta['estado'],
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isCompleted ? Colors.green : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}