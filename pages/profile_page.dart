// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import '../main.dart';
// import '../models/app_user.dart';
//
// class ProfilePage extends StatefulWidget {
//   @override
//   _ProfilePageState createState() => _ProfilePageState();
// }
//
// class _ProfilePageState extends State<ProfilePage> {
//   final _usernameController = TextEditingController();
//   final _phoneController = TextEditingController();
//   File? _avatar;
//   bool _isLoading = false;
//
//   Future<void> _pickAvatar() async {
//     final picker = ImagePicker();
//     final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       setState(() {
//         _avatar = File(pickedFile.path);
//       });
//     }
//   }
//
//   Future<void> _logout() async {
//     setState(() {
//       _isLoading = true;
//     });
//     try {
//       await Supabase.instance.client.auth.signOut();
//       Provider.of<UserProvider>(context, listen: false).setUser(null);
//       Navigator.pushReplacementNamed(context, '/login');
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка выхода: $e')));
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   Future<void> _saveProfile() async {
//     setState(() {
//       _isLoading = true;
//     });
//     try {
//       final user = Provider.of<UserProvider>(context, listen: false).user!;
//       String? avatarUrl = user.avatarUrl;
//       if (_avatar != null) {
//         //новодобавлено
//         final fileExtension = _avatar!.path.split('.').last;
//         final path = '${user.uid}.$fileExtension';
//         print('Uploading avatar to path: $path');
//         // final path = 'avatars/${user.uid}';
//         try {
//           await Supabase.instance.client.storage
//               .from('avatars')
//               .upload(path, _avatar!, fileOptions: FileOptions(upsert: true));
//           avatarUrl = Supabase.instance.client.storage
//               .from('avatars')
//               .getPublicUrl(path);
//           print('New avatar URL: $avatarUrl');
//         }catch(e){
//           print('Upload error: $e');
//           rethrow;
//         }
//       }
//       await Supabase.instance.client
//           .from('users')
//           .update({
//         'username': _usernameController.text,
//         'phone': _phoneController.text,
//         'avatar_url': avatarUrl,
//       })
//           .eq('id', user.uid);
//       Provider.of<UserProvider>(context, listen: false).setUser(AppUser(
//         uid: user.uid,
//         username: _usernameController.text,
//         phone: _phoneController.text,
//         avatarUrl: avatarUrl,
//         points: user.points,
//         solvedEquations: user.solvedEquations,
//         solvedTasks: user.solvedTasks,
//         isAdmin: user.isAdmin,
//       ));
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text('Профиль обновлён')));
//     } catch (e) {
//       print('Error saving profile: $e');
//       if (e is StorageException) {
//         print('StorageException: statusCode=${e.statusCode}, message=${e.message}, error=${e.error}');
//       }
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     final user = Provider.of<UserProvider>(context, listen: false).user;
//     if (user != null) {
//       _usernameController.text = user.username ?? '';
//       _phoneController.text = user.phone ?? '';
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final user = Provider.of<UserProvider>(context).user;
//     if (user == null) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         Navigator.pushReplacementNamed(context, '/login');
//       });
//       return Center(child: CircularProgressIndicator(color: Colors.blue[300]));
//     }
//
//     _usernameController.text = user.username ?? '';
//     _phoneController.text = user.phone ?? '';
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Профиль', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
//         child: Center(
//           child: SingleChildScrollView(
//             child: Card(
//               elevation: 8,
//               margin: EdgeInsets.all(20),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//               child: Padding(
//                 padding: EdgeInsets.all(20),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     CircleAvatar(
//                       radius: 50,
//                       backgroundImage: _avatar != null
//                           ? FileImage(_avatar!)
//                           : (user.avatarUrl != null && user.avatarUrl!.isNotEmpty
//                           ? NetworkImage(user.avatarUrl!) as ImageProvider
//                           : AssetImage('assets/default_avatar.png')),
//                       backgroundColor: Colors.grey[200],
//                     ),
//                     SizedBox(height: 20),
//                     AnimatedContainer(
//                       duration: Duration(milliseconds: 300),
//                       child: ElevatedButton.icon(
//                         onPressed: _pickAvatar,
//                         icon: Icon(Icons.camera_alt, color: Colors.white),
//                         label: Text('Выбрать аватар', style: TextStyle(fontSize: 16)),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue[400],
//                           foregroundColor: Colors.white,
//                           padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                           elevation: 4,
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     TextField(
//                       controller: _usernameController,
//                       decoration: InputDecoration(
//                         labelText: 'Имя',
//                         prefixIcon: Icon(Icons.person, color: Colors.blue[400]),
//                         filled: true,
//                         fillColor: Colors.grey[100],
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                       ),
//                     ),
//                     SizedBox(height: 12),
//                     TextField(
//                       controller: _phoneController,
//                       decoration: InputDecoration(
//                         labelText: 'Номер телефона',
//                         prefixIcon: Icon(Icons.phone, color: Colors.blue[400]),
//                         filled: true,
//                         fillColor: Colors.grey[100],
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                       ),
//                       keyboardType: TextInputType.phone,
//                     ),
//                     SizedBox(height: 20),
//                     Text(
//                       'Баллы: ${user.points}',
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800]),
//                     ),
//                     SizedBox(height: 20),
//                     AnimatedContainer(
//                       duration: Duration(milliseconds: 300),
//                       child: ElevatedButton.icon(
//                         onPressed: _isLoading ? null : _saveProfile,
//                         icon: Icon(Icons.save, color: Colors.white),
//                         label: Text('Сохранить', style: TextStyle(fontSize: 16)),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue[400],
//                           foregroundColor: Colors.white,
//                           padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                           elevation: 4,
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 12),
//                     AnimatedContainer(
//                       duration: Duration(milliseconds: 300),
//                       child: ElevatedButton.icon(
//                         onPressed: _isLoading ? null : _logout,
//                         icon: Icon(Icons.exit_to_app, color: Colors.white),
//                         label: Text('Выйти', style: TextStyle(fontSize: 16)),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red[300],
//                           foregroundColor: Colors.white,
//                           padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                           elevation: 4,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
//           BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Уравнения'),
//           BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Задания'),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
//         ],
//         currentIndex: 3,
//         selectedItemColor: Colors.blue[400],
//         unselectedItemColor: Colors.grey[600],
//         backgroundColor: Colors.blue[200],
//         elevation: 8,
//         onTap: (index) {
//           if (index == 0) Navigator.pushNamed(context, '/home');
//           if (index == 1) Navigator.pushNamed(context, '/equations');
//           if (index == 2) Navigator.pushNamed(context, '/tasks');
//         },
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../main.dart';
import '../models/app_user.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  File? _avatar;
  bool _isLoading = false;

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatar = File(pickedFile.path);
      });
    }
  }

  Future<void> _logout() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await Supabase.instance.client.auth.signOut();
      Provider.of<UserProvider>(context, listen: false).setUser(null);
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка выхода: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user!;
      String? avatarUrl = user.avatarUrl;
      if (_avatar != null) {
        final fileExtension = _avatar!.path.split('.').last;
        final path = '${user.uid}.$fileExtension';
        print('Uploading avatar to path: $path');
        try {
          await Supabase.instance.client.storage
              .from('avatars')
              .upload(path, _avatar!, fileOptions: FileOptions(upsert: true));
          avatarUrl = Supabase.instance.client.storage
              .from('avatars')
              .getPublicUrl(path);
          print('New avatar URL: $avatarUrl');
        } catch (e) {
          print('Upload error: $e');
          rethrow;
        }
      }
      await Supabase.instance.client
          .from('users')
          .update({
        'username': _usernameController.text,
        'phone': _phoneController.text,
        'avatar_url': avatarUrl,
      })
          .eq('id', user.uid);
      // Обновляем UserProvider с новыми данными
      final updatedUser = AppUser(
        uid: user.uid,
        username: _usernameController.text,
        phone: _phoneController.text,
        avatarUrl: avatarUrl,
        points: user.points,
        solvedEquations: user.solvedEquations,
        solvedTasks: user.solvedTasks,
        isAdmin: user.isAdmin,
      );
      Provider.of<UserProvider>(context, listen: false).setUser(updatedUser);
      // Синхронизируем контроллеры с новыми данными
      setState(() {
        _usernameController.text = updatedUser.username ?? '';
        _phoneController.text = updatedUser.phone ?? '';
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Профиль обновлён')));
    } catch (e) {
      print('Error saving profile: $e');
      if (e is StorageException) {
        print('StorageException: statusCode=${e.statusCode}, message=${e.message}, error=${e.error}');
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user != null) {
      _usernameController.text = user.username ?? '';
      _phoneController.text = user.phone ?? '';
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider
        .of<UserProvider>(context)
        .user;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return Center(child: CircularProgressIndicator(color: Colors.blue[300]));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Профиль',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
          child: SingleChildScrollView(
            child: Card(
              elevation: 8,
              margin: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: _avatar != null
                          ? FileImage(_avatar!)
                          : (user.avatarUrl != null &&
                          user.avatarUrl!.isNotEmpty
                          ? NetworkImage(user.avatarUrl!) as ImageProvider
                          : AssetImage('assets/default_avatar.png')),
                      backgroundColor: Colors.grey[200],
                    ),
                    SizedBox(height: 20),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      child: ElevatedButton.icon(
                        onPressed: _pickAvatar,
                        icon: Icon(Icons.camera_alt, color: Colors.white),
                        label: Text('Выбрать аватар', style: TextStyle(
                            fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[400],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'Имя',
                        prefixIcon: Icon(Icons.person, color: Colors.blue[400]),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius
                            .circular(10)),
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Номер телефона',
                        prefixIcon: Icon(Icons.phone, color: Colors.blue[400]),
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius
                            .circular(10)),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Баллы: ${user.points}',
                      style: TextStyle(fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800]),
                    ),
                    SizedBox(height: 20),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _saveProfile,
                        icon: Icon(Icons.save, color: Colors.white),
                        label: Text('Сохранить', style: TextStyle(
                            fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[400],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _logout,
                        icon: Icon(Icons.exit_to_app, color: Colors.white),
                        label: Text('Выйти', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[300],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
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
      ),

    bottomNavigationBar: BottomNavigationBar(
    items: [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
    BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Уравнения'),
    BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Задания'),
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
    ],
    currentIndex: 3,
    selectedItemColor: Colors.blue[400],
    unselectedItemColor: Colors.grey[600],
    backgroundColor: Colors.blue[200],
    elevation: 8,
    onTap: (index) {
    if (index == 0) Navigator.pushNamed(context, '/home');
    if (index == 1) Navigator.pushNamed(context, '/equations');
    if (index == 2) Navigator.pushNamed(context, '/tasks');
    },
    ),
    );
  }
}