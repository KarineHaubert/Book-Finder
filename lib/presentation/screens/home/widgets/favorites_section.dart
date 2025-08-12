import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_finder/presentation/screens/book_detail/book_detail_screen.dart';
import 'dart:developer' as developer;

import 'package:book_finder/presentation/viewModels/favorites_viewmodel.dart';
import 'package:book_finder/presentation/widgets/book_item_widget.dart';

class FavoritesSection extends StatelessWidget {
  const FavoritesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesViewModel>(
      builder: (context, viewModel, child) {
        Widget content;

        if (viewModel.state == FavoritesState.loading &&
            viewModel.favoriteBooks.isEmpty) {
          content = const _LoadingIndicator();
        } else if (viewModel.state == FavoritesState.error &&
            viewModel.favoriteBooks.isEmpty) {
          content = _ErrorMessage(message: viewModel.errorMessage);
        } else if (viewModel.favoriteBooks.isEmpty) {
          content = const _EmptyMessage();
        } else {
          content = SizedBox(
            height: 220,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              scrollDirection: Axis.horizontal,
              itemCount: viewModel.favoriteBooks.length,
              itemBuilder: (context, index) {
                final book = viewModel.favoriteBooks[index];
                return SizedBox(
                  width: 300,
                  child: BookItemWidget(
                    book: book,
                    isFavorite: true,
                    onTap: () {
                      developer.log(
                        'Navegar para detalhes do livro: ${book.id} - ${book.title}',
                        name: 'FavoritesSection',
                      );
                      Navigator.pushNamed(
                        context,
                        BookDetailScreen.routeName,
                        arguments: book.id,
                      );
                    },
                    onFavoriteToggle: () {
                      viewModel.removeBookFromFavorites(book.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${book.title} removido dos favoritos.',
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Meus Favoritos ⭐',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (viewModel.state == FavoritesState.loading &&
                      viewModel.favoriteBooks.isNotEmpty)
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
            content,
            if (viewModel.state == FavoritesState.error &&
                viewModel.favoriteBooks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
                child: Text(
                  "Erro ao atualizar favoritos: ${viewModel.errorMessage}",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 220,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text("Carregando favoritos..."),
          ],
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;
  const _ErrorMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            message.isNotEmpty
                ? message
                : 'Ocorreu um erro ao carregar os favoritos.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_outline, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'Sua estante de favoritos está vazia!',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Adicione livros que você ama para vê-los aqui.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
