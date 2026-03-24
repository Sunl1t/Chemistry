import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../main.dart';
import 'task_detail_page.dart';

class TasksPage extends StatefulWidget {
  @override
  _TasksPageState createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String selectedCategory = 'OGE';
  Map<String, Set<String>> selectedOptions = {};

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return Center(child: CircularProgressIndicator(color: Colors.blue[300]));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Задания', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[400],
        elevation: 4,
        shadowColor: Colors.blue[200],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                child: DropdownButton<String>(
                  value: selectedCategory,
                  items: ['OGE', 'EGE']
                      .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, style: TextStyle(color: Colors.grey[800], fontSize: 16)),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                      selectedOptions.clear();
                    });
                  },
                  isExpanded: true,
                  dropdownColor: Colors.blue[50],
                  style: TextStyle(color: Colors.grey[800]),
                  underline: Container(height: 2, color: Colors.blue[400]),
                ),
              ),
            ),
          ),
          if (user.isAdmin)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AddTaskPage()),
                    );
                  },
                  icon: Icon(Icons.add, color: Colors.white),
                  label: Text('Добавить задание', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[300],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 4,
                  ),
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder(
              stream: Supabase.instance.client
                  .from('tasks')
                  .stream(primaryKey: ['id'])
                  .eq('category', selectedCategory),
              builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.blue[300]));
                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data![index];
                    final isSolved = user.solvedTasks.contains(doc['id'].toString());
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        color: isSolved ? Colors.green[100] : Colors.white,
                        child: ListTile(
                          leading: Icon(Icons.assignment, color: Colors.blue[400]),
                          title: Text(
                            'Задание ${index + 1}',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800]),
                          ),
                          subtitle: Text(
                            doc['text'],
                            style: TextStyle(color: Colors.grey[600]),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => TaskDetailPage(task: doc)),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Уравнения'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Задания'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
        ],
        currentIndex: 2,
        selectedItemColor: Colors.red[400],
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.blue[200],
        elevation: 8,
        onTap: (index) {
          if (index == 0) Navigator.pushNamed(context, '/home');
          if (index == 1) Navigator.pushNamed(context, '/equations');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}

class AddTaskPage extends StatefulWidget {
  @override
  _AddTaskPageState createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _textController = TextEditingController();
  final _answerController = TextEditingController();
  final _optionsController = TextEditingController();
  String type = 'text';
  String category = 'OGE';
  File? _image;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveTask() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Валидация полей
      if (_textController.text.isEmpty) {
        throw Exception('Текст задания не может быть пустым.');
      }
      if (_answerController.text.isEmpty) {
        throw Exception('Правильный ответ не может быть пустым.');
      }
      if (type != 'text' && _optionsController.text.isEmpty) {
        throw Exception('Варианты ответа не могут быть пустыми для типов single_choice или multiple_choice.');
      }

      // Проверка авторизации
      if (Supabase.instance.client.auth.currentUser == null) {
        throw Exception('Пользователь не авторизован.');
      }

      String? imageUrl;
      if (_image != null) {
        if (!await _image!.exists()) {
          throw Exception('Файл изображения не найден на устройстве.');
        }

        final fileSize = await _image!.length();
        if (fileSize > 5 * 1024 * 1024) {
          throw Exception('Размер изображения не должен превышать 5MB.');
        }

        final path = 'task_images/${DateTime.now().millisecondsSinceEpoch}.jpg';
        print('Uploading image to path: $path');

        final uploadResponse = await Supabase.instance.client.storage
            .from('tasks')
            .upload(path, _image!, fileOptions: const FileOptions(upsert: true));
        print('Upload response: $uploadResponse');

        if (uploadResponse.isEmpty) {
          throw Exception('Не удалось загрузить изображение в Supabase Storage.');
        }

        // Используем createSignedUrl вместо getPublicUrl, если бакет приватный
        imageUrl = await Supabase.instance.client.storage
            .from('tasks')
            .createSignedUrl(path, 60 * 60 * 24 * 365); // URL действителен 1 год
        print('Image URL: $imageUrl');

        if (imageUrl.isEmpty) {
          throw Exception('Не удалось получить URL загруженного изображения.');
        }
      }

      final correctAnswer = type == 'multiple_choice'
          ? _answerController.text.split(',').map((e) => e.trim()).toList()
          : _answerController.text;

      final taskData = {
        'text': _textController.text,
        'image_url': imageUrl ?? '',
        'type': type,
        'options': _optionsController.text.isEmpty
            ? []
            : _optionsController.text.split(',').map((e) => e.trim()).toList(),
        'correct_answer': correctAnswer,
        'category': category,
        'created_by': Supabase.instance.client.auth.currentUser!.id,
      };

      print('Inserting task with data: $taskData');

      final insertResponse = await Supabase.instance.client.from('tasks').insert(taskData);
      print('Insert response: $insertResponse');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Задание добавлено')),
      );

      Navigator.pop(context);
    } catch (e) {
      print('Error saving task: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Добавить задание', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[400],
        elevation: 4,
        shadowColor: Colors.blue[200],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 8,
            margin: EdgeInsets.all(20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      labelText: 'Текст задания',
                      prefixIcon: Icon(Icons.description, color: Colors.blue[400]),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _answerController,
                    decoration: InputDecoration(
                      labelText: type == 'multiple_choice'
                          ? 'Правильные ответы (через запятую)'
                          : 'Правильный ответ',
                      prefixIcon: Icon(Icons.check_circle, color: Colors.blue[400]),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  SizedBox(height: 12),
                  if (type != 'text')
                    TextField(
                      controller: _optionsController,
                      decoration: InputDecoration(
                        labelText: 'Варианты ответа (через запятую)',
                        prefixIcon: Icon(Icons.list, color: Colors.blue[400]),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  SizedBox(height: 12),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                      child: DropdownButton<String>(
                        value: type,
                        items: ['text', 'single_choice', 'multiple_choice']
                            .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e, style: TextStyle(color: Colors.grey[800], fontSize: 16)),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            type = value!;
                          });
                        },
                        isExpanded: true,
                        dropdownColor: Colors.blue[50],
                        style: TextStyle(color: Colors.grey[800]),
                        underline: Container(height: 2, color: Colors.blue[400]),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                      child: DropdownButton<String>(
                        value: category,
                        items: ['OGE', 'EGE']
                            .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e, style: TextStyle(color: Colors.grey[800], fontSize: 16)),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            category = value!;
                          });
                        },
                        isExpanded: true,
                        dropdownColor: Colors.blue[50],
                        style: TextStyle(color: Colors.grey[800]),
                        underline: Container(height: 2, color: Colors.blue[400]),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: Icon(Icons.image, color: Colors.white),
                      label: Text('Выбрать изображение', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[400],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 4,
                      ),
                    ),
                  ),
                  if (_image != null)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Image.file(_image!, height: 100),
                    ),
                  SizedBox(height: 12),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveTask,
                      icon: Icon(Icons.save, color: Colors.white),
                      label: Text('Сохранить', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[300],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}