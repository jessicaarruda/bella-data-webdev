# Intelligent Web Development · Abordagem PWA (Progressive Web App)

> **Atividade:** *"Escolha uma das abordagens apresentadas na aula de Intelligent Web Development, e implemente através de um framework web (ou nenhum) a sua escolha. Explique a abordagem."*

---

## 1. Abordagem escolhida: Progressive Web App (PWA)

Um **Progressive Web App (PWA)** é uma aplicação construída sobre padrões abertos da web (HTML, CSS e JavaScript) que aplica **Melhoria Progressiva (*Progressive Enhancement*)** para entregar experiência próxima à de um aplicativo nativo — como instalação direta na tela inicial do celular ou desktop, execução em janela dedicada (*standalone*, sem a barra de endereços do navegador) e carregamento ágil — sem exigir publicação nem download em lojas de aplicativos (App Store / Google Play).

### Por que o PWA foi escolhido para o Bella Data

No contexto de clínicas de estética (**Bella Data**, história `HU05` da [especificação funcional](specs/especificacao-funcional.md)):

1. **Redução de atrito na adoção:** pacientes e profissionais acessam um único link e podem instalar o atalho na tela inicial em segundos, sem baixar dezenas de megabytes em uma loja.
2. **Acesso universal (*Progressive Enhancement*):** navegadores compatíveis (Chrome no Android/Desktop, Edge, Safari no iOS via *"Adicionar à Tela de Início"*) oferecem instalação em modo `standalone`; navegadores que não suportam instalação continuam executando 100% das funções normalmente na web (Critério 3 da `HU05`).
3. **Base única de código (*Mobile First*):** uma única aplicação atende celulares, tablets de atendimento e computadores da recepção, reduzindo custo operacional e de manutenção.

---

## 2. Framework utilizado: Ruby on Rails 8 + Hotwire (Turbo + Stimulus)

Conforme definido na [ADR 0001](adr/0001-stack-tecnologica.md), a implementação utiliza **Ruby on Rails 8** com **Hotwire (Turbo + Stimulus)** e **PostgreSQL**:

- **Renderização no servidor (SSR) + Hotwire:** em vez de duplicar estado entre uma SPA pesada no cliente e uma API separada, o servidor entrega HTML semântico pronto, o **Turbo Drive** acelera a navegação e o **Stimulus** conecta comportamentos pontuais do navegador (como o evento `beforeinstallprompt` de instalação do PWA) em poucas linhas de JavaScript, sem *build step* complexo graças ao `importmap-rails` e ao `propshaft`.
- **Suporte nativo a PWA no Rails 8:** o Rails 8 traz o `Rails::PwaController` integrado, expondo rotas dedicadas para o manifesto (`/manifest`) e para o Service Worker (`/service-worker`) renderizadas diretamente a partir de `app/views/pwa/`.

---

## 3. Pilares técnicos implementados em `src/`

| Componente | Arquivo | Papel na abordagem PWA |
|--|--|--|
| **Web App Manifest** | `src/app/views/pwa/manifest.json.erb` | Define nome (`Bella Data`), `start_url: "/"`, `display: "standalone"` (abertura sem barra do navegador), cores (`#493788` / `#fcfafd`) e ícones `192x192` e `512x512`. |
| **Service Worker (LGPD-safe)** | `src/app/views/pwa/service-worker.js` | Atende ao requisito de instalabilidade dos navegadores (`install`, `activate` e `fetch` *pass-through*) **sem usar `CacheStorage`**, garantindo que dados sensíveis/clínicos nunca fiquem gravados em cache *offline* (em conformidade com a LGPD, a `ADR 0001` e a exclusão do item `PA18` no MVP). |
| **Registro e Instalação Progressiva** | `src/app/javascript/application.js` e `src/app/javascript/controllers/pwa_install_controller.js` | Registra `/service-worker` quando suportado pelo navegador e intercepta `beforeinstallprompt` via Stimulus para exibir o botão **"Instalar aplicativo"** apenas em ambientes aptos à instalação. |
| **Interface *Mobile First*** | `src/app/views/layouts/application.html.erb`, `src/app/views/home/index.html.erb` e `src/app/assets/stylesheets/application.css` | Vincula `<link rel="manifest">`, `apple-touch-icon` e `theme-color`, aplicando o design system oficial da landing page da **Bella Data** com CSS puro e tipografia nativa do sistema. |
| **Testes de Contrato (`HU05`)** | `src/spec/requests/pwa_spec.rb` | Verifica em RSpec os 3 critérios Dado/Quando/Então da `HU05` e assegura que o Service Worker não armazene cache *offline*. |

```mermaid
flowchart LR
  U["Navegador / Celular"] -->|GET /| R["Rails 8 + Hotwire (SSR)"]
  R -->|HTML + Importmap| U
  U -->|GET /manifest| M["manifest.json.erb<br/>display: standalone"]
  U -->|Registra /service-worker| SW["service-worker.js<br/>Sem cache offline (LGPD)"]
  SW -->|Habilita beforeinstallprompt| ST["Stimulus: pwa-install<br/>Botão Instalar aplicativo"]
```

---

## 4. Como executar e validar

### Subir a aplicação com Docker

```bash
docker compose -f src/docker-compose.yml up --build -d
docker compose -f src/docker-compose.yml run --rm web ruby bin/rails db:prepare
```

Acesse `http://localhost:3000` no navegador.

### Executar os testes e o linter

```bash
docker compose -f src/docker-compose.yml run --rm -e RAILS_ENV=test web bash -c "ruby bin/rails db:prepare && bundle exec rspec && bundle exec rubocop"
```

### Validar o PWA no Chrome DevTools

1. Abra `http://localhost:3000` no Google Chrome e abra o **DevTools (`F12`) → aba Application**.
2. Em **Manifest**, verifique `Bella Data`, `Display: standalone`, `Theme color: #493788` e os ícones `192x192` e `512x512`.
3. Em **Service Workers**, confirme que `http://localhost:3000/service-worker` está com status **activated and is running**.
4. Em **Cache Storage**, confirme que não há caches de páginas/dados clínicos armazenados.
5. Clique no botão **"Instalar aplicativo"** na página (ou no ícone de instalação na barra de endereços do navegador) para instalar e abrir o aplicativo em janela dedicada sem a barra do navegador.
