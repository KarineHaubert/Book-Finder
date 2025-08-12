import 'dart:convert';
import 'package:flutter/foundation.dart';

class BookModel {
  final String id;
  final String title;
  final List<String> authors;
  final String? publisher;
  final String? publishedDate;
  final String? description;
  final List<String>? categories;
  final String? thumbnailUrlSmall;
  final String? thumbnailUrlNormal;
  final String? previewLink;
  final String? infoLink;
  final double? averageRating;
  final int? ratingsCount;
  final String? etag;

  BookModel({
    required this.id,
    required this.title,
    this.authors = const [],
    this.publisher,
    this.publishedDate,
    this.description,
    this.categories,
    this.thumbnailUrlSmall,
    this.thumbnailUrlNormal,
    this.previewLink,
    this.infoLink,
    this.averageRating,
    this.ratingsCount,
    this.etag,
  });

  String get authorsFormatted {
    if (authors.isEmpty) {
      return 'Autor desconhecido';
    }
    return authors.join(', ');
  }

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final volumeInfo = json['volumeInfo'] as Map<String, dynamic>? ?? {};
    final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>? ?? {};
    
    List<String> bookAuthors = [];
    if (volumeInfo['authors'] != null && volumeInfo['authors'] is List) {
      bookAuthors = List<String>.from(volumeInfo['authors']);
    }

    List<String>? bookCategories;
    if (volumeInfo['categories'] != null && volumeInfo['categories'] is List) {
      bookCategories = List<String>.from(volumeInfo['categories']);
    }

    return BookModel(
      id: json['id'] as String,
      title: volumeInfo['title'] as String? ?? 'Título indisponível',
      authors: bookAuthors,
      publisher: volumeInfo['publisher'] as String?,
      publishedDate: volumeInfo['publishedDate'] as String?,
      description: volumeInfo['description'] as String?,
      categories: bookCategories,
      thumbnailUrlSmall: imageLinks['smallThumbnail'] as String?,
      thumbnailUrlNormal: imageLinks['thumbnail'] as String?,
      previewLink: volumeInfo['previewLink'] as String?,
      infoLink: volumeInfo['infoLink'] as String?,
      averageRating: (volumeInfo['averageRating'] as num?)?.toDouble(),
      ratingsCount: volumeInfo['ratingsCount'] as int?,
      etag: json['etag'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'volumeInfo': {
        'title': title,
        'authors': authors,
        'publisher': publisher,
        'publishedDate': publishedDate,
        'description': description,
        'categories': categories,
        'imageLinks': {
          'smallThumbnail': thumbnailUrlSmall,
          'thumbnail': thumbnailUrlNormal,
        },
        'previewLink': previewLink,
        'infoLink': infoLink,
        'averageRating': averageRating,
        'ratingsCount': ratingsCount,
      },
      'etag': etag,
    };
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'title': title,
      'authors': jsonEncode(authors),
      'publisher': publisher,
      'publishedDate': publishedDate,
      'description': description,
      'categories': categories != null ? jsonEncode(categories) : null,
      'thumbnailUrlSmall': thumbnailUrlSmall,
      'thumbnailUrlNormal': thumbnailUrlNormal,
      'previewLink': previewLink,
      'infoLink': infoLink,
      'averageRating': averageRating,
      'ratingsCount': ratingsCount,
      'etag': etag,
    };
  }

  factory BookModel.fromDbMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] as String,
      title: map['title'] as String,
      authors: (jsonDecode(map['authors'] as String) as List<dynamic>).cast<String>(),
      publisher: map['publisher'] as String?,
      publishedDate: map['publishedDate'] as String?,
      description: map['description'] as String?,
      categories: map['categories'] != null ? (jsonDecode(map['categories'] as String) as List<dynamic>).cast<String>() : null,
      thumbnailUrlSmall: map['thumbnailUrlSmall'] as String?,
      thumbnailUrlNormal: map['thumbnailUrlNormal'] as String?,
      previewLink: map['previewLink'] as String?,
      infoLink: map['infoLink'] as String?,
      averageRating: map['averageRating'] as double?,
      ratingsCount: map['ratingsCount'] as int?,
      etag: map['etag'] as String?,
    );
  }
  
  BookModel copyWith({
    String? id,
    String? title,
    List<String>? authors,
    String? publisher,
    String? publishedDate,
    String? description,
    List<String>? categories,
    String? thumbnailUrlSmall,
    String? thumbnailUrlNormal,
    String? previewLink,
    String? infoLink,
    double? averageRating,
    int? ratingsCount,
    String? etag,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      authors: authors ?? this.authors,
      publisher: publisher ?? this.publisher,
      publishedDate: publishedDate ?? this.publishedDate,
      description: description ?? this.description,
      categories: categories ?? this.categories,
      thumbnailUrlSmall: thumbnailUrlSmall ?? this.thumbnailUrlSmall,
      thumbnailUrlNormal: thumbnailUrlNormal ?? this.thumbnailUrlNormal,
      previewLink: previewLink ?? this.previewLink,
      infoLink: infoLink ?? this.infoLink,
      averageRating: averageRating ?? this.averageRating,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      etag: etag ?? this.etag,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is BookModel &&
      other.id == id &&
      other.title == title &&
      listEquals(other.authors, authors) &&
      other.publisher == publisher &&
      other.publishedDate == publishedDate &&
      other.description == description &&
      listEquals(other.categories, categories) &&
      other.thumbnailUrlSmall == thumbnailUrlSmall &&
      other.thumbnailUrlNormal == thumbnailUrlNormal &&
      other.previewLink == previewLink &&
      other.infoLink == infoLink &&
      other.averageRating == averageRating &&
      other.ratingsCount == ratingsCount &&
      other.etag == etag;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      authors.hashCode ^
      publisher.hashCode ^
      publishedDate.hashCode ^
      description.hashCode ^
      categories.hashCode ^
      thumbnailUrlSmall.hashCode ^
      thumbnailUrlNormal.hashCode ^
      previewLink.hashCode ^
      infoLink.hashCode ^
      averageRating.hashCode ^
      ratingsCount.hashCode ^
      etag.hashCode;
  }
}