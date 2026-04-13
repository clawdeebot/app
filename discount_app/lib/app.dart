import 'package:flutter/material.dart';

class BuenosAiresDiscountApp extends StatelessWidget {
  const BuenosAiresDiscountApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BA Discount Helper',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('BA Discount App - MVP'),
        ),
      ),
    );
  }
}
