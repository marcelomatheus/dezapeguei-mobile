# Dezapeguei (Flutter)

Aplicativo Flutter do marketplace P2P Dezapeguei, com autenticação, catálogo de ofertas, chat em tempo real, listas de desejos e gestão de perfil.

## Arquitetura e pastas
- `lib/core`: fundamentos compartilhados
	- `constants/`: URLs de API/WebSocket, chaves de storage, enums.
	- `database/hive_service.dart`: inicialização do Hive, persistência de tokens, usuário, cache de ofertas/categorias/chats/mensagens e metadados de sincronização.
	- `network/dio_client.dart`: cliente HTTP com interceptors, inclusão automática de bearer token e refresh de token via refreshToken (secure storage + cache). Suporte a uploads multipart.
	- `router/app_router.dart`: rotas com `go_router`, redirecionamento por estado de autenticação e proteção de rotas.
	- `theme/app_theme.dart`: tema light (Material 3), cores e estilos globais.
	- `widgets/`: componentes compartilhados.
- `lib/features`: módulos de domínio
	- `auth`: login/registro, provider de sessão, DTOs, telas de login/registro.
	- `categories`: listagem/filtro de categorias.
	- `offers`: CRUD de ofertas, upload de imagens, filtros por status/categoria/busca; providers e telas (lista, detalhe, criar, editar, minhas ofertas).
	- `chats`: chat em tempo real com `socket_io_client`, sincronismo de mensagens e marcação de lidas.
	- `notifications`: (estrutura para push/in-app).
	- `profile`/`users`: perfil próprio e perfil de vendedor.
	- `sales`: fluxo de vendas (esqueleto).
	- `wishlists`: listas de desejos (criação, padrão, associação de ofertas).
- `lib/shared`: utilidades/estilos compartilhados.

## Principais bibliotecas
- UI/Roteamento: `go_router`, `intl`, `shimmer`, `cached_network_image`, `flutter_image_compress`.
- Estado: `provider`.
- Rede: `dio` (interceptors e multipart), `socket_io_client` (WebSocket).
- Persistência: `hive`/`hive_flutter` (cache + auth), `flutter_secure_storage` (refresh token).
- Outras: `flutter_dotenv` (env), `image_picker`, `uuid`, `equatable`.

## Especificidades
- **Autenticação e tokens**: access token no Hive; refresh token no secure storage com fallback em cache Hive. Interceptor renova tokens ao receber 401 e reenvia a requisição original.
- **Cache offline**: Hive guarda ofertas, categorias, chats, mensagens e timestamp do último evento para sincronizar perdas.
- **WebSocket**: `ChatSocketClient` conecta via `WS_URL`, autentica com token, faz sync incremental (`missedMessages`, `syncMessages`), emite `message`, `messageSent`, `markAsRead`.
- **Uploads de imagem**: via `OfferRepository.uploadImages` (multipart `dio`), com compressão/seleção (`image_picker`, `flutter_image_compress`).
- **Navegação protegida**: `go_router` redireciona para `/login` se não autenticado e garante `/home` para sessões válidas.
- **Variáveis de ambiente**: `.env` provê `API_URL`, `WS_URL` (fallbacks em `ApiConstants`).

## Funcionalidades
- Registro/login, persistência de sessão e refresh automático de token.
- Catálogo de ofertas com filtros, busca, criação/edição/exclusão e upload de imagens.
- Detalhe de oferta e perfil de vendedor.
- Chat em tempo real com sync de mensagens perdidas e marcação de lidas.
- Listas de desejos com nome padrão e associação de ofertas.
- Perfil do usuário (visualização/edição) e categorias gerenciáveis.

## Como executar
1) Pré-requisitos: Flutter SDK 3.9+, Android/iOS/Web toolchains, emulador ou device. Redis/DB não são necessários para o app, apenas o backend em execução.
2) Configure `.env` na raiz do app Flutter:
```
API_URL=https://seu-backend/api
WS_URL=wss://seu-backend/ws
```
3) Instale dependências: `flutter pub get`.
4) Rode: `flutter run` (selecione dispositivo/emulador) ou `flutter run -d chrome` para web.
5) Builds: `flutter build apk` / `flutter build ios` / `flutter build web` conforme alvo.
