# VeilChat

**Chat com privacidade máxima e zero identidade persistente.**

App de mensagens peer-to-peer / híbrido focado em **eliminar metadados** e rastreamento. Nada de número de telefone, email ou ID permanente. Conexões via links/QR de uso único. Mensagens nunca são legíveis por nenhum servidor.

## Diferencial

| Característica              | Signal | Session | SimpleX | VeilChat (alvo) |
|----------------------------|--------|---------|---------|-----------------|
| Sem telefone               | Não    | Sim     | Sim     | Sim             |
| Sem ID permanente          | Não    | Parcial | Sim     | Sim             |
| P2P direto (WebRTC)        | Não    | Não     | Não     | Sim (preferencial) |
| Sealed Sender (metadados)  | Sim    | Parcial | Sim     | Sim             |
| Relays anônimos opcionais  | Não    | Sim     | Sim     | Sim             |
| Código aberto auditável    | Sim    | Sim     | Sim     | Sim             |
| Offline mesh (futuro)      | Não    | Não     | Não     | Planejado       |

## Arquitetura

```
┌──────────────────┐         ┌──────────────────┐
│   Dispositivo A │◄───────►│   Dispositivo B │
│  (Flutter App)  │  WebRTC │  (Flutter App)  │
│                 │ DataCh. │                 │
│  - Chaves locais│         │  - Chaves locais│
│  - DB cifrado   │         │  - DB cifrado   │
└────────┬────────┘         └────────┬────────┘
         │                           │
         │  (quando P2P impossível)  │
         ▼                           ▼
┌────────────────────────────────────────────────────┐
│         Relay anônimo (opcional)            │
│  - Só vê blobs cifrados                     │
│  - Sealed Sender → não sabe quem enviou     │
│  - Sem armazenamento permanente             │
│  - Pode ser self-hosted ou rede pública     │
└───────────────────────────────────────────────────────┘
```

### Fluxo de conexão (zero identidade)
1. Usuário A gera par de chaves localmente (Ed25519 + X25519).
2. A cria um **link de convite de uso único** (contém prekey bundle cifrado).
3. A compartilha o link/QR por canal externo (pessoalmente, Signal, etc.).
4. B escaneia → estabelece sessão Signal Protocol (X3DH).
5. Comunicação preferencial via WebRTC DataChannel (P2P puro).
6. Fallback: relay com sealed sender (o relay não sabe quem enviou).

### Stack tecnológica
- **Frontend**: Flutter (Android, iOS, Desktop, Web)
- **Criptografia**: `libsignal` (wrapper oficial do libsignal Rust — Double Ratchet, X3DH, Sealed Sender, suporte a pós-quântico)
- **Transporte P2P**: `flutter_webrtc` (DataChannels)
- **Armazenamento**: Drift (SQLite) + criptografia local
- **Signaling / Relay**: Servidor mínimo (Go ou Rust) ou Cloudflare Worker. Pode ser totalmente self-hosted.
- **Estado**: Riverpod
- **Sem telemetria**, sem analytics, sem contas centrais.

## Status atual
Este é o esqueleto inicial do projeto. Próximos passos:

1. [ ] Geração de identidade e prekeys
2. [ ] Implementação de sessão Signal (enviar/receber)
3. [ ] WebRTC DataChannel básico
4. [ ] UI mínima de chat
5. [ ] Relay sealed-sender
6. [ ] Verificação de chave de segurança (safety numbers)
7. [ ] Mensagens efêmeras por padrão

## Como começar (desenvolvimento)

```bash
# Requisitos: Flutter 3.24+ e Dart 3.5+
flutter create --platforms=android,ios,macos,linux,windows,web veilchat
cd veilchat

# Adicionar dependências principais
flutter pub add libsignal flutter_webrtc riverpod drift sqlite3_flutter_libs
# ... outras conforme necessidade
```

## Princípios de privacidade

- Nenhuma mensagem em texto claro sai do dispositivo.
- Nenhum servidor armazena histórico.
- Metadados minimizados ao máximo (sealed sender + padding de mensagens).
- Código 100% aberto. Builds reproduzíveis planejados.
- O usuário controla seus relays (pode rodar o próprio).

## Licença
AGPL-3.0 (recomendado para apps de comunicação para garantir que modificações também sejam abertas).

---

**Vamos construir isso juntos.**  
Próximo passo sugerido: implementar o módulo de identidade e criptografia.
