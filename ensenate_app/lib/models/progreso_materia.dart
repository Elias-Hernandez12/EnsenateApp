class ProgresoMateria {
  final int estudianteId;
  final String materia;
  final int ejerciciosResueltos;
  final int ejerciciosCorrectos;
  final int porcentajeCompletado;
  final DateTime ultimaActualizacion;

  ProgresoMateria({
    required this.estudianteId,
    required this.materia,
    required this.ejerciciosResueltos,
    required this.ejerciciosCorrectos,
    required this.porcentajeCompletado,
    required this.ultimaActualizacion,
  });
}