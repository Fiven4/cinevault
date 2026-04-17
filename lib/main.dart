import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('moviesBox');
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? true;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MoviesProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(isDarkMode)),
      ],
      child: const CineVaultApp(),
    ),
  );
}

class AppColors {
  static const Color primaryDark = Color(0xFF0A192F);
  static const Color accentDark = Color(0xFF42A5F5);
  static const Color cardDark = Color(0xFF112240);
  static const Color textDark = Color(0xFFE0E0E0);
  static const Color buttonDark = Color(0xFF1F3A5E);
  static const Color errorDark = Color(0xFFCF6679);
  static const Color primaryLight = Color(0xFFF0F2F5);
  static const Color accentLight = Color(0xFF1565C0);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF1A1A1A);
}

ThemeData buildAppTheme(bool isDark) {
  final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
  final accentColor = isDark ? AppColors.accentDark : AppColors.accentLight;
  final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
  final textColor = isDark ? AppColors.textDark : AppColors.textLight;

  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: primaryColor,
    cardColor: cardColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: isDark ? Brightness.dark : Brightness.light,
      error: AppColors.errorDark,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: textColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: textColor,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        fontFamily: 'Roboto',
      ),
      iconTheme: IconThemeData(color: accentColor),
    ),
    textTheme: TextTheme(
      titleLarge: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: textColor.withOpacity(0.9)),
      titleSmall: TextStyle(color: textColor.withOpacity(0.8)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: textColor,
        backgroundColor: isDark ? AppColors.buttonDark : accentColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: accentColor.withOpacity(0.1), width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor.withOpacity(0.6),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: accentColor, width: 2)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? accentColor : Colors.grey.shade600),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? accentColor.withOpacity(0.4) : Colors.grey.shade400.withOpacity(0.4)),
    ),
  );
}

class CineVaultApp extends StatelessWidget {
  const CineVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'CineVault',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(false),
      darkTheme: buildAppTheme(true),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final path = settings.name?.split('/') ?? [];
        if (path.isEmpty) return null;

        if (path.length > 1 && path[1] == "add") {
          return MaterialPageRoute(builder: (_) => const AddEditMovieScreen());
        }
        if (path.length > 1 && path[1] == "edit") {
          return MaterialPageRoute(
            builder: (_) => AddEditMovieScreen(movieId: path.length > 2 ? path[2] : null),
          );
        }
        if (path.length > 1 && path[1] == "settings") {
          return MaterialPageRoute(builder: (_) => const SettingsScreen());
        }
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      },
    );
  }
}

class Movie {
  final String id;
  String title;
  int year;
  String genre;
  String imageUrl;
  String director;
  double rating;

  Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.genre,
    this.imageUrl = '',
    this.director = 'Неизвестный',
    this.rating = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'year': year, 'genre': genre,
    'imageUrl': imageUrl, 'director': director, 'rating': rating,
  };

  factory Movie.fromMap(Map map) => Movie(
    id: map['id'],
    title: map['title'],
    year: map['year'],
    genre: map['genre'],
    imageUrl: map['imageUrl'] ?? '',
    director: map['director'] ?? 'Неизвестный',
    rating: (map['rating'] is int) ? (map['rating'] as int).toDouble() : map['rating'] ?? 0.0,
  );
}

class MoviesProvider extends ChangeNotifier {
  final Box _moviesBox = Hive.box('moviesBox');
  List<Movie> _movies = [];

  List<Movie> get movies => _movies;

  MoviesProvider() {
    _loadMovies();
  }

  void _loadMovies() {
    _movies = _moviesBox.values.map((e) => Movie.fromMap(Map<String, dynamic>.from(e))).toList();
    notifyListeners();
  }

  void addMovie(Movie movie) {
    _moviesBox.put(movie.id, movie.toMap());
    _movies.add(movie);
    notifyListeners();
  }

  void updateMovie(Movie movie) {
    _moviesBox.put(movie.id, movie.toMap());
    final index = _movies.indexWhere((m) => m.id == movie.id);
    if (index != -1) _movies[index] = movie;
    notifyListeners();
  }

  void deleteMovie(String id) {
    _moviesBox.delete(id);
    _movies.removeWhere((m) => m.id == id);
    notifyListeners();
  }
}

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode;

  ThemeProvider(this._isDarkMode);

  bool get isDarkMode => _isDarkMode;

  Future<void> toggleTheme(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    notifyListeners();
  }
}

class SmartImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  const SmartImage({super.key, required this.imageUrl, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final defaultAsset = 'assets/images/placeholder.png';
    final targetUrl = imageUrl.isEmpty ? defaultAsset : imageUrl;

    if (targetUrl.startsWith('http')) {
      return Image.network(
        targetUrl,
        fit: fit,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : const Center(child: CircularProgressIndicator.adaptive()),
        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 40)),
      );
    } else if (targetUrl.endsWith('.svg')) {
      return SvgPicture.asset(
        targetUrl,
        fit: fit,
        placeholderBuilder: (_) => const Center(child: CircularProgressIndicator.adaptive()),
      );
    } else {
      return Image.asset(
        targetUrl,
        fit: fit,
        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 40)),
      );
    }
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои фильмы'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Consumer<MoviesProvider>(
        builder: (context, provider, child) {
          if (provider.movies.isEmpty) {
            return const Center(
              child: Text('Нет фильмов.\nДобавьте первый фильм!', textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: provider.movies.length,
            itemBuilder: (context, index) {
              final movie = provider.movies[index];
              return MovieCard(movie: movie);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        label: const Text('Добавить'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class MovieCard extends StatelessWidget {
  final Movie movie;

  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 90,
                height: 140,
                child: SmartImage(imageUrl: movie.imageUrl),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.title, style: Theme.of(context).textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text('Год: ${movie.year}', style: Theme.of(context).textTheme.titleSmall),
                  Text('Жанр: ${movie.genre}', style: Theme.of(context).textTheme.titleSmall),
                  Text('Режиссер: ${movie.director}', style: Theme.of(context).textTheme.titleSmall, maxLines: 1),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text('${movie.rating.toStringAsFixed(1)}/10', style: Theme.of(context).textTheme.titleSmall),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
                  onPressed: () => Navigator.pushNamed(context, '/edit/${movie.id}'),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                  onPressed: () => context.read<MoviesProvider>().deleteMovie(movie.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddEditMovieScreen extends StatefulWidget {
  final String? movieId;
  const AddEditMovieScreen({super.key, this.movieId});

  @override
  State<AddEditMovieScreen> createState() => _AddEditMovieScreenState();
}

class _AddEditMovieScreenState extends State<AddEditMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _directorCtrl;
  late final TextEditingController _ratingCtrl;

  String? _selectedGenre;
  Movie? _movieToEdit;

  final Map<String, String> _genreImages = {
    'Боевик': 'assets/images/action.svg',
    'Комедия': 'assets/images/comedy.svg',
    'Драма': 'assets/images/drama.svg',
    'Фантастика': 'assets/images/scifi.svg',
  };

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _yearCtrl = TextEditingController();
    _directorCtrl = TextEditingController();
    _ratingCtrl = TextEditingController(text: '0.0');

    if (widget.movieId != null) {
      _movieToEdit = context.read<MoviesProvider>().movies.firstWhere((m) => m.id == widget.movieId);
      _titleCtrl.text = _movieToEdit!.title;
      _yearCtrl.text = _movieToEdit!.year.toString();
      _directorCtrl.text = _movieToEdit!.director;
      _ratingCtrl.text = _movieToEdit!.rating.toString();
      _selectedGenre = _movieToEdit!.genre;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _yearCtrl.dispose();
    _directorCtrl.dispose();
    _ratingCtrl.dispose();
    super.dispose();
  }

  void _saveMovie() {
    if (!_formKey.currentState!.validate() || _selectedGenre == null) return;

    final imgUrl = _genreImages[_selectedGenre] ?? '';

    if (_movieToEdit == null) {
      final newMovie = Movie(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        year: int.parse(_yearCtrl.text),
        genre: _selectedGenre!,
        imageUrl: imgUrl,
        director: _directorCtrl.text.trim(),
        rating: double.parse(_ratingCtrl.text),
      );
      context.read<MoviesProvider>().addMovie(newMovie);
    } else {
      _movieToEdit!
        ..title = _titleCtrl.text.trim()
        ..year = int.parse(_yearCtrl.text)
        ..genre = _selectedGenre!
        ..imageUrl = imgUrl
        ..director = _directorCtrl.text.trim()
        ..rating = double.parse(_ratingCtrl.text);
      context.read<MoviesProvider>().updateMovie(_movieToEdit!);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _movieToEdit != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Редактировать' : 'Добавить фильм')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Название фильма'),
                validator: (v) => v!.isEmpty ? 'Обязательное поле' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _yearCtrl,
                      decoration: const InputDecoration(labelText: 'Год'),
                      keyboardType: TextInputType.number,
                      validator: (v) => int.tryParse(v ?? '') == null ? 'Ошибка' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _ratingCtrl,
                      decoration: const InputDecoration(labelText: 'Рейтинг (0-10)'),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final val = double.tryParse(v ?? '');
                        return (val == null || val < 0 || val > 10) ? 'Ошибка' : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGenre,
                decoration: const InputDecoration(labelText: 'Жанр'),
                items: _genreImages.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (val) => setState(() => _selectedGenre = val),
                validator: (v) => v == null ? 'Выберите жанр' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _directorCtrl,
                decoration: const InputDecoration(labelText: 'Режиссер'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveMovie,
                child: Text(isEditing ? 'Сохранить изменения' : 'Добавить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Тёмная тема'),
              value: themeProvider.isDarkMode,
              onChanged: (val) => context.read<ThemeProvider>().toggleTheme(val),
            ),
          ),
        ],
      ),
    );
  }
}