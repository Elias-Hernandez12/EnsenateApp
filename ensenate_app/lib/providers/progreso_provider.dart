import 'package:flutter/material.dart';
import '../models/progreso_materia.dart';
import '../repositories/progreso_repository.dart';

class ProgresoProvider with ChangeNotifier {
  final ProgresoRepository _repository = ProgresoRepository();
  List<ProgresoMateria> _progreso = [];
  bool _isLoading = false;

  List<ProgresoMateria> get progreso => _progreso;
  bool get isLoading => _isLoading;

  Future<void> fetchProgreso(int estudianteId) async {
    _isLoading = true;
    notifyListeners();

    _progreso = await _repository.getProgresoByEstudiante(estudianteId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> registrarProgreso(int estudianteId, String materia) async {
    final nuevoProgreso = ProgresoMateria(
      estudianteId: estudianteId,
      materia: materia,
      ejerciciosResueltos: 10, // Valor de ejemplo
      ejerciciosCorrectos: 8, // Valor de ejemplo
      porcentajeCompletado: 80, // Valor de ejemplo
      ultimaActualizacion: DateTime.now(),
    );

    await _repository.insertProgreso(nuevoProgreso);
    // Vuelve a cargar el progreso para reflejar los cambios
    await fetchProgreso(estudianteId);
  }
}