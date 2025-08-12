import 'package:flutter/material.dart';
import 'package:book_finder/data/models/book_model.dart';

class BookItemWidget extends StatelessWidget {
  final BookModel book;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const BookItemWidget({
    super.key,
    required this.book,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 80,
                height: 120,
                child: _buildBookCover(),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                  children: <Widget>[
                    Text(
                      book.title,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      book.authorsFormatted,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (book.publishedDate != null && book.publishedDate!.isNotEmpty) ...[
                      const SizedBox(height: 4.0),
                      Text(
                        'Publicado em: ${_formatPublishedDate(book.publishedDate!)}',
                        style: textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (onFavoriteToggle == null) const Spacer(),

                    if (onFavoriteToggle != null)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? colorScheme.primary : Colors.grey,
                            size: 24,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: onFavoriteToggle,
                          tooltip: isFavorite ? "Remover dos favoritos" : "Adicionar aos favoritos",
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookCover() {
    final imageUrl = book.thumbnailUrlNormal ?? book.thumbnailUrlSmall;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl.replaceFirst("http://", "https://"),
        fit: BoxFit.cover,
        width: 80,
        height: 120,
        loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
          return _buildPlaceholderCover();
        },
      );
    } else {
      return _buildPlaceholderCover();
    }
  }

  Widget _buildPlaceholderCover() {
    return Container(
      width: 80,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: Icon(
        Icons.book_outlined,
        color: Colors.grey[500],
        size: 40,
      ),
    );
  }

  String _formatPublishedDate(String dateStr) {
    if (dateStr.length == 4) return dateStr;
    if (dateStr.length == 7) {
      final parts = dateStr.split('-');
      return "${parts[1]}/${parts[0]}";
    }
    try {
      final date = DateTime.parse(dateStr);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (e) {
      return dateStr;
    }
  }
}