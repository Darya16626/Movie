import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'movie.dart';

class MoviesPage extends StatefulWidget {
  final Future<void> Function(String themeKey) onThemeChanged;
  final ThemeMode currentThemeMode;

  const MoviesPage({
    super.key,
    required this.onThemeChanged,
    required this.currentThemeMode,
  });

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Movie> _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    try {
      final movies = await _databaseHelper.getMovies();
      if (mounted) {
        setState(() {
          _movies = movies;
          _isLoading = false;
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print('Load movies error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddEditDialog([Movie? movie]) {
    final titleController = TextEditingController(text: movie?.title ?? '');
    final yearController = TextEditingController(text: movie?.year ?? '');
    final genreController = TextEditingController(text: movie?.genre ?? '');
    final imageUrlController =
        TextEditingController(text: movie?.imageUrl ?? '');
    final isEditing = movie != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Редактировать фильм' : 'Добавить фильм'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Название фильма',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: yearController,
                decoration: const InputDecoration(
                  labelText: 'Год выпуска',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: genreController,
                decoration: const InputDecoration(
                  labelText: 'Жанр',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Ссылка на изображение (URL)',
                  border: OutlineInputBorder(),
                  helperText: 'Картинка появится в списке после сохранения',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isNotEmpty &&
                  yearController.text.trim().isNotEmpty &&
                  genreController.text.trim().isNotEmpty) {
                final newMovie = Movie(
                  id: isEditing ? movie!.id : null,
                  title: titleController.text.trim(),
                  year: yearController.text.trim(),
                  genre: genreController.text.trim(),
                  imageUrl: imageUrlController.text.trim().isEmpty
                      ? null
                      : imageUrlController.text.trim(),
                );

                try {
                  if (isEditing) {
                    await _databaseHelper.updateMovie(newMovie);
                  } else {
                    await _databaseHelper.insertMovie(newMovie);
                  }
                  await _loadMovies();
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEditing ? 'Фильм обновлен!' : 'Фильм добавлен!',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              }
            },
            child: Text(isEditing ? 'Обновить' : 'Добавить'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMovie(int id) async {
    try {
      await _databaseHelper.deleteMovie(id);
      await _loadMovies();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Фильм удален!')),
        );
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error deleting movie: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка удаления: $e')),
        );
      }
    }
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final isDark = widget.currentThemeMode == ThemeMode.dark;
        return Padding(
          padding:
              const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Настройки',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.brightness_6),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text('Тёмная тема'),
                  ),
                  Switch(
                    value: isDark,
                    onChanged: (value) async {
                      await widget.onThemeChanged(value ? 'dark' : 'light');
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Любимые фильмы'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _movies.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.movie, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Любимых фильмов пока нет'),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _movies.length,
                        itemBuilder: (context, index) {
                          final movie = _movies[index];
                          return Card(
                            margin: const EdgeInsets.all(8.0),
                            child: ListTile(
                              leading: movie.imageUrl != null &&
                                      movie.imageUrl!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        movie.imageUrl!,
                                        width: 60,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            width: 60,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              size: 30,
                                              color: Colors.grey,
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : Container(
                                      width: 60,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[300],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.movie,
                                        size: 30,
                                        color: Colors.grey,
                                      ),
                                    ),
                              title: Text(
                                movie.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Год: ${movie.year}'),
                                  Text('Жанр: ${movie.genre}'),
                                  if (movie.imageUrl != null &&
                                      movie.imageUrl!.isNotEmpty)
                                    const Text(
                                      '🖼️ Есть постер',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blue),
                                    onPressed: () =>
                                        _showAddEditDialog(movie),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () =>
                                        _deleteMovie(movie.id!),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
