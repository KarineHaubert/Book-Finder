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
- [Roadmap](#roadmap)
- [Créditos](#créditos)
- [Licença](#licença)

---

## 📖 Visão Geral

O **Search Book G2** é um aplicativo que permite pesquisar livros, visualizar detalhes e gerenciar favoritos de forma simples e rápida.  
Foi desenvolvido com foco em **Clean Architecture** e **MVVM**, separando as camadas de apresentação, domínio e dados, visando escalabilidade e manutenção fácil.

---

## 🔄 Como Funciona

1. O usuário insere um termo de busca.  
2. O aplicativo envia a requisição para a **API do Google Books**.  
3. Os resultados são exibidos com título, autor e imagem da capa.  
4. O usuário pode marcar livros como favoritos.  
5. Os favoritos ficam salvos no banco local (**Sqflite**) e disponíveis mesmo offline.  

---

## 🏛 Arquitetura

**Padrão:** Clean Architecture + MVVM  
**Camadas:**

- **presentation/** → Widgets, páginas, ViewModels (Provider)
- **domain/** → Entidades e casos de uso
- **data/** → Repositórios, Data Sources (local/remote), DTOs, mapeadores
- **core/** → Código utilitário, constantes, theming, injeção de dependência

**Fluxo de dependências:**  
`presentation → domain → data` (somente para baixo)

---

## 🛠 Stack Tecnológico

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

## ✨ Funcionalidades

- 🔍 Busca de livros com integração à API do Google Books
- 📌 Marcar e gerenciar livros favoritos
- 💾 Armazenamento offline de configurações e favoritos
- 🖼 UI responsiva e animada
- 🌗 Suporte a temas claro/escuro

---

## 🖼 Screenshots

![Inicio](docs/screenshots/home.png)
![Busca](docs/screenshots/search.png)
![Favoritos](docs/screenshots/favorites.png)
![Detalhes](docs/screenshots/details_01.png)
![Detalhes](docs/screenshots/details_02.png)
![Modo Escuro](docs/screenshots/theme_mode.png)

---

## ⚙️ Configuração do Ambiente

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

## 📂 Estrutura do Projeto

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

## 🧪 Testes

```bash
flutter test
```

- **Unit tests:** casos de uso e repositórios  
- **Widget tests:** componentes visuais  
- **Mocks:** datasources e serviços externos

---

## 👨‍🎓 Créditos

Desenvolvido por **Karine Haubert Cagliari** como parte do Trabalho da Matéria de Flutter do curso de **Ciência da Computação**, na instituição **Atitus Educação**.

---

## 📄 Licença

Este projeto foi desenvolvido para fins acadêmicos e não possui fins comerciais.
