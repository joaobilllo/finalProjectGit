# GIF Search App

Aplicativo Flutter para busca e visualização de GIFs usando a API do Giphy. Implementado com Clean Architecture, Provider para gerenciamento de estado e SharedPreferences para persistência local.

## Como Rodar o Projeto

### Pré-requisitos
- Flutter SDK 3.0.0+
- Dart SDK 3.0.0+
- Conta Giphy (gratuita) para obter API Key

### Passo a Passo

1. **Obter API Key do Giphy**
   - Acesse https://developers.giphy.com/
   - Crie uma conta e um novo App
   - Copie sua API Key

2. **Configurar o projeto**
   ```bash
   # Abra o arquivo .env e adicione sua chave
   GIPHY_API_KEY=sua_chave_aqui
   ```

3. **Instalar dependências**
   ```bash
   flutter pub get
   ```

4. **Executar**
   ```bash
   flutter run
   ```

### Verificar instalação
```bash
flutter doctor
```

## Decisões Técnicas

### Arquitetura: Clean Architecture (3 camadas)

**Por que essa escolha?**
- Separa responsabilidades de forma clara
- Facilita testes e manutenção
- Permite mudanças sem afetar todo o sistema
- Segue princípios SOLID

**Estrutura**:
```
lib/
  domain/          # Regras de negócio (entities + interfaces)
  data/            # Implementação (API + storage)
  presentation/    # UI + state management
```

**Camadas**:

1. **Domain** (Domínio) - Regras de negócio
   - `gif_entity.dart` - Entidade GIF
   - `gif_repository.dart` - Interface do repositório de GIFs
   - `local_storage_repository.dart` - Interface do storage

2. **Data** (Dados) - Acesso a dados externos
   - `giphy_data_source.dart` - Comunicação com API Giphy
   - `local_data_source.dart` - Wrapper SharedPreferences
   - `gif_model.dart` - Model com parsing JSON
   - `*_repository_impl.dart` - Implementações dos repositórios

3. **Presentation** (Apresentação) - UI e Estado
   - `*_provider.dart` - Gerenciadores de estado (4 providers)
   - `*_screen.dart` - Telas do app (4 screens)
   - `gif_card.dart` - Componente reutilizável

### State Management: Provider

**Por que Provider?**
- Solução oficial do Flutter
- Leve e performático
- Curva de aprendizado baixa
- Ideal para projetos de médio porte

**Alternativas consideradas**:
- BLoC: Mais complexo, desnecessário para este projeto
- Riverpod: Mais moderno, mas Provider é suficiente
- GetX: Não segue padrões oficiais do Flutter

**Providers implementados**:
- `GifSearchProvider` - Busca, trending, paginação
- `FavoritesProvider` - Gerencia favoritos
- `SearchHistoryProvider` - Gerencia histórico
- `SettingsProvider` - Tema e preferências

### Persistência: SharedPreferences

**Por que SharedPreferences?**
- Dados simples (IDs, strings, ints)
- Multiplataforma
- Sincronização rápida
- Não precisa de banco relacional

**O que persiste**:
- Favoritos: Lista de IDs dos GIFs
- Histórico: Últimas 20 buscas
- Tema: system/light/dark
- Grid: 2-4 colunas

**Alternativas**:
- SQLite/Hive: Overkill para dados simples
- Secure Storage: Desnecessário (dados não sensíveis)

### API: Giphy v1

**Endpoints usados**:
- `/v1/gifs/search?q={query}` - Busca por termo
- `/v1/gifs/trending` - GIFs em alta

**Features**:
- Debounce de 500ms (evita requisições excessivas)
- Paginação (20 GIFs por página)
- Tratamento de erros de rede
- API Key em variável de ambiente (.env)

### Cache: cached_network_image

**Por quê?**
- Evita redownload de imagens
- Reduz consumo de dados
- Melhora performance significativamente
- Gerenciamento automático de memória

## Funcionalidades Implementadas

### 1. Busca com Debounce
- Aguarda 500ms após usuário parar de digitar
- Cancela requisições anteriores automaticamente
- Feedback visual durante busca

```dart
// Implementação
Timer(Duration(milliseconds: 500), () => performSearch());
```

### 2. GIFs em Alta (Trending)
- Carrega automaticamente ao iniciar o app
- Endpoint separado da API
- Indicador visual na tela

### 3. Scroll Infinito
- Detecta quando usuário chega ao fim da lista
- Carrega mais 20 GIFs automaticamente
- Loading indicator durante carregamento
- Offset incremental (0, 20, 40, ...)

### 4. Favoritos
- Toggle com um toque (ícone de coração)
- Sincronização automática com storage
- Tela dedicada para visualizar
- Persiste entre sessões

### 5. Histórico de Busca
- Salva últimas 20 buscas
- Modal para acesso rápido
- Reutilização de buscas anteriores
- Limpar individual ou tudo

### 6. Configurações
- **Tema**: Sistema (auto), Claro, Escuro
- **Grid**: 2-4 colunas ajustáveis
- **Limpeza**: Limpar histórico
- Todas as preferências persistem

### 7. Tratamento de Erros
- Estados bem definidos (loading, success, error, empty)
- Mensagens amigáveis ao usuário
- Botão "Tentar novamente" em erros
- Validação de API Key

## Dependências

```yaml
provider: ^6.1.1              # State management
http: ^1.1.2                  # Requisições HTTP
shared_preferences: ^2.2.2    # Persistência local
cached_network_image: ^3.3.1  # Cache de imagens
flutter_dotenv: ^5.1.0        # Variáveis de ambiente (.env)
```

## Estrutura do Projeto

```
lib/
├── domain/
│   ├── entities/
│   │   └── gif_entity.dart
│   └── repositories/
│       ├── gif_repository.dart
│       └── local_storage_repository.dart
├── data/
│   ├── datasources/
│   │   ├── giphy_data_source.dart
│   │   └── local_data_source.dart
│   ├── models/
│   │   └── gif_model.dart
│   └── repositories/
│       ├── gif_repository_impl.dart
│       └── local_storage_repository_impl.dart
├── presentation/
│   ├── providers/
│   │   ├── gif_search_provider.dart
│   │   ├── favorites_provider.dart
│   │   ├── search_history_provider.dart
│   │   └── settings_provider.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── favorites_screen.dart
│   │   ├── settings_screen.dart
│   │   └── main_navigation.dart
│   └── widgets/
│       ├── gif_card.dart
│       └── gif_detail_screen.dart
└── main.dart
```

## Fluxo de Dados

### Exemplo: Busca de GIFs

```
User Input → HomeScreen
    ↓
GifSearchProvider.searchGifs()
    ↓ (debounce 500ms)
GifRepository.searchGifs()
    ↓
GiphyDataSource.searchGifs()
    ↓ (HTTP GET)
Giphy API Response
    ↓
GifModel.fromJson()
    ↓
List<GifEntity>
    ↓
Provider.notifyListeners()
    ↓
UI Updates
```

## Troubleshooting

### "GIPHY_API_KEY not found"
```bash
# 1. Verifique se o arquivo .env existe
# 2. Adicione sua API key:
GIPHY_API_KEY=sua_chave_aqui

# 3. Reinstale dependências
flutter pub get
```

### Erro de compilação
```bash
flutter clean
flutter pub get
flutter run
```

### App não conecta à API
1. Verifique sua conexão com internet
2. Confirme que a API key está correta
3. Verifique se não excedeu o limite da API

## Estatísticas do Projeto

- **19 arquivos Dart** (~1850 linhas de código)
- **3 camadas** (domain, data, presentation)
- **4 providers** (state management)
- **7 telas/widgets** (UI)
- **5 funcionalidades principais** implementadas

## Princípios Aplicados

- Clean Architecture
- SOLID Principles
- Separation of Concerns
- Dependency Inversion
- Repository Pattern
- Provider Pattern (State Management)
- DRY (Don't Repeat Yourself)

---

**Desenvolvido com Flutter • Clean Architecture • Provider**
