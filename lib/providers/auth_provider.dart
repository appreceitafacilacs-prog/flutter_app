import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/auth_service.dart';

/// Provider de autenticação
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  Usuario? _currentUser;
  bool _isLoading = false;
  String? _error;

  Usuario? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Faz login
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _authService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return _currentUser != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Faz logout
  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  /// Registra novo usuário
  Future<bool> registerUser({
    required String email,
    required String password,
    required String nome,
    required UserRole role,
    required String municipioId,
    String? unidadeId,
    String? cpf,
    String? crm,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.registerUser(
        email: email,
        password: password,
        nome: nome,
        role: role,
        municipioId: municipioId,
        unidadeId: unidadeId,
        cpf: cpf,
        crm: crm,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Atualiza usuário atual
  void setCurrentUser(Usuario? user) {
    _currentUser = user;
    notifyListeners();
  }
}
