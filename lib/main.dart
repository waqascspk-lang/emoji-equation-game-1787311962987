import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

class Category {
  final String id;
  final String name;
  final List<Level> levels;

  Category({
    this.id = '',
    this.name = '',
    this.levels = const [],
  });

  Category copyWith({
    String? id,
    String? name,
    List<Level>? levels,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      levels: levels ?? this.levels,
    );
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      levels: (json['levels'] as List<dynamic>?)
              ?.map((e) => Level.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Level {
  final int id;
  final String emoji1;
  final String emoji2;
  final String answer;
  final List<String> letterGrid;

  Level({
    this.id = 0,
    this.emoji1 = '',
    this.emoji2 = '',
    this.answer = '',
    this.letterGrid = const [],
  });

  Level copyWith({
    int? id,
    String? emoji1,
    String? emoji2,
    String? answer,
    List<String>? letterGrid,
  }) {
    return Level(
      id: id ?? this.id,
      emoji1: emoji1 ?? this.emoji1,
      emoji2: emoji2 ?? this.emoji2,
      answer: answer ?? this.answer,
      letterGrid: letterGrid ?? this.letterGrid,
    );
  }

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: json['id'] ?? 0,
      emoji1: json['emoji1'] ?? '',
      emoji2: json['emoji2'] ?? '',
      answer: json['answer'] ?? '',
      letterGrid: (json['letterGrid'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}

class GameProvider extends ChangeNotifier {
  Category? _selectedCategory;
  int _currentLevelIndex = 0;
  int _score = 0;
  List<String> _currentGuess = [];
  bool _isGameComplete = false;

  Category? get selectedCategory => _selectedCategory;
  int get currentLevelIndex => _currentLevelIndex;
  int get score => _score;
  List<String> get currentGuess => _currentGuess;
  bool get isGameComplete => _isGameComplete;

  Level? get currentLevel {
    if (_selectedCategory == null || 
        _currentLevelIndex >= _selectedCategory!.levels.length) {
      return null;
    }
    return _selectedCategory!.levels[_currentLevelIndex];
  }

  void selectCategory(Category category) {
    _selectedCategory = category;
    _currentLevelIndex = 0;
    _score = 0;
    _currentGuess = [];
    _isGameComplete = false;
    notifyListeners();
  }

  void submitGuess() {
    final level = currentLevel;
    if (level == null) return;

    if (_currentGuess.join('').toUpperCase() == level.answer.toUpperCase()) {
      _score += 10;
      nextLevel();
    } else {
      _currentGuess = [];
      notifyListeners();
    }
  }

  void skipLevel() {
    nextLevel();
  }

  void nextLevel() {
    if (_selectedCategory == null) return;

    _currentLevelIndex++;
    _currentGuess = [];

    if (_currentLevelIndex >= _selectedCategory!.levels.length) {
      _isGameComplete = true;
    }
    notifyListeners();
  }

  void resetGame() {
    _currentLevelIndex = 0;
    _score = 0;
    _currentGuess = [];
    _isGameComplete = false;
    notifyListeners();
  }

  void addToGuess(String letter) {
    final level = currentLevel;
    if (level == null) return;

    if (_currentGuess.length < level.answer.length) {
      _currentGuess.add(letter);
      notifyListeners();
    }
  }

  void removeLastGuess() {
    if (_currentGuess.isNotEmpty) {
      _currentGuess.removeLast();
      notifyListeners();
    }
  }
}

class CategorySelection extends StatelessWidget {
  const CategorySelection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Category> categories = [
      Category(
        id: 'cat1',
        name: 'Animals & Nature',
        levels: List.generate(20, (index) => Level(id: index, emoji1: '🐶', emoji2: '🐱', answer: 'PETS', letterGrid: ['P', 'E', 'T', 'S', 'A', 'B', 'C', 'D'])),
      ),
      Category(
        id: 'cat2',
        name: 'Food & Drink',
        levels: List.generate(20, (index) => Level(id: index, emoji1: '🍎', emoji2: '🥧', answer: 'APPLEPIE', letterGrid: ['A', 'P', 'P', 'L', 'E', 'P', 'I', 'E', 'X', 'Y', 'Z'])),
      ),
      Category(
        id: 'cat3',
        name: 'Objects & Tools',
        levels: List.generate(20, (index) => Level(id: index, emoji1: '☀️', emoji2: '👓', answer: 'SUNGLASSES', letterGrid: ['S', 'U', 'N', 'G', 'L', 'A', 'S', 'S', 'E', 'S', 'O', 'P'])),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Category',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Choose a theme to start playing!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView.separated(
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return InkWell(
                    onTap: () {
                      context.read<GameProvider>().selectCategory(category);
                      // Navigation is handled by the app router/wrapper
                    },
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.blue.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            category.name,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                            color: Colors.blue,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GamePlay extends StatefulWidget {
  const GamePlay({super.key});

  @override
  State<GamePlay> createState() => _GamePlayState();
}

class _GamePlayState extends State<GamePlay> {
  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, child) {
        final level = provider.currentLevel;
        final category = provider.selectedCategory;

        if (provider.isGameComplete) {
          return Scaffold(
            appBar: AppBar(
              title: Text(category?.name ?? 'Game Over', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Congratulations!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  SizedBox(height: 10),
                  Text('Final Score: ${provider.score}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400)),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => provider.resetGame(),
                    child: Text('Play Again', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          );
        }

        if (level == null) {
          return Scaffold(
            body: Center(child: Text('No level available', style: TextStyle(fontWeight: FontWeight.w400))),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(category?.name ?? 'Emoji Game', style: TextStyle(fontWeight: FontWeight.w700)),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Score: ${provider.score}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Level ${provider.currentLevelIndex + 1} / ${category?.levels.length ?? 0}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(level.emoji1, style: TextStyle(fontSize: 60)),
                          SizedBox(width: 20),
                          Text('+', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w300)),
                          SizedBox(width: 20),
                          Text(level.emoji2, style: TextStyle(fontSize: 60)),
                          SizedBox(width: 20),
                          Text('=', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w300)),
                        ],
                      ),
                      SizedBox(height: 40),
                      SizedBox(
                        height: 60,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(level.answer.length, (index) {
                            String char = '';
                            if (index < provider.currentGuess.length) {
                              char = provider.currentGuess[index];
                            }
                            return Container(
                              width: 45,
                              margin: EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey, width: 2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                char,
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                              ),
                            );
                          }),
                        ),
                      ),
                      SizedBox(height: 40),
                      if (provider.currentGuess.isNotEmpty)
                        TextButton(
                          onPressed: () => provider.removeLastGuess(),
                          child: Text('Remove Last Letter', style: TextStyle(fontWeight: FontWeight.w500)),
                        ),
                      SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: level.letterGrid.map((letter) {
                          return GestureDetector(
                            onTap: () => provider.addToGuess(letter),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.blueAccent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                letter,
                                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => provider.skipLevel(),
                        style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 15)),
                        child: Text('Skip', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => provider.submitGuess(),
                        style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 15)),
                        child: Text('Solve', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class GameSummary extends StatelessWidget {
  const GameSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        final categoryName = gameProvider.selectedCategory?.name ?? 'Unknown Category';
        final score = gameProvider.score;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Game Summary',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    size: 120,
                    color: Colors.amber,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Congratulations!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey[900],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'You have completed the',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    categoryName,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.blue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'FINAL SCORE',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$score',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        gameProvider.resetGame();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'PLAY AGAIN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'BACK TO MENU',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emoji Equation Game',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings?.name) {
          case '/':
            return MaterialPageRoute(builder: (context) => const CategorySelection());
          case '/game':
            return MaterialPageRoute(builder: (context) => const GamePlay());
          case '/summary':
            return MaterialPageRoute(builder: (context) => const GameSummary());
          default:
            return MaterialPageRoute(builder: (context) => const CategorySelection());
        }
      },
    );
  }
}
