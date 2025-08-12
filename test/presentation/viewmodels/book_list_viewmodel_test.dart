import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:book_finder/presentation/viewModels/book_list_viewmodel.dart';

import '../../mocks/mocks.mocks.dart';

void main() {
  late BookListViewModel viewModel;
  late MockBookRepository mockBookRepository;

  final tBook1 = BookModel(
    id: '1',
    title: 'Livro de Flutter',
    authors: ['Autor A'],
  );
  final tBook2 = BookModel(
    id: '2',
    title: 'Livro de Dart',
    authors: ['Autor B'],
  );
  final tBookList = [tBook1, tBook2];

  setUp(() {
    mockBookRepository = MockBookRepository();
    viewModel = BookListViewModel(mockBookRepository);
  });

  test('Estado inicial deve ser "initial" e todas as listas vazias', () {
    expect(viewModel.searchState, ListScreenState.initial);
    expect(viewModel.popularBooksState, ListScreenState.initial);
    expect(viewModel.newestBooksState, ListScreenState.initial);

    expect(viewModel.searchResults, isEmpty);
    expect(viewModel.popularBooks, isEmpty);
    expect(viewModel.newestBooks, isEmpty);
  });

  group('searchBooks', () {
    const tQuery = 'flutter';

    test(
      'Deve buscar livros e atualizar o estado para "loaded" em caso de sucesso',
      () async {
        when(
          mockBookRepository.searchBooks(any),
        ).thenAnswer((_) async => tBookList);

        await viewModel.searchBooks(tQuery);

        expect(viewModel.searchState, ListScreenState.loaded);
        expect(viewModel.searchResults, tBookList);
        verify(mockBookRepository.searchBooks(tQuery));
        verifyNoMoreInteractions(mockBookRepository);
      },
    );

    test(
      'Deve atualizar o estado para "empty" se a busca não retornar resultados',
      () async {
        when(mockBookRepository.searchBooks(any)).thenAnswer((_) async => []);

        await viewModel.searchBooks(tQuery);

        expect(viewModel.searchState, ListScreenState.empty);
        expect(viewModel.searchResults, isEmpty);
        verify(mockBookRepository.searchBooks(tQuery));
        verifyNoMoreInteractions(mockBookRepository);
      },
    );

    test(
      'Deve atualizar o estado para "error" quando o repositório lançar uma exceção',
      () async {
        final tException = Exception('Falha na rede');
        when(mockBookRepository.searchBooks(any)).thenThrow(tException);

        await viewModel.searchBooks(tQuery);

        expect(viewModel.searchState, ListScreenState.error);
        expect(viewModel.searchErrorMessage, contains('Falha na rede'));
        verify(mockBookRepository.searchBooks(tQuery));
        verifyNoMoreInteractions(mockBookRepository);
      },
    );
  });

  group('fetchPopularBooks', () {
    test(
      'Deve buscar livros populares e atualizar o estado para "loaded"',
      () async {
        when(
          mockBookRepository.getPopularBooks(),
        ).thenAnswer((_) async => tBookList);

        await viewModel.fetchPopularBooks();

        expect(viewModel.popularBooksState, ListScreenState.loaded);
        expect(viewModel.popularBooks, tBookList);
        verify(mockBookRepository.getPopularBooks());
        verifyNoMoreInteractions(mockBookRepository);
      },
    );

    test(
      'Deve atualizar o estado para "error" quando a busca de populares falhar',
      () async {
        when(
          mockBookRepository.getPopularBooks(),
        ).thenThrow(Exception('Erro de servidor'));

        await viewModel.fetchPopularBooks();

        expect(viewModel.popularBooksState, ListScreenState.error);
        expect(
          viewModel.popularBooksErrorMessage,
          contains('Erro de servidor'),
        );
        verify(mockBookRepository.getPopularBooks());
        verifyNoMoreInteractions(mockBookRepository);
      },
    );
  });

  group('fetchNewestBooks', () {
    test(
      'Deve buscar livros mais recentes e atualizar o estado para "loaded"',
      () async {
        when(
          mockBookRepository.getNewestBooks(),
        ).thenAnswer((_) async => tBookList);

        await viewModel.fetchNewestBooks();

        expect(viewModel.newestBooksState, ListScreenState.loaded);
        expect(viewModel.newestBooks, tBookList);
        verify(mockBookRepository.getNewestBooks());
        verifyNoMoreInteractions(mockBookRepository);
      },
    );
  });

  group('clearSearchResults', () {
    test(
      'Deve limpar a lista de resultados e resetar o estado da pesquisa',
      () async {
        const tQuery = 'flutter';
        when(
          mockBookRepository.searchBooks(any),
        ).thenAnswer((_) async => tBookList);
        await viewModel.searchBooks(tQuery);

        expect(viewModel.searchResults, isNotEmpty);
        expect(viewModel.searchState, ListScreenState.loaded);

        viewModel.clearSearchResults();

        expect(viewModel.searchResults, isEmpty);
        expect(viewModel.searchState, ListScreenState.initial);
      },
    );
  });
}
