import 'package:flutter/material.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'dart:developer' as developer;

import 'package:book_finder/domain/repositories/book_repository.dart';

enum ListScreenState { initial, loading, loaded, error, empty }

class BookListViewModel extends ChangeNotifier {
  final BookRepository _bookRepository;

  BookListViewModel(this._bookRepository);

  ListScreenState _searchState = ListScreenState.initial;
  ListScreenState get searchState => _searchState;

  List<BookModel> _searchResults = [];
  List<BookModel> get searchResults => _searchResults;

  String _searchErrorMessage = '';
  String get searchErrorMessage => _searchErrorMessage;

  int _currentPage = 0;
  final int _resultsPerPage = 20;
  bool _canLoadMore = false;
  bool get canLoadMore => _canLoadMore;


  Future<void> searchBooks(String query, {bool newSearch = true}) async {
    if (newSearch) {
      _currentPage = 0;
      _searchResults = [];
      _canLoadMore = false;
    }

    _setSearchState(ListScreenState.loading);
    try {
      final newBooks = await _bookRepository.searchBooks(
        query,
        startIndex: _currentPage * _resultsPerPage,
        maxResults: _resultsPerPage,
      );

      if (newBooks.isEmpty && _currentPage == 0) {
        _setSearchState(ListScreenState.empty);
      } else {
        _searchResults.addAll(newBooks);
        _canLoadMore = newBooks.length == _resultsPerPage;
        _setSearchState(ListScreenState.loaded);
      }
      if (newSearch == false && newBooks.isNotEmpty) _currentPage++;

    } catch (e) {
      _searchErrorMessage = "Erro ao buscar livros: ${e.toString()}";
      developer.log(_searchErrorMessage, name: 'BookListViewModel.Search', error: e);
      _setSearchState(ListScreenState.error);
    }
  }

  Future<void> loadMoreSearchResults(String currentQuery) async {
    if (_searchState == ListScreenState.loading || !_canLoadMore) return;
    _currentPage++;
    await searchBooks(currentQuery, newSearch: false);
  }


  ListScreenState _popularBooksState = ListScreenState.initial;
  ListScreenState get popularBooksState => _popularBooksState;

  List<BookModel> _popularBooks = [];
  List<BookModel> get popularBooks => _popularBooks;

  String _popularBooksErrorMessage = '';
  String get popularBooksErrorMessage => _popularBooksErrorMessage;

  Future<void> fetchPopularBooks() async {
    _setPopularBooksState(ListScreenState.loading);
    try {
      _popularBooks = await _bookRepository.getPopularBooks();
      if (_popularBooks.isEmpty) {
        _setPopularBooksState(ListScreenState.empty);
      } else {
        _setPopularBooksState(ListScreenState.loaded);
      }
    } catch (e) {
      _popularBooksErrorMessage = "Erro ao buscar livros populares: ${e.toString()}";
      developer.log(_popularBooksErrorMessage, name: 'BookListViewModel.Popular', error: e);
      _setPopularBooksState(ListScreenState.error);
    }
  }

  ListScreenState _newestBooksState = ListScreenState.initial;
  ListScreenState get newestBooksState => _newestBooksState;

  List<BookModel> _newestBooks = [];
  List<BookModel> get newestBooks => _newestBooks;

  String _newestBooksErrorMessage = '';
  String get newestBooksErrorMessage => _newestBooksErrorMessage;

  Future<void> fetchNewestBooks() async {
    _setNewestBooksState(ListScreenState.loading);
    try {
      _newestBooks = await _bookRepository.getNewestBooks();
       if (_newestBooks.isEmpty) {
        _setNewestBooksState(ListScreenState.empty);
      } else {
        _setNewestBooksState(ListScreenState.loaded);
      }
    } catch (e) {
      _newestBooksErrorMessage = "Erro ao buscar novos livros: ${e.toString()}";
      developer.log(_newestBooksErrorMessage, name: 'BookListViewModel.Newest', error: e);
      _setNewestBooksState(ListScreenState.error);
    }
  }

  void _setSearchState(ListScreenState newState) {
    _searchState = newState;
    notifyListeners();
  }

  void _setPopularBooksState(ListScreenState newState) {
    _popularBooksState = newState;
    notifyListeners();
  }

  void _setNewestBooksState(ListScreenState newState) {
    _newestBooksState = newState;
    notifyListeners();
  }

  void clearSearchResults() {
    _searchResults = [];
    _searchState = ListScreenState.initial;
    _currentPage = 0;
    _canLoadMore = false;
    notifyListeners();
  }
}