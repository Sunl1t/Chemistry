import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'equation_detail_page.dart';

class EquationsPage extends StatefulWidget {
  @override
  _EquationsPageState createState() => _EquationsPageState();
}

class _EquationsPageState extends State<EquationsPage> {
  String selectedDifficulty = 'easy';

  String formatEquation(String equation) {
    // Простое форматирование: заменяем -> на → и нижние индексы на текст
    String formatted = equation.replaceAll('->', '→');
    formatted = formatted.replaceAllMapped(RegExp(r'([A-Z]+)(\d+)'), (match) {
      return '${match.group(1)}${match.group(2)}'; // Например, H₂ → H2
    });
    return formatted;
  }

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
        title: Text('Химические уравнения', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: DropdownButton<String>(
                    value: selectedDifficulty,
                    items: ['easy', 'medium', 'hard']
                        .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e, style: TextStyle(color: Colors.grey[800], fontSize: 16)),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDifficulty = value!;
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
                        MaterialPageRoute(builder: (context) => AddEquationPage()),
                      );
                    },
                    icon: Icon(Icons.add, color: Colors.white),
                    label: Text('Добавить уравнение', style: TextStyle(fontSize: 16)),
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
                    .from('equations')
                    .stream(primaryKey: ['id'])
                    .eq('difficulty', selectedDifficulty),
                builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.blue[300]));
                  return ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final doc = snapshot.data![index];
                      final isSolved = user.solvedEquations.contains(doc['id'].toString());
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          color: isSolved ? Colors.green[100] : Colors.white,
                          child: ListTile(
                            leading: Icon(Icons.science, color: Colors.blue[400]),
                            title: Text('Уравнение ${index + 1}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[800])),
                            subtitle: Text(
                              formatEquation(doc['equation']),
                              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => EquationDetailPage(equation: doc)),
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
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Уравнения'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Задания'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
        ],
        currentIndex: 1,
        selectedItemColor: Colors.red[400],
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.blue[200],
        elevation: 8,
        onTap: (index) {
          if (index == 0) Navigator.pushNamed(context, '/home');
          if (index == 2) Navigator.pushNamed(context, '/tasks');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}

class AddEquationPage extends StatefulWidget {
  @override
  _AddEquationPageState createState() => _AddEquationPageState();
}

class _AddEquationPageState extends State<AddEquationPage> {
  final _equationController = TextEditingController();
  final _coefficientsController = TextEditingController();
  String difficulty = 'easy';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Добавить уравнение', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        child: Center(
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
                    controller: _equationController,
                    decoration: InputDecoration(
                      labelText: 'Уравнение (например, H₂ + O₂ → H₂O)',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      prefixIcon: Icon(Icons.science, color: Colors.blue[400]),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _coefficientsController,
                    decoration: InputDecoration(
                      labelText: 'Коэффициенты (через запятую)',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      prefixIcon: Icon(Icons.numbers, color: Colors.blue[400]),
                    ),
                  ),
                  SizedBox(height: 12),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                      child: DropdownButton<String>(
                        value: difficulty,
                        items: ['easy', 'medium', 'hard']
                            .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e, style: TextStyle(color: Colors.grey[800], fontSize: 16)),
                        ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            difficulty = value!;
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
                      onPressed: () async {
                        try {
                          await Supabase.instance.client.from('equations').insert({
                            'equation': _equationController.text,
                            'correct_coefficients': _coefficientsController.text.split(',').map((e) => e.trim()).toList(),
                            'difficulty': difficulty,
                            'created_by': Supabase.instance.client.auth.currentUser!.id,
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Уравнение добавлено')));
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
                        }
                      },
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

