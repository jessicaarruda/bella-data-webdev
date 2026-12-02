# Bella Data · Gestão de Agendas para Clínicas de Estética

Aplicação web desenvolvida como **Progressive Web App (PWA)** para gestão de agendas de clínicas de estética projeto Bootcamp.

---

## Contexto Acadêmico

- **Matéria:** Intelligent Web Development
- **Professor:** Emilio Murta Resende
- **Participantes do grupo:**
  - Jéssica Arruda
  - Rafael Evangelista
  - Bruno Salomão

---

## Sobre o Projeto

O **Bella Data** aplica a abordagem de **Progressive Web App (PWA)** com melhoria progressiva (*Progressive Enhancement*), permitindo que pacientes e profissionais acessem a plataforma diretamente pelo navegador ou instalem o aplicativo na tela inicial do celular/desktop em modo `standalone` (sem barra de endereços), sem depender de lojas de aplicativos.

### Principais pilares implementados

- **Web App Manifest (`src/app/views/pwa/manifest.json.erb`):** define nome, descrição, `start_url: "/"`, `display: "standalone"`, tema (`#493788` / `#fcfafd`) e ícones (`192x192` e `512x512`).
- **Service Worker LGPD-safe (`src/app/views/pwa/service-worker.js`):** habilita a instalabilidade do PWA sem armazenar dados clínicos/sensíveis em `CacheStorage`.
- **Instalação Progressiva (`src/app/javascript/controllers/pwa_install_controller.js`):** registra `/service-worker` e intercepta `beforeinstallprompt` via Stimulus para exibir o botão de instalação nos navegadores compatíveis.
- **Testes e Qualidade (`src/spec/requests/pwa_spec.rb`):** suíte RSpec para os contratos PWA e verificação de estilo com RuboCop.

---

## Stack Tecnológica

- **Backend / SSR:** Ruby 3.3 + Ruby on Rails 8
- **Frontend:** Hotwire (`turbo-rails`, `stimulus-rails`), `importmap-rails`, `propshaft`
- **Banco de Dados:** PostgreSQL 16
- **Servidor:** Puma
- **Testes e Linter:** RSpec (`rspec-rails`), RuboCop (`rubocop-rails`, `rubocop-rspec`)
- **Infraestrutura:** Docker e Docker Compose

---

## Estrutura do Repositório

```text
.
├── docs/
│   └── entrega-intelligent-web-pwa.md   # Documentação detalhada da abordagem PWA
└── src/
    ├── app/
    │   ├── assets/stylesheets/          # Estilos da aplicação
    │   ├── controllers/                 # Controllers Rails
    │   ├── javascript/controllers/      # Controllers Stimulus (pwa_install)
    │   └── views/
    │       ├── home/                    # Página inicial
    │       ├── layouts/                 # Layout principal e tags PWA
    │       └── pwa/                     # Manifest e Service Worker
    ├── config/                          # Rotas e configurações Rails
    ├── spec/requests/pwa_spec.rb        # Testes de contrato PWA (RSpec)
    ├── docker-compose.yml               # Orquestração dos serviços db e web
    └── Dockerfile                       # Imagem da aplicação Rails
```

---

## Como Executar

### Pré-requisitos

- [Docker](https://www.docker.com/) e Docker Compose

### 1. Subir os containers e preparar o banco de dados

```bash
docker compose -f src/docker-compose.yml up --build -d
docker compose -f src/docker-compose.yml exec web ruby bin/rails db:prepare
```

Acesse a aplicação em: **http://localhost:3000**

### 2. Executar testes e linter

```bash
docker compose -f src/docker-compose.yml run --rm -e RAILS_ENV=test web bash -c "ruby bin/rails db:prepare && bundle exec rspec && bundle exec rubocop"
```

### 3. Validar o PWA no navegador

1. Abra `http://localhost:3000` no Google Chrome e abra o **DevTools (`F12`) → Application**.
2. Em **Manifest**, confira os metadados de `Bella Data`, `Display: standalone` e os ícones `192x192` e `512x512`.
3. Em **Service Workers**, verifique se `/service-worker` está com status `activated and is running`.
4. Em **Cache Storage**, confirme que não há caches de páginas ou dados armazenados.

Para mais detalhes sobre a arquitetura e a justificativa da abordagem, consulte [`docs/entrega-intelligent-web-pwa.md`](docs/entrega-intelligent-web-pwa.md).
