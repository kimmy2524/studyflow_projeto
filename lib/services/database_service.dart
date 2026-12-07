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

  static Future<void> inserirUsuario(String nome, String email, String senha) async {
    final db = await database;
    await db.insert(
      'usuarios',
      {'nome': nome, 'email': email, 'senha': senha},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<RegistroMap?> buscarUsuario(String email) async {
    final db = await database;
    final res = await db.query(
      'usuarios',
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase()],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<List<RegistroMap>> listarTarefas(String userEmail) async {
    final db = await database;
    final rows = await db.query('tarefas', where: 'user_email = ?', whereArgs: [userEmail]);
    return rows.map((e) => RegistroMap.from(e)).toList();
  }

  static Future<int> inserirTarefa(String userEmail, RegistroMap tarefa) async {
    final db = await database;
    return await db.insert('tarefas', {
      'user_email': userEmail,
      'titulo': tarefa['titulo'],
      'data': tarefa['data'],
      'tag': tarefa['tag'],
      'cor': tarefa['cor'],
      'status': tarefa['status'],
    });
  }

  static Future<void> atualizarStatusTarefa(int id, int novoStatus) async {
    final db = await database;
    await db.update('tarefas', {'status': novoStatus}, where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<RegistroMap>> listarMaterias(String userEmail) async {
    final db = await database;
    final rows = await db.query('materias', where: 'user_email = ?', whereArgs: [userEmail]);
    return rows.map((e) => RegistroMap.from(e)).toList();
  }

  static Future<int> inserirMateria(String userEmail, RegistroMap materia) async {
    final db = await database;
    return await db.insert('materias', {
      'user_email': userEmail,
      'title': materia['title'],
      'subtitle': materia['subtitle'],
      'color': materia['color'],
      'icon': materia['icon'],
      'progress': materia['progress'],
      'p1': materia['p1'],
    });
  }
}