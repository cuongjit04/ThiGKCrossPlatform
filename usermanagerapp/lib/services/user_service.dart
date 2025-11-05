import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';

class UserService {
  static const String baseUrl = 'http://localhost:5000/api/users';

  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => User.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<User> createUser(User user, XFile? imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse(baseUrl));
    request.fields['username'] = user.username;
    request.fields['email'] = user.email;
    request.fields['password'] = user.password;

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: imageFile.name,
      );
      request.files.add(multipartFile);
    }

    var response = await request.send();
    if (response.statusCode == 201) {
      final responseData = await response.stream.bytesToString();
      return User.fromJson(json.decode(responseData));
    } else {
      final responseData = await response.stream.bytesToString();
      throw Exception('Failed to create user: $responseData');
    }
  }

  Future<User> updateUser(String id, User user, XFile? imageFile) async {
    var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/$id'));
    request.fields['username'] = user.username;
    request.fields['email'] = user.email;
    if (user.password.isNotEmpty) {
      request.fields['password'] = user.password;
    }

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: imageFile.name,
      );
      request.files.add(multipartFile);
    }

    var response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.bytesToString();
      return User.fromJson(json.decode(responseData));
    } else {
      final responseData = await response.stream.bytesToString();
      throw Exception('Failed to update user: $responseData');
    }
  }

  Future<void> deleteUser(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete user');
    }
  }

  Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }
}
