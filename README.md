# Cofre de Senhas Mobile

Trabalho da disciplina Desenvolvimento Mobile III.

Repositório: https://github.com/martinsotavio/CofreMobile3

- APK para Android: https://github.com/martinsotavio/CofreMobile3/releases/download/v1.0/CofreMobile3.apk
- Vídeo da apresentação: https://youtu.be/FGDNqkjsaQo

Versão mobile do Cofre de Senhas feito em Tópicos de Desenvolvimento 2. A API em Node.js é a mesma; o front-end em React virou um app Flutter para Android. O usuário cria uma conta, faz login (JWT), ativa a verificação em duas etapas e guarda suas senhas em pastas. As senhas ficam cifradas no banco (AES-256-GCM) e só aparecem quando o usuário toca para ver. O que é excluído vai para a lixeira e pode ser restaurado em até 30 dias.

## Tecnologias

- App: Flutter 3.50, Dart, Provider, go_router, dio, flutter_secure_storage, local_auth (biometria), shared_preferences, mocktail e integration_test
- Back-end: Node.js, Express, Prisma, SQLite, JWT, bcrypt, otplib (2FA), zod, Jest e Supertest

## Como rodar

Precisa do Node.js 22 ou superior, do Flutter e de um emulador Android (ou celular com depuração USB).

```bash
git clone https://github.com/martinsotavio/CofreMobile3.git
cd CofreMobile3
```

API:

```bash
cd backend
npm install
cp .env.example .env    # preencher JWT_SECRET e VAULT_KEY
npx prisma migrate deploy
npm run dev
```

A API roda em http://localhost:3000 e a documentação das rotas fica em http://localhost:3000/docs.

App (em outro terminal, com o emulador aberto):

```bash
cd app
flutter pub get
flutter run
```

O app procura a API em `http://10.0.2.2:3000`, que é o `localhost` do computador visto de dentro do emulador. Num celular de verdade, passar o IP do PC na rede:

```bash
flutter run --dart-define=API_URL=http://192.168.0.10:3000
```

Para gerar o APK:

```bash
flutter build apk --release --dart-define=API_URL=http://192.168.0.10:3000
```

## Testes

```bash
cd backend
npm test
```

```bash
cd app
flutter test
```

Teste ponta a ponta no emulador (com a API rodando):

```bash
cd app
flutter test integration_test
```

Em PC com pouca memória, `app/tool/e2e.sh` faz o mesmo rodando um processo pesado por vez.

## Autor

Otávio Marques
