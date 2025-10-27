# 🎬 GIF Search App - Roteiro de Apresentação (15 min)

## 📋 Estrutura da Apresentação

### Minuto 0-2: Introdução e Demo
### Minuto 2-5: Arquitetura do Projeto
### Minuto 5-8: Funcionalidades Principais
### Minuto 8-11: Decisões Técnicas
### Minuto 11-14: Código em Ação
### Minuto 14-15: Conclusão

---

## 🎯 MINUTO 0-2: INTRODUÇÃO E DEMO

### O que é o projeto?
"Este é um aplicativo Flutter de busca de GIFs que consome a API do Giphy. Foi desenvolvido seguindo as melhores práticas de arquitetura e otimização."

### Demo Rápida (mostre na tela):
1. **Buscar GIFs**: Digite "flutter" e pressione Enter
2. **Favoritar**: Clique no coração de um GIF
3. **Histórico**: Mostre o histórico de buscas
4. **Detalhes**: Abra um GIF e dê zoom
5. **Configurações**: Mude o tema e ajuste as colunas

**Frase de impacto**: "Tudo isso com persistência local, scroll infinito e uma arquitetura escalável!"

---

## 🏗️ MINUTO 2-5: ARQUITETURA DO PROJETO

### Por que Clean Architecture?

**Mostre no VS Code a estrutura de pastas:**

```
lib/
├── domain/          # Regras de negócio
├── data/            # Acesso a dados
└── presentation/    # Interface e estado
```

### Explique cada camada:

#### 1. Domain (Domínio) - "O Coração do Sistema"
```
domain/
├── entities/
│   └── gif_entity.dart         # Modelo puro de GIF
└── repositories/
    ├── gif_repository.dart           # "Contrato" de como buscar GIFs
    └── local_storage_repository.dart # "Contrato" de como salvar dados
```

**Diga**: "A camada Domain é independente de tudo. Ela define COMO os dados devem ser, não DE ONDE vêm."

**Benefícios**:
- ✅ Testável isoladamente
- ✅ Sem dependências externas
- ✅ Regras de negócio centralizadas

#### 2. Data (Dados) - "A Ponte com o Mundo Externo"
```
data/
├── datasources/
│   ├── giphy_data_source.dart    # Faz requisições HTTP para Giphy API
│   └── local_data_source.dart    # Gerencia SharedPreferences
├── models/
│   └── gif_model.dart            # Converte JSON da API para Entity
└── repositories/
    ├── gif_repository_impl.dart         # Implementa o "contrato" de GIFs
    └── local_storage_repository_impl.dart # Implementa o "contrato" de storage
```

**Diga**: "A camada Data implementa os contratos do Domain. Se amanhã eu quiser trocar a API do Giphy por outra, só mudo aqui!"

**Mostre o arquivo `gif_model.dart`**:
```dart
factory GifModel.fromGiphyJson(Map<String, dynamic> json) {
  // Converte o JSON complexo da API Giphy
  // Para nossa entidade simples
}
```

#### 3. Presentation (Apresentação) - "O que o Usuário Vê"
```
presentation/
├── providers/        # Gerenciamento de estado (Provider)
│   ├── gif_search_provider.dart
│   ├── favorites_provider.dart
│   ├── search_history_provider.dart
│   └── settings_provider.dart
├── screens/          # Telas do app
│   ├── home_screen.dart
│   ├── favorites_screen.dart
│   └── settings_screen.dart
└── widgets/          # Componentes reutilizáveis
    ├── gif_card.dart
    └── gif_detail_screen.dart
```

**Diga**: "Aqui está toda a UI e lógica de estado. Uso Provider porque é a solução oficial do Flutter, leve e eficaz."

### Fluxo de Dados Completo

**Desenhe mentalmente ou mostre um diagrama**:

```
Usuário digita "flutter"
        ↓
HomeScreen (presentation)
        ↓
GifSearchProvider (presentation)
        ↓
GifRepository Interface (domain)
        ↓
GifRepositoryImpl (data)
        ↓
GiphyDataSource (data)
        ↓
API Giphy
        ↓
JSON Response
        ↓
GifModel.fromJson() (data)
        ↓
GifEntity (domain)
        ↓
Provider.notifyListeners()
        ↓
UI atualiza automaticamente
```

---

## 🚀 MINUTO 5-8: FUNCIONALIDADES PRINCIPAIS

### 1. Busca com Debounce (1.5 segundos)

#### O que é Debounce?

**Diga**: "Debounce é uma técnica que ATRASA a execução de uma função até que o usuário PARE de fazer algo por um tempo determinado."

**Exemplo prático**:
- Usuário digita: "f" "l" "u" "t" "t" "e" "r"
- **Sem debounce**: 7 requisições à API (uma por letra!) ❌ 💸
- **Com debounce de 1.5s**: 1 requisição (após parar de digitar) ✅ 💰

**Por que 1.5 segundos?**
- Tempo suficiente para o usuário completar frases completas
- Evita buscas intermediárias desnecessárias
- Economiza recursos da API
- Usuário tem controle com Enter para busca imediata

#### Nossa Implementação

**Mostre o arquivo `home_screen.dart`**:

```dart
TextField(
  onChanged: (value) {
    setState(() {}); // Atualiza UI (mostra botão clear)
    
    // Busca COM DEBOUNCE - aguarda 1.5s
    context.read<GifSearchProvider>().searchGifs(value);
  },
  onSubmitted: (value) {
    // Enter: Busca IMEDIATA + Salva no histórico
    context.read<SearchHistoryProvider>().addToHistory(value);
    context.read<GifSearchProvider>().searchGifsImmediate(value);
  },
)

// Botão de histórico ao lado
IconButton(
  icon: Icon(Icons.history),
  onPressed: () => _showSearchHistory(),
)
```

**Mostre o arquivo `gif_search_provider.dart`**:

```dart
// Timer que controla o debounce
Timer? _debounceTimer;

/// Busca COM debounce - chamada ao digitar
void searchGifs(String query) {
  _currentQuery = query.trim();

  // CANCELA o timer anterior (se existir)
  _debounceTimer?.cancel();

  if (_currentQuery.isEmpty) {
    _state = SearchState.initial;
    _gifs = [];
    notifyListeners();
    return;
  }

  // Define estado de loading IMEDIATAMENTE
  _state = SearchState.loading;
  _gifs = [];
  notifyListeners();

  // AGUARDA 1.5 segundos antes de executar
  _debounceTimer = Timer(const Duration(milliseconds: 1500), () {
    _performSearch(saveToHistory: true); // SALVA no histórico
  });
}

/// Busca IMEDIATA - sem debounce
Future<void> searchGifsImmediate(String query) async {
  _debounceTimer?.cancel(); // Cancela qualquer debounce pendente
  _currentQuery = query.trim();
  
  _state = SearchState.loading;
  _gifs = [];
  notifyListeners();
  
  await _performSearch(saveToHistory: true); // SALVA no histórico
}

/// Executa a busca
Future<void> _performSearch({bool saveToHistory = false}) async {
  try {
    final results = await _gifRepository.searchGifs(_currentQuery);
    
    if (results.isEmpty) {
      _state = SearchState.empty;
    } else {
      _state = SearchState.success;
      _gifs = results;
      
      // Salva no histórico APENAS se for busca intencional (Enter/botão)
      if (saveToHistory && _currentQuery.isNotEmpty) {
        await _localStorageRepository.addSearchHistory(_currentQuery);
      }
    }
  } catch (e) {
    _state = SearchState.error;
  }
  notifyListeners();
}
```

**Explique o Fluxo**:

1. **Usuário digita "f"**:
   - Timer inicia (1500ms)
   - UI mostra loading
   
2. **Usuário digita "l" (antes de 1.5s)**:
   - Timer ANTERIOR é cancelado
   - NOVO timer inicia (1500ms)
   - UI continua em loading
   
3. **Usuário digita "u", "t", "t", "e", "r"** (cada letra antes de 1.5s):
   - Mesmo processo: cancela e recria timer
   
4. **Usuário PARA de digitar**:
   - Timer completa os 1.5 segundos
   - **AGORA SIM** executa a busca
   - **SALVA no histórico** (busca completa) ✅
   - Apenas 1 requisição à API! ✅

5. **Usuário pressiona ENTER**:
   - Cancela debounce
   - Busca IMEDIATA
   - **SALVA no histórico** (busca intencional) ✅

**Histórico Inteligente**:
- ✅ Salva quando aguarda os **1.5 segundos completos**
- ✅ Salva quando pressiona **Enter**
- ✅ Salva quando clica no **botão buscar**
- ✅ Evita duplicatas (remove e adiciona no início)

**Demonstração no App**:
1. Digite "flutter" LENTAMENTE → Aguarda 1.5s, busca E salva no histórico
2. Digite "react" e pressione ENTER → Busca imediata E salva no histórico
3. Abra o histórico → Ambas as buscas estão salvas

**Benefícios**:
- 🚀 **Performance**: Reduz chamadas à API drasticamente
- 💰 **Economia**: Respeita limites de rate da API
- 📝 **Histórico completo**: Todas as buscas executadas são salvas
- ⚡ **Responsivo**: Loading aparece imediatamente
- 🎯 **Flexível**: Enter busca instantaneamente
- 🧠 **Inteligente**: Evita buscas enquanto usuário digita

### 2. Scroll Infinito

**Mostre o código**:

```dart
void _onScroll() {
  if (_scrollController.position.pixels >= 
      _scrollController.position.maxScrollExtent - 200) {
    provider.loadMoreGifs();
  }
}
```

**Explique**:
- "Quando o usuário está a 200px do final, carregamos mais 20 GIFs"
- "Paginação automática e transparente"

### 3. Favoritos com Persistência

**Mostre `favorites_provider.dart`**:

```dart
Future<void> toggleFavorite(GifEntity gif) async {
  final isCurrentlyFavorite = _favoriteIds.contains(gif.id);
  
  if (isCurrentlyFavorite) {
    _favoriteIds.remove(gif.id);
    await _localStorageRepository.removeFavorite(gif.id);
  } else {
    _favoriteIds.add(gif.id);
    await _localStorageRepository.addFavorite(gif.id);
  }
  
  notifyListeners(); // UI atualiza automaticamente
}
```

**Explique**:
- "Uso Set para IDs (busca O(1))"
- "Map para objetos completos (acesso O(1))"
- "Persiste no SharedPreferences"
- "notifyListeners() avisa todos os widgets interessados"

### 4. Cache de Imagens

**Mostre `gif_card.dart`**:

```dart
CachedNetworkImage(
  imageUrl: widget.gif.previewUrl,
  memCacheWidth: 300,
  memCacheHeight: 300,
  maxWidthDiskCache: 300,
  maxHeightDiskCache: 300,
)
```

**Explique**:
- "Limita tamanho em memória e disco"
- "Evita carregar GIFs em resolução total na grid"
- "Cache automático - segunda vez carrega instantaneamente"

### 5. Histórico Inteligente

**Mostre `search_history_provider.dart`**:

```dart
Future<void> addToHistory(String query) async {
  if (query.isEmpty) return;
  
  _history.remove(query); // Remove duplicata
  _history.insert(0, query); // Adiciona no início
  
  if (_history.length > 20) {
    _history = _history.sublist(0, 20); // Mantém apenas 20
  }
  
  await _localStorageRepository.addSearchHistory(query);
  notifyListeners();
}
```

---

## 💡 MINUTO 8-11: DECISÕES TÉCNICAS

### 1. Por que Provider ao invés de BLoC ou GetX?

**Mostre uma tabela mental**:

| Aspecto | Provider | BLoC | GetX |
|---------|----------|------|------|
| Curva de aprendizado | ✅ Baixa | ❌ Alta | ⚠️ Média |
| Performance | ✅ Ótima | ✅ Ótima | ✅ Ótima |
| Boilerplate | ✅ Mínimo | ❌ Muito | ✅ Mínimo |
| Oficial Flutter | ✅ Sim | ⚠️ Recomendado | ❌ Não |
| Testabilidade | ✅ Boa | ✅ Excelente | ⚠️ Boa |

**Diga**: "Para este projeto, Provider é perfeito: oficial, leve, testável e sem complexidade desnecessária."

### 2. Por que SharedPreferences ao invés de SQLite?

**Explique**:
- ✅ Dados simples (IDs, strings, ints)
- ✅ Sincronização rápida (key-value)
- ✅ Multiplataforma out-of-the-box
- ✅ Não precisa de migrations
- ❌ SQLite seria overkill para este caso

**Mostre o código de persistência**:

```dart
// Salvar favoritos
final json = jsonEncode(_favoriteIds.toList());
await _prefs.setString('favorites', json);

// Carregar favoritos
final jsonString = _prefs.getString('favorites');
final list = jsonDecode(jsonString);
```

### 3. Por que essa estrutura de arquivos?

**Mostre a estrutura**:

```
lib/
├── domain/
│   ├── entities/          # Modelos puros
│   └── repositories/      # Interfaces (contratos)
├── data/
│   ├── datasources/       # Fontes de dados
│   ├── models/            # Conversores JSON
│   └── repositories/      # Implementações
└── presentation/
    ├── providers/         # Estado
    ├── screens/           # Telas
    └── widgets/           # Componentes
```

**Benefícios**:
- ✅ **Separação de responsabilidades**: Cada pasta tem um propósito claro
- ✅ **Dependency Inversion**: Domain não depende de nada
- ✅ **Escalável**: Fácil adicionar novos recursos
- ✅ **Testável**: Posso mockar qualquer camada

### 4. Dependências Escolhidas

**Mostre o `pubspec.yaml`**:

```yaml
dependencies:
  provider: ^6.1.1              # State management oficial
  http: ^1.1.2                  # Requisições HTTP simples
  shared_preferences: ^2.2.2    # Persistência key-value
  cached_network_image: ^3.3.1  # Cache automático
  flutter_dotenv: ^5.1.0        # Variáveis de ambiente (.env)
```

**Explique cada uma**:
- **provider**: Gerenciamento de estado recomendado pelo Flutter team
- **http**: Simples e eficaz, sem necessidade de Dio
- **shared_preferences**: Perfeito para dados pequenos
- **cached_network_image**: Cache inteligente de imagens
- **flutter_dotenv**: Segurança - API key fora do código

---

## 💻 MINUTO 11-14: CÓDIGO EM AÇÃO

### Exemplo 1: Adicionando um Favorito

**Mostre passo a passo**:

1. **Usuário clica no coração** (`gif_card.dart`)
```dart
onTap: () {
  favoritesProvider.toggleFavorite(widget.gif);
}
```

2. **Provider processa** (`favorites_provider.dart`)
```dart
Future<void> toggleFavorite(GifEntity gif) async {
  _favoriteIds.add(gif.id);
  await _localStorageRepository.addFavorite(gif.id);
  notifyListeners(); // ← ISSO é a mágica!
}
```

3. **Repository salva** (`local_storage_repository_impl.dart`)
```dart
Future<void> addFavorite(String gifId) async {
  final favorites = await getFavorites();
  favorites.add(gifId);
  final json = jsonEncode(favorites);
  await _localDataSource.saveFavorites(json);
}
```

4. **DataSource persiste** (`local_data_source.dart`)
```dart
Future<void> saveFavorites(String json) async {
  await _prefs.setString('favorites', json);
}
```

5. **UI atualiza automaticamente** porque está "ouvindo" o Provider:
```dart
Consumer<FavoritesProvider>(
  builder: (context, provider, child) {
    final isFavorite = provider.isFavorite(gif.id);
    // Widget reconstrói automaticamente
  }
)
```

### Exemplo 2: Busca com Cache

**Mostre o fluxo**:

1. **Usuário busca "flutter"**
2. **Provider faz requisição HTTP**
3. **API retorna JSON**
4. **Model converte para Entity**
5. **Imagens começam a carregar**
6. **CachedNetworkImage verifica cache**:
   - Se existe → carrega do cache
   - Se não → baixa e salva no cache
7. **Próxima vez → instantâneo!**

### Exemplo 3: Otimização de Performance

**Mostre o `gif_card.dart`**:

```dart
class GifCard extends StatefulWidget {
  // StatefulWidget ao invés de StatelessWidget
}

class _GifCardState extends State<GifCard> 
    with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true; // ← Mantém estado ao rolar
  
  @override
  Widget build(BuildContext context) {
    super.build(context); // ← Necessário para keepAlive
    // ...
  }
}
```

**Explique**:
- "Sem isso, ao rolar, os cards são recriados"
- "Com isso, o Flutter mantém o estado e apenas reposiciona"
- "Resultado: scroll muito mais suave!"

---

## 🎯 MINUTO 14-15: CONCLUSÃO

### Recap Rápido

**O que construímos**:
- ✅ App completo de busca de GIFs
- ✅ Clean Architecture profissional
- ✅ 7 funcionalidades principais
- ✅ Otimizado e performático
- ✅ Código limpo e manutenível

### Números do Projeto

- **19 arquivos Dart** (~1850 linhas)
- **3 camadas** bem definidas
- **4 providers** para estado
- **5 funcionalidades** com persistência
- **100% funcional** multiplataforma

### Diferenciais

1. **Arquitetura Escalável**: Fácil adicionar features
2. **Performance Otimizada**: Cache, keepAlive, scroll suave
3. **Código Limpo**: Seguindo SOLID e Clean Architecture
4. **Testável**: Cada camada pode ser testada isoladamente
5. **Seguro**: API key em .env, não no código

### Como Rodar

```bash
# 1. Instalar dependências
flutter pub get

# 2. Configurar API key no .env
GIPHY_API_KEY=sua_chave_aqui

# 3. Executar
flutter run -d chrome
```

### Próximos Passos (Se tivesse mais tempo)

- 📝 Testes unitários (domain/data)
- 📱 Testes de widget (presentation)
- 🔄 CI/CD com GitHub Actions
- 🌍 Internacionalização (i18n)
- 📤 Compartilhamento de GIFs

---

## 🎬 DICAS PARA O VÍDEO

### Estrutura Ideal (15 min):

**00:00-02:00** - Intro + Demo visual  
**02:00-05:00** - Arquitetura (mostre as pastas)  
**05:00-08:00** - Funcionalidades (execute e mostre código)  
**08:00-11:00** - Decisões técnicas (explique o "porquê")  
**11:00-14:00** - Código em ação (trace o fluxo)  
**14:00-15:00** - Conclusão + call to action  

### O que Mostrar na Tela:

1. **VS Code** com a estrutura de pastas aberta
2. **App rodando** em uma janela ao lado
3. **Alterne entre** código e app funcionando
4. **Use anotações** na tela para destacar pontos importantes

### Frases de Impacto:

- "Clean Architecture não é complexidade, é organização!"
- "Provider: simples, oficial e eficaz"
- "Cada linha de código tem um propósito"
- "Performance não é acidente, é design"

### Evite:

- ❌ Ficar muito tempo em um arquivo só
- ❌ Explicar linha por linha
- ❌ Falar muito rápido
- ❌ Esquecer de mostrar o app funcionando

### Priorize:

- ✅ Mostrar COMO funciona, não só FALAR
- ✅ Intercalar teoria e prática
- ✅ Demonstrar no app rodando
- ✅ Explicar o "porquê" das decisões

---

## 📝 CHECKLIST PRÉ-GRAVAÇÃO

- [ ] App rodando sem erros
- [ ] API key configurada
- [ ] VS Code com tema claro (melhor para vídeo)
- [ ] Fontes grandes (legível no vídeo)
- [ ] Testar todas as funcionalidades
- [ ] Preparar exemplos de GIFs para buscar
- [ ] Ter favoritos já salvos
- [ ] Histórico com algumas buscas

---

## 🎓 PONTOS PARA ENFATIZAR

### Se for para avaliação acadêmica:

1. **Arquitetura**: "Segui Clean Architecture, princípio amplamente usado na indústria"
2. **SOLID**: "Cada classe tem uma responsabilidade única"
3. **Testes**: "A arquitetura permite testar cada camada isoladamente"
4. **Escalabilidade**: "Fácil adicionar novos recursos sem quebrar o existente"
5. **Manutenibilidade**: "Código organizado e documentado"

### Se for para portfólio profissional:

1. **Production-ready**: "Este código poderia ir para produção hoje"
2. **Best practices**: "Segui as recomendações oficiais do Flutter"
3. **Performance**: "Otimizações de cache e memória"
4. **UX**: "Interface intuitiva e responsiva"
5. **Segurança**: "API key protegida, não versionada"

---

**Boa gravação! 🎬🚀**
