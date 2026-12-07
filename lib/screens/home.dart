import 'dart:async';
import 'package:flutter/material.dart';
import '../user_session.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _segundosRestantes = 25 * 60;
  Timer? _timer;
  bool _rodando = false;

  void _alternarTimer() {
    if (_rodando) {
      _timer?.cancel();
      setState(() => _rodando = false);
    } else {
      setState(() => _rodando = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_segundosRestantes > 0) {
          setState(() => _segundosRestantes--);
        } else {
          timer.cancel();
          setState(() => _rodando = false);
        }
      });
    }
  }

  void _resetarTimer() {
    _timer?.cancel();
    setState(() {
      _rodando = false;
      _segundosRestantes = 25 * 60;
    });
  }

  String get _tempoFormatado {
    final min = (_segundosRestantes ~/ 60).toString().padLeft(2, '0');
    final seg = (_segundosRestantes % 60).toString().padLeft(2, '0');
    return '$min:$seg';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pendentes = UserSession.tarefas.where((t) => t['status'] != 2).take(3).toList();
    final progresso = UserSession.progressoGeral;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Olá, ${UserSession.nomeAtual}! 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const Text('Que bom te ver por aqui!', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none, size: 28)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E5F5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Foco Pomodoro', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B9A))),
                      Text(_tempoFormatado, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(_rodando ? Icons.pause_circle_filled : Icons.play_circle_fill, color: const Color(0xFF6A1B9A), size: 38),
                        onPressed: _alternarTimer,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.black54),
                        onPressed: _resetarTimer,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: const Color(0xFF6A1B9A), borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Próximas tarefas', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Ver todas >', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (pendentes.isEmpty)
                    const Text('Tudo concluído por hoje! 🎉', style: TextStyle(color: Colors.white))
                  else
                    ...pendentes.map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.radio_button_unchecked, color: Colors.white, size: 20),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t['titulo'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                                  Text(t['data'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 140,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFF5F5F7), borderRadius: BorderRadius.circular(20)),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Próximas provas', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text('2', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF6A1B9A))),
                        Text('nos próximos 30 dias', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    height: 140,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFF5F5F7), borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Progresso geral', style: TextStyle(fontWeight: FontWeight.w600)),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 72,
                              height: 72,
                              child: CircularProgressIndicator(
                                value: progresso,
                                strokeWidth: 7,
                                backgroundColor: Colors.grey.shade300,
                                color: const Color(0xFF6A1B9A),
                              ),
                            ),
                            Text('${(progresso * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
