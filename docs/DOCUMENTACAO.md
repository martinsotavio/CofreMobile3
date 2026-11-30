# Cofre de Senhas Mobile — Documentação do Projeto

Trabalho Final de Desenvolvimento Mobile III — Universidade de Passo Fundo
Aluno: Otávio Marques
Repositório: https://github.com/martinsotavio/CofreMobile3

## 1. Descrição da solução

**Nome do aplicativo:** Cofre de Senhas Mobile

**Problema:** as pessoas usam dezenas de contas e acabam repetindo a mesma senha ou anotando em lugares inseguros (bloco de notas, papel, planilha). Quando um site vaza, todas as contas com aquela senha ficam expostas.

**Solução:** um cofre de senhas no celular. O usuário guarda o login e a senha de cada site num só lugar, protegido por senha mestra, verificação em duas etapas e biometria. As senhas ficam cifradas no servidor e só aparecem quando o usuário pede. O app também gera senhas fortes, para que cada conta tenha uma diferente.

O projeto é a versão mobile do Cofre de Senhas feito em Tópicos de Desenvolvimento 2. A API em Node.js é a mesma e já estava testada; o front-end em React foi substituído por este app Flutter.

**Público-alvo:** qualquer pessoa que tenha muitas contas online e queira parar de repetir senhas. Também serve para profissionais que guardam acessos de trabalho (sistemas, servidores, clientes) separados em pastas.

**Principais funcionalidades:**

- Criar conta, entrar e sair; a sessão expira sozinha depois de 1 hora
- Verificação em duas etapas (2FA) com app autenticador (Google Authenticator e similares)
- Desbloqueio por biometria (digital ou rosto) ao voltar para o app
- Guardar, editar, buscar e excluir senhas; ver a senha só ao tocar em "revelar"
- Copiar senha, com limpeza automática da área de transferência em 30 segundos
- Gerador de senhas fortes, com tamanho e tipos de caractere configuráveis
- Histórico de cada senha (quando foi criada, alterada, revelada, excluída, restaurada)
- Pastas para organizar as senhas, com filtro no cofre
- Lixeira: o que é excluído fica 30 dias e pode ser restaurado
- Tema claro e escuro; layout que se adapta a celular e tablet

## 2. Requisitos funcionais

| # | Requisito |
|---|-----------|
| RF01 | O usuário poderá criar uma conta com nome, e-mail e senha |
| RF02 | O usuário poderá entrar com e-mail e senha e sair da conta |
| RF03 | O usuário poderá ativar a verificação em duas etapas lendo um QR code, abrindo o app autenticador direto do celular ou digitando a chave |
| RF04 | Com o 2FA ativo, o login pedirá também o código de 6 dígitos |
| RF05 | O usuário poderá desativar o 2FA informando a senha e um código válido |
| RF06 | O usuário só poderá guardar senhas depois de ativar o 2FA |
| RF07 | O usuário poderá cadastrar, editar, consultar e excluir senhas (título, site, login, senha, notas e pasta) |
| RF08 | O usuário poderá buscar senhas pelo título e filtrar por pasta |
| RF09 | O usuário poderá revelar e copiar uma senha; a cópia é apagada da área de transferência após 30 segundos |
| RF10 | O usuário poderá gerar uma senha forte (8 a 128 caracteres, escolhendo maiúsculas, minúsculas, números e símbolos) |
| RF11 | O usuário poderá consultar o histórico de ações de cada senha |
| RF12 | O usuário poderá criar, renomear e excluir pastas; o nome da pasta não se repete |
| RF13 | Ao excluir uma pasta, ela e as senhas dela irão para a lixeira |
| RF14 | O usuário poderá restaurar itens da lixeira, excluí-los na hora ou esvaziar a lixeira; após 30 dias eles são apagados sozinhos |
| RF15 | Ao restaurar uma pasta cujo nome já está em uso, ela voltará como "Nome (restaurada)"; uma senha cuja pasta está na lixeira voltará sem pasta |
| RF16 | O usuário poderá ativar o desbloqueio por biometria; com ele ativo, o app pede a digital ao abrir ou voltar do segundo plano |
| RF17 | O usuário poderá editar o perfil, trocar o tema e excluir a conta |

Regras de segurança que valem para todo o app: a senha da conta é guardada com hash (bcrypt), as senhas do cofre são cifradas com AES-256-GCM, a mensagem de erro do login não diz se o e-mail ou a senha estão errados, e há limite de 20 tentativas de login a cada 15 minutos.

## 3. Tecnologias utilizadas

**App**

| Item | Versão / uso |
|------|--------------|
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Plataforma | Android (testado no emulador com Android 12) |
| provider | 6.1 — gerenciamento de estado |
| go_router | 18.1 — navegação e proteção das rotas |
| dio | 5.11 — chamadas HTTP à API |
| flutter_secure_storage | 11.2 — guarda o token no Keystore do Android |
| shared_preferences | 2.5 — preferências locais (tema, biometria) |
| local_auth | 3.0 — biometria |
| url_launcher | 6.3 — abre o app autenticador pelo link `otpauth://` |
| intl | 0.20 — datas em português |
| flutter_test, mocktail, integration_test | testes de unidade, de widget e ponta a ponta |

**Back-end (o mesmo de Tópicos 2)**

| Item | Versão / uso |
|------|--------------|
| Node.js | 22 |
| Express | 5.2 — API REST |
| Prisma | 6.19 — acesso ao banco |
| SQLite | banco de dados |
| jsonwebtoken | 9.0 — login com JWT (1 hora) |
| bcrypt | hash da senha da conta |
| otplib | 12.0 — códigos TOTP do 2FA |
| zod | 3.25 — validação das requisições |
| Jest e Supertest | testes da API |

**APIs e serviços externos:** a API REST do próprio projeto (documentada com Swagger em `/docs`) e o app autenticador do usuário (Google Authenticator ou similar), integrado pelo padrão TOTP e pelo link `otpauth://`.

## 4. Arquitetura da aplicação

### Visão geral

O app é cliente de uma API REST. O banco e a chave que cifra as senhas ficam só no servidor: se a chave fosse dentro do APK, qualquer pessoa poderia extraí-la e abrir as senhas.

```
┌──────────── App Flutter ────────────┐          ┌──────── API Node.js ────────┐
│ screens  →  state  →  services  ────┼── HTTP ──┼→ rotas → services → Prisma │
│ (telas)    (Provider)  (dio)        │  JSON +  │                     │      │
│                                     │   JWT    │                  SQLite    │
│ Keystore (token)  SharedPreferences │          │  senhas cifradas AES-256   │
└─────────────────────────────────────┘          └────────────────────────────┘
```

### Organização dos diretórios

```
CofreMobile3/
├── backend/                 API Node.js (mesma de Tópicos 2)
├── docs/                    plano de execução e esta documentação
└── app/
    ├── lib/
    │   ├── main.dart        monta as dependências e os Providers
    │   ├── app.dart         MaterialApp, tema e bloqueio ao sair do app
    │   ├── core/            cliente HTTP, rotas, tema, validações, formatação, erros da API
    │   ├── models/          classes de dados (Usuario, Credencial, Pasta, Lixeira...)
    │   ├── services/        uma classe por recurso da API + recursos do aparelho
    │   ├── state/           estados das telas (ChangeNotifier)
    │   ├── screens/         uma pasta por tela
    │   └── widgets/         componentes reaproveitados (menu lateral, diálogos, campo de senha)
    ├── test/
    │   ├── unit/            modelos, serviços, estados, validações, regras da lixeira
    │   └── widget/          telas isoladas (login, cofre, lixeira)
    ├── integration_test/    fluxos completos no emulador contra a API real
    └── tool/e2e.sh          roda os testes ponta a ponta
```

### Padrão arquitetural

Arquitetura em camadas, em que cada camada só conversa com a de baixo:

1. **screens** — só desenham a tela e repassam as ações do usuário. Não chamam a API direto.
2. **state** — guardam o estado de cada parte do app (lista do cofre, pastas, lixeira, sessão) e avisam as telas quando ele muda.
3. **services** — uma classe por recurso da API (`AuthService`, `CredencialService`, `PastaService`, `LixeiraService`...) e uma por recurso do aparelho (`BiometriaService`, `ClipboardService`, `TokenStorage`). Transformam JSON em objetos de `models`.
4. **core/api_client** — o único lugar que faz HTTP. Coloca o token em toda requisição e converte qualquer erro em `ApiException`, com uma mensagem em português e o código da API (`TOTP_REQUIRED`, `TOKEN_EXPIRED`...).

As dependências são criadas uma vez no `main.dart` e entregues por Provider. Por isso os testes trocam os services por versões falsas (mocktail) sem mudar nada nas telas.

### Gerenciamento de estado

**Provider + ChangeNotifier.** Cada estado é uma classe que estende `ChangeNotifier`; a tela lê com `context.watch` e se redesenha quando o estado chama `notifyListeners()`.

- `SessaoState` — estado global: iniciando, deslogado, bloqueado (pedindo biometria) ou logado. O roteador (`go_router`) escuta as mudanças de status e manda para a tela certa: sem sessão vai para o login; com o app bloqueado vai para a biometria. Assim nenhuma tela precisa checar se o usuário está logado.
- `CofreState`, `PastasState`, `LixeiraState` — listas de cada aba. Herdam de `Carregavel`, que cuida do "carregando" e do erro de forma igual em todas.
- `PreferenciasState` — tema e biometria, salvos no aparelho.

As abas principais (Cofre, Pastas, Lixeira, Conta) ficam num `StatefulShellRoute`: cada uma mantém sua rolagem e estado ao trocar de aba, e os dados são recarregados ao entrar, porque uma aba pode ter mudado o que a outra mostra (por exemplo, restaurar da lixeira).

### Componentes de interface usados

Scaffold, AppBar, Drawer (menu lateral), BottomNavigationBar e NavigationRail (em telas largas), Cards, ListView, Forms com validação, Dialogs, BottomSheets (gerador de senha, editar perfil), SnackBars, MaterialBanner (aviso de 2FA desativado), SearchBar, DropdownButtonFormField e RefreshIndicator (puxar para atualizar).

## 5. Como o app atende os requisitos técnicos

| Requisito do enunciado | Como foi atendido |
|------------------------|-------------------|
| 3.1 Interface Flutter | 12 telas com navegação por rotas, menu lateral e abas; layout responsivo troca a barra inferior por menu lateral fixo em telas a partir de 640 px |
| 3.2 Gerenciamento de estado | Provider + ChangeNotifier (seção 4) |
| 3.3 Persistência | Remota: API REST com SQLite. Local: token no Keystore e preferências no SharedPreferences. Ao fechar e abrir o app, a sessão e os dados continuam |
| 3.4 Serviço externo | API REST com autenticação JWT e 2FA por TOTP, integrada ao app autenticador do celular |
| 3.5 Recurso do dispositivo | Biometria (local_auth), armazenamento seguro (Keystore), área de transferência com limpeza automática e abertura de outro app por link (`otpauth://`) |

## 6. Testes

| Onde | Ferramenta | O que cobre | Quantidade |
|------|-----------|-------------|-----------|
| API | Jest + Supertest | Todas as rotas e regras de negócio | 86 |
| App, unidade | flutter_test + mocktail | Modelos, services, estados, validações, regras da lixeira, roteador | 60 (unidade + widget) |
| App, widget | flutter_test | Telas de login, cofre e lixeira isoladas | |
| App, ponta a ponta | integration_test | No emulador, contra a API real: (1) cadastro → ativar 2FA → guardar senha → revelar → lixeira → restaurar; (2) pasta com senha → nome repetido recusado → excluir pasta → restaurar como "(restaurada)" | 2 fluxos |

O teste ponta a ponta gera o código do 2FA sozinho, com o mesmo algoritmo do app autenticador, para conseguir ativar o 2FA sem intervenção.
