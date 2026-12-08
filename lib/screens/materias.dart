import 'package:flutter/material.dart';
import '../user_session.dart';
import 'detalhe_materia.dart';

class MateriasScreen extends StatefulWidget {
  const MateriasScreen({super.key});

  @override
  State<MateriasScreen> createState() => _MateriasScreenState();
}

class _MateriasScreenState extends State<MateriasScreen> {
  String _busca = '';

  IconData? get icone => null;

  void _adicionarMateria() {
    final nomeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova Matéria'),
        content: TextField(
          controller: nomeCtrl,
          decoration: const InputDecoration(hintText: 'Ex: Cálculo I'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A1B9A)),
            onPressed: () async {
              if (nomeCtrl.text.trim().isNotEmpty) {
                setState(() {
                  final materiaId = DateTime.now().millisecondsSinceEpoch;
                  UserSession.materias.add({
                    'id': materiaId,
                    'title': nomeCtrl.text.trim(),
                    'subtitle': '0 Atividades · 0 prova',
                    'color': 0xFF6A1B9A,
                    'icon': Icons.book.codePoint,
                    'progress': 0.0,
                    'p1': 0.0,
                  });
                });
                await UserSession.salvarTudo();
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Salvar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtradas = UserSession.materias
        .where((m) => m['title'].toString().toLowerCase().contains(_busca.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Minhas matérias', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF6A1B9A),
                    child: IconButton(icon: const Icon(Icons.add, color: Colors.white), onPressed: _adicionarMateria),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (valor) => setState(() => _busca = valor),
                decoration: InputDecoration(
                  hintText: 'Buscar matéria...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF3F4F6),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: filtradas.length,
                  itemBuilder: (context, index) {
                    final item = filtradas[index];
                    final cor = Color(item['color']);
                    IconData _getIcon(int codePoint) {
                      if (codePoint == Icons.storage.codePoint) return Icons.storage;
                      if (codePoint == Icons.dns.codePoint) return Icons.dns;
                      if (codePoint == Icons.code.codePoint) return Icons.code;
                      if (codePoint == Icons.engineering.codePoint) return Icons.engineering;
                      if (codePoint == Icons.memory.codePoint) return Icons.memory;
                      if (codePoint == Icons.hub.codePoint) return Icons.hub;
                      return Icons.book;
                    }

                    final codePoint = item['icon'] is num
                        ? (item['icon'] as num).toInt()
                        : Icons.book.codePoint;
                    final iconeMateria = _getIcon(codePoint);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(12)),
                          child: Icon(iconeMateria, color: Colors.white, size: 28),
                        ),
                        title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(item['subtitle'], style: const TextStyle(color: Colors.grey)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetalheMateriaScreen(
                                materiaId: item['id'] is num
                                    ? (item['id'] as num).toInt()
                                    : null,
                                materiaTitle: item['title']?.toString() ?? '',
                                subtitle: item['subtitle']?.toString() ?? '',
                                color: cor,
                                icon: iconeMateria,
                                progress: (item['progress'] is num)
                                    ? (item['progress'] as num).toDouble()
                                    : 0.0,
                                p1Inicial: (item['p1'] is num)
                                    ? (item['p1'] as num).toDouble()
                                    : 0.0,
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
