import 'package:flutter/material.dart';
import 'package:studyflow_projeto/services/database_service.dart';

class DetalheMateriaScreen extends StatefulWidget {
  final int? materiaId;
  final String materiaTitle;
  final String subtitle;
  final Color color;
  final IconData icon;
  final double progress;
  final double p1Inicial;

  const DetalheMateriaScreen({
    super.key,
    this.materiaId,
    required this.materiaTitle,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.progress,
    this.p1Inicial = 0.0,
  });

  @override
  State<DetalheMateriaScreen> createState() => _DetalheMateriaScreenState();
}

class _DetalheMateriaScreenState extends State<DetalheMateriaScreen> {
  int _selectedTab = 0;
  late double _notaP1;
  late final TextEditingController _p1Controller;

  @override
  void initState() {
    super.initState();
    _notaP1 = widget.p1Inicial;
    _p1Controller = TextEditingController(
      text: widget.p1Inicial > 0 ? widget.p1Inicial.toStringAsFixed(1) : '',
    );
  }

  @override
  void dispose() {
    _p1Controller.dispose();
    super.dispose();
  }

  Future<void> _onP1Changed(String valor) async {
    final parsed = double.tryParse(valor.replaceAll(',', '.')) ?? 0.0;
    final p1 = parsed.clamp(0.0, 10.0);

    setState(() => _notaP1 = p1);

    if (widget.materiaId != null) {
      await DatabaseService.atualizarMateria(widget.materiaId!, p1: p1);
    }
  }

  String _mensagemNota() {
    final necessariaP2 = 14.0 - _notaP1;
    if (necessariaP2 <= 0) {
      return 'Você já está aprovado!';
    }
    if (necessariaP2 > 10.0) {
      return 'Você precisa de ${necessariaP2.toStringAsFixed(1)} na P2 (acima de 10,0 — necessário exame final).';
    }
    return 'Você precisa tirar ${necessariaP2.toStringAsFixed(1)} na P2 para passar direto.';
  }

  Widget _buildCalculadoraNotas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Simulador de Nota (Média 7.0)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _p1Controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Nota da P1 (0 a 10)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: _onP1Changed,
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3E5F5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            _mensagemNota(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF6A1B9A),
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.materiaTitle),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(widget.icon, color: Colors.white, size: 42),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.materiaTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: widget.progress,
                          backgroundColor: Colors.white24,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildTab('Atividades', 0),
                const SizedBox(width: 8),
                _buildTab('Provas', 1),
                const SizedBox(width: 8),
                _buildTab('Notas', 2),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _selectedTab == 2
                  ? _buildCalculadoraNotas()
                  : Center(
                      child: Text(
                        _selectedTab == 0
                            ? 'Lista de atividades da matéria'
                            : 'Datas de provas e avaliações',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final active = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? widget.color : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
