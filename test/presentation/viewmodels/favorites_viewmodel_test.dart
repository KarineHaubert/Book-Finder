import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:book_finder/presentation/viewModels/favorites_viewmodel.dart';

import '../../mocks/mocks.mocks.dart';

void main() {
  late FavoritesViewModel viewModel;
  late MockBookRepository mockBookRepository;

  final tBook = BookModel(id: '1', title: 'Test Book', authors: ['Author 1']);

  setUp(() {
    mockBookRepository = MockBookRepository();
    viewModel = FavoritesViewModel(mockBookRepository);
  });

  test('Estado inicial deve ser initial e a lista de favoritos vazia', () {
    expect(viewModel.state, FavoritesState.initial);
    expect(viewModel.favoriteBooks, isEmpty);
  });

  group('loadFavoriteBooks', () {
    final tBookList = [tBook];

    test('Deve carregar os livros do repositório e atualizar o estado para loaded', () async {
      when(mockBookRepository.getFavoriteBooks()).thenAnswer((_) async => tBookList);

      await viewModel.loadFavoriteBooks();

      expect(viewModel.state, FavoritesState.loaded);
      expect(viewModel.favoriteBooks, tBookList);
      verify(mockBookRepository.getFavoriteBooks());
      verifyNoMoreInteractions(mockBookRepository);
    });

    test('Deve atualizar o estado para error quando o repositório lançar uma exceção', () async {
      // Arrange: Configura o mock para lançar um erro
      final tException = Exception('Erro de Teste');
      when(mockBookRepository.getFavoriteBooks()).thenThrow(tException);

      await viewModel.loadFavoriteBooks();

      expect(viewModel.state, FavoritesState.error);
      expect(viewModel.errorMessage, contains('Erro de Teste'));
      verify(mockBookRepository.getFavoriteBooks());
      verifyNoMoreInteractions(mockBookRepository);
    });
  });

  group('addBookToFavorites', () {
    test('Deve chamar addFavorite no repositório e recarregar a lista', () async {
      when(mockBookRepository.addFavorite(tBook)).thenAnswer((_) async => Future.value());
      when(mockBookRepository.getFavoriteBooks()).thenAnswer((_) async => [tBook]);

      await viewModel.addBookToFavorites(tBook);

      verify(mockBookRepository.addFavorite(tBook)).called(1);
      verify(mockBookRepository.getFavoriteBooks()).called(1);
      expect(viewModel.favoriteBooks, [tBook]);
    });
  });
}