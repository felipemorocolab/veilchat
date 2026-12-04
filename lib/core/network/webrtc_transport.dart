import 'dart:async';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../crypto/session_manager.dart';
import 'secure_signaling.dart';

class WebRTCTransport {
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;
  SecureSignaling? _signaling;

  Future<void> initialize({SecureSignaling? signaling}) async {
    _signaling = signaling;

    final config = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ]
    };
    _peerConnection = await createPeerConnection(config);

    _peerConnection!.onIceCandidate = (candidate) async {
      if (candidate.candidate != null && _signaling != null) {
        await _signaling!.sendSdp('ice', candidate.candidate!);
      }
    };

    _dataChannel = await _peerConnection!.createDataChannel(
      'veilchat',
      RTCDataChannelInit(),
    );

    _dataChannel!.onMessage = (message) {
      print('Mensagem recebida via WebRTC');
    };
  }

  Future<String> createOffer() async {
    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);
    final sdp = offer.sdp ?? '';
    if (_signaling != null) {
      await _signaling!.sendSdp('offer', sdp);
    }
    return sdp;
  }

  Future<void> handleRemoteMessage(Uint8List ciphertext) async {
    if (_signaling == null) return;
    final data = await _signaling!.receiveAndDecrypt(ciphertext);
    if (data == null) return;

    final action = data['action'] as String?;
    final sdp = data['sdp'] as String?;

    if (action == 'offer' && sdp != null) {
      await setRemoteOffer(sdp);
      await createAnswer();
    } else if (action == 'answer' && sdp != null) {
      await _peerConnection!.setRemoteDescription(
        RTCSessionDescription(sdp, 'answer'),
      );
    } else if (action == 'ice' && sdp != null) {
      await _peerConnection!.addCandidate(
        RTCIceCandidate(sdp, '', 0),
      );
    }
  }

  Future<void> setRemoteOffer(String sdp) async {
    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(sdp, 'offer'),
    );
  }

  Future<String> createAnswer() async {
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);
    final sdp = answer.sdp ?? '';
    if (_signaling != null) {
      await _signaling!.sendSdp('answer', sdp);
    }
    return sdp;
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
