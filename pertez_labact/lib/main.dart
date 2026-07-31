import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class Movie {
  final String title;
  final String director;

  const Movie({required this.title, required this.director});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Movie && other.title == title && other.director == director;
  }

  @override
  int get hashCode => Object.hash(title, director);
}

class Favorites extends ChangeNotifier {
  final List<Movie> _movies = [];

  List<Movie> get movies => List.unmodifiable(_movies);

  int get total => _movies.length;

  bool contains(Movie movie) => _movies.contains(movie);

  void toggleMovie(Movie movie) {
    if (contains(movie)) {
      _movies.remove(movie);
    } else {
      _movies.add(movie);
    }
    notifyListeners();
  }

  void clear() {
    if (_movies.isNotEmpty) {
      _movies.clear();
      notifyListeners();
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => Favorites(),
      child: MaterialApp(
        title: 'Movie Favorites',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.purple),
        home: const MovieHomePage(),
      ),
    );
  }
}

class MovieHomePage extends StatefulWidget {
  const MovieHomePage({super.key});

  @override
  State<MovieHomePage> createState() => _MovieHomePageState();
}

class _MovieHomePageState extends State<MovieHomePage> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    MovieListScreen(),
    FavoritesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Movie List'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}

class MovieListScreen extends StatelessWidget {
  const MovieListScreen({super.key});

  static const List<Movie> movies = [
    Movie(title: '(500) Days of Summer', director: 'Marc Webb'),
    Movie(title: 'La La Land', director: 'Damien Chazelle'),
    Movie(title: 'Pulp Fiction', director: 'Quentin Tarantino'),
    Movie(title: 'Fallen Angels', director: 'Wong Kar-Wai'),
    Movie(title: 'All About Lily Chou-Chou', director: 'Shunji Iwai'),
    Movie(title: 'The Perks of Being a Wallflower', director: 'Stephen Chbosky',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<Favorites>();

    return Scaffold(
      appBar: AppBar(title: const Text('Movie List')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          final isFavorite = favorites.contains(movie);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'by ${movie.director}',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => favorites.toggleMovie(movie),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                    ),
                    tooltip: 'Add to Favorites',
                  ),
                  TextButton(
                    onPressed: () => favorites.toggleMovie(movie),
                    child: const Text('Add to Favorites'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Consumer<Favorites>(
        builder: (context, favorites, child) {
          final movieList = favorites.movies;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Favorite Movies',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Total Favorites: ${favorites.total}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: favorites.clear,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear'),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: movieList.isEmpty
                      ? const Center(
                          child: Text(
                            'No favorite movies yet.',
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          itemCount: movieList.length,
                          itemBuilder: (context, index) {
                            final movie = movieList[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.favorite,
                                  color: Colors.red,
                                ),
                                title: Text(movie.title),
                                subtitle: Text('by ${movie.director}'),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
