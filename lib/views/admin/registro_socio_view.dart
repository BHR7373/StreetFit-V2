import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/gym_viewmodel.dart';

class RegistroSocioView extends StatefulWidget {
  final Map<String, dynamic>? socioParaEditar;
  const RegistroSocioView({Key? key, this.socioParaEditar}) : super(key: key);

  @override
  State<RegistroSocioView> createState() => _RegistroSocioViewState();
}

class _RegistroSocioViewState extends State<RegistroSocioView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _montoController = TextEditingController();
  DateTime? _fechaVencimiento;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.socioParaEditar != null) {
      _isEditing = true;
      _cargarDatosParaEditar();
    }
  }

  void _cargarDatosParaEditar() {
    final socio = widget.socioParaEditar!;
    _nombreController.text = socio['nombre'] ?? '';
    _emailController.text = socio['email'] ?? '';
    _telefonoController.text = socio['telefono'] ?? '';
    _montoController.text = socio['montoMensual']?.toString() ?? '1500';
    if (socio['membershipExpiry'] != null) {
      _fechaVencimiento = DateTime.parse(socio['membershipExpiry']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Socio' : 'Registrar Nuevo Socio'),
        backgroundColor: const Color(0xFFBE123C),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              _buildNombreField(),
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 16),
              if (!_isEditing) _buildPasswordField(),
              const SizedBox(height: 16),
              _buildTelefonoField(),
              const SizedBox(height: 16),
              _buildMontoField(),
              const SizedBox(height: 16),
              _buildFechaVencimiento(),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _guardarSocio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBE123C),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditing ? 'ACTUALIZAR SOCIO' : 'REGISTRAR SOCIO',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNombreField() {
    return TextFormField(
      controller: _nombreController,
      decoration: InputDecoration(
        labelText: 'Nombre completo',
        prefixIcon: const Icon(Icons.person),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Por favor ingresa el nombre';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Correo electrónico',
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Por favor ingresa el correo';
        }
        if (!value.contains('@')) {
          return 'Ingresa un correo válido';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Contraseña',
        prefixIcon: const Icon(Icons.lock),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Dejar en blanco para usar "user123" por defecto',
      ),
    );
  }

  Widget _buildTelefonoField() {
    return TextFormField(
      controller: _telefonoController,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        labelText: 'Teléfono',
        prefixIcon: const Icon(Icons.phone),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildMontoField() {
    return TextFormField(
      controller: _montoController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Monto mensual (MXN)',
        prefixIcon: const Icon(Icons.attach_money),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Por favor ingresa el monto';
        }
        return null;
      },
    );
  }

  Widget _buildFechaVencimiento() {
    return GestureDetector(
      onTap: () async {
        final fecha = await showDatePicker(
          context: context,
          initialDate: _fechaVencimiento ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (fecha != null) {
          setState(() {
            _fechaVencimiento = fecha;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFFBE123C)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _fechaVencimiento != null
                    ? 'Vencimiento: ${_fechaVencimiento!.day}/${_fechaVencimiento!.month}/${_fechaVencimiento!.year}'
                    : 'Seleccionar fecha de vencimiento',
                style: TextStyle(
                  color: _fechaVencimiento != null ? Colors.black : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardarSocio() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final gymVM = context.read<GymViewModel>();
      
      final socioData = {
        'nombre': _nombreController.text,
        'email': _emailController.text,
        'password': _passwordController.text.isNotEmpty ? _passwordController.text : 'user123',
        'telefono': _telefonoController.text,
        'montoMensual': double.parse(_montoController.text),
        'membershipExpiry': _fechaVencimiento?.toIso8601String(),
      };
      
      bool success;
      if (_isEditing) {
        socioData['id'] = widget.socioParaEditar!['id'];
        socioData['activo'] = true;
        success = await gymVM.actualizarSocio(socioData);
      } else {
        success = await gymVM.registrarSocio(socioData);
      }
      
      setState(() => _isLoading = false);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing 
                ? '✅ Socio actualizado correctamente' 
                : '✅ Socio registrado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Error al guardar el socio'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _telefonoController.dispose();
    _montoController.dispose();
    super.dispose();
  }
}