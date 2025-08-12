# Book Finder — Flutter

Aplicativo Flutter para busca de livros, utilizando a **API do Google Books** como fonte de dados, com arquitetura limpa, gerenciamento de estado via Provider, injeção de dependência com GetIt e persistência local usando Sqflite e SharedPreferences.

---

## 📋 Sumário
- [Visão Geral](#visão-geral)
- [Como Funciona](#como-funciona)
- [Arquitetura](#arquitetura)
- [Stack Tecnológico](#stack-tecnológico)
- [Funcionalidades](#funcionalidades)
- [Screenshots](#screenshots)
- [Configuração do Ambiente](#configuração-do-ambiente)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Testes](#testes)
- [Créditos](#créditos)
- [Licença](#licença)

---

<h2 id="visao-geral">📖 Visão Geral</h2>

O **Search Book G2** é um aplicativo que permite pesquisar livros, visualizar detalhes e gerenciar favoritos de forma simples e rápida.  
Foi desenvolvido com foco em **Clean Architecture** e **MVVM**, separando as camadas de apresentação, domínio e dados, visando escalabilidade e manutenção fácil.

---

<h2 id="como-funciona">🔄 Como Funciona</h2>

1. O usuário insere um termo de busca.  
2. O aplicativo envia a requisição para a **API do Google Books**.  
3. Os resultados são exibidos com título, autor e imagem da capa.  
4. O usuário pode marcar livros como favoritos.  
5. Os favoritos ficam salvos no banco local (**Sqflite**) e disponíveis mesmo offline.  

---

<h2 id="arquietura">🏛 Arquitetura</h2>

**Padrão:** Clean Architecture + MVVM  
**Camadas:**

- **presentation/** → Widgets, páginas, ViewModels (Provider)
- **domain/** → Entidades e casos de uso
- **data/** → Repositórios, Data Sources (local/remote), DTOs, mapeadores
- **core/** → Código utilitário, constantes, theming, injeção de dependência

**Fluxo de dependências:**  
`presentation → domain → data` (somente para baixo)

---

<h2 id="stack-tecnológico">🛠 Stack Tecnológico</h2>

### Principais dependências
- **Flutter SDK:** 3.8.1
- **Gerenciamento de Estado:** [provider](https://pub.dev/packages/provider) ^6.0.5
- **Injeção de Dependência:** [get_it](https://pub.dev/packages/get_it) ^7.6.4
- **HTTP:** [dio](https://pub.dev/packages/dio) ^5.3.3 + [retrofit](https://pub.dev/packages/retrofit) ^4.0.3
- **Banco de Dados Local:** [sqflite](https://pub.dev/packages/sqflite) ^2.3.0
- **Armazenamento simples:** [shared_preferences](https://pub.dev/packages/shared_preferences) ^2.2.2
- **UI e Animações:** google_fonts, shimmer, flutter_staggered_animations, flutter_html
- **Logger:** logger ^2.0.2+1

### Dev dependencies
- mockito, network_image_mock

---

<h2 id="funcionalidades">✨ Funcionalidades</h2>

- 🔍 Busca de livros com integração à API do Google Books
- 📌 Marcar e gerenciar livros favoritos
- 💾 Armazenamento offline de configurações e favoritos
- 🖼 UI responsiva e animada
- 🌗 Suporte a temas claro/escuro

---

<h2 id="screenshots">🖼 Screenshots</h2>

![Inicio](docs/screenshots/home.png)
![Busca](docs/screenshots/search.png)
![Favoritos](docs/screenshots/favorites.png)
![Detalhes](docs/screenshots/details_01.png)
![Detalhes](docs/screenshots/details_02.png)
![Modo Escuro](docs/screenshots/theme_mode.png)

---

<h2 id="configuração-do-ambiente">⚙️ Configuração do Ambiente</h2>

### Pré-requisitos
- Flutter SDK instalado (`flutter --version`)
- Dart SDK
- Android Studio ou VSCode com plugins do Flutter
- Java 17+ (para builds Android)

### Instalação
```bash
flutter pub get
```

---

<h2 id="estrutura-do-projeto">📂 Estrutura do Projeto</h2>

```
lib/
  core/
    constants/
    database/
    di/
  data/
    datasources/
      local/
      remote/
    models/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    pages/
    viewmodels/
    widgets/
test/
```

---

<h2 id="testes">🧪 Testes</h2>

```bash
flutter test
```

- **Unit tests:** casos de uso e repositórios  
- **Widget tests:** componentes visuais  
- **Mocks:** datasources e serviços externos

---

<h2 id="créditos">👨‍🎓 Créditos</h2>

Desenvolvido por **Karine Haubert Cagliari** como parte do Trabalho da Matéria de Flutter do curso de **Ciência da Computação**, na instituição **Atitus Educação**.

---

<h2 id="licença">📄 Licença</h2>

Este projeto foi desenvolvido para fins acadêmicos e não possui fins comerciais.
