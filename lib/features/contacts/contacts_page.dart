import 'package:flutter/material.dart';
import '../../core/crypto/session_manager.dart';
import '../chat/chat_page.dart';

class ContactsPage extends StatelessWidget {
  final SessionManager session;

  const ContactsPage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    // Lista simples por enquanto. Depois virá do banco.
    final contacts = <String>['contato-demo'];

    return Scaffold(
      appBar: AppBar(title: const Text('Conversas')),
      body: contacts.isEmpty
          ? const Center(
              child: Text(
                'Nenhuma conversa ainda.\nUse o convite para começar.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final id = contacts[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(id),
                  subtitle: const Text('Toque para abrir'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatPage(
                          session: session,
                          remoteId: id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Futuro: adicionar contato via convite
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Use o menu principal para aceitar um convite')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
