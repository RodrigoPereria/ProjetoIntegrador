import 'dart:convert';
import 'package:http/http.dart' as http;

class LlamaService {
  final String baseUrl;
  
  LlamaService({this.baseUrl = 'http://localhost:3000/api/chat'});
  
  Future<String> getChatResponse(String userMessage, String motivationalArea) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'message': userMessage,
          'motivationalArea': motivationalArea ?? 'general',
        }),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['response'];
      } else {
        print('Erro ao obter resposta do chatbot: ${response.statusCode}');
        return 'Desculpe, estou tendo dificuldades para responder no momento. Podemos tentar novamente?';
      }
    } catch (e) {
      print('Exceção ao comunicar com o serviço Llama: $e');
      return 'Não foi possível conectar ao serviço de chat. Verifique sua conexão e tente novamente.';
    }
  }
}