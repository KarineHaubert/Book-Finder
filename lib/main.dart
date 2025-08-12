import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_finder/core/di/service_locator.dart';
import 'package:book_finder/domain/repositories/book_repository.dart';
import 'package:book_finder/presentation/screens/book_detail/book_detail_screen.dart';
import 'package:book_finder/presentation/screens/home/home_screen.dart';
import 'package:book_finder/presentation/viewModels/book_detail_viewmodel.dart';
import 'package:book_finder/presentation/viewModels/book_list_viewmodel.dart'
    show BookListViewModel;
import 'package:book_finder/presentation/viewModels/favorites_viewmodel.dart';
import 'package:book_finder/presentation/viewModels/settings_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<SettingsViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<BookListViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<FavoritesViewModel>()),
      ],
      child: Consumer<SettingsViewModel>(
        builder: (context, settingsViewModel, child) {
          return MaterialApp(
            title: 'Pesquisa de Livros Google',
            theme: ThemeData.light(useMaterial3: true).copyWith(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            ),
            darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
            ),
            themeMode: settingsViewModel.themeMode,
            home: const HomeScreen(),
            debugShowCheckedModeBanner: false,
            onGenerateRoute: (settings) {
              if (settings.name == BookDetailScreen.routeName) {
                final bookId = settings.arguments as String?;
                if (bookId != null) {
                  return MaterialPageRoute(
                    builder: (context) {
                      return ChangeNotifierProvider<BookDetailViewModel>(
                        create: (_) =>
                            BookDetailViewModel(sl<BookRepository>(), bookId),
                        child: BookDetailScreen(bookId: bookId),
                      );
                    },
                  );
                }
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
