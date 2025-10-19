import 'package:flutter/material.dart';
import '../models/student_model.dart';

class StudentProvider with ChangeNotifier {
  final List<Student> _students = [];

  List<Student> get students => _students;

  void addStudent(String name, String avatarUrl, String pin) {
    final newId = _students.isEmpty ? 1 : _students.last.id + 1;
    _students.add(Student(
        id: newId,
        name: name,
        avatarUrl: avatarUrl,
        pin: pin,
        level: 1,
        points: 0,
        achievements: 0,
        lastActive: 'Recién añadido'));
    notifyListeners(); // Notifica a los widgets que escuchan para que se redibujen
  }

  void editStudent(Student updatedStudent) {
    final index = _students.indexWhere((student) => student.id == updatedStudent.id);
    if (index != -1) {
      _students[index] = updatedStudent;
      notifyListeners();
    }
  }

  void deleteStudent(int studentId) {
    _students.removeWhere((student) => student.id == studentId);
    notifyListeners();
  }
}