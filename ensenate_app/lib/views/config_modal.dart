import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ConfigModal extends StatefulWidget {
  final VoidCallback onClose;

  const ConfigModal({Key? key, required this.onClose}) : super(key: key);

  @override
  State<ConfigModal> createState() => _ConfigModalState();
}

class _ConfigModalState extends State<ConfigModal> {
  double _volume = 70;
  String _language = 'es';
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Center(
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600), // Ancho máximo para web
            padding: const EdgeInsets.all(24),
            child: DefaultTabController(
              length: 3,
              child: _buildContent(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Configuración',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: widget.onClose,
            ),
          ],
        ),
        const Text('Personaliza tu experiencia en ENSÉÑATE'),
        const SizedBox(height: 16),

        // TabBar
        const TabBar(
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.black54,
          indicatorColor: Colors.blue,
          tabs: [
            Tab(text: 'General'),
            Tab(text: 'Soporte'),
            Tab(text: 'Información'),
          ],
        ),

        // TabBarView
        Flexible(
          child: SizedBox(
            height: 400, // Altura máxima para el contenido
            child: TabBarView(
              children: [
                _buildGeneralTab(),
                _buildSoporteTab(),
                _buildInfoTab(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGeneralTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Idioma
          const Row(children: [
            Icon(LucideIcons.globe, size: 20, color: Colors.blue),
            SizedBox(width: 8),
            Text('Idioma',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _language,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'es', child: Text('Español')),
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'fr', child: Text('Français')),
              DropdownMenuItem(value: 'pt', child: Text('Português')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _language = val);
            },
          ),
          const SizedBox(height: 24),

          // Volumen
          Row(children: [
            const Icon(LucideIcons.volume2, size: 20, color: Colors.blue),
            const SizedBox(width: 8),
            Text('Volumen: ${_volume.toInt()}%',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          Slider(
            value: _volume,
            min: 0,
            max: 100,
            divisions: 100,
            label: _volume.round().toString(),
            onChanged: (val) => setState(() => _volume = val),
          ),
          const Text(
            'Ajusta el volumen de los sonidos y efectos de la aplicación',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSoporteTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Icon(LucideIcons.messageSquare, size: 20, color: Colors.blue),
              SizedBox(width: 8),
              Text('Reportar un problema',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Nombre', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'El nombre es requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v!.isEmpty ? 'El email es requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                  labelText: 'Descripción del problema',
                  border: OutlineInputBorder()),
              maxLines: 4,
              validator: (v) =>
                  v!.isEmpty ? 'La descripción es requerida' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  // Lógica para enviar el formulario
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Reporte enviado con éxito.')));
                  widget.onClose();
                }
              },
              child: const Text('Enviar reporte'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(LucideIcons.info, size: 20, color: Colors.blue),
            SizedBox(width: 8),
            Text('Acerca de ENSÉÑATE',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          _buildInfoCard('Versión', '1.0.0'),
          _buildInfoCard('Descripción',
              'ENSÉÑATE es una aplicación educativa diseñada para ayudar a niños de primaria a desarrollar habilidades matemáticas básicas de forma interactiva y divertida.'),
          _buildInfoCard(
              'Características',
              '• Ejercicios de suma, resta, etc.\n'
              '• Niveles de dificultad adaptables\n'
              '• Sistema de logros y recompensas\n'
              '• Seguimiento de progreso para tutores'),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Card(
      elevation: 0,
      color: Colors.grey.shade100,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(content, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
