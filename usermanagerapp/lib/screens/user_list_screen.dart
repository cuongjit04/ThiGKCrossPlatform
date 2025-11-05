import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import '../services/user_service.dart';
import '../models/user.dart';
import 'login_screen.dart';

class UserListScreen extends StatefulWidget {
  @override
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final UserService _userService = UserService();
  late Future<List<User>> _users;

  @override
  void initState() {
    super.initState();
    _refreshUsers();
  }

  void _refreshUsers() {
    setState(() {
      _users = _userService.getUsers();
    });
  }

  void _deleteUser(String id) async {
    try {
      await _userService.deleteUser(id);
      _refreshUsers();
      _showCupertinoAlert('Success', 'User deleted successfully.');
    } catch (e) {
      _showCupertinoAlert('Error', 'Failed to delete user: $e');
    }
  }

  void _showCupertinoAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (context) => LoginScreen()),
                (Route<dynamic> route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showUserDialog({User? user}) {
    final _usernameController = TextEditingController(text: user?.username);
    final _emailController = TextEditingController(text: user?.email);
    final _passwordController = TextEditingController();
    XFile? _selectedImage;
    String? _imageFileName;

    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return CupertinoAlertDialog(
              title: Text(user == null ? 'Add User' : 'Update User'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    CupertinoTextField(
                      controller: _usernameController,
                      placeholder: 'Username',
                      padding: const EdgeInsets.all(12.0),
                    ),
                    const SizedBox(height: 10),
                    CupertinoTextField(
                      controller: _emailController,
                      placeholder: 'Email',
                      padding: const EdgeInsets.all(12.0),
                    ),
                    const SizedBox(height: 10),
                    CupertinoTextField(
                      controller: _passwordController,
                      placeholder: 'Password',
                      obscureText: true,
                      padding: const EdgeInsets.all(12.0),
                    ),
                    const SizedBox(height: 16),
                    CupertinoButton(
                      onPressed: () async {
                        final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (pickedFile != null) {
                          setState(() {
                            _selectedImage = pickedFile;
                            _imageFileName = p.basename(pickedFile.name);
                          });
                        }
                      },
                      child: const Text('Select Image'),
                    ),
                    if (_selectedImage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: Column(
                          children: [
                            Image.network(
                              _selectedImage!.path,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(height: 5),
                            Text(_imageFileName ?? 'No file selected'),
                          ],
                        ),
                      )
                    else if (user?.image != null && !Uri.parse(user!.image!).isAbsolute)
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: Column(
                          children: [
                            Image.network(
                              'http://10.0.2.2:5000/${user.image!.replaceAll('\\', '/')}',
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(height: 5),
                            const Text('Current Image'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                CupertinoDialogAction(
                  onPressed: () async {
                    if (_usernameController.text.isEmpty ||
                        _emailController.text.isEmpty ||
                        _passwordController.text.isEmpty) {
                      _showCupertinoAlert('Missing Information', 'Please fill in all the information.');
                      return;
                    }

                    final newUser = User(
                      id: user?.id,
                      username: _usernameController.text,
                      email: _emailController.text,
                      password: _passwordController.text,
                    );

                    try {
                      if (user == null) {
                        await _userService.createUser(newUser, _selectedImage);
                      } else {
                        await _userService.updateUser(user.id!, newUser, _selectedImage);
                      }
                      _refreshUsers();
                      Navigator.pop(context);
                      _showCupertinoAlert('Success', 'User saved successfully.');
                    } catch (e) {
                      _showCupertinoAlert('Error', 'Failed to save user: $e');
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildUserCard(User user) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white.withOpacity(0.3),
            backgroundImage: user.image != null && !Uri.parse(user.image!).isAbsolute
                ? NetworkImage('http://localhost:5000/${user.image!.replaceAll('\\', '/')}')
                : null,
            child: user.image == null || Uri.parse(user.image!).isAbsolute
                ? Icon(CupertinoIcons.person_fill, color: Colors.white.withOpacity(0.8), size: 35)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            onPressed: () => _showUserDialog(user: user),
            child: const Text(
              'Edit',
              style: TextStyle(color: Color(0xFF4A90E2), fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            onPressed: () => _deleteUser(user.id!),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4A90E2),
            Color(0xFF357ABD),
            Color(0xFF2E5F8F),
          ],
        ),
      ),
      child: CupertinoPageScaffold(
        backgroundColor: Colors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: Colors.transparent,
          border: null,
          middle: const Text(
            'User Manager',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _logout,
            child: const Icon(CupertinoIcons.square_arrow_right, color: Colors.white),
          ),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => _showUserDialog(),
            child: const Icon(CupertinoIcons.add_circled_solid, color: Colors.white),
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<List<User>>(
            future: _users,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CupertinoActivityIndicator(color: Colors.white));
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('No users found', style: TextStyle(color: Colors.white70)),
                );
              }

              final users = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.only(top: 20, bottom: 40),
                itemCount: users.length,
                itemBuilder: (context, index) => _buildUserCard(users[index]),
              );
            },
          ),
        ),
      ),
    );
  }
}
