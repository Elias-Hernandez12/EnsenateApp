import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';

enum TutorSection { perfiles, progreso }
class TutorPage extends StatefulWidget {
  TutorPage({Key? key}) : super(key: key);

  
  @override
  State<TutorPage> createState() => _TutorPageState();
}

class _TutorPageState extends State<TutorPage> {
  TutorSection _activeSection = TutorSection.perfiles;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // El botón de regreso es manejado automáticamente por Navigator
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Panel del Tutor', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Gestiona y supervisa el progreso', style: TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(LucideIcons.logOut, size: 20),
            label: const Text('Cerrar sesión'),
            onPressed: () {
              // Vuelve a la pantalla de inicio, eliminando todas las rutas anteriores.
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.black87),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSectionTabs(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _activeSection == TutorSection.perfiles
                  ? _PerfilesSection()
                  : _ProgresoSection(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTabs() {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          _buildTab(TutorSection.perfiles, LucideIcons.users, 'Gestionar Perfiles'),
          _buildTab(TutorSection.progreso, LucideIcons.trendingUp, 'Ver Progreso'),
        ],
      ),
    );
  }

  Widget _buildTab(TutorSection section, IconData icon, String text) {
    final bool isActive = _activeSection == section;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeSection = section),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? Colors.blue : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isActive ? Colors.blue : Colors.grey.shade600),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.blue : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SECCIÓN DE GESTIONAR PERFILES ---
class _PerfilesSection extends StatelessWidget {
  _PerfilesSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final studentProvider = Provider.of<StudentProvider>(context);
    final students = studentProvider.students;

    return Column(
      key: const ValueKey('perfiles'),
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Perfiles de estudiantes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                icon: const Icon(LucideIcons.userPlus, size: 18),
                label: const Text('Agregar'),
                onPressed: () {
                  if (students.length >= 5) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Has alcanzado el límite de 5 perfiles.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } else {
                    _showStudentDialog(context, studentProvider);
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: students.isEmpty
              ? const Center(child: Text('Aún no hay perfiles. ¡Agrega uno!'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return _buildStudentCard(context, student);
                  },
                ),
        ),
      ],
    );
  }

  void _showStudentDialog(BuildContext context, StudentProvider provider, {Student? student}) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return _StudentProfileDialog(
          student: student,
          onSave: (name, avatar, pin) {
            if (student == null) { // Agregando nuevo
              provider.addStudent(name, avatar, pin);
            } else { // Editando existente
              final updatedStudent = Student(
                id: student.id, name: name, avatarUrl: avatar, pin: pin,
                level: student.level, points: student.points,
                achievements: student.achievements, lastActive: student.lastActive,
              );
              provider.editStudent(updatedStudent);
            }
            Navigator.of(dialogContext).pop();
          },
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, StudentProvider provider, Student student) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar Perfil'),
          content: Text('¿Estás seguro de que quieres eliminar el perfil de ${student.name}? Esta acción no se puede deshacer.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancelar')),
            TextButton(onPressed: () {
              provider.deleteStudent(student.id);
              Navigator.of(dialogContext).pop();
            }, child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
          ],
        );
      },
    );
  }

  Widget _buildStudentCard(BuildContext context, Student student) {
    final provider = Provider.of<StudentProvider>(context, listen: false);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: student.avatarUrl.isNotEmpty ? AssetImage(student.avatarUrl) : null,
                  child: student.avatarUrl.isEmpty ? Text(student.name.split(" ").map((n) => n[0]).join("")) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Última actividad: ${student.lastActive}', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                IconButton(onPressed: () => _showStudentDialog(context, provider, student: student), icon: const Icon(LucideIcons.edit, size: 18, color: Colors.grey)),
                IconButton(onPressed: () => _showDeleteConfirmationDialog(context, provider, student), icon: const Icon(LucideIcons.trash2, color: Colors.red, size: 18)),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(label: 'Nivel', value: '${student.level}', color: Colors.blue),
                _StatItem(label: 'Puntos', value: '${student.points}', color: Colors.amber, icon: LucideIcons.star),
                _StatItem(label: 'Logros', value: '${student.achievements}', color: Colors.green, icon: LucideIcons.trophy),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// --- SECCIÓN DE VER PROGRESO ---
class _ProgresoSection extends StatefulWidget {
  _ProgresoSection({Key? key}) : super(key: key);

  @override
  State<_ProgresoSection> createState() => _ProgresoSectionState();
}

class _ProgresoSectionState extends State<_ProgresoSection> {
  Student? _selectedStudent;
  
  @override
  Widget build(BuildContext context) {
    final students = Provider.of<StudentProvider>(context).students;

    // Si no hay estudiante seleccionado y la lista no está vacía, selecciona el primero.
    if (_selectedStudent == null && students.isNotEmpty) {
      _selectedStudent = students.first;
    }

    if (students.isEmpty) {
      return const Center(child: Text('No hay estudiantes para mostrar progreso.'));
    }

    return Column(
      key: const ValueKey('progreso'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: const Text('Progreso del Estudiante', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        // Selector de estudiantes horizontal
        Scrollbar(
          thumbVisibility: true, // Hace la barra de scroll visible
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), // Espacio para la barra de scroll
            child: Row(
              children: students.map((student) {
                return _buildStudentSelectorItem(student, _selectedStudent?.id == student.id);
              }).toList(),
            ),
          ),
        ),
        // Estadísticas del estudiante seleccionado (con su propio scroll)
        Expanded(
          child: _selectedStudent == null
              ? const Center(child: Text('Selecciona un estudiante para ver su progreso.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildStatsContent(_selectedStudent!),
                ),
        ),
      ],
    );
  }

  Widget _buildStudentSelectorItem(Student student, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStudent = student;
        });
      },
      child: Container(
        width: 100, // Ancho fijo para cada item
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28, // Avatar más grande
              backgroundImage: AssetImage(student.avatarUrl),
            ),
            const SizedBox(height: 8),
            Text(
              student.name.split(' ').first, // Muestra solo el primer nombre
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsContent(Student student) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Estadísticas de ${student.name}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        // Tarjetas de resumen
        LayoutBuilder(
          builder: (context, constraints) {
            // Si la pantalla es demasiado estrecha para 3 tarjetas, las apila.
            bool useVerticalLayout = constraints.maxWidth < 450;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                SizedBox(
                  width: useVerticalLayout ? double.infinity : 120,
                  child: _buildStatSummaryCard(
                    icon: LucideIcons.checkCircle2,
                    value: '82',
                    label: 'Ejercicios semanales',
                    color: Colors.blue,
                  ),
                ),
                SizedBox(
                  width: useVerticalLayout ? double.infinity : 120,
                  child: _buildStatSummaryCard(
                    icon: LucideIcons.target,
                    value: '86%',
                    label: 'Promedio general',
                    color: Colors.orange,
                  ),
                ),
                SizedBox(
                  width: useVerticalLayout ? double.infinity : 120,
                  child: _buildStatSummaryCard(
                    icon: LucideIcons.calendar,
                    value: '5 días',
                    label: 'Racha consecutiva',
                    color: Colors.green,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        // Gráfico de precisión por operación
        _buildPerformanceChart(),
      ],
    );
  }

  Widget _buildStatSummaryCard({required IconData icon, required String value, required String label, required Color color}) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Icon(icon, size: 32, color: color),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceChart() {
    // Datos de ejemplo
    final performanceData = [
      {'operation': 'Suma', 'accuracy': 95, 'color': Colors.blue},
      {'operation': 'Resta', 'accuracy': 88, 'color': Colors.red},
      {'operation': 'Multiplicación', 'accuracy': 82, 'color': Colors.green},
      {'operation': 'División', 'accuracy': 78, 'color': Colors.orange},
    ];

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Precisión por Operación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...performanceData.map((data) {
              final operation = data['operation'] as String;
              final accuracy = data['accuracy'] as int;
              final color = data['color'] as Color;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    SizedBox(width: 100, child: Text(operation, style: const TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: accuracy / 100,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(6),
                        backgroundColor: color.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                    SizedBox(width: 60, child: Text('$accuracy%', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, color: color))),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

// --- DIÁLOGO PARA AGREGAR/EDITAR ESTUDIANTE ---
class _StudentProfileDialog extends StatefulWidget {
  final Student? student;
  final void Function(String name, String avatarUrl, String pin) onSave;
  const _StudentProfileDialog({Key? key, this.student, required this.onSave}) : super(key: key);

  @override
  __StudentProfileDialogState createState() => __StudentProfileDialogState();
}

class __StudentProfileDialogState extends State<_StudentProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _pinController;

  final List<String> _avatars = [
    'assets/avatars/avatar1.png',
    'assets/avatars/avatar2.png',
    'assets/avatars/avatar3.png',
    'assets/avatars/avatar4.png',
    'assets/avatars/avatar5.png',
  ];
  late String _selectedAvatar;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _pinController = TextEditingController(text: widget.student?.pin ?? '');
    _selectedAvatar = widget.student?.avatarUrl ?? _avatars.first;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.student == null ? 'Agregar nuevo perfil' : 'Editar perfil'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Elige un avatar:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: _avatars.map((avatar) {
                  final isSelected = _selectedAvatar == avatar;
                  return InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => setState(() => _selectedAvatar = avatar),
                    child: Container(
                      padding: const EdgeInsets.all(3), // Espacio para el borde
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage(avatar),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del niño'),
                validator: (v) => v!.isEmpty ? 'El nombre es requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pinController,
                decoration: const InputDecoration(labelText: 'PIN de 6 dígitos'),
                keyboardType: TextInputType.number,
                maxLength: 6,
                validator: (v) {
                  if (v!.isEmpty) return 'El PIN es requerido';
                  if (v.length != 6) return 'El PIN debe tener 6 dígitos';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onSave(
                _nameController.text,
                _selectedAvatar,
                _pinController.text,
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

// --- WIDGETS REUTILIZABLES ---
class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData? icon;

  const _StatItem({required this.label, required this.value, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            if (icon != null) Icon(icon, color: color, size: 20),
            if (icon != null) const SizedBox(width: 4),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}