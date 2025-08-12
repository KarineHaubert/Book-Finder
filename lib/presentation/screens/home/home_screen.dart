import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:book_finder/presentation/screens/book_detail/book_detail_screen.dart';
import 'package:book_finder/presentation/screens/home/widgets/book_list_section.dart';
import 'package:book_finder/presentation/screens/home/widgets/favorites_section.dart';
import 'package:book_finder/presentation/screens/home/widgets/search_bar_widget.dart';
import 'dart:developer' as developer;

import 'package:book_finder/presentation/viewModels/book_list_viewmodel.dart';
import 'package:book_finder/presentation/viewModels/favorites_viewmodel.dart';
import 'package:book_finder/presentation/viewModels/settings_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  String _currentSearchQuery = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookListViewModel>(
        context,
        listen: false,
      ).fetchPopularBooks();
      Provider.of<BookListViewModel>(context, listen: false).fetchNewestBooks();
      Provider.of<FavoritesViewModel>(
        context,
        listen: false,
      ).loadFavoriteBooks();
    });
  }

  Future<void> _refreshData() async {
    final bookListVm = Provider.of<BookListViewModel>(context, listen: false);
    final favoritesVm = Provider.of<FavoritesViewModel>(context, listen: false);

    await Future.wait([
      bookListVm.fetchPopularBooks(),
      bookListVm.fetchNewestBooks(),
      favoritesVm.loadFavoriteBooks(),
      if (_currentSearchQuery.isNotEmpty)
        bookListVm.searchBooks(_currentSearchQuery, newSearch: true),
    ]);
  }

  void _handleBookTap(BookModel book, BuildContext ctx) {
    developer.log(
      'Navegando para detalhes do livro: ${book.id} - ${book.title}',
      name: 'HomeScreen',
    );
    Navigator.pushNamed(ctx, BookDetailScreen.routeName, arguments: book.id);
  }

  void _handleFavoriteToggle(BookModel book, BuildContext ctx) {
    final favoritesVm = Provider.of<FavoritesViewModel>(ctx, listen: false);
    final isCurrentlyFavorite = favoritesVm.isBookFavorite(book.id);

    if (isCurrentlyFavorite) {
      favoritesVm.removeBookFromFavorites(book.id);
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(content: Text('"${book.title}" removido dos favoritos.')),
      );
    } else {
      favoritesVm.addBookToFavorites(book);
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(content: Text('"${book.title}" adicionado aos favoritos!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookListVm = Provider.of<BookListViewModel>(context);
    final favoritesVm = Provider.of<FavoritesViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisa de Livros Google'),
        actions: [
          Consumer<SettingsViewModel>(
            builder: (context, settingsVm, _) {
              return IconButton(
                icon: Icon(
                  settingsVm.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                tooltip: settingsVm.isDarkMode ? "Modo Claro" : "Modo Escuro",
                onPressed: () {
                  settingsVm.updateThemeMode(
                    settingsVm.isDarkMode ? ThemeMode.light : ThemeMode.dark,
                  );
                },
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _refreshData,
        child: ListView(
          children: <Widget>[
            SearchBarWidget(
              onSearchChanged: (query) {
                setState(() {
                  _currentSearchQuery = query;
                });
                if (query.isEmpty) {
                  bookListVm.clearSearchResults();
                } else {
                  bookListVm.searchBooks(query, newSearch: true);
                }
              },
              hintText: 'Pesquise por título, autor, ISBN...',
            ),

            Consumer<BookListViewModel>(
              builder: (context, vm, child) {
                if (vm.searchState == ListScreenState.initial &&
                    vm.searchResults.isEmpty) {
                  return const SizedBox.shrink();
                }
                return BookListSection(
                  title: 'Resultados da Pesquisa',
                  books: vm.searchResults,
                  listState: vm.searchState,
                  errorMessage: vm.searchErrorMessage,
                  onBookTap: (book) => _handleBookTap(book, context),
                  onFavoriteToggle: (book) =>
                      _handleFavoriteToggle(book, context),
                  isBookFavoriteCheck: (bookId) =>
                      favoritesVm.isBookFavorite(bookId),
                  onRetry: () {
                    if (_currentSearchQuery.isNotEmpty) {
                      vm.searchBooks(_currentSearchQuery, newSearch: true);
                    }
                  },
                );
              },
            ),

            const SizedBox(height: 16.0),

            const FavoritesSection(),

            const SizedBox(height: 16.0),

            Consumer<BookListViewModel>(
              builder: (context, vm, child) {
                return BookListSection(
                  title: 'Populares',
                  books: vm.popularBooks,
                  listState: vm.popularBooksState,
                  errorMessage: vm.popularBooksErrorMessage,
                  onBookTap: (book) => _handleBookTap(book, context),
                  onFavoriteToggle: (book) =>
                      _handleFavoriteToggle(book, context),
                  isBookFavoriteCheck: (bookId) =>
                      favoritesVm.isBookFavorite(bookId),
                  onRetry: vm.fetchPopularBooks,
                );
              },
            ),
            const SizedBox(height: 16.0),
            Consumer<BookListViewModel>(
              builder: (context, vm, child) {
                return BookListSection(
                  title: 'Novidades',
                  books: vm.newestBooks,
                  listState: vm.newestBooksState,
                  errorMessage: vm.newestBooksErrorMessage,
                  onBookTap: (book) => _handleBookTap(book, context),
                  onFavoriteToggle: (book) =>
                      _handleFavoriteToggle(book, context),
                  isBookFavoriteCheck: (bookId) =>
                      favoritesVm.isBookFavorite(bookId),
                  onRetry: vm.fetchNewestBooks,
                );
              },
            ),
            const SizedBox(height: 24.0),
          ],
        ),
      ),
    );
  }
}
