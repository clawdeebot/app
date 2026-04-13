import 'package:flutter/material.dart';
import 'features/stores/presentation/store_list_screen.dart';

class BuenosAiresDiscountApp extends StatelessWidget {
  const BuenosAiresDiscountApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BA Discount Helper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
      ),
      // Устанавливаем основной экран
      home: const StoreListScreen(),
      // В будущем добавим сюда appRouter для навигации
    );
  }
}
