import 'package:flutter/material.dart';

import 'package:book_finder/data/models/book_model.dart';
import 'package:book_finder/presentation/viewModels/book_list_viewmodel.dart';
import 'package:book_finder/presentation/widgets/book_item_widget.dart';

class BookListSection extends StatelessWidget {
  final String title;
  final List<BookModel> books;
  final ListScreenState listState;
  final String? errorMessage;
  final Function(BookModel book) onBookTap;
  final Function(BookModel book) onFavoriteToggle;
  final bool Function(String bookId) isBookFavoriteCheck;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;

  const BookListSection({
    super.key,
    required this.title,
    required this.books,
    required this.listState,
    this.errorMessage,
    required this.onBookTap,
    required this.onFavoriteToggle,
    required this.isBookFavoriteCheck,
    this.onRetry,
    this.onLoadMore,
    this.isLoadingMore = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (listState == ListScreenState.loading && books.isEmpty) {
      content = _LoadingPlaceholder(title: title);
    } else if (listState == ListScreenState.error && books.isEmpty) {
      content = _ErrorPlaceholder(
        message: errorMessage ?? 'Ocorreu um erro.',
        onRetry: onRetry,
      );
    } else if (listState == ListScreenState.empty || (listState == ListScreenState.loaded && books.isEmpty)) {
      content = _EmptyPlaceholder(message: 'Nenhum livro encontrado para "$title".');
    } else {
      content = SizedBox(
        height: 230, 
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          scrollDirection: Axis.horizontal,
          itemCount: books.length + (isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (isLoadingMore && index == books.length) {
              return const _LoadMoreIndicator();
            }
            final book = books[index];
            return SizedBox(
              width: 170,
              child: BookItemWidget(
                book: book,
                isFavorite: isBookFavoriteCheck(book.id),
                onTap: () => onBookTap(book),
                onFavoriteToggle: () => onFavoriteToggle(book),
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
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (listState == ListScreenState.loading && books.isNotEmpty)
                const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
            ],
          ),
        ),
        content,
         if (listState == ListScreenState.error && books.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Erro ao atualizar: ${errorMessage ?? 'Tente novamente'}",
                    style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                  ),
                  if(onRetry != null)
                  TextButton(onPressed: onRetry, child: const Text("Tentar novamente"))
                ],
              ),
            )
      ],
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  final String title;
  const _LoadingPlaceholder({required this.title});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 10),
            Text("Carregando $title..."),
          ],
        ),
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorPlaceholder({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error, size: 40),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Tentar Novamente'),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  final String message;
  const _EmptyPlaceholder({required this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off_outlined, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                message,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 170,
      height: 230,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}