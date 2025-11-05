import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../services/user_service.dart';
import 'user_list_screen.dart';
import 'user_profile_screen.dart';
import '../models/user.dart';

enum LoginType { admin, user }

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AdminService _adminService = AdminService();
  final UserService _userService = UserService();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  LoginType _loginType = LoginType.user; // Default to user login

  void _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (_loginType == LoginType.admin) {
        await _adminService.login(_identifierController.text, _passwordController.text);
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (context) => UserListScreen()),
        );
      } else {
        final User loggedInUser =
            await _userService.login(_identifierController.text, _passwordController.text);
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (context) => UserProfileScreen(user: loggedInUser)),
        );
      }
    } catch (e) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Login Failed'),
          content: Text('Failed to login: $e'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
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
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.5),
                          Colors.white.withOpacity(0.2),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.6),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      CupertinoIcons.person_fill,
                      color: Colors.white,
                      size: 60,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Please log in to continue',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Login Type Switch
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTabButton('User', LoginType.user),
                        _buildTabButton('Admin', LoginType.admin),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Identifier Field
                  _buildTextField(
                    controller: _identifierController,
                    placeholder: _loginType == LoginType.admin ? 'Name' : 'Email Address',
                    icon: CupertinoIcons.mail,
                  ),

                  const SizedBox(height: 16),

                  // Password Field
                  _buildTextField(
                    controller: _passwordController,
                    placeholder: 'Password',
                    icon: CupertinoIcons.lock,
                    isPassword: true,
                  ),

                  const SizedBox(height: 36),

                  // Login Button
                  _isLoading
                      ? const CupertinoActivityIndicator(color: Colors.white)
                      : GestureDetector(
                          onTap: _login,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Text(
                              'LOGIN',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF357ABD),
                                letterSpacing: 1.2,
                              ),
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

  Widget _buildTabButton(String text, LoginType type) {
    bool isSelected = _loginType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _loginType = type;
          _identifierController.clear();
          _passwordController.clear();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.3) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String placeholder,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: CupertinoTextField(
        controller: controller,
        placeholder: placeholder,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        placeholderStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        prefix: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Icon(icon, color: Colors.white.withOpacity(0.7), size: 20),
        ),
        decoration: const BoxDecoration(
          border: Border.fromBorderSide(BorderSide.none),
        ),
      ),
    );
  }
}
