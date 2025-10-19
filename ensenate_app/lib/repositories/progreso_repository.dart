import '../models/progreso_materia.dart';

class ProgresoRepository {
  // Simulación de una base de datos en memoria
  final List<ProgresoMateria> _progresoDb = [];

  Future<List<ProgresoMateria>> getProgresoByEstudiante(int estudianteId) async {
    // Simula una llamada asíncrona
    await Future.delayed(const Duration(milliseconds: 100));
    return _progresoDb
        .where((progreso) => progreso.estudianteId == estudianteId)
        .toList();
  }

  Future<void> insertProgreso(ProgresoMateria progreso) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _progresoDb.add(progreso);
  }

  // Podrías agregar métodos de update y delete aquí si fueran necesarios
}