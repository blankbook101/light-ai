import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/chat_message.dart';
import '../models/llm_model_info.dart';

/// All persistence is local SQLite in the app's own documents directory.
/// There is no network client anywhere in this service, by design —
/// nothing here should ever gain a `dio`/`http` import.
class StorageService {
  static final StorageService instance = StorageService._();
  StorageService._();

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'light.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE sessions(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE messages(
            id TEXT PRIMARY KEY,
            sessionId TEXT NOT NULL,
            role TEXT NOT NULL,
            text TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            FOREIGN KEY(sessionId) REFERENCES sessions(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE models(
            id TEXT PRIMARY KEY,
            displayName TEXT NOT NULL,
            path TEXT NOT NULL,
            mmprojPath TEXT,
            sizeBytes INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // ---- Sessions ----

  Future<void> saveSession(ChatSession s) async {
    final database = await db;
    await database.insert(
      'sessions',
      {'id': s.id, 'title': s.title, 'createdAt': s.createdAt.toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> appendMessage(String sessionId, ChatMessage m) async {
    final database = await db;
    await database.insert(
      'messages',
      {...m.toMap(), 'sessionId': sessionId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ChatSession>> loadSessions() async {
    final database = await db;
    final rows = await database.query('sessions', orderBy: 'createdAt DESC');
    final sessions = <ChatSession>[];
    for (final row in rows) {
      final id = row['id'] as String;
      final msgRows = await database.query(
        'messages',
        where: 'sessionId = ?',
        whereArgs: [id],
        orderBy: 'createdAt ASC',
      );
      sessions.add(ChatSession(
        id: id,
        title: row['title'] as String,
        createdAt: DateTime.parse(row['createdAt'] as String),
        messages: msgRows.map((r) => ChatMessage.fromMap(r)).toList(),
      ));
    }
    return sessions;
  }

  Future<void> deleteSession(String id) async {
    final database = await db;
    await database.delete('messages', where: 'sessionId = ?', whereArgs: [id]);
    await database.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Model library ----

  Future<void> saveModel(LlmModelInfo m) async {
    final database = await db;
    await database.insert(
      'models',
      {
        'id': m.id,
        'displayName': m.displayName,
        'path': m.path,
        'mmprojPath': m.mmprojPath,
        'sizeBytes': m.sizeBytes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<LlmModelInfo>> loadModels() async {
    final database = await db;
    final rows = await database.query('models');
    return rows
        .map((r) => LlmModelInfo(
              id: r['id'] as String,
              displayName: r['displayName'] as String,
              path: r['path'] as String,
              mmprojPath: r['mmprojPath'] as String?,
              sizeBytes: r['sizeBytes'] as int,
            ))
        .toList();
  }

  Future<void> deleteModel(String id) async {
    final database = await db;
    await database.delete('models', where: 'id = ?', whereArgs: [id]);
  }
}
