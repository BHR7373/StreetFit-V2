import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/gym_viewmodel.dart';

class AdminRutinasView extends StatefulWidget {
  const AdminRutinasView({Key? key}) : super(key: key);

  @override
  State<AdminRutinasView> createState() => _AdminRutinasViewState();
}

class _AdminRutinasViewState extends State<AdminRutinasView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _nivelController = TextEditingController();
  final _duracionController = TextEditingController();
  
  List<Map<String, dynamic>> _ejercicios = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Rutinas'),
        backgroundColor: const Color(0xFFBE123C),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _mostrarDialogAgregarRutina,
          ),
        ],
      ),
      body: const Center(
        child: Text('Vista de gestión de rutinas'),
      ),
    );
  }

  void _mostrarDialogAgregarRutina() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Rutina'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: _descripcionController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                TextFormField(
                  controller: _nivelController,
                  decoration: const InputDecoration(labelText: 'Nivel'),
                ),
                TextFormField(
                  controller: _duracionController,
                  decoration: const InputDecoration(labelText: 'Duración (min)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                const Text('Ejercicios:'),
                ..._ejercicios.asMap().entries.map((entry) {
                  return ListTile(
                    title: Text(entry.value['nombre'] ?? 'Ejercicio ${entry.key + 1}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _ejercicios.removeAt(entry.key);
                        });
                      },
                    ),
                  );
                }),
                ElevatedButton(
                  onPressed: _agregarEjercicio,
                  child: const Text('Agregar Ejercicio'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _guardarRutina,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFBE123C)),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _agregarEjercicio() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Ejercicio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: TextEditingController(),
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: TextEditingController(),
              decoration: const InputDecoration(labelText: 'Series'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: TextEditingController(),
              decoration: const InputDecoration(labelText: 'Repeticiones'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              // Aquí iría la lógica para agregar ejercicio
              Navigator.pop(context);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _guardarRutina() async {
    if (_formKey.currentState!.validate()) {
      final gymVM = context.read<GymViewModel>();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rutina agregada correctamente')),
      );
    }
  }
}