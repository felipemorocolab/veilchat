import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/crypto/invite_parser.dart';
import '../../core/crypto/session_manager.dart';

class QrScannerPage extends StatefulWidget {
  final SessionManager session;

  const QrScannerPage({super.key, required this.session});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final MobileScannerController controller = MobileScannerController();
  String _status = 'Aponte para o QR de convite';
  bool _processing = false;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() {
      _processing = true;
      _status = 'Processando...';
    });

    final link = barcode!.rawValue!;
    final payload = InviteParser.parseLink(link);
    if (payload == null) {
      setState(() {
        _status = 'QR inválido';
        _processing = false;
      });
      return;
    }

    final bundle = InviteParser.bundleFromPayload(payload);
    if (bundle == null) {
      setState(() {
        _status = 'Falha ao ler PreKeyBundle';
        _processing = false;
      });
      return;
    }

    try {
      final remoteId = 'peer-${payload['regId']}';
      await widget.session.establishSession(remoteId, bundle);
      if (mounted) {
        setState(() => _status = 'Sessão estabelecida com $remoteId!');
        await Future.delayed(const Duration(seconds: 1));
        Navigator.pop(context, remoteId);
      }
    } catch (e) {
      setState(() {
        _status = 'Erro: $e';
        _processing = false;
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear Convite')),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: MobileScanner(
              controller: controller,
              onDetect: _onDetect,
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_status, textAlign: TextAlign.center),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
