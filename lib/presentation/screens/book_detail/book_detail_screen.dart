import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:book_finder/presentation/viewModels/book_detail_viewmodel.dart';

class BookDetailScreen extends StatelessWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  static const String routeName = '/book-detail';

  @override
  Widget build(BuildContext context) {
    return Consumer<BookDetailViewModel>(
      builder: (context, viewModel, child) {
        final book = viewModel.book;
        String appBarTitle = 'Detalhes do Livro';
        if (viewModel.state == BookDetailState.loading) {
          appBarTitle = 'Carregando...';
        } else if (book != null) {
          appBarTitle = book.title;
        } else if (viewModel.state == BookDetailState.error) {
          appBarTitle = 'Erro';
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              appBarTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (viewModel.state == BookDetailState.loaded && book != null)
                IconButton(
                  icon: Icon(
                    viewModel.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: viewModel.isFavorite
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  tooltip: viewModel.isFavorite
                      ? "Remover dos Favoritos"
                      : "Adicionar aos Favoritos",
                  onPressed: () {
                    viewModel.toggleFavorite();
                  },
                ),
            ],
          ),
          body: _buildBody(context, viewModel),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, BookDetailViewModel viewModel) {
    switch (viewModel.state) {
      case BookDetailState.initial:
      case BookDetailState.loading:
        return const Center(child: CircularProgressIndicator());
      case BookDetailState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  viewModel.errorMessage.isNotEmpty
                      ? viewModel.errorMessage
                      : 'Ocorreu um erro.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => viewModel.fetchBookDetails(),
                  child: const Text('Tentar Novamente'),
                ),
              ],
            ),
          ),
        );
      case BookDetailState.loaded:
        final book = viewModel.book;
        if (book == null) {
          return const Center(
            child: Text('Detalhes do livro não disponíveis.'),
          );
        }
        return _buildBookDetailsContent(context, book);
    }
  }

  Widget _buildBookDetailsContent(BuildContext context, BookModel book) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                height: 180,
                child: _buildBookCover(book, context),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(book.authorsFormatted, style: textTheme.titleMedium),
                    if (book.publisher != null &&
                        book.publisher!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Editora: ${book.publisher}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                    if (book.publishedDate != null &&
                        book.publishedDate!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Publicado em: ${book.publishedDate}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (book.description != null && book.description!.isNotEmpty) ...[
            Text('Descrição', style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Html(data: book.description!),
            const SizedBox(height: 24),
          ],

          if (book.categories != null && book.categories!.isNotEmpty) ...[
            Text('Categorias', style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: book.categories!
                  .map((category) => Chip(label: Text(category)))
                  .toList(),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildBookCover(BookModel book, BuildContext context) {
    final imageUrl = book.thumbnailUrlNormal ?? book.thumbnailUrlSmall;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Image.network(
          imageUrl.replaceFirst("http://", "https://"),
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stackTrace) {
            return _placeholderCover(context);
          },
        ),
      );
    }
    return _placeholderCover(context);
  }

  Widget _placeholderCover(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Icon(
        Icons.book_outlined,
        size: 60,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
