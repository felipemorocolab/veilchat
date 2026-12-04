# VeilChat

Chat com **zero identidade permanente** e máxima privacidade.

- Sem telefone, e-mail ou conta central
- Identidade só no dispositivo
- Signal Protocol (X3DH + Double Ratchet)
- Convite por QR / link de uso único
- P2P WebRTC + relay cifrado
- Mensagens efêmeras
- Safety Number

## Rodar o app

### Mobile (Android / iOS)

```bash
git clone https://github.com/felipemorocolab/veilchat.git
cd veilchat
flutter pub get
flutter pub run build_runner build
flutter run
```

### Web (teste rápido no navegador)

```bash
flutter run -d chrome
```

Ou gere o build estático:

```bash
flutter build web
```

Os arquivos ficam em `build/web`. Você pode servir com qualquer servidor estático.

## Como convidar alguém

1. Abra o app → **Gerar Convite**.
2. Compartilhe o link ou QR por qualquer canal (WhatsApp, e-mail, etc.).
3. A outra pessoa cola o link ou escaneia o QR em **Aceitar Convite**.
4. A sessão é estabelecida e vocês podem conversar.

O link contém apenas chaves públicas.

## Gerar APK (Android)

```bash
flutter build apk --release
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

## Estrutura

- `lib/core/crypto/` — Identity, Session, Invite Parser, Safety Number
- `lib/core/network/` — WebRTC + Secure Signaling + Relay
- `lib/core/storage/` — Drift (mensagens + stores do Signal)
- `lib/features/` — UI (Invite, Chat, Contacts)

## Licença

AGPL-3.0
