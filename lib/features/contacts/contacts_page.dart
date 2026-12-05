import 'package:flutter/material.dart';
import '../../core/crypto/session_manager.dart';
import '../../core/storage/database.dart';
import '../chat/chat_page.dart';

class ContactsPage extends StatefulWidget {
  final SessionManager session;
  final AppDatabase? database;

  const ContactsPage({
    super.key,
    required this.session,
    this.database,
  });

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    if (widget.database == null) {
      setState(() {
        _contacts = [];
        _loading = false;
      });
      return;
    }
    final rows = await widget.database!.select(widget.database!.contacts).get();
    if (!mounted) return;
    setState(() {
      _contacts = rows;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conversas')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhuma conversa ainda.\nAceite um convite para começar.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: _contacts.length,
                  itemBuilder: (context, index) {
                    final c = _contacts[index];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(c.displayName ?? c.remoteId),
                      subtitle: Text(c.remoteId),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatPage(
                              session: widget.session,
                              remoteId: c.remoteId,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
