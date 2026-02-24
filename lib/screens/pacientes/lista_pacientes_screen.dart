import 'package:flutter/material.dart';
import '../receitas/nova_receita_screen.dart';

/// Tela de Lista de Pacientes
class ListaPacientesScreen extends StatelessWidget {
  const ListaPacientesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campo de busca
            TextField(
              decoration: InputDecoration(
                labelText: 'Buscar paciente',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Meus Pacientes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) {
                  return _buildPacienteCard(context, index);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Funcionalidade de cadastro em desenvolvimento'),
            ),
          );
        },
        backgroundColor: const Color(0xFF2E7D32),
        icon: const Icon(Icons.person_add),
        label: const Text('Novo Paciente'),
      ),
    );
  }

  Widget _buildPacienteCard(BuildContext context, int index) {
    final nomes = [
      'Maria Silva',
      'João Santos',
      'Ana Costa',
      'Carlos Oliveira',
      'Fernanda Lima',
      'Pedro Souza',
      'Juliana Alves',
      'Roberto Mendes',
      'Camila Rodrigues',
      'Lucas Ferreira',
    ];

    final statusList = [
      'Ativo',
      'Em Acompanhamento',
      'Renovação Pendente',
    ];

    final colors = [
      Colors.green,
      Colors.orange,
      Colors.red,
    ];

    final statusIndex = index % 3;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[300],
          child: Icon(Icons.person, color: Colors.grey[600]),
        ),
        title: Text(
          nomes[index],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colors[statusIndex].withAlpha(51),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusList[statusIndex],
                style: TextStyle(
                  fontSize: 12,
                  color: colors[statusIndex],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.medical_services),
          color: const Color(0xFF2E7D32),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NovaReceitaScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}
