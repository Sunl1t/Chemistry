import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatelessWidget {
  final List<Map<String, String>> resources = [
    {
      'title': 'Химия для начинающих',
      'url': 'https://www.chemguide.co.uk',
      'description': 'Основы химии для новичков'
    },
    {
      'title': 'ОГЭ Химия',
      'url': 'https://4ege.ru/himiya',
      'description': 'Подготовка к ОГЭ по химии'
    },
    {
      'title': 'ЕГЭ Химия',
      'url': 'https://ege.sdamgia.ru',
      'description': 'Ресурсы для подготовки к ЕГЭ'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Главная')),
      body: ListView.builder(
        itemCount: resources.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: ListTile(
              title: Text(resources[index]['title']!),
              subtitle: Text(resources[index]['description']!),
              onTap: () async {
                final url = Uri.parse(resources[index]['url']!);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Не удалось открыть ссылку')),
                  );
                }
              },
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Уравнения'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Задания'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
        ],
        currentIndex: 0,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/equations');
          if (index == 2) Navigator.pushNamed(context, '/tasks');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}