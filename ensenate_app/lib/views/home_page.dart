import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'nino_page.dart';
import 'tutor_login_page.dart';
import 'student_selection_page.dart';
import 'config_modal.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final students = studentProvider.students;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.withOpacity(0.2),
                  Colors.white,
                  Colors.orange.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Logo y título
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,                          children: const [
                            Icon(Icons.auto_awesome,
                                size: 48, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'ENSÉÑATE',
                              style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.auto_awesome,
                                size: 48, color: Colors.blue),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Aprende matemáticas de forma divertida',
                          style: TextStyle(fontSize: 20, color: Colors.black54),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),

                    // Opciones de acceso
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Si la pantalla es ancha (web), usa una fila. Si es estrecha (móvil), usa una columna.
                        bool isWide = constraints.maxWidth > 650;
                        return isWide
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: _buildRoleCards(context, students, isWide: true),
                              )
                            : Column(
                                children: _buildRoleCards(context, students, isWide: false),
                              );
                      },
                    ),
                    const SizedBox(height: 32),
                    // Footer
                    const Text(
                      'Desarrolla habilidades matemáticas básicas de forma interactiva',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Botón de configuración flotante
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'settings_button', // Evita conflictos si hay otros FABs
              backgroundColor: Colors.white.withOpacity(0.8),
              elevation: 2,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => ConfigModal(onClose: () => Navigator.of(context).pop()),
                );
              },
              child: const Icon(Icons.settings, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRoleCards(BuildContext context, List<Student> students, {required bool isWide}) {
    final cardWidth = isWide ? 300.0 : double.infinity;

    final ninoCard = SizedBox(
      width: cardWidth,
      height: 420, // Re-introducimos una altura fija para la tarjeta
      child: _RoleCard(
        icon: LucideIcons.baby,
        title: 'Soy un niño',
        description: 'Accede a tus ejercicios, juegos y logros',
        buttonText: '¡Empezar a aprender!',
        color: Colors.blue,
        onPressed: () {
          if (students.isEmpty) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('No hay perfiles'),
                content: const Text('Aún no se han creado perfiles de niño. Pídele a tu tutor que cree uno.'),
                actions: [
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Entendido')),
                ],
              ),
            );
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentSelectionPage()));
          }
        },
      ),
    );

    final tutorCard = SizedBox(
      width: cardWidth,
      height: 420, // Re-introducimos una altura fija para la tarjeta
      child: _RoleCard(
        icon: LucideIcons.users,
        title: 'Soy tutor/padre',
        description: 'Gestiona perfiles y supervisa el progreso',
        buttonText: 'Acceder al panel',
        color: Colors.green,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TutorLoginPage())),
      ),
    );

    return isWide ? [ninoCard, const SizedBox(width: 24), tutorCard] : [ninoCard, const SizedBox(height: 24), tutorCard];
  }
}

/// Widget reutilizable para las tarjetas de selección de rol (Niño/Tutor)
class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String buttonText;
  final Color color;
  final VoidCallback onPressed;

  const _RoleCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.color,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Contenido superior (icono y textos)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: color),
            ),
            const SizedBox(height: 30),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
              child: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}
