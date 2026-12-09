# MealMate — Discover. Cook. Enjoy.

MealMate is a Flutter recipe discovery app for Android and Web. It uses the free TheMealDB API to browse meal categories, view recipes, search by name, and save favorite meals.

## Features

- Browse meal categories on the home page
- View meals inside each category
- Open recipe details, including ingredients and cooking instructions
- Search meals by name
- Save and remove favorites; favorites are stored locally with SharedPreferences
- Bottom navigation for Home, Search, and Favorites
- Loading indicators, error messages, and retry actions
- Responsive grid layouts for mobile and wider browser screens

## Built with

- Flutter and Dart
- TheMealDB API: https://www.themealdb.com/api.php
- http package for API requests
- shared_preferences for local favorites storage

## Run the project

You need the Flutter SDK and Android Studio (for Android) or a modern browser (for Web).

1. Clone this repository:
   `git clone https://github.com/karkimamataaa0555-oss/mobile-app-final-2024591255.git`
2. Open the project folder in a terminal.
3. Generate the Android and Web platform folders if they are not present:
   `flutter create . --platforms=android,web`
4. Download packages:
   `flutter pub get`
5. Check available devices:
   `flutter devices`
6. Run on a connected Android device/emulator:
   `flutter run -d <device-id>`
7. Run in Chrome:
   `flutter run -d chrome`

To create release builds:
- Android APK: `flutter build apk`
- Web: `flutter build web`

## Project structure

```
lib/
  main.dart
  models/
    meal.dart
    meal_category.dart
  services/
    meal_api.dart
    favorites_storage.dart
pubspec.yaml
.gitignore
README.md
```

## API endpoints used

- `categories.php` — list meal categories
- `filter.php?c=<category>` — meals in a category
- `lookup.php?i=<meal-id>` — full meal information
- `search.php?s=<meal-name>` — search meals

## Notes

- An internet connection is required to retrieve recipes and images.
- Favorite meals are stored on the device/browser using SharedPreferences.
- This project targets Android and Web. macOS and Linux desktop builds are not required.
- Review and understand the code, test it on your own device, and make sure you can explain each feature during the practical exam.
