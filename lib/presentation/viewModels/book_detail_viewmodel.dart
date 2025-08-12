import 'package:flutter/material.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'dart:developer' as developer;

import 'package:book_finder/domain/repositories/book_repository.dart';

enum BookDetailState { initial, loading, loaded, error }

class BookDetailViewModel extends ChangeNotifier {
  final BookRepository _bookRepository;
  final String _bookId;

  BookDetailViewModel(this._bookRepository, this._bookId) {
    fetchBookDetails();
  }

  BookDetailState _state = BookDetailState.initial;
  BookDetailState get state => _state;

  BookModel? _book;
  BookModel? get book => _book;

  bool _isFavorite = false;
  bool get isFavorite => _isFavorite;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> fetchBookDetails() async {
    _setState(BookDetailState.loading);
    try {
      _book = await _bookRepository.getBookById(_bookId);
      if (_book != null) {
        _isFavorite = await _bookRepository.isFavorite(_bookId);
        _setState(BookDetailState.loaded);
      } else {
        _errorMessage = "Livro não encontrado.";
        _setState(BookDetailState.error);
      }
    } catch (e) {
      _errorMessage = "Erro ao carregar detalhes do livro: ${e.toString()}";
      developer.log(_errorMessage, name: 'BookDetailViewModel', error: e);
      _setState(BookDetailState.error);
    }
  }

  Future<void> toggleFavorite() async {
    if (_book == null) return;

    final currentFavStatus = _isFavorite;
    _isFavorite = !currentFavStatus;
    notifyListeners();

    try {
      if (currentFavStatus) {
        await _bookRepository.removeFavorite(_book!.id);
      } else {
        await _bookRepository.addFavorite(_book!);
      }
    } catch (e) {
      _isFavorite = currentFavStatus;
      _errorMessage = "Erro ao ${currentFavStatus ? 'remover dos' : 'adicionar aos'} favoritos: ${e.toString()}";
      developer.log(_errorMessage, name: 'BookDetailViewModel.ToggleFavorite', error: e);
    } finally {
      notifyListeners();
    }
  }

  void _setState(BookDetailState newState) {
    _state = newState;
    notifyListeners();
  }
}