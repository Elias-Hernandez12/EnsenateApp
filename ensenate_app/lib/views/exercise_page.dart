import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ExercisePage extends StatefulWidget {
  final String operation;
  final String level;

  const ExercisePage({Key? key, required this.operation, required this.level}) : super(key: key);

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  Timer? _timer;
  int _remainingTime = 15; // 15 segundos por pregunta
  double _progress = 1.0;
  int _score = 0;
  int _questionCount = 0;
  final int _totalQuestions = 10;

  String _problemText = '';
  int _correctAnswer = 0;
  List<int> _options = [];

  @override
  void initState() {
    super.initState();
    _generateNewProblem();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingTime = 15;
    _progress = 1.0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingTime > 0) {
        setState(() {
          _remainingTime--;
          _progress = _remainingTime / 15.0;
        });
      } else {
        _handleAnswer(isCorrect: false, selectedAnswer: -1); // Timeout
      }
    });
  }

  void _generateNewProblem() {
    final random = Random();
    int num1 = random.nextInt(10) + 1; // Números del 1 al 10
    int num2 = random.nextInt(10) + 1;

    // Ajustar dificultad (ejemplo simple)
    if (widget.level == 'Intermedio') {
      num1 = random.nextInt(50) + 10;
      num2 = random.nextInt(50) + 10;
    } else if (widget.level == 'Difícil') {
      num1 = random.nextInt(100) + 20;
      num2 = random.nextInt(100) + 20;
    }

    switch (widget.operation) {
      case 'Suma':
        _problemText = '$num1 + $num2 = ?';
        _correctAnswer = num1 + num2;
        break;
      case 'Resta':
        // Asegurar que el resultado no sea negativo
        if (num1 < num2) {
          final temp = num1;
          num1 = num2;
          num2 = temp;
        }
        _problemText = '$num1 - $num2 = ?';
        _correctAnswer = num1 - num2;
        break;
      // Añadir casos para Multiplicación y División aquí
      default:
        _problemText = '$num1 + $num2 = ?';
        _correctAnswer = num1 + num2;
    }

    // Generar opciones únicas usando un Set
    final Set<int> tempOptions = {_correctAnswer};
    while (tempOptions.length < 4) {
      // Genera una opción aleatoria cerca de la respuesta correcta
      int randomOption = _correctAnswer + random.nextInt(11) - 5; // Rango de -5 a +5
      tempOptions.add(randomOption);
    }
    _options = tempOptions.toList()..shuffle(); // Convertir a lista y barajar
    _questionCount++;
  }

  void _handleAnswer({required bool isCorrect, required int selectedAnswer}) {
    _timer?.cancel();
    if (isCorrect) {
      _score++;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(isCorrect ? '¡Correcto!' : '¡Oh, no!'),
        content: Text(isCorrect
            ? '¡Muy bien hecho!'
            : 'La respuesta correcta era $_correctAnswer.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (_questionCount < _totalQuestions) {
                setState(() {
                  _generateNewProblem();
                });
                _startTimer();
              } else {
                // Fin del juego
                _showFinalScore();
              }
            },
            child: const Text('Siguiente'),
          )
        ],
      ),
    );
  }

  void _showFinalScore() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('¡Juego Terminado!'),
        content: Text('Tu puntuación final es: $_score / $_totalQuestions'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Cierra diálogo final
              Navigator.of(context).pop(); // Vuelve a la página del niño
            },
            child: const Text('Volver al menú'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.operation),
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6.0),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.grey.shade300,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Puntuación y contador de preguntas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Puntuación: $_score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Pregunta: $_questionCount / $_totalQuestions', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),

            // Problema
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _problemText,
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
            ),
            const Spacer(),

            // Opciones
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 2.5,
              ),
              itemCount: _options.length,
              itemBuilder: (context, index) {
                final option = _options[index];
                return ElevatedButton(
                  onPressed: () => _handleAnswer(
                    isCorrect: option == _correctAnswer,
                    selectedAnswer: option,
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  child: Text('$option'),
                );
              },
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}