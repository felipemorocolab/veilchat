import 'package:flutter/material.dart';

void main() {
  runApp(const VeilChatWebApp());
}

class VeilChatWebApp extends StatelessWidget {
  const VeilChatWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeilChat',
      theme: ThemeData.dark(useMaterial3: true),
      home: const WebHomePage(),
    );
  }
}

class WebHomePage extends StatelessWidget {
  const WebHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VeilChat')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'VeilChat',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Chat com zero identidade e máxima privacidade',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            const Text(
              'Esta é a versão web de demonstração.\n\n'
              'O app nativo (Android/iOS) tem o protocolo Signal completo, '
              'WebRTC e mensagens efêmeras.\n\n'
              'Aqui você pode ver a interface e o fluxo de convite.',
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.qr_code),
              label: const Text('Gerar Convite (demo)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.person_add),
              label: const Text('Aceitar Convite (demo)'),
            ),
            const Spacer(),
            const Text(
              'Código aberto · Sem conta · Sem telefone',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
