import 'package:flutter_webrtc/flutter_webrtc.dart';

/// Transporte P2P usando WebRTC DataChannels.
/// Preferencial para mensagens em tempo real (sem relay).
class WebRTCTransport {
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;

  Future<void> initialize() async {
    final config = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ]
    };
    _peerConnection = await createPeerConnection(config);

    _peerConnection!.onIceCandidate = (candidate) {
      // Enviar candidate via signaling seguro
    };

    _dataChannel = await _peerConnection!.createDataChannel(
      'veilchat',
      RTCDataChannelInit(),
    );

    _dataChannel!.onMessage = (message) {
      // Receber mensagem cifrada
    };
  }

  Future<void> send(String encryptedPayload) async {
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      await _dataChannel!.send(RTCDataChannelMessage(encryptedPayload));
    }
  }

  Future<void> close() async {
    await _dataChannel?.close();
    await _peerConnection?.close();
  }
}
