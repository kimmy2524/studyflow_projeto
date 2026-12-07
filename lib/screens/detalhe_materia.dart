import 'package:flutter/material.dart';

class DetalheMateriaScreen extends StatefulWidget {
  final String materiaTitle;
  final String subtitle;
  final Color color;
  final IconData icon;
  final double progress;

  const DetalheMateriaScreen({
    super.key,
    required this.materiaTitle,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.progress,
  });

  @override
  State<DetalheMateriaScreen> createState() => _DetalheMateriaScreenState();
}

class _DetalheMateriaScreenState extends State<DetalheMateriaScreen> {
  int _selectedTab = 0;
  double _notaP1 = 0.0;

  Widget _buildCalculadoraNotas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Simulador de Nota (Média 7.0)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Nota da P1 (0 a 10)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: (v) {
            final p1 = double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
            setState(() => _notaP1 = p1);
          },
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFF3E5F5), borderRadius: BorderRadius.circular(14)),
          child: Text(
            _notaP1 >= 14
                ? 'Você já está aprovado!'
                : 'Você precisa tirar ${((14.0 - _notaP1).clamp(0.0, 10.0)).toStringAsFixed(1)} na P2 para passar direto.',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B9A), fontSize: 15),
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
              decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Icon(widget.icon, color: Colors.white, size: 42),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.materiaTitle, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(widget.subtitle, style: const TextStyle(color: Colors.white70)),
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
                        _selectedTab == 0 ? 'Lista de atividades da matéria' : 'Datas de provas e avaliações',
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
            style: TextStyle(color: active ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
