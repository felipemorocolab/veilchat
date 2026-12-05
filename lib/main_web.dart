import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const VeilChatWebApp());
}

class VeilChatWebApp extends StatelessWidget {
  const VeilChatWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeilChat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0088CC),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const WebHomePage(),
    );
  }
}

class WebHomePage extends StatefulWidget {
  const WebHomePage({super.key});

  @override
  State<WebHomePage> createState() => _WebHomePageState();
}

class _WebHomePageState extends State<WebHomePage> {
  final String _myId = 'peer-${Random().nextInt(99999)}';
  final List<Map<String, String>> _contacts = [];
  String? _activeChat;

  void _generateInvite() {
    final invite = 'veilchat://invite?id=$_myId&reg=${Random().nextInt(9999)}';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Seu Convite'),
        content: SelectableText(invite),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _acceptInvite() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Aceitar Convite'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Cole o link veilchat://...'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.contains('veilchat://')) {
                final id = text.contains('id=')
                    ? text.split('id=')[1].split('&')[0]
                    : 'peer-${Random().nextInt(9999)}';
                setState(() {
                  _contacts.add({'id': id, 'name': id});
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Conectado com $id')),
                );
              }
            },
            child: const Text('Conectar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_activeChat != null) {
      return WebChatPage(
        remoteId: _activeChat!,
        onBack: () => setState(() => _activeChat = null),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('VeilChat')),
      body: _contacts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[600]),
                    const SizedBox(height: 16),
                    const Text(
                      'Nenhuma conversa ainda',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gere um convite e envie para a outra pessoa.\nOu aceite o convite dela.',
                      style: TextStyle(color: Colors.grey[500]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text('Seu ID: $_myId', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            )
          : ListView.builder(
              itemCount: _contacts.length,
              itemBuilder: (context, i) {
                final c = _contacts[i];
                return ListTile(
                  leading: CircleAvatar(child: Text(c['name']![0].toUpperCase())),
                  title: Text(c['name']!),
                  onTap: () => setState(() => _activeChat = c['id']),
                );
              },
            ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'gen',
            onPressed: _generateInvite,
            child: const Icon(Icons.qr_code),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'acc',
            onPressed: _acceptInvite,
            child: const Icon(Icons.person_add),
          ),
        ],
      ),
    );
  }
}

class WebChatPage extends StatefulWidget {
  final String remoteId;
  final VoidCallback onBack;

  const WebChatPage({super.key, required this.remoteId, required this.onBack});

  @override
  State<WebChatPage> createState() => _WebChatPageState();
}

class _WebChatPageState extends State<WebChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'text': text, 'outgoing': true});
      _messages.add({'text': 'Eco: $text', 'outgoing': false});
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
        title: Text(widget.remoteId),
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text('Envie a primeira mensagem'))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final msg = _messages[_messages.length - 1 - i];
                      final outgoing = msg['outgoing'] as bool;
                      return Align(
                        alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: outgoing ? Theme.of(context).colorScheme.primary : Colors.grey[800],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(msg['text'] as String, style: const TextStyle(color: Colors.white)),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Mensagem...',
                        filled: true,
                        fillColor: Colors.grey[900],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
