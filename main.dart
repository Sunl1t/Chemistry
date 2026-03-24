import 'package:chemistry_app/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

// Импорты страниц
import 'models/app_user.dart';
import 'pages/login_page.dart';
import 'pages/equations_page.dart';
import 'pages/tasks_page.dart';

class UserProvider with ChangeNotifier {
  AppUser? _user;
  AppUser? get user => _user;

  void setUser(AppUser? user) {
    _user = user;
    notifyListeners();
  }

  Future<void> updatePoints(int newPoints) async {
    if (_user == null) return;
    _user = _user!.copyWith(points: newPoints);
    await Supabase.instance.client
        .from('users')
        .update({'points': newPoints})
        .eq('id', _user!.uid);
    notifyListeners();
  }

  Future<void> updateSolvedTasks(String taskId) async {
    if (_user == null) return;
    final updatedTasks = [..._user!.solvedTasks, taskId];
    _user = _user!.copyWith(solvedTasks: updatedTasks);
    await Supabase.instance.client
        .from('users')
        .update({'solved_tasks': updatedTasks})
        .eq('id', _user!.uid);
    notifyListeners();
  }

  Future<void> updateSolvedEquations(String equationId) async {
    if (_user == null) return;
    final updatedEquations = [..._user!.solvedEquations, equationId];
    _user = _user!.copyWith(solvedEquations: updatedEquations);
    await Supabase.instance.client
        .from('users')
        .update({'solved_equations': updatedEquations})
        .eq('id', _user!.uid);
    notifyListeners();
  }

  Future<void> recalculatePoints(BuildContext context) async {
    if (_user == null) return;
    final totalTasksResponse = await Supabase.instance.client
        .from('tasks')
        .select()
        .count(CountOption.exact);
    final totalTasks = totalTasksResponse.count;
    if (_user!.points > totalTasks) {
      await updatePoints(totalTasks);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Баллы пересчитаны: $totalTasks')));
      }
    }
  }

  Future<void> loadUser() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      print('Current user: $user');
      if (user != null) {
        final userData = await Supabase.instance.client
            .from('users')
            .select()
            .eq('id', user.id)
            .single();
        setUser(AppUser(
          uid: userData['id'],
          username: userData['username'],
          phone: userData['phone'],
          avatarUrl: userData['avatar_url'],
          points: userData['points'],
          solvedEquations: List<String>.from(userData['solved_equations']),
          solvedTasks: List<String>.from(userData['solved_tasks']),
          isAdmin: userData['is_admin'] ?? false,
        ));
      } else {
        setUser(null);
      }
    } catch (e) {
      print('Error loading user: $e');
      setUser(null);
    }
  }
}

extension AppUserExtension on AppUser {
  AppUser copyWith({
    String? uid,
    String? username,
    String? phone,
    String? avatarUrl,
    int? points,
    List<String>? solvedEquations,
    List<String>? solvedTasks,
    bool? isAdmin,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      points: points ?? this.points,
      solvedEquations: solvedEquations ?? this.solvedEquations,
      solvedTasks: solvedTasks ?? this.solvedTasks,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(
      url: 'https://ktwjnfgfmiyntrervgro.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt0d2puZmdmbWl5bnRyZXJ2Z3JvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDAyMTQwMTYsImV4cCI6MjA1NTc5MDAxNn0.HB_nAJ4fldVrZJ0Fx92JmptZj9PayXROWBYZ4lj_2Tc',
    );
    runApp(
      ChangeNotifierProvider(
        create: (context) => UserProvider(),
        child: MyApp(),
      ),
    );
    print('Supabase initialized successfully');
  } catch (e) {
    print('Supabase initialization failed: $e');
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Provider.of<UserProvider>(context, listen: false).loadUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            home: Scaffold(
              body: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue[100]!, Colors.grey[100]!],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(child: CircularProgressIndicator(color: Colors.blue[300])),
              ),
            ),
          );
        }
        final userProvider = Provider.of<UserProvider>(context);
        return MaterialApp(
          title: 'Химия',
          theme: ThemeData(
            primaryColor: Colors.blue[400],
            scaffoldBackgroundColor: Colors.transparent,
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.blue[400],
              titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              elevation: 4,
              shadowColor: Colors.blue[200],
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.blue[200],
              selectedItemColor: Colors.red[400],
              unselectedItemColor: Colors.grey[600],
              elevation: 8,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[300],
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 4,
              ),
            ),
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: Colors.grey[800], fontSize: 16),
              titleLarge: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold, fontSize: 20),
            ),
            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              labelStyle: TextStyle(color: Colors.grey[800]),
              prefixIconColor: Colors.blue[400],
            ),
          ),
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[100]!, Colors.grey[100]!],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: child,
            );
          },
          home: userProvider.user == null ? LoginPage() : HomePage(),
          onGenerateRoute: (settings) {
            Widget page;
            switch (settings.name) {
              case '/login':
                page = LoginPage();
                break;
              case '/home':
                page = HomePage();
                break;
              case '/equations':
                page = EquationsPage();
                break;
              case '/tasks':
                page = TasksPage();
                break;
              case '/profile':
                page = ProfilePage();
                break;
              default:
                page = HomePage();
            }
            return PageRouteBuilder(
              settings: settings,
              pageBuilder: (context, animation, secondaryAnimation) => page,
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              transitionDuration: Duration(milliseconds: 400),
            );
          },
        );
      },
    );
  }
}

class HomePage extends StatelessWidget {
  final List<Map<String, String>> learningResources = [
    {'title': 'ОГЭ по химии', 'url': 'https://chem-oge.sdamgia.ru/'},
    {'title': 'ЕГЭ по химии', 'url': 'https://ege.sdamgia.ru/'},
    {'title': 'Химия для всех', 'url': 'https://www.khanacademy.org/science/chemistry'},
    {'title': 'Курс химии (YOUTUBE)', 'url': 'https://www.youtube.com/playlist?list=PLai4qoTZtgwTMSEhTOMh48-wQzRCYumwW'},
  ];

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
        title: Text('Главная'),
        backgroundColor: Colors.blue[400],
      ),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          Card(
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text('Привет, ${user.username ?? 'Гость'}!'),
              subtitle: Text('Ваши баллы: ${user.points}'),
            ),
          ),
          SizedBox(height: 20),
          Card(
            child: Column(
              children: learningResources.map((resource) {
                return ListTile(
                  leading: Icon(Icons.book),
                  title: Text(resource['title']!),
                  onTap: () {
                    launchUrl(Uri.parse(resource['url']!));
                  },
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/equations');
            },
            child: Text('Химические уравнения'),
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/tasks');
            },
            child: Text('Задания'),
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
        currentIndex: 0,
        selectedItemColor: Colors.red[400],
        unselectedItemColor: Colors.grey[600],
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/equations');
          if (index == 2) Navigator.pushNamed(context, '/tasks');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }
}
