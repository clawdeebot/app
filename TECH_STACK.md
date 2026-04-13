# Tech Stack & Architecture: Buenos Aires Discount App

This document outlines the proposed tech stack, system architecture, API documentation, and initial boilerplate for the discount collection mobile application.

## 1. Core App Idea

An application that collects discounts from stores in Buenos Aires, acts as a helper to select offers based on daily discounts (including Mercado Pago specific days), and calculates the final cost.

## 2. Guiding Principles

*   **Speed-to-Market:** Prioritize rapid development and iteration.
*   **Scalable MVP:** Build a solid foundation that can grow.
*   **Lean Code:** Maintainability, simplicity, and efficiency.
*   **Cross-Platform:** Native performance on Android and iOS.

## 3. Tech Stack

*   **Frontend Framework:**
    *   **Flutter:** For building native-looking UIs for both iOS and Android from a single codebase. Excellent performance and fast development cycle.
*   **State Management:**
    *   **Riverpod:** A reactive state management library for Flutter. It's a compile-time safe evolution of Provider, offering better testability, dependency injection, and flexibility, fitting Lean principles.
*   **Backend Services:**
    *   **Firebase:** A comprehensive backend-as-a-service (BaaS) platform ideal for rapid MVP development.
        *   **Firebase Authentication:** For user sign-up/login (Email/Password, Google Sign-In, Apple Sign-In).
        *   **Cloud Firestore:** A NoSQL cloud database for storing store information, discount data, user profiles, and saved offers. Offers real-time synchronization.
        *   **Cloud Functions for Firebase:** For server-side logic, custom business rules, and integration with third-party APIs. This will handle discount calculations, fetching Mercado Pago specific data, and potentially data scraping if official APIs are unavailable.
*   **APIs:**
    *   **Internal APIs (Cloud Functions):** RESTful endpoints for app-specific logic.
    *   **External APIs:**
        *   Mercado Pago API (for daily discounts).
        *   Potentially store-specific APIs or general deal aggregation APIs.
*   **Data Storage (Client-side):**
    *   `shared_preferences`: For simple key-value storage like user preferences, theme settings.
    *   Local caching strategies for performance if needed.
*   **Development Tools:**
    *   **IDE:** VS Code with Flutter/Dart extensions.
    *   **Version Control:** Git with GitHub/GitLab.
    *   **CI/CD:** GitHub Actions or GitLab CI for automated builds and deployments.

## 4. System Architecture

The architecture follows a client-server model, leveraging Firebase services for the backend.

```
+---------------------+        +-----------------------+        +---------------------+
|                     |        |                       |        |                     |
|   Flutter Mobile    | <----->|   Firebase Backend    | <----->| External Services   |
|       App           |        |                       |        | (Mercado Pago, etc.)|
| (Android/iOS)       |        | - Authentication      |        |                     |
|                     |        | - Cloud Firestore     |        |                     |
| - UI Layer          |        | - Cloud Functions     |        |                     |
| - State Mgmt (Riverpod)|        |                       |        |                     |
| - Services/API Calls|        +-----------------------+        +---------------------+
| - Local Storage     |
+---------------------+
```

**Component Breakdown:**

1.  **Flutter Mobile App (Client):**
    *   **UI Layer:** Widgets and screens built with Flutter.
    *   **State Management (Riverpod):** Manages application state, handles data flow between UI and business logic.
    *   **Services Layer:** Abstracted classes for making API calls to Cloud Functions, handling data parsing, and local storage operations.
    *   **Local Storage:** `shared_preferences` for user settings and caching.

2.  **Firebase Backend:**
    *   **Firebase Authentication:** Manages user identities securely.
    *   **Cloud Firestore:**
        *   `stores`: Collection of retail stores in Buenos Aires (name, address, category, etc.).
        *   `discounts`: Collection of discount offers (storeId, title, description, validity dates, discount percentage/amount, terms, Mercado Pago specific flag).
        *   `users`: User profiles, saved offers, preferences.
    *   **Cloud Functions:**
        *   **API Endpoints:** Exposed as HTTP functions to be called by the Flutter app.
        *   **Business Logic:** Discount calculation, offer matching, validation.
        *   **Integrations:** Connects to Mercado Pago and other external services.
        *   **Scheduled Jobs:** For periodic updates of discount data.

3.  **External Services:**
    *   **Mercado Pago API:** To fetch daily specific discount information.
    *   Other potential APIs for broader discount data.

## 5. API Documentation (Cloud Functions Endpoints)

These are example HTTP endpoints that Cloud Functions would expose to the Flutter app.

*   **Stores:**
    *   `GET /stores`: Retrieve a list of all stores in Buenos Aires.
        *   Query params: `?city=Buenos Aires` (if supporting multiple cities later)
        *   Response: `[{ "id": "store123", "name": "Supermercado XYZ", "category": "Groceries", ... }]`
*   **Discounts:**
    *   `GET /discounts`: Get discounts, filterable by store, date, or type.
        *   Query params: `?storeId=store123`, `?date=2023-10-27`, `?isMercadoPago=true`
        *   Response: `[{ "id": "disc456", "storeId": "store123", "title": "20% off all dairy", "description": "Valid for purchases over $1000", "validUntil": "2023-10-30T23:59:59Z", "isMercadoPago": true, "terms": "...", "discountType": "percentage", "discountValue": 20 }]`
*   **Offer Calculation:**
    *   `POST /calculate-cost`: Calculates the final cost of items given selected offers.
        *   Request Body: `{"items": [{"name": "Milk", "price": 150, "quantity": 2}], "offers": ["disc456"]}`
        *   Response: `{"originalTotal": 300, "discountApplied": 60, "finalTotal": 240}`
*   **User Management:**
    *   `POST /user/offers/save`: Save specific offers to a user's profile.
        *   Request Body: `{"userId": "user789", "offerId": "disc456"}`
    *   `GET /user/offers`: Retrieve saved offers for a user.
        *   Query params: `?userId=user789`

## 6. Boilerplate Code Snippets

### a) Project Structure Example

```
lib/
├── main.dart                  # App entry point
├── app.dart                   # MaterialApp setup, theme
├── core/                      # Core utilities, constants
│   ├── constants/             # App-wide constants
│   ├── utils/                 # Helper functions
│   └── theme/                 # App theme data
├── features/                  # Feature-based modules
│   ├── stores/                # Stores feature
│   │   ├── presentation/      # UI (screens, widgets)
│   │   │   ├── screens/
│   │   │   │   └── store_list_screen.dart
│   │   │   └── widgets/
│   │   ├── domain/            # Business logic (entities, use cases)
│   │   │   └── entities/
│   │   │       └── store.dart
│   │   └── data/              # Data sources (repositories, API services)
│   │       ├── datasources/
│   │       │   └── store_remote_datasource.dart
│   │       └── repositories/
│   │           └── store_repository_impl.dart
│   └── discounts/             # Discounts feature (similar structure)
├── providers.dart             # Riverpod providers setup
└── services/                  # API service client setup
    └── api_service.dart
```

### b) Example Riverpod Provider (`providers.dart`)

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart'; // Assuming Dio for HTTP requests

// Base API Service Client
final apiServiceProvider = Provider<Dio>((ref) {
  // Base URL for your Cloud Functions HTTP endpoints
  // e.g., 'https://us-central1-your-project-id.cloudfunctions.net/'
  final baseUrl = Uri.https('your-project-id.cloudfunctions.net', '/api').toString(); // Example
  
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    // Add headers like Authorization if needed for authenticated requests
    // headers: {'Authorization': 'Bearer ${ref.read(authProvider).idToken}'},
  ));

  // Add interceptors for logging, error handling, etc. if needed
  // dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));

  return dio;
});

// Example Provider for fetching stores
final storesProvider = FutureProvider<List<Store>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  // Call your Cloud Function endpoint
  final response = await apiService.get('/stores'); 
  
  // Parse the response into your Store model
  // This assumes your Store model has a fromJson factory constructor
  // Example: List<Store> stores = (response.data as List).map((json) => Store.fromJson(json)).toList();
  // return stores;
  return []; // Placeholder
});

// Placeholder for Store model and other entities
class Store {
  final String id;
  final String name;
  // ... other properties
  
  Store({required this.id, required this.name});

  // factory Store.fromJson(Map<String, dynamic> json) {
  //   return Store(id: json['id'], name: json['name']);
  // }
}
```

### c) Example Service Class (`services/api_service.dart`)

```dart
import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  Future<dynamic> getStores() async {
    try {
      final response = await _dio.get('/stores');
      return response.data; // Assuming response.data is List<Map<String, dynamic>>
    } catch (e) {
      // Handle errors
      print('Error fetching stores: $e');
      rethrow; // Rethrow to be caught by Riverpod or other error handlers
    }
  }

  Future<dynamic> calculateCost(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/calculate-cost', data: data);
      return response.data; // Assuming response.data is Map<String, dynamic>
    } catch (e) {
      // Handle errors
      print('Error calculating cost: $e');
      rethrow;
    }
  }

  // Add other API methods here (getDiscounts, saveOffer, etc.)
}
```

---
**Next Steps:**
1.  Set up the Flutter project.
2.  Configure Firebase project and integrate with the Flutter app.
3.  Implement Cloud Functions for backend logic and API endpoints.
4.  Develop UI screens and integrate with Riverpod providers and API services.
5.  Iterate based on feedback and user testing.
