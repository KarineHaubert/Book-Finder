import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:book_finder/presentation/widgets/book_item_widget.dart';


void main() {
  final tBook = BookModel(
    id: '1',
    title: 'Flutter em Ação',
    authors: ['Eric Windmill'],
    thumbnailUrlNormal: 'https://example.com/image.png',
  );

  testWidgets('BookItemWidget deve exibir título e autor corretamente', (WidgetTester tester) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookItemWidget(book: tBook),
          ),
        ),
      );

      expect(find.text('Flutter em Ação'), findsOneWidget);
      expect(find.text('Eric Windmill'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });
  });

  testWidgets('BookItemWidget deve chamar onTap quando pressionado', (WidgetTester tester) async {
    await mockNetworkImagesFor(() async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookItemWidget(
              book: tBook,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(BookItemWidget));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}