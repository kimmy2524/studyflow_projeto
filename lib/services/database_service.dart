import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

typedef RegistroMap = Map<String, dynamic>;

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static String _normalizarEmail(String email) => email.trim().toLowerCase();

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'studyflow.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            senha TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE tarefas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            titulo TEXT NOT NULL,
            data TEXT NOT NULL,
            tag TEXT NOT NULL,
            cor INTEGER NOT NULL,
            status INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE materias (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_email TEXT NOT NULL,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL,
            color INTEGER NOT NULL,
            icon INTEGER NOT NULL,
            progress REAL NOT NULL,
            p1 REAL NOT NULL
          )
        ''');
      },
    );
  }

  // ==================== USUÁRIOS ====================

  /// Retorna true se cadastrou com sucesso, ou false se o e-mail já existir.
  static Future<bool> inserirUsuario(
    String nome,
    String email,
    String senha,
  ) async {
    final db = await database;
    final emailNorm = _normalizarEmail(email);

    final existente = await buscarUsuario(emailNorm);
    if (existente != null) return false;

    await db.insert(
      'usuarios',
      {
        'nome': nome.trim(),
        'email': emailNorm,
        'senha': senha,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return true;
  }

  static Future<RegistroMap?> buscarUsuario(String email) async {
    final db = await database;
    final res = await db.query(
      'usuarios',
      where: 'LOWER(email) = ?',
      whereArgs: [_normalizarEmail(email)],
      limit: 1,
    );
    return res.isNotEmpty ? RegistroMap.from(res.first) : null;
  }

  // ==================== TAREFAS ====================

  static Future<List<RegistroMap>> listarTarefas(String userEmail) async {
    final db = await database;
    final rows = await db.query(
      'tarefas',
      where: 'LOWER(user_email) = ?',
      whereArgs: [_normalizarEmail(userEmail)],
    );
    return rows.map((e) => RegistroMap.from(e)).toList();
  }

  static Future<int> inserirTarefa(String userEmail, RegistroMap tarefa) async {
    final db = await database;
    return await db.insert('tarefas', {
      'user_email': _normalizarEmail(userEmail),
      'titulo': tarefa['titulo'],
      'data': tarefa['data'],
      'tag': tarefa['tag'],
      'cor': tarefa['cor'],
      'status': tarefa['status'],
    });
  }

  static Future<void> atualizarStatusTarefa(int id, int novoStatus) async {
    final db = await database;
    await db.update(
      'tarefas',
      {'status': novoStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deletarTarefa(int id) async {
    final db = await database;
    await db.delete(
      'tarefas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== MATÉRIAS ====================

  static Future<List<RegistroMap>> listarMaterias(String userEmail) async {
    final db = await database;
    final rows = await db.query(
      'materias',
      where: 'LOWER(user_email) = ?',
      whereArgs: [_normalizarEmail(userEmail)],
    );
    return rows.map((e) => RegistroMap.from(e)).toList();
  }

  static Future<int> inserirMateria(String userEmail, RegistroMap materia) async {
    final db = await database;
    return await db.insert('materias', {
      'user_email': _normalizarEmail(userEmail),
      'title': materia['title'],
      'subtitle': materia['subtitle'],
      'color': materia['color'],
      'icon': materia['icon'],
      'progress': materia['progress'],
      'p1': materia['p1'],
    });
  }

  static Future<void> atualizarMateria(
    int id, {
    double? p1,
    double? progress,
  }) async {
    final db = await database;
    final campos = <String, dynamic>{};
    if (p1 != null) campos['p1'] = p1;
    if (progress != null) campos['progress'] = progress;

    if (campos.isEmpty) return;

    await db.update(
      'materias',
      campos,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deletarMateria(int id) async {
    final db = await database;
    await db.delete(
      'materias',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
