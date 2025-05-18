import 'package:mysql1/mysql1.dart';
import '../models/message.dart';
import '../models/user.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  MySqlConnection? _conn;

  Future<void> init() async {
    final settings = ConnectionSettings(
      host: 'localhost', 
      port: 3306,
      user: 'motivapp_user',
      password: 'your_password',
      db: 'motivational_app',
    );
    
    try {
      _conn = await MySqlConnection.connect(settings);
      print('Conexão com banco de dados estabelecida');
    } catch (e) {
      print('Erro ao conectar ao banco de dados: $e');
      // Em uma aplicação real, você pode querer implementar uma lógica 
      // de fallback para SQLite local quando o MySQL não estiver disponível
    }
  }

  Future<void> close() async {
    await _conn?.close();
  }

  // Usuários
  Future<User> createUser(User user) async {
    final result = await _conn?.query(
      'INSERT INTO users (username, email, motivationalArea) VALUES (?, ?, ?)',
      [user.username, user.email, user.motivationalArea],
    );
    
    return User(
      id: result?.insertId,
      username: user.username,
      email: user.email,
      motivationalArea: user.motivationalArea,
    );
  }

  Future<User?> getUserByEmail(String email) async {
    final results = await _conn?.query(
      'SELECT * FROM users WHERE email = ?',
      [email],
    );
    
    if (results != null && results.isNotEmpty) {
      return User.fromMap({
        'id': results.first['id'],
        'username': results.first['username'],
        'email': results.first['email'],
        'motivationalArea': results.first['motivationalArea'],
      });
    }
    return null;
  }

  // Mensagens
  Future<void> saveMessage(Message message) async {
    await _conn?.query(
      'INSERT INTO messages (userId, content, isFromUser, timestamp) VALUES (?, ?, ?, ?)',
      [
        message.userId,
        message.content,
        message.isFromUser ? 1 : 0,
        message.timestamp.toIso8601String(),
      ],
    );
  }

  Future<List<Message>> getMessagesForUser(int userId) async {
    final results = await _conn?.query(
      'SELECT * FROM messages WHERE userId = ? ORDER BY timestamp ASC',
      [userId],
    );
    
    List<Message> messages = [];
    if (results != null) {
      for (var row in results) {
        messages.add(Message.fromMap({
          'id': row['id'],
          'userId': row['userId'],
          'content': row['content'],
          'isFromUser': row['isFromUser'],
          'timestamp': row['timestamp'],
        }));
      }
    }
    return messages;
  }

  // Cria tabelas se não existirem
  Future<void> createTablesIfNeeded() async {
    await _conn?.query('''
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        username VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        motivationalArea VARCHAR(100)
      )
    ''');

    await _conn?.query('''
      CREATE TABLE IF NOT EXISTS messages (
        id INT AUTO_INCREMENT PRIMARY KEY,
        userId INT NOT NULL,
        content TEXT NOT NULL,
        isFromUser TINYINT(1) NOT NULL,
        timestamp DATETIME NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');

    // Tabela para armazenar frases motivacionais
    await _conn?.query('''
      CREATE TABLE IF NOT EXISTS motivational_quotes (
        id INT AUTO_INCREMENT PRIMARY KEY,
        category VARCHAR(50) NOT NULL,
        quote TEXT NOT NULL,
        author VARCHAR(100)
      )
    ''');

    // Inserir algumas frases motivacionais iniciais
    await _insertDefaultQuotes();
  }

  Future<void> _insertDefaultQuotes() async {
    final quoteCount = await _conn?.query(
      'SELECT COUNT(*) as count FROM motivational_quotes'
    );
    
    if (quoteCount != null && quoteCount.first['count'] == 0) {
      final quotes = [
        ['success', 'O sucesso não é final, o fracasso não é fatal: é a coragem de continuar que conta.', 'Winston Churchill'],
        ['mindset', 'Quer você acredite que pode ou que não pode, você está certo.', 'Henry Ford'],
        ['resilience', 'A persistência é o caminho do êxito.', 'Charles Chaplin'],
        ['inspiration', 'Comece onde você está. Use o que você tem. Faça o que você pode.', 'Arthur Ashe'],
        ['motivation', 'Não importa o quão devagar você vá, desde que você não pare.', 'Confúcio'],
      ];
      
      for (var quote in quotes) {
        await _conn?.query(
          'INSERT INTO motivational_quotes (category, quote, author) VALUES (?, ?, ?)',
          quote,
        );
      }
    }
  }

  Future<List<Map<String, dynamic>>> getRandomQuotes(int limit) async {
    final results = await _conn?.query(
      'SELECT * FROM motivational_quotes ORDER BY RAND() LIMIT ?',
      [limit],
    );
    
    List<Map<String, dynamic>> quotes = [];
    if (results != null) {
      for (var row in results) {
        quotes.add({
          'id': row['id'],
          'category': row['category'],
          'quote': row['quote'],
          'author': row['author'],
        });
      }
    }
    return quotes;
  }
}
