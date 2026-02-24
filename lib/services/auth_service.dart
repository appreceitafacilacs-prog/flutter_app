import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

/// Serviço de autenticação e gerenciamento de sessão
class AuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Usuário atual do Firebase Auth
  firebase_auth.User? get currentFirebaseUser => _auth.currentUser;

  // Stream de mudanças de autenticação
  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  /// Faz login com email e senha
  Future<Usuario?> signIn(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Buscar dados completos do usuário no Firestore
        final userDoc = await _firestore
            .collection('usuarios')
            .doc(userCredential.user!.uid)
            .get();

        if (userDoc.exists) {
          final usuario = Usuario.fromFirestore(userDoc);

          // Atualizar último acesso
          await _firestore.collection('usuarios').doc(usuario.id).update({
            'ultimo_acesso': FieldValue.serverTimestamp(),
          });

          return usuario;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao fazer login: $e');
    }
  }

  /// Faz logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Busca usuário completo pelo ID
  Future<Usuario?> getUsuario(String userId) async {
    try {
      final doc = await _firestore.collection('usuarios').doc(userId).get();
      if (doc.exists) {
        return Usuario.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao buscar usuário: $e');
    }
  }

  /// Registra novo usuário (apenas para gestores)
  Future<Usuario?> registerUser({
    required String email,
    required String password,
    required String nome,
    required UserRole role,
    required String municipioId,
    String? unidadeId,
    String? cpf,
    String? crm,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final usuario = Usuario(
          id: userCredential.user!.uid,
          email: email,
          nome: nome,
          cpf: cpf,
          role: role,
          municipioId: municipioId,
          unidadeId: unidadeId,
          crm: crm,
          criadoEm: DateTime.now(),
        );

        await _firestore
            .collection('usuarios')
            .doc(usuario.id)
            .set(usuario.toFirestore());

        return usuario;
      }
      return null;
    } catch (e) {
      throw Exception('Erro ao registrar usuário: $e');
    }
  }

  /// Reseta senha
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Erro ao resetar senha: $e');
    }
  }
}
