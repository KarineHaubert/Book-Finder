import 'package:flutter/material.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'dart:developer' as developer;

import 'package:book_finder/domain/repositories/book_repository.dart';


enum FavoritesState { initial, loading, loaded, error }

class FavoritesViewModel extends ChangeNotifier {
  final BookRepository _bookRepository;

  FavoritesViewModel(this._bookRepository) {
    // loadFavoriteBooks();
  }

  FavoritesState _state = FavoritesState.initial;
  FavoritesState get state => _state;

  List<BookModel> _favoriteBooks = [];
  List<BookModel> get favoriteBooks => _favoriteBooks;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> loadFavoriteBooks() async {
    _setState(FavoritesState.loading);
    try {
      _favoriteBooks = await _bookRepository.getFavoriteBooks();
      _setState(FavoritesState.loaded);
    } catch (e) {
      _errorMessage = "Erro ao carregar favoritos: ${e.toString()}";
      developer.log(_errorMessage, name: 'FavoritesViewModel', error: e);
      _setState(FavoritesState.error);
    }
  }

  Future<void> addBookToFavorites(BookModel book) async {
    if (!_favoriteBooks.any((favBook) => favBook.id == book.id)) {
      _favoriteBooks.add(book);
      notifyListeners();
    }

    try {
      await _bookRepository.addFavorite(book);
      await loadFavoriteBooks();
    } catch (e) {
      _errorMessage = "Erro ao adicionar favorito: ${e.toString()}";
      developer.log(_errorMessage, name: 'FavoritesViewModel', error: e);
      notifyListeners();
    }
  }

  Future<void> removeBookFromFavorites(String bookId) async {
    _favoriteBooks.removeWhere((book) => book.id == bookId);
    notifyListeners();

    try {
      await _bookRepository.removeFavorite(bookId);
      await loadFavoriteBooks();
    } catch (e) {
      _errorMessage = "Erro ao remover favorito: ${e.toString()}";
      developer.log(_errorMessage, name: 'FavoritesViewModel', error: e);
      // loadFavoriteBooks();
      notifyListeners();
    }
  }

  bool isBookFavorite(String bookId) {
    return _favoriteBooks.any((book) => book.id == bookId);
  }

  void _setState(FavoritesState newState) {
    _state = newState;
    notifyListeners();
  }
}