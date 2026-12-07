import 'package:flutter/material.dart';
import '../user_session.dart';

class TarefasScreen extends StatefulWidget {
  const TarefasScreen({super.key});

  @override
  State<TarefasScreen> createState() => _TarefasScreenState();
}

class _TarefasScreenState extends State<TarefasScreen> {
  int _tabIndex = 0;

  void _abrirModalNovaTarefa() {
    final tituloCtrl = TextEditingController();
    final dataCtrl = TextEditingController(text: 'Hoje · 20:00');
    String tagSelecionada = 'Estudo';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nova Tarefa', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: tituloCtrl,
              decoration: InputDecoration(labelText: 'Título da tarefa', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dataCtrl,
              decoration: InputDecoration(labelText: 'Data e horário', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: tagSelecionada,
              decoration: InputDecoration(labelText: 'Categoria', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
              items: ['Trabalho', 'Estudo', 'Leitura', 'Exercícios', 'Projeto']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => tagSelecionada = v!,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A1B9A)),
                onPressed: () async {
                  if (tituloCtrl.text.trim().isNotEmpty) {
                    setState(() {
                      UserSession.tarefas.add({
                        'titulo': tituloCtrl.text.trim(),
                        'data': dataCtrl.text.trim(),
                        'tag': tagSelecionada,
                        'cor': 0xFF6A1B9A,
                        'status': 0,
                      });
                    });
                    await UserSession.salvarTudo();
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                child: const Text('Adicionar Tarefa', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listaFiltrada = UserSession.tarefas.where((t) => t['status'] == _tabIndex).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6A1B9A),
        shape: const CircleBorder(),
        onPressed: _abrirModalNovaTarefa,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tarefas', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildFilterPill('Pendentes', 0),
                  const SizedBox(width: 8),
                  _buildFilterPill('Em andamento', 1),
                  const SizedBox(width: 8),
                  _buildFilterPill('Concluídas', 2),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: listaFiltrada.isEmpty
                    ? Center(child: Text(_tabIndex == 1 ? 'Nenhuma tarefa em andamento' : 'Nenhuma tarefa aqui'))
                    : ListView.builder(
                        itemCount: listaFiltrada.length,
                        itemBuilder: (context, i) {
                          final t = listaFiltrada[i];
                          final concluida = t['status'] == 2;
                          final cor = Color(t['cor']);
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    concluida ? Icons.check_circle : Icons.radio_button_unchecked,
                                    color: concluida ? Colors.green : Colors.grey,
                                  ),
                                  onPressed: () async {
                                    setState(() {
                                      t['status'] = concluida ? 0 : 2;
                                    });
                                    await UserSession.salvarTudo();
                                  },
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      setState(() {
                                        t['status'] = (t['status'] + 1) % 3;
                                      });
                                      await UserSession.salvarTudo();
                                    },
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t['titulo'],
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            decoration: concluida ? TextDecoration.lineThrough : null,
                                          ),
                                        ),
                                        Text(t['data'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(color: cor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                                  child: Text(t['tag'], style: TextStyle(color: cor, fontWeight: FontWeight.bold, fontSize: 12)),
                                ),
                              ],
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

  Widget _buildFilterPill(String label, int index) {
    final active = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF6A1B9A) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: active ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
