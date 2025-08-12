import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:book_finder/presentation/screens/home/widgets/search_bar_widget.dart';

void main() {
  testWidgets('SearchBarWidget deve chamar onSearchChanged após o debounce', (WidgetTester tester) async {
    String? searchedQuery;
    const debounceDuration = Duration(milliseconds: 500);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchBarWidget(
            onSearchChanged: (query) {
              searchedQuery = query;
            },
            debounceDuration: debounceDuration,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Flutter');
    
    await tester.pump(const Duration(milliseconds: 300));
    expect(searchedQuery, isNull);

    await tester.pump(debounceDuration);
    expect(searchedQuery, 'Flutter');
  });

    testWidgets('SearchBarWidget deve chamar onSearchChanged imediatamente ao submeter', (WidgetTester tester) async {
    String? searchedQuery;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchBarWidget(
            onSearchChanged: (query) {
              searchedQuery = query;
            },
          ),
        ),
      ),
    );

    final textField = find.byType(TextField);
    await tester.enterText(textField, 'Dart');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(searchedQuery, 'Dart');
  });
}