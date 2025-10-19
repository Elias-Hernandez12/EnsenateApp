import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/student_model.dart';
import 'exercise_page.dart';

class NinoPage extends StatefulWidget {
  final Student student;
  const NinoPage({Key? key, required this.student}) : super(key: key);

  @override
  _NinoPageState createState() => _NinoPageState();
}

class _NinoPageState extends State<NinoPage> {
  int _selectedIndex = 0;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _InicioSection(onNavigateToEjercicios: () => _onItemTapped(1)), // Navega a Ejercicios (índice 1)
          _EjerciciosSection(onNavigateToNiveles: () => _onItemTapped(2)), // Navega a Niveles (índice 2)
          const _NivelesSection(),
          const _LogrosSection(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.bookOpen),
            label: 'Ejercicios',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.graduationCap),
            label: 'Niveles',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.award),
            label: 'Logros',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey.shade600,
        onTap: _onItemTapped,
      ),
    );
  }

  // Header con el perfil del niño
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false, // Oculta el botón de regreso
      toolbarHeight: 80,
      title: Row(
        children: [
          CircleAvatar(
            radius: 25,            backgroundImage:
                AssetImage(widget.student.avatarUrl),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('¡Hola, ${widget.student.name}!',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Row(
                children: [
                  Icon(LucideIcons.sparkles, color: Colors.amber, size: 16),
                  SizedBox(width: 4),
                  Text('Nivel ${widget.student.level} - Explorador',
                      style: TextStyle(fontSize: 14, color: Colors.black54)),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        _buildStatChip(LucideIcons.star, widget.student.points.toString(), Colors.amber),
        const SizedBox(width: 8),
        _buildStatChip(LucideIcons.trophy, widget.student.achievements.toString(), Colors.green),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(LucideIcons.logOut, color: Colors.black54),
          tooltip: 'Cerrar sesión',
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildStatChip(IconData icon, String value, Color color) {
    return Chip(
      avatar: Icon(icon, color: color, size: 18),
      label: Text(value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      backgroundColor: color.withOpacity(0.1),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}

// --- SECCIÓN DE INICIO ---
class _InicioSection extends StatelessWidget {
  final VoidCallback onNavigateToEjercicios;
  const _InicioSection({Key? key, required this.onNavigateToEjercicios}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text('ENSÉÑATE',
              style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: Colors.blue)),
          const Text('¡Aprende matemáticas jugando!',
              style: TextStyle(fontSize: 18, color: Colors.black54)),
          const SizedBox(height: 24),
          _buildProgressCard(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard('156', 'Ejercicios completados', Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('5', 'Días de racha', Colors.orange)),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(LucideIcons.sparkles, size: 28),
            label: const Text('¡Empezar a practicar!'),
            onPressed: onNavigateToEjercicios,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 60),
              textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tu progreso de hoy', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('7/10', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: 0.7, minHeight: 10, borderRadius: BorderRadius.circular(5)),
            const SizedBox(height: 8),
            const Text('¡Solo 3 más para completar tu meta diaria!', style: TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// --- SECCIÓN DE EJERCICIOS ---
class _EjerciciosSection extends StatelessWidget {
  final VoidCallback onNavigateToNiveles;
  const _EjerciciosSection({Key? key, required this.onNavigateToNiveles}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final operations = [
      {'name': 'Suma', 'icon': LucideIcons.plus, 'color': Colors.blue},
      {'name': 'Resta', 'icon': LucideIcons.minus, 'color': Colors.red},
      {'name': 'Multiplicación', 'icon': LucideIcons.x, 'color': Colors.green},
      {'name': 'División', 'icon': LucideIcons.divide, 'color': Colors.orange},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Qué quieres practicar hoy?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            itemCount: operations.length,
            itemBuilder: (context, index) {
              final op = operations[index];
              return _buildOperationCard(
                name: op['name'] as String,
                icon: op['icon'] as IconData,
                color: op['color'] as Color,
                onTap: onNavigateToNiveles,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOperationCard({required String name, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// --- SECCIÓN DE NIVELES ---
class _NivelesSection extends StatelessWidget {
  const _NivelesSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final levels = [
      {'name': 'Fácil', 'stars': 1, 'color': Colors.green},
      {'name': 'Intermedio', 'stars': 2, 'color': Colors.orange},
      {'name': 'Difícil', 'stars': 3, 'color': Colors.red},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Elige un nivel', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...levels.map((level) => _buildLevelCard(
            context: context,
            name: level['name'] as String,
            stars: level['stars'] as int,
            color: level['color'] as Color,
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildLevelCard({required BuildContext context, required String name, required int stars, required Color color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // TODO: Guardar la operación seleccionada en la sección anterior.
          // Por ahora, se asume 'Suma'.
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExercisePage(operation: 'Suma', level: name),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              Row(
                children: List.generate(3, (index) {
                  return Icon(
                    index < stars ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 28,
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SECCIÓN DE LOGROS ---
class _LogrosSection extends StatelessWidget {
  const _LogrosSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tus logros y estadísticas', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildAchievementCard('¡Primera estrella!', LucideIcons.star, true),
          _buildAchievementCard('Racha de 5 días', LucideIcons.zap, true),
          _buildAchievementCard('Maestro de sumas', LucideIcons.trophy, false),
          _buildAchievementCard('100 ejercicios', LucideIcons.target, false),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(String name, IconData icon, bool earned) {
    return Card(
      elevation: 0,
      color: earned ? Colors.green.withOpacity(0.1) : Colors.grey.shade200,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: earned ? Colors.green : Colors.grey, size: 32),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: earned ? Colors.black : Colors.grey)),
        trailing: earned ? const Icon(Icons.check_circle, color: Colors.green) : null,
      ),
    );
  }
}
