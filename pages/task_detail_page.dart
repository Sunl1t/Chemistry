import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import '../main.dart';

class TaskDetailPage extends StatefulWidget {
  final Map<String, dynamic> task;

  TaskDetailPage({required this.task});

  @override
  _TaskDetailPageState createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  final _answerController = TextEditingController();
  String? _selectedOption;
  Set<String> _selectedOptions = {};

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final isSolved = user!.solvedTasks.contains(widget.task['id'].toString());

    return Scaffold(
      appBar: AppBar(
        title: Text('Задание', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[400],
        elevation: 4,
        shadowColor: Colors.blue[200],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[100]!, Colors.grey[100]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.task['text'], style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800])),
              if (widget.task['image_url'] != null && widget.task['image_url'].isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Image.network(widget.task['image_url'], height: MediaQuery.of(context).size.height * 0.52, // 30% от высоты экрана
                    fit: BoxFit.contain,),
                ),
              SizedBox(height: 10),
              if (isSolved) ...[
                Text('Задание уже решено!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ] else ...[
                if (widget.task['type'] == 'text')
                  TextField(
                    controller: _answerController,
                    decoration: InputDecoration(
                      labelText: 'Ответ',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      prefixIcon: Icon(Icons.edit, color: Colors.blue[400]),
                    ),
                    onSubmitted: (value) async {
                      if (value.trim() == widget.task['correct_answer'].toString().trim()) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Верно!')));
                        await Provider.of<UserProvider>(context, listen: false)
                            .updateSolvedTasks(widget.task['id']);
                        await Provider.of<UserProvider>(context, listen: false)
                            .updatePoints(user.points + 1);
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Неверно!')));
                      }
                    },
                  ),
                if (widget.task['type'] == 'single_choice')
                  Column(
                    children: (widget.task['options'] as List<dynamic>).map((option) {
                      return RadioListTile<String>(
                        title: Text(option.toString(), style: TextStyle(color: Colors.grey[800])),
                        value: option.toString(),
                        groupValue: _selectedOption,
                        activeColor: Colors.blue[400],
                        onChanged: (value) async {
                          setState(() {
                            _selectedOption = value;
                          });
                          if (value == widget.task['correct_answer'].toString()) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Верно!')));
                            await Provider.of<UserProvider>(context, listen: false)
                                .updateSolvedTasks(widget.task['id']);
                            await Provider.of<UserProvider>(context, listen: false)
                                .updatePoints(user.points + 1);
                            setState(() {});
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Неверно!')));
                          }
                        },
                      );
                    }).toList(),
                  ),
                if (widget.task['type'] == 'multiple_choice')
                  Column(
                    children: [
                      ...((widget.task['options'] as List<dynamic>).map((option) {
                        return CheckboxListTile(
                          title: Text(option.toString(), style: TextStyle(color: Colors.grey[800])),
                          value: _selectedOptions.contains(option.toString()),
                          activeColor: Colors.blue[400],
                          onChanged: (value) {
                            setState(() {
                              if (value!) {
                                _selectedOptions.add(option.toString());
                              } else {
                                _selectedOptions.remove(option.toString());
                              }
                            });
                          },
                        );
                      }).toList()),
                      ElevatedButton(
                        onPressed: () async {
                          final userSelectedOptions = _selectedOptions.map((e) => e.trim()).toList()..sort();
                          final correctAnswers = widget.task['correct_answer'] is String
                              ? (widget.task['correct_answer'] as String)
                              .split(',')
                              .map((e) => e.trim())
                              .toList()
                              : List<String>.from(widget.task['correct_answer']).map((e) => e.toString().trim()).toList();
                          correctAnswers.sort();

                          print('User selected: $userSelectedOptions');
                          print('Correct answers: $correctAnswers');

                          if (ListEquality().equals(userSelectedOptions, correctAnswers)) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Верно!')));
                            await Provider.of<UserProvider>(context, listen: false)
                                .updateSolvedTasks(widget.task['id']);
                            await Provider.of<UserProvider>(context, listen: false)
                                .updatePoints(user.points + 1);
                            setState(() {});
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Неверно!')));
                          }
                        },
                        child: Text('Проверить', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[300],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}