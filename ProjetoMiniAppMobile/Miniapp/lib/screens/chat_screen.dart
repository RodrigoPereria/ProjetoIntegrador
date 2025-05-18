import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../services/llama_service.dart';
import '../widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  final User user;
  
  const ChatScreen({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final DatabaseService _dbService = DatabaseService();
  final LlamaService _llamaService = LlamaService();
  
  List<Message> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }
  
  Future<void> _loadMessages() async {
    if (widget.user.id != null) {
      setState(() {
        _isLoading = true;
      });
      
      try {
        final messages = await _dbService.getMessagesForUser(widget.user.id!);
        setState(() {
          _messages = messages;
          _isLoading = false;
        });
        
        // Se não houver mensagens, envie uma mensagem de boas-vindas
        if (_messages.isEmpty) {
          _sendWelcomeMessage();
        }
        
        _scrollToBottom();
      } catch (e) {
        print('Erro ao carregar mensagens: $e');
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _sendWelcomeMessage() async {
    final welcomeMessage = Message(
      userId: widget.user.id!,
      content: "Olá ${widget.user.username}! Estou aqui para te ajudar com motivação ${widget.user.motivationalArea != null ? 'especialmente em ${widget.user.motivationalArea}' : 'em qualquer área'}. Como posso inspirar você hoje?",
      isFromUser: false,
      timestamp: DateTime.now(),
    );
    
    await _dbService.saveMessage(welcomeMessage);
    setState(() {
      _messages.add(welcomeMessage);
    });
  }

  void _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty || widget.user.id == null) return;

    // Criar e salvar a mensagem do usuário
    final userMessage = Message(
      userId: widget.user.id!,
      content: messageText,
      isFromUser: true,
      timestamp: DateTime.now(),
    );
    
    await _dbService.saveMessage(userMessage);
    
    setState(() {
      _messages.add(userMessage);
      _messageController.clear();
      _isLoading = true;
    });
    
    _scrollToBottom();

    // Obter resposta do Llama
    try {
      final botResponse = await _llamaService.getChatResponse(
        messageText,
        widget.user.motivationalArea ?? 'general',
      );
      
      // Criar e salvar a resposta do bot
      final botMessage = Message(
        userId: widget.user.id!,
        content: botResponse,
        isFromUser: false,
        timestamp: DateTime.now(),
      );
      
      await _dbService.saveMessage(botMessage);
      
      setState(() {
        _messages.add(botMessage);
        _isLoading = false;
      });
      
      _scrollToBottom();
    } catch (e) {
      print('Erro ao obter resposta do chatbot: $e');
      setState(() {
        _isLoading = false;
      });
      
      // Mensagem de erro para exibir ao usuário
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível obter resposta. Tente novamente mais tarde.'),
        ),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Coach Virtual - ${widget.user.motivationalArea ?? "Geral"}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading && _messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: ChatBubble(
                          message: message.content,
                          isFromUser: message.isFromUser,
                          timestamp: DateFormat('HH:mm').format(message.timestamp),
                        ),
                      );
                    },
                  ),
          ),
          if (_isLoading && _messages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Pensando...",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  offset: Offset(0, -2),
                  blurRadius: 4.0,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Digite sua mensagem...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.0),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                    ),
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8.0),
                FloatingActionButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  mini: true,
                  child: Icon(_isLoading ? Icons.hourglass_empty : Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
