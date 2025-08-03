# 🎬 MovieBase - Movies Database Application

A comprehensive Flutter application that provides users with access to trending movies, detailed movie information, search functionality, and offline capabilities using the TMDB (The Movie Database) API.

## 📱 Features

### Core Features
- **🏠 Home Screen**: Browse trending and now playing movies
- **🔍 Real-time Search**: Search movies with 500ms debounced input
- **📚 Bookmarks**: Save and manage favorite movies
- **🎬 Movie Details**: Comprehensive movie information with ratings, genres, and overview
- **📱 Offline Support**: Works without internet using cached data
- **🌙 Dark Theme**: IMDB-inspired dark UI design
- **🔄 Pull-to-Refresh**: Refresh content with swipe gesture

### Advanced Features
- **⚡ Lightning Fast**: Isar NoSQL database for super-fast queries
- **🔐 Secure API**: Bearer token authentication with TMDB API
- **📊 Comprehensive Logging**: Built-in logging system for debugging
- **🏗️ Clean Architecture**: MVVM pattern with Stacked framework
- **📱 Responsive Design**: Adapts to different screen sizes
- **🎯 Error Handling**: Graceful error handling with user-friendly messages

## 🛠 Technical Stack

### Frontend
- **Framework**: Flutter 3.5.0+
- **Architecture**: MVVM with Stacked
- **State Management**: Stacked BaseViewModel
- **Navigation**: Stacked Router

### Backend & Data
- **Database**: Isar NoSQL (Type-safe, Super fast)
- **API**: TMDB (The Movie Database) REST API
- **Network**: Retrofit + Dio with Bearer token authentication
- **Caching**: Offline-first with automatic cache management

### UI/UX
- **Theme**: Dark IMDB-inspired design
- **Components**: Reusable widgets (MovieCard, MovieGrid, etc.)
- **Images**: Cached network images with placeholders
- **Animations**: Hero animations and smooth transitions

## 📋 Requirements

- Flutter SDK 3.5.0 or higher
- Dart SDK 3.1.0 or higher
- Android Studio / VS Code
- TMDB API Key (free registration required)

## 🚀 Getting Started

### 1. Clone the Repository
```bash
git clone https://github.com/yourusername/moviebase.git
cd moviebase
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Generate Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Setup TMDB API Key
1. Register at [TMDB](https://www.themoviedb.org/settings/api)
2. Get your API Bearer Token
3. Update the token in `lib/core/constants/api_constants.dart`

### 5. Run the App
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── app/                    # App configuration
├── core/                   # Core utilities and constants
│   ├── constants/          # API constants and app constants
│   ├── services/           # Logger and other services
│   └── theme/              # App theme configuration
├── data/                   # Data layer
│   ├── database/           # Isar database service
│   ├── datasources/        # Remote data sources
│   ├── models/             # Data models
│   └── repositories/       # Repository implementations
├── domain/                 # Domain layer
│   ├── entities/           # Domain entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Business logic use cases
└── ui/                     # Presentation layer
    ├── views/              # Screen views and ViewModels
    └── widgets/            # Reusable UI components
```

## 🏗️ Architecture

This app follows **Clean Architecture** principles with **MVVM pattern**:

- **Presentation Layer**: Views and ViewModels using Stacked
- **Domain Layer**: Use cases and repository interfaces
- **Data Layer**: Repository implementations and data sources

### Key Design Patterns
- **Repository Pattern**: Abstracts data sources
- **Dependency Injection**: Using get_it for service location
- **Observer Pattern**: Reactive UI updates with Stacked
- **Factory Pattern**: Model creation and mapping

## 📊 Database Schema

### Isar Collections
- **IsarMovie**: Basic movie information
- **IsarMovieDetails**: Detailed movie information
- **IsarBookmark**: User bookmarks

### Relationships
- Movies can have multiple bookmarks
- Cached data with automatic expiration
- Unique indexes to prevent duplicates

## 🔧 Configuration

### API Configuration
Update `lib/core/constants/api_constants.dart`:
```dart
class ApiConstants {
  static const String bearerToken = 'YOUR_TMDB_BEARER_TOKEN';
  // ... other constants
}
```

### Database Configuration
The app uses Isar database with automatic initialization. No manual setup required.

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Build APK
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
```

## 📱 Screenshots

| Home Screen | Search | Movie Details | Bookmarks |
|-------------|--------|---------------|-----------|
| ![Home](screenshots/home.png) | ![Search](screenshots/search.png) | ![Details](screenshots/details.png) | ![Bookmarks](screenshots/bookmarks.png) |

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [TMDB](https://www.themoviedb.org/) for providing the movie database API
- [Flutter](https://flutter.dev/) for the amazing framework
- [Isar](https://isar.dev/) for the super-fast database
- [Stacked](https://pub.dev/packages/stacked) for the MVVM architecture

## 📞 Support

If you have any questions or need help, please open an issue on GitHub.

---

**Made with ❤️ using Flutter**