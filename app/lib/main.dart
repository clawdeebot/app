import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart'; // Не забудьте добавить в pubspec.yaml
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Инициализация Firebase (предполагаем, что конфиг создан через FlutterFire CLI)
  // await Firebase.initializeApp(); 
  
  runApp(const ProviderScope(child: BuenosAiresDiscountApp()));
}
