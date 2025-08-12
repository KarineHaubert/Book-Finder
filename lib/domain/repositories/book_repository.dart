import 'package:book_finder/data/datasources/local/favorite_local_data_source.dart';
import 'package:book_finder/data/datasources/remote/book_api_service.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import 'dart:convert';

abstract class BookRepository {
  Future<List<BookModel>> searchBooks(
    String query, {
    int startIndex = 0,
    int maxResults = 20,
  });

  Future<BookModel?> getBookById(String bookId);

  Future<List<BookModel>> getPopularBooks({int maxResults = 10});

  Future<List<BookModel>> getNewestBooks({int maxResults = 10});

  Future<void> addFavorite(BookModel book);
  Future<void> removeFavorite(String bookId);
  Future<bool> isFavorite(String bookId);
  Future<List<BookModel>> getFavoriteBooks();
}

class BookRepositoryImpl implements BookRepository {
  final BookApiService _bookApiService;
  final FavoriteLocalDataSource _favoriteLocalDataSource;

  BookRepositoryImpl({
    required BookApiService bookApiService,
    required FavoriteLocalDataSource favoriteLocalDataSource,
  }) : _bookApiService = bookApiService,
       _favoriteLocalDataSource = favoriteLocalDataSource;

  @override
  Future<List<BookModel>> searchBooks(
    String query, {
    int startIndex = 0,
    int maxResults = 20,
  }) async {
    try {
      final String responseString = await _bookApiService.searchBooks(query);
      final Map<String, dynamic> responseData =
          jsonDecode(responseString) as Map<String, dynamic>;
      if (responseData['items'] is List) {
        final List<dynamic> items = responseData['items'];
        final books = await Future.wait(
          items.map((itemData) async {
            final book = BookModel.fromJson(itemData as Map<String, dynamic>);
            return book;
          }).toList(),
        );
        return books;
      }
      return [];
    } on DioException catch (e) {
      developer.log(
        'SearchBooks DioException: ${e.message} - Status: ${e.response?.statusCode}',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro de conexão ao buscar livros: ${e.message}');
    } catch (e) {
      developer.log(
        'SearchBooks Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro desconhecido ao buscar livros: $e');
    }
  }

  @override
  Future<BookModel?> getBookById(String bookId) async {
    try {
      final favoriteBook = await _favoriteLocalDataSource.getFavorite(bookId);
      if (favoriteBook != null) {
        return favoriteBook;
      }

      final String responseString = await _bookApiService.getBookById(bookId);
      final Map<String, dynamic> responseData =
          jsonDecode(responseString) as Map<String, dynamic>;
      return BookModel.fromJson(responseData);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        developer.log(
          'GetBookById: Livro não encontrado (404)',
          name: 'BookRepositoryImpl',
          error: e,
        );
        return null;
      }
      developer.log(
        'GetBookById DioException: ${e.message}',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception(
        'Erro de conexão ao buscar detalhes do livro: ${e.message}',
      );
    } catch (e) {
      developer.log(
        'GetBookById Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro desconhecido ao buscar detalhes do livro: $e');
    }
  }

  @override
  Future<List<BookModel>> getPopularBooks({int maxResults = 10}) async {
    try {
      final String responseString = await _bookApiService.getPopularBooks();
      final Map<String, dynamic> responseData =
          jsonDecode(responseString) as Map<String, dynamic>;
      if (responseData['items'] is List) {
        final List<dynamic> items = responseData['items'];
        return items
            .map(
              (itemData) =>
                  BookModel.fromJson(itemData as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } on DioException catch (e) {
      developer.log(
        'GetPopularBooks DioException: ${e.message}',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception(
        'Erro de conexão ao buscar livros populares: ${e.message}',
      );
    } catch (e) {
      developer.log(
        'GetPopularBooks Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro desconhecido ao buscar livros populares: $e');
    }
  }

  @override
  Future<List<BookModel>> getNewestBooks({int maxResults = 10}) async {
    try {
      final String responseString = await _bookApiService.getNewestBooks();
      final Map<String, dynamic> responseData =
          jsonDecode(responseString) as Map<String, dynamic>;
      if (responseData['items'] is List) {
        final List<dynamic> items = responseData['items'];
        return items
            .map(
              (itemData) =>
                  BookModel.fromJson(itemData as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } on DioException catch (e) {
      developer.log(
        'GetNewestBooks DioException: ${e.message}',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro de conexão ao buscar novos livros: ${e.message}');
    } catch (e) {
      developer.log(
        'GetNewestBooks Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro desconhecido ao buscar novos livros: $e');
    }
  }

  @override
  Future<void> addFavorite(BookModel book) async {
    try {
      await _favoriteLocalDataSource.addFavorite(book);
    } catch (e) {
      developer.log(
        'AddFavorite Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro ao adicionar favorito: $e');
    }
  }

  @override
  Future<List<BookModel>> getFavoriteBooks() async {
    try {
      return await _favoriteLocalDataSource.getAllFavorites();
    } catch (e) {
      developer.log(
        'GetFavoriteBooks Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro ao buscar livros favoritos: $e');
    }
  }

  @override
  Future<bool> isFavorite(String bookId) async {
    try {
      return await _favoriteLocalDataSource.isFavorite(bookId);
    } catch (e) {
      developer.log(
        'IsFavorite Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      return false;
    }
  }

  @override
  Future<void> removeFavorite(String bookId) async {
    try {
      await _favoriteLocalDataSource.removeFavorite(bookId);
    } catch (e) {
      developer.log(
        'RemoveFavorite Exception: $e',
        name: 'BookRepositoryImpl',
        error: e,
      );
      throw Exception('Erro ao remover favorito: $e');
    }
  }
}
