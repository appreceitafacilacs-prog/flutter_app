import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';
import 'unidade_saude.dart';

/// Modelo de Paciente
class Paciente {
  final String id;
  final String municipioId;
  final String unidadeId;
  final String acsId; // ID do ACS responsável
  final String nomeCompleto;
  final String cpf; // Único por município
  final DateTime dataNascimento;
  final String? cartaoSus;
  final String? telefone;
  final Endereco endereco;
  final StatusPaciente status;
  final DateTime criadoEm;
  final DateTime? atualizadoEm;
  final String? observacoes;

  Paciente({
    required this.id,
    required this.municipioId,
    required this.unidadeId,
    required this.acsId,
    required this.nomeCompleto,
    required this.cpf,
    required this.dataNascimento,
    this.cartaoSus,
    this.telefone,
    required this.endereco,
    this.status = StatusPaciente.ativo,
    required this.criadoEm,
    this.atualizadoEm,
    this.observacoes,
  });

  factory Paciente.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Paciente(
      id: doc.id,
      municipioId: data['municipio_id'] as String? ?? '',
      unidadeId: data['unidade_id'] as String? ?? '',
      acsId: data['acs_id'] as String? ?? '',
      nomeCompleto: data['nome_completo'] as String? ?? '',
      cpf: data['cpf'] as String? ?? '',
      dataNascimento: (data['data_nascimento'] as Timestamp?)?.toDate() ?? DateTime.now(),
      cartaoSus: data['cartao_sus'] as String?,
      telefone: data['telefone'] as String?,
      endereco: Endereco.fromMap(data['endereco'] as Map<String, dynamic>? ?? {}),
      status: StatusPaciente.fromString(data['status'] as String? ?? 'ativo'),
      criadoEm: (data['criado_em'] as Timestamp?)?.toDate() ?? DateTime.now(),
      atualizadoEm: (data['atualizado_em'] as Timestamp?)?.toDate(),
      observacoes: data['observacoes'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'municipio_id': municipioId,
      'unidade_id': unidadeId,
      'acs_id': acsId,
      'nome_completo': nomeCompleto,
      'cpf': cpf,
      'data_nascimento': Timestamp.fromDate(dataNascimento),
      'cartao_sus': cartaoSus,
      'telefone': telefone,
      'endereco': endereco.toMap(),
      'status': status.value,
      'criado_em': Timestamp.fromDate(criadoEm),
      'atualizado_em': atualizadoEm != null ? Timestamp.fromDate(atualizadoEm!) : null,
      'observacoes': observacoes,
    };
  }

  int get idade {
    final hoje = DateTime.now();
    int idade = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) {
      idade--;
    }
    return idade;
  }

  String get cpfFormatado {
    if (cpf.length != 11) return cpf;
    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9)}';
  }
}
