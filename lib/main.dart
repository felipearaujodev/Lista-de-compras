import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/sqlite_shopping_repository.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/state/shopping_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final repository = SqliteShoppingRepository();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ShoppingProvider(repository)..loadHomeData(),
        ),
      ],
      child: const ShoppingApp(),
    ),
  );
}

class ShoppingApp extends StatelessWidget {
  const ShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minhas Compras',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E8B57), // Teal / SeaGreen
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 2,
        ),
      ),
      home: const HomePage(),
    );
  }
}
