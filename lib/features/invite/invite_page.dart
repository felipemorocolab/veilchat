import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/crypto/identity_manager.dart';

class InvitePage extends StatelessWidget {
  final IdentityManager identity;

  const InvitePage({super.key, required this.identity});

  @override
  Widget build(BuildContext context) {
    final link = identity.createInviteLink();

    return Scaffold(
      appBar: AppBar(title: const Text('Convidar contato')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Mostre este QR ou compartilhe o link',
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              QrImageView(
                data: link,
                version: QrVersions.auto,
                size: 250,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 24),
              SelectableText(
                link,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Este convite é de uso único e contém apenas dados públicos.',
                style: TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
