import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'grade.dart';

void main() {
  // DatabaseHelper handles database init per platform, no FFI init here
  runApp(const StudentGradeBook());
}

class StudentGradeBook extends StatelessWidget {
  const StudentGradeBook({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Grade Book',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const GradeBookScreen(),
    );
  }
}

class GradeBookScreen extends StatefulWidget {
  const GradeBookScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _GradeBookScreenState createState() => _GradeBookScreenState();
}

class _GradeBookScreenState extends State<GradeBookScreen> {
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _marksController = TextEditingController();
  final _gradeController = TextEditingController();

  List<Grade> _grades = [];
  double _averageMarks = 0.0;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  void _loadGrades() async {
    try {
      final data = await DatabaseHelper.instance.getAllGrades();
      double total = 0;
      for (var g in data) {
        total += g.marks;
      }
      if (!mounted) return;
      setState(() {
        _grades = data;
        _averageMarks = data.isNotEmpty ? total / data.length : 0.0;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error loading grades: $e")),
      );
    }
  }

  void _addGrade() async {
    if (_nameController.text.isEmpty ||
        _subjectController.text.isEmpty ||
        _marksController.text.isEmpty ||
        _gradeController.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill all fields")),
      );
      return;
    }
    try {
      final newGrade = Grade(
        studentName: _nameController.text.trim(),
        subject: _subjectController.text.trim(),
        marks: double.tryParse(_marksController.text) ?? 0.0,
        grade: _gradeController.text.trim(),
      );

      await DatabaseHelper.instance.insertGrade(newGrade);
      if (!mounted) return;

      _clearFields();
      _loadGrades();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Grade added successfully!")),
      );
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error in _addGrade: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error adding grade: $e")),
      );
    }
  }

  void _clearFields() {
    _nameController.clear();
    _subjectController.clear();
    _marksController.clear();
    _gradeController.clear();
  }

  void _deleteGrade(int id) async {
    try {
      await DatabaseHelper.instance.deleteGrade(id);
      if (!mounted) return;
      _loadGrades();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🗑️ Grade deleted")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error deleting grade: $e")),
      );
    }
  }

  void _updateGrade(Grade grade) async {
    _nameController.text = grade.studentName;
    _subjectController.text = grade.subject;
    _marksController.text = grade.marks.toString();
    _gradeController.text = grade.grade;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Update Grade"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: "Subject")),
            TextField(
                controller: _marksController,
                decoration: const InputDecoration(labelText: "Marks")),
            TextField(
                controller: _gradeController,
                decoration: const InputDecoration(labelText: "Grade")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                final updatedGrade = Grade(
                  id: grade.id,
                  studentName: _nameController.text.trim(),
                  subject: _subjectController.text.trim(),
                  marks: double.tryParse(_marksController.text) ?? 0.0,
                  grade: _gradeController.text.trim(),
                );
                await DatabaseHelper.instance.updateGrade(updatedGrade);
                if (!mounted) return;
                _clearFields();
                Navigator.pop(context);
                _loadGrades();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✏️ Grade updated successfully!")),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("❌ Error updating grade: $e")),
                );
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📚 Student Grade Book")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Student Name")),
            TextField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: "Subject")),
            TextField(
                controller: _marksController,
                decoration: const InputDecoration(labelText: "Marks"),
                keyboardType: TextInputType.number),
            TextField(
                controller: _gradeController,
                decoration: const InputDecoration(labelText: "Grade")),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _addGrade, child: const Text("Add Grade")),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _grades.length,
                itemBuilder: (context, index) {
                  final grade = _grades[index];
                  return Card(
                    child: ListTile(
                      title: Text("${grade.studentName} - ${grade.subject}"),
                      subtitle:
                          Text("Marks: ${grade.marks} | Grade: ${grade.grade}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              onPressed: () => _updateGrade(grade),
                              icon:
                                  const Icon(Icons.edit, color: Colors.blue)),
                          IconButton(
                              onPressed: () => _deleteGrade(grade.id!),
                              icon:
                                  const Icon(Icons.delete, color: Colors.red)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(thickness: 1),
            Text(
              "📊 Average Marks: ${_averageMarks.toStringAsFixed(2)}",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal),
            ),
          ],
        ),
      ),
    );
  }
}