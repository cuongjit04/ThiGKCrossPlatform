import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import '../models/user.dart';
import '../services/user_service.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  XFile? _selectedImage;
  String? _imageFileName;
  final UserService _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.user.username);
    _emailController = TextEditingController(text: widget.user.email);
    _passwordController = TextEditingController();
    if (widget.user.image != null && !Uri.parse(widget.user.image!).isAbsolute) {
      _imageFileName = p.basename(widget.user.image!.replaceAll('\\', '/'));
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showCupertinoAlert(String title, String message, {bool isSuccess = false}) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('OK'),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showImageSourcePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: const Text('Change Profile Photo'),
        message: const Text('Choose a photo from your library'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(context);
              final pickedFile = await ImagePicker().pickImage(
                source: ImageSource.gallery,
                maxWidth: 1024,
                maxHeight: 1024,
                imageQuality: 85,
              );
              if (pickedFile != null) {
                setState(() {
                  _selectedImage = pickedFile;
                  _imageFileName = p.basename(pickedFile.name);
                });
              }
            },
            child: const Text('Choose from Library'),
          ),
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(context);
              final pickedFile = await ImagePicker().pickImage(
                source: ImageSource.camera,
                maxWidth: 1024,
                maxHeight: 1024,
                imageQuality: 85,
              );
              if (pickedFile != null) {
                setState(() {
                  _selectedImage = pickedFile;
                  _imageFileName = p.basename(pickedFile.name);
                });
              }
            },
            child: const Text('Take Photo'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _saveProfile() async {
    if (_usernameController.text.trim().isEmpty || _emailController.text.trim().isEmpty) {
      _showCupertinoAlert('Missing Information', 'Username and email are required.');
      return;
    }

    setState(() => _isLoading = true);

    final updatedUser = User(
      id: widget.user.id,
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    try {
      final resultUser = await _userService.updateUser(
        widget.user.id!,
        updatedUser,
        _selectedImage,
      );
      
      setState(() => _isLoading = false);
      Navigator.pop(context, resultUser);
      _showCupertinoAlert('Success', 'Your profile has been updated successfully.', isSuccess: true);
    } catch (e) {
      setState(() => _isLoading = false);
      _showCupertinoAlert('Error', 'Failed to update profile. Please try again.');
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Icon(
              icon,
              color: Colors.white.withOpacity(0.9),
              size: 24,
            ),
          ),
          Expanded(
            child: CupertinoTextField(
              controller: controller,
              placeholder: hint,
              placeholderStyle: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 16,
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: null,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              obscureText: obscureText,
              keyboardType: keyboardType,
              enabled: !_isLoading,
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
            'Edit Profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                
                // Profile Image Section
                GestureDetector(
                  onTap: _isLoading ? null : _showImageSourcePicker,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.4),
                              width: 3,
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.3),
                                Colors.white.withOpacity(0.1),
                              ],
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 70,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            backgroundImage: _selectedImage != null
                                ? NetworkImage(_selectedImage!.path)
                                : (widget.user.image != null && !Uri.parse(widget.user.image!).isAbsolute
                                    ? NetworkImage('http://localhost:5000/${widget.user.image!.replaceAll('\\', '/')}')
                                    : null),
                            child: (_selectedImage == null && 
                                   (widget.user.image == null || Uri.parse(widget.user.image!).isAbsolute))
                                ? Icon(
                                    CupertinoIcons.person_fill,
                                    size: 70,
                                    color: Colors.white.withOpacity(0.6),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 5,
                        right: 5,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            CupertinoIcons.camera_fill,
                            size: 20,
                            color: Color(0xFF4A90E2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Text Fields
                _buildTextField(
                  controller: _usernameController,
                  hint: 'Username',
                  icon: CupertinoIcons.person_fill,
                ),
                
                _buildTextField(
                  controller: _emailController,
                  hint: 'Email',
                  icon: CupertinoIcons.mail_solid,
                  keyboardType: TextInputType.emailAddress,
                ),
                
                _buildTextField(
                  controller: _passwordController,
                  hint: 'New Password (optional)',
                  icon: CupertinoIcons.lock_fill,
                  obscureText: true,
                ),
                
                const SizedBox(height: 40),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: _isLoading ? null : () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.white.withOpacity(_isLoading ? 0.5 : 1),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: _isLoading ? null : _saveProfile,
                          child: _isLoading
                              ? const CupertinoActivityIndicator()
                              : const Text(
                                  'Save',
                                  style: TextStyle(
                                    color: Color(0xFF4A90E2),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}