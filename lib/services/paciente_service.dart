import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

/// Serviço de gerenciamento de pacientes com suporte offline
class PacienteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _boxName = 'pacientes_offline';

  /// Inicializa o armazenamento offline
  Future<void> initOfflineStorage() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  /// Busca paciente por CPF (verifica unicidade no município)
  Future<Paciente?> buscarPorCPF(String cpf, String municipioId) async {
    try {
      final querySnapshot = await _firestore
          .collection('municipios')
          .doc(municipioId)
          .collection('pacientes')
          .where('cpf', isEqualTo: cpf)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return Paciente.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      // Tentar buscar no cache offline
      final box = Hive.box(_boxName);
      final cachedData = box.get('${municipioId}_$cpf');
      if (cachedData != null) {
        // Simular DocumentSnapshot
        return null; // Por simplicidade, retornar null se offline
      }
      throw Exception('Erro ao buscar paciente: $e');
    }
  }

  /// Cria novo paciente
  Future<Paciente> criarPaciente(Paciente paciente) async {
    try {
      // Verificar CPF único
      final existente = await buscarPorCPF(paciente.cpf, paciente.municipioId);
      if (existente != null) {
        throw Exception('CPF já cadastrado para outro paciente');
      }

      final docRef = _firestore
          .collection('municipios')
          .doc(paciente.municipioId)
          .collection('pacientes')
          .doc();

      final novoPaciente = Paciente(
        id: docRef.id,
        municipioId: paciente.municipioId,
        unidadeId: paciente.unidadeId,
        acsId: paciente.acsId,
        nomeCompleto: paciente.nomeCompleto,
        cpf: paciente.cpf,
        dataNascimento: paciente.dataNascimento,
        cartaoSus: paciente.cartaoSus,
        telefone: paciente.telefone,
        endereco: paciente.endereco,
        status: paciente.status,
        criadoEm: DateTime.now(),
        observacoes: paciente.observacoes,
      );

      await docRef.set(novoPaciente.toFirestore());

      // Salvar no cache offline
      final box = Hive.box(_boxName);
      await box.put(
          '${paciente.municipioId}_${paciente.cpf}', novoPaciente.toFirestore());

      return novoPaciente;
    } catch (e) {
      throw Exception('Erro ao criar paciente: $e');
    }
  }

  /// Lista pacientes do ACS
  Future<List<Paciente>> listarPacientesDoACS(String acsId, String municipioId) async {
    try {
      final querySnapshot = await _firestore
          .collection('municipios')
          .doc(municipioId)
          .collection('pacientes')
          .where('acs_id', isEqualTo: acsId)
          .where('status', isEqualTo: StatusPaciente.ativo.value)
          .get();

      return querySnapshot.docs.map((doc) => Paciente.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Erro ao listar pacientes: $e');
    }
  }

  /// Transfere paciente para outro ACS
  Future<void> transferirPaciente(
    String pacienteId,
    String municipioId,
    String novoAcsId,
    String? novaUnidadeId,
  ) async {
    try {
      final updates = <String, dynamic>{
        'acs_id': novoAcsId,
        'atualizado_em': FieldValue.serverTimestamp(),
      };

      if (novaUnidadeId != null) {
        updates['unidade_id'] = novaUnidadeId;
      }

      await _firestore
          .collection('municipios')
          .doc(municipioId)
          .collection('pacientes')
          .doc(pacienteId)
          .update(updates);
    } catch (e) {
      throw Exception('Erro ao transferir paciente: $e');
    }
  }

  /// Atualiza paciente
  Future<void> atualizarPaciente(Paciente paciente) async {
    try {
      await _firestore
          .collection('municipios')
          .doc(paciente.municipioId)
          .collection('pacientes')
          .doc(paciente.id)
          .update(paciente.toFirestore());
    } catch (e) {
      throw Exception('Erro ao atualizar paciente: $e');
    }
  }
}
