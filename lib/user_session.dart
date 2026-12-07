import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/database_service.dart';

class UserSession {
  static String nomeAtual = 'Eugênio';
  static String emailAtual = 'eugenio@exemplo.com';

  static List<RegistroMap> tarefas = [];
  static List<RegistroMap> materias = [];

  static Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    nomeAtual = prefs.getString('nomeAtual') ?? nomeAtual;
    emailAtual = prefs.getString('emailAtual') ?? emailAtual;

    tarefas = await DatabaseService.listarTarefas(emailAtual);
    materias = await DatabaseService.listarMaterias(emailAtual);

    if (tarefas.isEmpty && materias.isEmpty) {
      await _popularDadosIniciais();
    }
  }

  static Future<void> _popularDadosIniciais() async {
    final iniciaisTarefas = [
      {'titulo': 'Trabalho de Programação', 'data': 'Hoje · 20:00', 'tag': 'Trabalho', 'cor': 0xFF6A1B9A, 'status': 0},
      {'titulo': 'Estudar Banco de Dados', 'data': 'Amanhã · 14:00', 'tag': 'Estudo', 'cor': 0xFF2E7D32, 'status': 0},
      {'titulo': 'Leitura de Estrutura de Dados', 'data': '19/10 · 19:00', 'tag': 'Leitura', 'cor': 0xFF2196F3, 'status': 0},
    ];
    for (final t in iniciaisTarefas) {
      await DatabaseService.inserirTarefa(emailAtual, t);
    }

    final iniciaisMaterias = [
      {'title': 'Estrutura de Dados', 'subtitle': '4 Atividades · 1 prova', 'color': 0xFF6A1B9A, 'icon': Icons.storage.codePoint, 'progress': 0.5, 'p1': 7.5},
      {'title': 'Banco de Dados', 'subtitle': '2 Atividades · 2 provas', 'color': 0xFF2196F3, 'icon': Icons.dns.codePoint, 'progress': 0.4, 'p1': 6.0},
      {'title': 'Programação', 'subtitle': '3 Atividades · 1 prova', 'color': 0xFF2E7D32, 'icon': Icons.code.codePoint, 'progress': 0.8, 'p1': 8.5},
    ];
    for (final m in iniciaisMaterias) {
      await DatabaseService.inserirMateria(emailAtual, m);
    }

    tarefas = await DatabaseService.listarTarefas(emailAtual);
    materias = await DatabaseService.listarMaterias(emailAtual);
  }

  static Future<void> salvarTudo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nomeAtual', nomeAtual);
    await prefs.setString('emailAtual', emailAtual);

    for (final t in tarefas) {
      if (t['id'] == null) {
        t['id'] = await DatabaseService.inserirTarefa(emailAtual, t);
      } else {
        await DatabaseService.atualizarStatusTarefa(t['id'] as int, t['status'] as int);
      }
    }

    for (final m in materias) {
      if (m['id'] == null) {
        m['id'] = await DatabaseService.inserirMateria(emailAtual, m);
      }
    }
  }

  static Future<void> cadastrar(String nome, String email, String senha) async {
    final novoNome = nome.trim().isEmpty ? 'Estudante' : nome.trim();
    final novoEmail = email.trim().isEmpty ? 'usuario@exemplo.com' : email.trim();
    await DatabaseService.inserirUsuario(novoNome, novoEmail, senha);
    nomeAtual = novoNome;
    emailAtual = novoEmail;
    await carregarDados();
    await salvarTudo();
  }

  static Future<bool> entrar(String email, String senha) async {
    final emailLimpo = email.trim();
    if (emailLimpo.isEmpty) return true;

    final usuario = await DatabaseService.buscarUsuario(emailLimpo);
    if (usuario != null) {
      if (usuario['senha'] == senha || senha.isEmpty) {
        nomeAtual = usuario['nome'] as String;
        emailAtual = usuario['email'] as String;
        await carregarDados();
        await salvarTudo();
        return true;
      }
      return false;
    }

    nomeAtual = emailLimpo.contains('@') ? emailLimpo.split('@')[0] : emailLimpo;
    emailAtual = emailLimpo;
    await DatabaseService.inserirUsuario(nomeAtual, emailAtual, senha);
    await carregarDados();
    await salvarTudo();
    return true;
  }

  static double get progressoGeral {
    if (tarefas.isEmpty) return 0.68;
    final concluidas = tarefas.where((t) => t['status'] == 2).length;
    return concluidas / tarefas.length;
  }
}
