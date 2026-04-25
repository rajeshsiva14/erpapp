import '../models/user_model.dart';

class AuthService {
  // Demo credentials — replace with Firebase Auth calls
  static final _users = {
    'admin@garments.com': UserModel(id: 'usr_1', name: 'Admin User', email: 'admin@garments.com', role: 'admin'),
    'supervisor@garments.com': UserModel(id: 'usr_2', name: 'Supervisor', email: 'supervisor@garments.com', role: 'supervisor'),
    'worker@garments.com': UserModel(id: 'usr_3', name: 'Worker', email: 'worker@garments.com', role: 'worker'),
  };

  Future<UserModel?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (password == '123456') return _users[email];
    return null;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
