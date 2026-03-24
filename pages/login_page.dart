// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../main.dart';
// import '../models/app_user.dart';
//
// class LoginPage extends StatefulWidget {
//   @override
//   _LoginPageState createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//
//   Future<void> _login() async {
//     try {
//       final response = await Supabase.instance.client.auth.signInWithPassword(
//         email: _emailController.text,
//         password: _passwordController.text,
//       );
//       final userData = await Supabase.instance.client
//           .from('users')
//           .select()
//           .eq('id', response.user!.id)
//           .single();
//
//       Provider.of<UserProvider>(context, listen: false).setUser(AppUser(
//         uid: response.user!.id,
//         username: userData['username'],
//         phone: userData['phone'],
//         avatarUrl: userData['avatar_url'],
//         points: userData['points'],
//         solvedEquations: List<String>.from(userData['solved_equations']),
//         solvedTasks: List<String>.from(userData['solved_tasks']),
//         isAdmin: userData['is_admin'] ?? false,
//       ));
//       Navigator.pushReplacementNamed(context, '/home');
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка входа: $e')));
//     }
//   }
//   Future<void> _register() async {
//     try {
//       final response = await Supabase.instance.client.auth.signUp(
//         email: _emailController.text,
//         password: _passwordController.text,
//       );
//       // Optionally, verify the insertion via trigger
//       final userData = await Supabase.instance.client
//           .from('users')
//           .select()
//           .eq('id', response.user!.id)
//           .single();
//       Provider.of<UserProvider>(context, listen: false).setUser(AppUser(
//         uid: response.user!.id,
//         username: userData['username'],
//         phone: userData['phone'],
//         avatarUrl: userData['avatar_url'],
//         points: userData['points'],
//         solvedEquations: List<String>.from(userData['solved_equations']),
//         solvedTasks: List<String>.from(userData['solved_tasks']),
//         isAdmin: false,
//       ));
//       Navigator.pushReplacementNamed(context, '/home');
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка регистрации: $e')));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Вход')),
//       body: Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             TextField(
//               controller: _emailController,
//               decoration: InputDecoration(labelText: 'Email'),
//             ),
//             TextField(
//               controller: _passwordController,
//               decoration: InputDecoration(labelText: 'Пароль'),
//               obscureText: true,
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(onPressed: _login, child: Text('Войти')),
//             SizedBox(height: 10),
//             ElevatedButton(onPressed: _register, child: Text('Регистрация')),
//           ],
//         ),
//       ),
//     );
//   }
// }







import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/app_user.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final userData = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single();

      Provider.of<UserProvider>(context, listen: false).setUser(AppUser(
        uid: response.user!.id,
        username: userData['username'],
        phone: userData['phone'],
        avatarUrl: userData['avatar_url'],
        points: userData['points'],
        solvedEquations: List<String>.from(userData['solved_equations']),
        solvedTasks: List<String>.from(userData['solved_tasks']),
        isAdmin: userData['is_admin'] ?? false,
      ));
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка входа: перепроверьте почту и пароль и повторите вход.')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _register() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final userData = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single();
      Provider.of<UserProvider>(context, listen: false).setUser(AppUser(
        uid: response.user!.id,
        username: userData['username'],
        phone: userData['phone'],
        avatarUrl: userData['avatar_url'],
        points: userData['points'],
        solvedEquations: List<String>.from(userData['solved_equations']),
        solvedTasks: List<String>.from(userData['solved_tasks']),
        isAdmin: false,
      ));
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка регистрации: введите корректные почту и пароль прежде чем регистрироваться.')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[300]!, Colors.grey[100]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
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
                    Icon(Icons.lock, size: 50, color: Colors.blue[400]),
                    SizedBox(height: 20),
                    Text(
                      'Вход',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email, color: Colors.blue[400]),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Пароль',
                        prefixIcon: Icon(Icons.lock, color: Colors.blue[400]),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      obscureText: true,
                    ),
                    SizedBox(height: 20),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[400],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                        ),
                        child: _isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text('Войти', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    SizedBox(height: 12),
                    TextButton(
                      onPressed: _isLoading ? null : _register,
                      child: Text(
                        'Регистрация',
                        style: TextStyle(color: Colors.blue[700], fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}