// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:collection/collection.dart';
// import '../main.dart';
//
// class EquationDetailPage extends StatefulWidget {
//   final Map<String, dynamic> equation;
//
//   EquationDetailPage({required this.equation});
//
//   @override
//   _EquationDetailPageState createState() => _EquationDetailPageState();
// }
//
// class _EquationDetailPageState extends State<EquationDetailPage> {
//   List<String> _parseEquation(String equation) {
//     final parts = equation.replaceAll(' ', '').split('->');
//     final reactants = parts[0].split('+');
//     final products = parts[1].split('+');
//     return [...reactants, '->', ...products];
//   }
//
//   List<TextEditingController> _coefficientControllers = [];
//
//   @override
//   void initState() {
//     super.initState();
//     final equationParts = _parseEquation(widget.equation['equation']);
//     _coefficientControllers = equationParts
//         .asMap()
//         .entries
//         .where((entry) => entry.value != '->')
//         .map((entry) => TextEditingController())
//         .toList();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final user = Provider.of<UserProvider>(context).user;
//     final isSolved = user!.solvedEquations.contains(widget.equation['id'].toString());
//     final equationParts = _parseEquation(widget.equation['equation']);
//     int controllerIndex = 0;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Уравнение', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.blue[400],
//         elevation: 4,
//         shadowColor: Colors.blue[200],
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.blue[100]!, Colors.grey[100]!],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Padding(
//           padding: EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               if (isSolved) ...[
//                 Text('Уравнение уже решено!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
//               ] else ...[
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: equationParts.map((part) {
//                     if (part == '->') {
//                       return Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 8.0),
//                         child: Text('→', style: TextStyle(fontSize: 18, color: Colors.grey[800])),
//                       );
//                     }
//                     final currentController = _coefficientControllers[controllerIndex];
//                     controllerIndex++;
//                     return Row(
//                       children: [
//                         SizedBox(
//                           width: 40,
//                           child: TextField(
//                             controller: currentController,
//                             decoration: InputDecoration(
//                               hintText: '1',
//                               filled: true,
//                               fillColor: Colors.grey[100],
//                               border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                               contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                             ),
//                             keyboardType: TextInputType.number,
//                             style: TextStyle(color: Colors.grey[800]),
//                           ),
//                         ),
//                         Padding(
//                           padding: EdgeInsets.symmetric(horizontal: 4.0),
//                           child: Text(part, style: TextStyle(fontSize: 18, color: Colors.grey[800])),
//                         ),
//                         if (equationParts.indexOf(part) < equationParts.length - 1 &&
//                             equationParts[equationParts.indexOf(part) + 1] != '->')
//                           Text('+', style: TextStyle(fontSize: 18, color: Colors.grey[800])),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//                 SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () async {
//                     final userCoefficients = _coefficientControllers
//                         .map((controller) => controller.text.isEmpty ? '1' : controller.text)
//                         .toList();
//                     final correctCoefficients = List<String>.from(widget.equation['correct_coefficients']);
//                     if (ListEquality().equals(userCoefficients, correctCoefficients)) {
//                       ScaffoldMessenger.of(context)
//                           .showSnackBar(SnackBar(content: Text('Верно!')));
//                       await Provider.of<UserProvider>(context, listen: false)
//                           .updateSolvedEquations(widget.equation['id']);
//                       await Provider.of<UserProvider>(context, listen: false)
//                           .updatePoints(user.points + 1);
//                       setState(() {});
//                     } else {
//                       ScaffoldMessenger.of(context)
//                           .showSnackBar(SnackBar(content: Text('Неверно!')));
//                     }
//                   },
//                   child: Text('Проверить', style: TextStyle(fontSize: 16)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red[300],
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                     elevation: 4,
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import '../main.dart';

class EquationDetailPage extends StatefulWidget {
  final Map<String, dynamic> equation;

  EquationDetailPage({required this.equation});

  @override
  _EquationDetailPageState createState() => _EquationDetailPageState();
}

class _EquationDetailPageState extends State<EquationDetailPage> {
  List<String> _parseEquation(String equation) {
    // Удаляем лишние пробелы и разбиваем по стрелке
    final parts = equation.replaceAll(' ', '').split('->');
    if (parts.length != 2) {
      throw ArgumentError('Некорректный формат уравнения: должно быть два члена, разделенных "->"');
    }
    final reactants = parts[0].split('+').where((s) => s.isNotEmpty).toList();
    final products = parts[1].split('+').where((s) => s.isNotEmpty).toList();
    return [...reactants, '->', ...products];
  }

  List<TextEditingController> _coefficientControllers = [];

  @override
  void initState() {
    super.initState();
    final equationParts = _parseEquation(widget.equation['equation']);
    _coefficientControllers = equationParts
        .asMap()
        .entries
        .where((entry) => entry.value != '->')
        .map((entry) => TextEditingController())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final isSolved = user!.solvedEquations.contains(widget.equation['id'].toString());
    final equationParts = _parseEquation(widget.equation['equation']);
    int controllerIndex = 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Уравнение', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              if (isSolved) ...[
                Text('Уравнение уже решено!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ] else ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8.0, // Горизонтальный отступ между элементами
                  runSpacing: 4.0, // Вертикальный отступ между строками
                  children: List.generate(equationParts.length, (index) {
                    final part = equationParts[index];
                    if (part == '->') {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text('→', style: TextStyle(fontSize: 18, color: Colors.grey[800])),
                      );
                    }
                    final currentController = _coefficientControllers[controllerIndex];
                    controllerIndex++;
                    // Определяем, нужно ли добавлять +
                    bool addPlus = index < equationParts.length - 1 &&
                        equationParts[index + 1] != '->' &&
                        index < equationParts.indexOf('->') - 1 ||
                        (index >= equationParts.indexOf('->') + 1 && index < equationParts.length - 1);
                    return Row(
                      mainAxisSize: MainAxisSize.min, // Ограничиваем ширину каждого элемента
                      children: [
                        SizedBox(
                          width: 40,
                          child: TextField(
                            controller: currentController,
                            decoration: InputDecoration(
                              hintText: '1',
                              filled: true,
                              fillColor: Colors.grey[100],
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: Colors.grey[800]),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(part, style: TextStyle(fontSize: 18, color: Colors.grey[800])),
                        ),
                        if (addPlus)
                          Text('+', style: TextStyle(fontSize: 18, color: Colors.grey[800])),
                      ],
                    );
                  }),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    final userCoefficients = _coefficientControllers
                        .map((controller) => controller.text.isEmpty ? '1' : controller.text)
                        .toList();
                    final correctCoefficients = List<String>.from(widget.equation['correct_coefficients']);
                    if (ListEquality().equals(userCoefficients, correctCoefficients)) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Верно!')));
                      await Provider.of<UserProvider>(context, listen: false)
                          .updateSolvedEquations(widget.equation['id']);
                      await Provider.of<UserProvider>(context, listen: false)
                          .updatePoints(user.points + 1);
                      setState(() {});
                    } else {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Неверно!')));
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
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _coefficientControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

