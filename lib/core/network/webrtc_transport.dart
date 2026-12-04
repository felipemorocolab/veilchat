import 'package:flutter_webrtc/flutter_webrtc.dart';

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
      print('ICE Candidate: ${candidate.candidate}');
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
    return offer.sdp ?? '';
  }

  Future<void> setRemoteOffer(String sdp) async {
    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(sdp, 'offer'),
    );
  }

  Future<String> createAnswer() async {
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);
    return answer.sdp ?? '';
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
