# Arquitetura Detalhada - VeilChat

## 1. Modelo de Ameaça

Protegemos contra:
- Servidores maliciosos ou comprometidos
- Observadores de rede (ISP, governos)
- Correlação de metadados (quem fala com quem)
- Vazamento de histórico

Não protegemos (ainda) contra:
- Comprometimento físico do dispositivo
- Malware no dispositivo
- Ataques de correlação de tráfego muito avançados (sem Tor completo)

## 2. Protocolo de Sessão

Usamos o **Signal Protocol** completo via `libsignal`:
- **X3DH** para estabelecimento inicial de sessão
- **Double Ratchet** para perfect forward secrecy e post-compromise security
- **Sealed Sender** para que o relay não saiba o remetente
- Suporte futuro a **Kyber** (pós-quântico) já disponível no libsignal

## 3. Transportes

### Preferencial: WebRTC DataChannel (P2P puro)
- Após a sessão criptográfica estar estabelecida, troca de SDP/ICE via canal seguro ou signaling temporário.
- Mensagens viajam direto entre dispositivos.
- Servidor de signaling só vê dados cifrados e temporários.

### Fallback: Relay com Sealed Sender
- Quando um dos lados está offline ou NAT impede P2P.
- O relay recebe apenas:
  - Destinatário (endereço da fila)
  - Blob cifrado
  - Tamanho (com padding)
- Com Sealed Sender, o remetente fica oculto.

### Futuro: Mesh offline
- Bluetooth / Wi-Fi Direct (inspirado no Briar)

## 4. Identidade

Não existe conta.
- Cada instalação gera um `IdentityKeyPair` único.
- Contatos são estabelecidos exclusivamente via **convites de uso único**.
- Após o primeiro contato, a sessão é mantida localmente.
- Não há lista de contatos no servidor.

## 5. Próximos módulos a implementar

```
lib/
├── core/
│   ├── crypto/
│   │   ├── identity_manager.dart      ← já iniciado
│   │   ├── session_manager.dart
│   │   └── sealed_sender.dart
│   ├── storage/
│   │   └── database.dart              (Drift)
│   └── network/
│       ├── webrtc_transport.dart
│       └── relay_client.dart
├── features/
│   ├── chat/
│   └── contacts/
└── main.dart
```

## Referências de projetos excelentes
- SimpleX Chat (melhor modelo de zero-ID)
- FunChat (Flutter + Signal + WebRTC)
- Spectre (Sealed Sender)
- libsignal oficial (Rust)
