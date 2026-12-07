import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static String nomeAtual = 'Eugênio';
  static String emailAtual = 'eugenio@exemplo.com';

  static var contas = [
    <String, String>{'nome': 'Eugênio', 'email': 'eugenio@exemplo.com', 'senha': '123'},
  ];

  static var tarefas = [
    <String, dynamic>{'titulo': 'Trabalho de Programação', 'data': 'Hoje · 20:00', 'tag': 'Trabalho', 'cor': 0xFF6A1B9A, 'status': 0},
    <String, dynamic>{'titulo': 'Estudar Banco de Dados', 'data': 'Amanhã · 14:00', 'tag': 'Estudo', 'cor': 0xFF2E7D32, 'status': 0},
    <String, dynamic>{'titulo': 'Leitura de Estrutura de Dados', 'data': '19/10 · 19:00', 'tag': 'Leitura', 'cor': 0xFF2196F3, 'status': 0},
    <String, dynamic>{'titulo': 'Listas de Exercícios - BD', 'data': '20/10 · 20:00', 'tag': 'Exercícios', 'cor': 0xFFE91E63, 'status': 0},
    <String, dynamic>{'titulo': 'Projeto Final', 'data': '22/10 · 19:00', 'tag': 'Projeto', 'cor': 0xFFEF6C00, 'status': 0},
  ];

  static var materias = [
    <String, dynamic>{'title': 'Estrutura de Dados', 'subtitle': '4 Atividades · 1 prova', 'color': 0xFF6A1B9A, 'icon': Icons.storage.codePoint, 'progress': 0.5, 'p1': 7.5},
    <String, dynamic>{'title': 'Banco de Dados', 'subtitle': '2 Atividades · 2 provas', 'color': 0xFF2196F3, 'icon': Icons.dns.codePoint, 'progress': 0.4, 'p1': 6.0},
    <String, dynamic>{'title': 'Programação', 'subtitle': '3 Atividades · 1 prova', 'color': 0xFF2E7D32, 'icon': Icons.code.codePoint, 'progress': 0.8, 'p1': 8.5},
    <String, dynamic>{'title': 'Engenharia de Software', 'subtitle': '1 Atividade · 1 prova', 'color': 0xFFEF6C00, 'icon': Icons.engineering.codePoint, 'progress': 0.8, 'p1': 7.0},
    <String, dynamic>{'title': 'Sistemas Operacionais', 'subtitle': '0 Atividades · 0 prova', 'color': 0xFFE91E63, 'icon': Icons.memory.codePoint, 'progress': 1.0, 'p1': 0.0},
    <String, dynamic>{'title': 'Redes de Computadores', 'subtitle': '0 Atividades · 0 prova', 'color': 0xFF00ACC1, 'icon': Icons.hub.codePoint, 'progress': 1.0, 'p1': 0.0},
  ];

  static Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    nomeAtual = prefs.getString('nomeAtual') ?? nomeAtual;
    emailAtual = prefs.getString('emailAtual') ?? emailAtual;

    final contasJson = prefs.getString('contas');
    if (contasJson != null) {
      contas = (jsonDecode(contasJson) as List).map((e) => Map<String, String>.from(e)).toList();
    }

    final tarefasJson = prefs.getString('tarefas');
    if (tarefasJson != null) {
      tarefas = (jsonDecode(tarefasJson) as List).map((e) => Map<String, dynamic>.from(e)).toList();
    }

    final materiasJson = prefs.getString('materias');
    if (materiasJson != null) {
      materias = (jsonDecode(materiasJson) as List).map((e) => Map<String, dynamic>.from(e)).toList();
    }
  }

  static Future<void> salvarTudo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nomeAtual', nomeAtual);
    await prefs.setString('emailAtual', emailAtual);
    await prefs.setString('contas', jsonEncode(contas));
    await prefs.setString('tarefas', jsonEncode(tarefas));
    await prefs.setString('materias', jsonEncode(materias));
  }

  static Future<void> cadastrar(String nome, String email, String senha) async {
    final novoNome = nome.trim().isEmpty ? 'Estudante' : nome.trim();
    final novoEmail = email.trim().isEmpty ? 'usuario@exemplo.com' : email.trim();
    contas.add({'nome': novoNome, 'email': novoEmail, 'senha': senha});
    nomeAtual = novoNome;
    emailAtual = novoEmail;
    await salvarTudo();
  }

  static Future<bool> entrar(String email, String senha) async {
    final emailLimpo = email.trim();
    if (emailLimpo.isEmpty) return true;

    for (final conta in contas) {
      if (conta['email']!.toLowerCase() == emailLimpo.toLowerCase()) {
        if (conta['senha'] == senha || senha.isEmpty) {
          nomeAtual = conta['nome']!;
          emailAtual = conta['email']!;
          await salvarTudo();
          return true;
        }
        return false;
      }
    }
    nomeAtual = emailLimpo.contains('@') ? emailLimpo.split('@')[0] : emailLimpo;
    emailAtual = emailLimpo;
    await salvarTudo();
    return true;
  }

  static double get progressoGeral {
    if (tarefas.isEmpty) return 0.68;
    final concluidas = tarefas.where((t) => t['status'] == 2).length;
    return concluidas / tarefas.length;
  }
}