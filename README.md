# CofreMobile3 — Cofre de Senhas Mobile

Trabalho da disciplina Desenvolvimento Mobile III.

Versão mobile (Flutter) do Cofre de Senhas feito em Tópicos de Desenvolvimento 2. As regras de negócio são as mesmas: conta com login JWT, verificação em duas etapas (TOTP), senhas cifradas no servidor (AES-256-GCM), pastas, lixeira com 30 dias e histórico de acesso.

## Estrutura

```
CofreMobile3/
├── backend/   API Node.js + Express + Prisma (veio do projeto de Tópicos 2)
├── app/       App Flutter (Dart), criado com `flutter create`
└── docs/      Plano de execução e regras de negócio
```

## Tecnologias

- App: Flutter, Dart, dio (HTTP), flutter_secure_storage (token), go_router, flutter_test e integration_test
- API: Node.js, Express, Prisma, SQLite, JWT, bcrypt, otplib (2FA), zod, Jest e Supertest

## Como rodar

API:

```bash
cd backend
npm install
cp .env.example .env    # preencher JWT_SECRET e VAULT_KEY
npx prisma migrate deploy
npm run dev
```

App (em outro terminal, com emulador aberto ou celular conectado):

```bash
cd app
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:3000   # emulador Android
```

No emulador Android, `10.0.2.2` é o `localhost` do computador. Em celular físico, use o IP do PC na rede (ex.: `http://192.168.0.10:3000`).

## Testes

```bash
cd backend && npm test
cd app && flutter test
cd app && flutter test integration_test
```

## Autor

Otávio Marques
