class EjercicioRepository {
  // Simulación de una base de datos de ejercicios en memoria

  Future<int> getTotalEjerciciosByEstudiante(int estudianteId) async {
    // Simula una llamada asíncrona y devuelve un valor de ejemplo
    await Future.delayed(const Duration(milliseconds: 100));
    return 156; // Valor de ejemplo
  }

  Future<int> getEjerciciosCorrectosByEstudiante(int estudianteId) async {
    // Simula una llamada asíncrona y devuelve un valor de ejemplo
    await Future.delayed(const Duration(milliseconds: 100));
    return 140; // Valor de ejemplo
  }
}