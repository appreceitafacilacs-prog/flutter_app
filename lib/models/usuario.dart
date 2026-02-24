import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// Modelo de Usuário do sistema
class Usuario {
  final String id;
  final String email;
  final String nome;
  final String? cpf;
  final UserRole role;
  final String municipioId;
  final String? unidadeId; // Opcional para SuperAdmin e Gestor Municipal
  final String? crm; // Apenas para médicos
  final String? fotoUrl;
  final bool ativo;
  final DateTime criadoEm;
  final DateTime? atualizadoEm;
  final DateTime? ultimoAcesso;

  Usuario({
    required this.id,
    required this.email,
    required this.nome,
    this.cpf,
    required this.role,
    required this.municipioId,
    this.unidadeId,
    this.crm,
    this.fotoUrl,
    this.ativo = true,
    required this.criadoEm,
    this.atualizadoEm,
    this.ultimoAcesso,
  });

  factory Usuario.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Usuario(
      id: doc.id,
      email: data['email'] as String? ?? '',
      nome: data['nome'] as String? ?? '',
      cpf: data['cpf'] as String?,
      role: UserRole.fromString(data['role'] as String? ?? 'acs'),
      municipioId: data['municipio_id'] as String? ?? '',
      unidadeId: data['unidade_id'] as String?,
      crm: data['crm'] as String?,
      fotoUrl: data['foto_url'] as String?,
      ativo: data['ativo'] as bool? ?? true,
      criadoEm: (data['criado_em'] as Timestamp?)?.toDate() ?? DateTime.now(),
      atualizadoEm: (data['atualizado_em'] as Timestamp?)?.toDate(),
      ultimoAcesso: (data['ultimo_acesso'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'nome': nome,
      'cpf': cpf,
      'role': role.value,
      'municipio_id': municipioId,
      'unidade_id': unidadeId,
      'crm': crm,
      'foto_url': fotoUrl,
      'ativo': ativo,
      'criado_em': Timestamp.fromDate(criadoEm),
      'atualizado_em': atualizadoEm != null ? Timestamp.fromDate(atualizadoEm!) : null,
      'ultimo_acesso': ultimoAcesso != null ? Timestamp.fromDate(ultimoAcesso!) : null,
    };
  }

  bool get isSuperAdmin => role == UserRole.superAdmin;
  bool get isGestorMunicipal => role == UserRole.gestorMunicipal;
  bool get isGestorUnidade => role == UserRole.gestorUnidade;
  bool get isMedico => role == UserRole.medico;
  bool get isACS => role == UserRole.acs;
  bool get isGestor => isGestorMunicipal || isGestorUnidade;
}
