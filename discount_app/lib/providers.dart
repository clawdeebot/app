import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

// API Client
final apiServiceProvider = Provider<Dio>((ref) {
  final baseUrl = 'https://us-central1-your-project-id.cloudfunctions.net/api';
  return Dio(BaseOptions(baseUrl: baseUrl));
});

// Example for fetching data
final storesProvider = FutureProvider<List<dynamic>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  final response = await apiService.get('/stores');
  return response.data;
});
