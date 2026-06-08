// lib/views/admin/asignar_rutina_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/gym_viewmodel.dart';
import '../../models/rutina_model.dart';

class AsignarRutinaView extends StatefulWidget {
  final Map<String, dynamic> socio;
  const AsignarRutinaView({Key? key, required this.socio}) : super(key: key);

  @override
  State<AsignarRutinaView> createState() => _AsignarRutinaViewState();
}

class _AsignarRutinaViewState extends State<AsignarRutinaView> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _nivelController = TextEditingController();
  final _duracionController = TextEditingController();
  
  List<Map<String, dynamic>> _ejercicios = [];
  bool _isLoading = false;
  bool _isDarkMode = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final Color _primaryRed = const Color(0xFFBE123C);
  final Color _secondaryRed = const Color(0xFF9F1239);
  final Color _darkRed = const Color(0xFF881337);
  final Color _softRed = const Color(0xFFFFE4E6);
  final Color _darkBackground = const Color(0xFF0A0A0A);
  final Color _darkCardColor = const Color(0xFF1C1C1E);
  final Color _darkSurfaceColor = const Color(0xFF2C2C2E);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nombreController.dispose();
    _descripcionController.dispose();
    _nivelController.dispose();
    _duracionController.dispose();
    super.dispose();
  }

  Color _getTextPrimaryColor() => _isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF111827);
  Color _getTextSecondaryColor() => _isDarkMode ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
  Color _getCardColor() => _isDarkMode ? _darkCardColor : Colors.white;
  Color _getBackgroundColor() => _isDarkMode ? _darkBackground : const Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoSocio(),
                const SizedBox(height: 20),
                _buildNombreField(),
                const SizedBox(height: 16),
                _buildDescripcionField(),
                const SizedBox(height: 16),
                _buildNivelField(),
                const SizedBox(height: 16),
                _buildDuracionField(),
                const SizedBox(height: 24),
                _buildEjerciciosSection(),
                const SizedBox(height: 24),
                _buildGuardarButton(),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Asignar Rutina',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          letterSpacing: -0.5,
        ),
      ),
      backgroundColor: _primaryRed,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: IconButton(
            icon: Icon(
              _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isDarkMode = !_isDarkMode;
              });
            },
          ),
        ),
      ],
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryRed, _secondaryRed, _darkRed],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSocio() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isDarkMode 
              ? [const Color(0xFF1C1C1E), _primaryRed.withOpacity(0.2)]
              : [_softRed, _softRed.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isDarkMode ? _primaryRed.withOpacity(0.2) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryRed, _secondaryRed],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Asignando rutina a:',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _getTextSecondaryColor(),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.socio['nombre']?.toString() ?? 'Socio',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _getTextPrimaryColor(),
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  widget.socio['email']?.toString() ?? '',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _getTextSecondaryColor(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNombreField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _nombreController,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Nombre de la rutina',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Ej: Rutina de Fuerza',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.fitness_center_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ingresa un nombre';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDescripcionField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _descripcionController,
        maxLines: 3,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Descripción',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Describe los objetivos de la rutina',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.description_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ingresa una descripción';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildNivelField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Nivel',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          prefixIcon: Icon(Icons.trending_up_rounded, color: _primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        value: _nivelController.text.isEmpty ? null : _nivelController.text,
        dropdownColor: _getCardColor(),
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        items: [
          DropdownMenuItem(value: 'Principiante', child: Text('Principiante', style: GoogleFonts.inter())),
          DropdownMenuItem(value: 'Intermedio', child: Text('Intermedio', style: GoogleFonts.inter())),
          DropdownMenuItem(value: 'Avanzado', child: Text('Avanzado', style: GoogleFonts.inter())),
        ],
        onChanged: (value) {
          setState(() {
            _nivelController.text = value!;
          });
        },
        validator: (value) {
          if (value == null) {
            return 'Selecciona un nivel';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDuracionField() {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _duracionController,
        keyboardType: TextInputType.number,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: 'Duración (minutos)',
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: 'Ej: 45',
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(Icons.timer_rounded, color: _primaryRed),
          suffixText: 'min',
          suffixStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: _getCardColor(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ingresa la duración';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildEjerciciosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_primaryRed, _secondaryRed],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'EJERCICIOS',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _getTextPrimaryColor(),
                    letterSpacing: 1,
                  ),
                ),
              ],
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
                  onTap: _agregarEjercicio,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          'Agregar',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_ejercicios.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _primaryRed.withOpacity(0.15)),
            ),
            child: Column(
              children: [
                Icon(Icons.fitness_center_rounded, size: 50, color: _getTextSecondaryColor().withOpacity(0.5)),
                const SizedBox(height: 10),
                Text(
                  'No hay ejercicios agregados',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: _getTextSecondaryColor(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Toca el botón "+" para agregar',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _getTextSecondaryColor().withOpacity(0.7),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _ejercicios.length,
            itemBuilder: (context, index) {
              final ejercicio = _ejercicios[index];
              return TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 200 + (index * 50)),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(20 * (1 - value), 0),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _isDarkMode 
                          ? [const Color(0xFF2C2C2C), const Color(0xFF252525)]
                          : [_softRed, _softRed.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _primaryRed.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_primaryRed, _secondaryRed],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: _primaryRed.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ejercicio['nombre'],
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _getTextPrimaryColor(),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 10,
                              children: [
                                _buildChip(
                                  Icons.repeat_rounded,
                                  '${ejercicio['series']} series',
                                ),
                                _buildChip(
                                  Icons.fitness_center_rounded,
                                  '${ejercicio['repeticiones']} reps',
                                ),
                                if (ejercicio['descanso'] != null)
                                  _buildChip(
                                    Icons.timer_outlined,
                                    ejercicio['descanso'],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.delete_rounded, color: Colors.red, size: 20),
                          onPressed: () {
                            setState(() {
                              _ejercicios.removeAt(index);
                            });
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _primaryRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: _primaryRed),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: _primaryRed,
            ),
          ),
        ],
      ),
    );
  }

  void _agregarEjercicio() {
    _mostrarDialogEjercicio(null);
  }

  void _mostrarDialogEjercicio(int? index) {
    final nombreController = TextEditingController();
    final seriesController = TextEditingController();
    final repeticionesController = TextEditingController();
    final descansoController = TextEditingController();

    if (index != null) {
      final ejercicio = _ejercicios[index];
      nombreController.text = ejercicio['nombre'];
      seriesController.text = ejercicio['series'].toString();
      repeticionesController.text = ejercicio['repeticiones'].toString();
      descansoController.text = ejercicio['descanso'] ?? '';
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: _getCardColor(),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                index == null ? 'Agregar Ejercicio' : 'Editar Ejercicio',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _primaryRed,
                ),
              ),
              const SizedBox(height: 16),
              _buildDialogTextField(
                controller: nombreController,
                label: 'Nombre del ejercicio',
                hint: 'Ej: Press de banca',
                icon: Icons.fitness_center_rounded,
              ),
              const SizedBox(height: 12),
              _buildDialogTextField(
                controller: seriesController,
                label: 'Series',
                hint: 'Ej: 3',
                icon: Icons.repeat_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildDialogTextField(
                controller: repeticionesController,
                label: 'Repeticiones',
                hint: 'Ej: 12',
                icon: Icons.fitness_center_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildDialogTextField(
                controller: descansoController,
                label: 'Descanso (opcional)',
                hint: 'Ej: 60 segundos',
                icon: Icons.timer_outlined,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: _primaryRed.withOpacity(0.3)),
                        ),
                      ),
                      child: Text(
                        'Cancelar',
                        style: GoogleFonts.inter(
                          color: _getTextSecondaryColor(),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_primaryRed, _secondaryRed],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          if (nombreController.text.isNotEmpty &&
                              seriesController.text.isNotEmpty &&
                              repeticionesController.text.isNotEmpty) {
                            
                            final nuevoEjercicio = {
                              'nombre': nombreController.text,
                              'series': int.parse(seriesController.text),
                              'repeticiones': int.parse(repeticionesController.text),
                              'descanso': descansoController.text.isNotEmpty ? descansoController.text : null,
                            };

                            setState(() {
                              if (index != null) {
                                _ejercicios[index] = nuevoEjercicio;
                              } else {
                                _ejercicios.add(nuevoEjercicio);
                              }
                            });
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Completa todos los campos'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Guardar',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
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

  Widget _buildDialogTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _isDarkMode ? _darkSurfaceColor : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _primaryRed.withOpacity(0.15)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: GoogleFonts.inter(color: _getTextPrimaryColor()),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(color: _getTextSecondaryColor()),
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: _getTextSecondaryColor().withOpacity(0.5)),
          prefixIcon: Icon(icon, color: _primaryRed, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildGuardarButton() {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_primaryRed, _secondaryRed, _darkRed],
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
        onPressed: _isLoading ? null : _guardarRutina,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: _isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.save_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'ASIGNAR RUTINA',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _guardarRutina() async {
    if (_formKey.currentState!.validate()) {
      if (_ejercicios.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agrega al menos un ejercicio'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      final gymVM = context.read<GymViewModel>();
      
      final rutina = RutinaModel(
        nombre: _nombreController.text,
        descripcion: _descripcionController.text,
        nivel: _nivelController.text,
        duracion: int.parse(_duracionController.text),
        assignedToUserId: widget.socio['id'].toString(),
        fechaAsignacion: DateTime.now(),
      );

      await gymVM.agregarRutina(rutina, _ejercicios);

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Rutina asignada correctamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true);
      }
    }
  }
}