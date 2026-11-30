# Plano de Execução — CofreMobile3

## 1. Decisão de arquitetura

O app **não acessa o banco direto**. O Prisma só roda em Node.js, e deixar banco e chave de cifra dentro do celular quebraria a segurança do cofre: quem tivesse o APK teria a `VAULT_KEY`.

```
[App Flutter]  --HTTPS + JWT-->  [API Node/Express]  --Prisma-->  [SQLite/Postgres]
  telas, estado,                   regras de negócio,
  token seguro                     2FA, cifra AES-256-GCM
```

- **Backend:** reaproveitado do Tópicos 2 (`backend/`). Continua sendo a fonte das regras de negócio e mantém os testes Jest.
- **App:** cliente Flutter que substitui o front React. Guarda o JWT no `flutter_secure_storage` (Keystore no Android e Keychain no iOS), e não no `localStorage`.
- **Ajustes previstos no backend:** CORS não afeta app nativo, então não precisa mexer. A API precisa ficar acessível pela rede local ou por túnel (Cloudflare/Render) para testar em celular físico.

## 2. Regras de negócio (mesmas do Tópicos 2)

| # | Regra |
|---|-------|
| RN01 | E-mail único; senha com hash bcrypt |
| RN02 | Login devolve JWT (1h); rotas protegidas exigem `Authorization: Bearer` |
| RN03 | Erro de login é genérico ("e-mail ou senha incorretos"), sem dizer qual dos dois errou |
| RN04 | Com 2FA ativo, o login exige o código TOTP, pedido só depois da senha correta |
| RN05 | Ativar 2FA: gera o segredo e o QR code, e o 2FA só vale depois de confirmar o 1º código |
| RN06 | Desativar 2FA exige a senha e um código válido |
| RN07 | **Só dá para adicionar senha com 2FA ativo** |
| RN08 | Senhas cifradas com AES-256-GCM; a listagem nunca traz a senha, que só aparece em "revelar" |
| RN09 | Toda ação na credencial (criar/atualizar/revelar/excluir/restaurar) vai para o histórico |
| RN10 | Nome de pasta único por usuário (entre as pastas ativas) |
| RN11 | Excluir pasta manda ela e as senhas dela para a lixeira |
| RN12 | A lixeira guarda por 30 dias e depois apaga de vez |
| RN13 | Restaurar pasta com nome repetido acrescenta "(restaurada)" ao nome; senha cuja pasta foi excluída volta sem pasta |
| RN14 | Gerador de senha: 8–128 caracteres, com pelo menos um caractere de cada conjunto ativo |
| RN15 | Rate limit no login/registro (20 tentativas a cada 15 min) |

## 3. Diferenciais mobile (opcionais, se der tempo)

- **Desbloqueio por biometria** (`local_auth`): ao reabrir o app com token válido, pede a digital ou o rosto
- **Copiar senha com limpeza automática** da área de transferência (30s)
- **Bloquear captura de tela** na tela de senha revelada (`FLAG_SECURE` no Android)
- **Abrir o app autenticador direto** pelo link `otpauth://`, porque no celular não tem como escanear o QR code da própria tela. Mostrar também o segredo em texto para copiar

## 4. Telas do app

1. Login (e-mail e senha, depois o código 2FA quando o servidor responder `TOTP_REQUIRED`)
2. Cadastro
3. Cofre: lista de credenciais, busca, filtro por pasta e botão "+" (bloqueado sem 2FA, com aviso)
4. Formulário de credencial, com o gerador de senha
5. Detalhe da credencial: revelar, copiar e histórico
6. Pastas: criar, renomear e excluir
7. Lixeira: restaurar, excluir agora e esvaziar
8. Conta: editar dados, ativar/desativar 2FA e excluir conta
9. Sobre

## 5. Estrutura do app (`app/lib/`)

```
lib/
├── main.dart
├── core/          config (API_URL), cliente HTTP (dio + interceptor JWT), erros
├── models/        Usuario, Pasta, Credencial, LogAcesso, Lixeira
├── services/      AuthService, CredencialService, PastaService, LixeiraService...
├── state/         estado de sessão (Provider/ChangeNotifier)
└── screens/       uma pasta por tela
```

Gerência de estado: **Provider + ChangeNotifier**, que é simples e o padrão mais ensinado. Riverpod e Bloc ficam de fora para não complicar.

## 6. Testes

| Camada | Ferramenta | O que cobre |
|--------|------------|-------------|
| API | Jest + Supertest (já existe) | Todas as RNs no servidor |
| App, unidade | `flutter_test` + `mocktail` | Models (fromJson), services com HTTP mockado, tratamento de erros (`TOTP_REQUIRED`, `TOKEN_EXPIRED`) |
| App, widget | `flutter_test` | Telas isoladas: validação de formulário, botão "+" bloqueado sem 2FA, campo de código aparecendo |
| App, E2E | `integration_test` | Fluxos completos contra a API de teste, como o Playwright fazia: cadastro → ativar 2FA → criar senha → lixeira |

## 7. Fases de execução

| Fase | Entrega | Pronto quando |
|------|---------|---------------|
| **0. Ambiente** | Flutter SDK, Android Studio/emulador, `flutter doctor` ok | `flutter doctor` sem erros |
| **1. Base** | `flutter create app`, estrutura de pastas, config de `API_URL`, cliente dio | O app abre e chama `GET /` da API |
| **2. Autenticação** | Login, cadastro, token seguro, logout, expiração do token volta para o login | Teste de widget e de unidade passando |
| **3. 2FA** | Ativar (QR, link e segredo), confirmar código, login com código, desativar | Fluxo completo com Google Authenticator |
| **4. Cofre** | Listar, buscar, criar, editar, excluir, revelar, copiar, histórico, gerador | RN07–RN09 e RN14 visíveis no app |
| **5. Pastas** | CRUD de pastas e filtro | RN10 e RN11 |
| **6. Lixeira** | Listar, restaurar, excluir agora, esvaziar | RN12 e RN13 |
| **7. Conta** | Editar perfil e excluir conta | — |
| **8. Testes E2E** | `integration_test` dos fluxos principais | Rodando no emulador |
| **9. Diferenciais** | Biometria, limpeza da área de transferência, FLAG_SECURE | Opcional |
| **10. Entrega** | README, prints, APK de release, apresentação | `flutter build apk` |

## 8. Pendências

Enunciado oficial: `DesenvMobile-III-TrabalhoFinal.pdf` (fora do repo). Pede app Flutter, gerenciamento de estado,
persistência, integração externa, recurso do dispositivo, documento do projeto, APK e vídeo de ~5 min.

- [x] Repositório `CofreMobile3` no GitHub (martinsotavio)
- [x] Backend reaproveitado do Tópicos 2: aceito, fica como está (Jest: 86/86)
- [x] Fase 0: Flutter SDK, Android SDK, JDK 21 em `~/development/jdk-21`, emulador `cofre_leve`
- [x] Fases 1–7: app completo (auth, 2FA, cofre, pastas, lixeira, conta)
- [x] Fase 8: E2E rodando no emulador (`app/tool/e2e.sh`), testes de unidade/widget
- [~] Fase 9: biometria e limpeza da área de transferência feitas; FLAG_SECURE pendente
- [x] Documento do projeto (`docs/DOCUMENTACAO.md`) e README
- [ ] Fase 10: prints, APK de release, roteiro + usuário de demonstração, vídeo
- [ ] **Confirmar com o professor:** a seção 7 "Apresentação Final" do enunciado está vazia. A seção 6 pede vídeo de ~5 min
  (objetivo, funcionalidades, execução, decisões técnicas). Provavelmente vídeo + apresentação ao vivo: ver prazo e duração

### PC com pouca RAM (7 GB)

Rodar **um processo pesado por vez**: Gradle e emulador juntos travaram o PC em 30/11.
`app/tool/e2e.sh` faz isso em sequência. O Gradle está limitado a 1,5 GB em `android/gradle.properties`
e o emulador roda com teto de 2,5 GB (`systemd-run -p MemoryMax`).

## 9. Retomar em outro PC

```bash
git clone https://github.com/martinsotavio/CofreMobile3.git
cd CofreMobile3/backend && npm install && cp .env.example .env   # preencher JWT_SECRET e VAULT_KEY
npx prisma migrate deploy && npm test                            # confere se a API está ok
flutter doctor                                                   # confere o ambiente mobile
```
