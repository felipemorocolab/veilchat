import 'package:flutter/material.dart';
import '../../core/crypto/session_manager.dart';

class ChatPage extends StatefulWidget {
  final SessionManager session;
  final String remoteId;

  const ChatPage({super.key, required this.session, required this.remoteId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    try {
      final encrypted = await widget.session.encrypt(widget.remoteId, text);
      final decrypted = await widget.session.decrypt(widget.remoteId, encrypted);

      setState(() {
        _messages.add('Você: $text');
        _messages.add('Decifrado: $decrypted');
      });
      _controller.clear();
    } catch (e) {
      setState(() {
        _messages.add('Erro: $e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat com ${widget.remoteId}')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_messages[i]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Mensagem...'),
                  ),
                ),
                IconButton(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
