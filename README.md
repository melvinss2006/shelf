# Shelf – Offline Barcode-Based Inventory Management System

Shelf is an offline Flutter application designed for supermarkets and retail stores to manage product inventories efficiently. The app allows users to scan product barcodes, capture multiple product images, organize products into sections, and store all data locally using SQLite without requiring an internet connection.

## Features

- Barcode scanning using Mobile Scanner
- Offline SQLite database
- Add, edit, update, and delete products
- Multiple product image support
- Product thumbnail preview
- Barcode generation (Code 128)
- Product search
- Section management
- Dashboard with inventory statistics
- Material Design UI
- Works completely offline

## Tech Stack

- Flutter
- Dart
- SQLite (sqflite)
- Provider
- Mobile Scanner
- Image Picker
- Barcode Widget
- UUID
- Intl
- Shared Preferences

## Screenshots

> Add screenshots of the application here.

## Project Structure

```
lib/
├── database/
├── models/
├── repositories/
├── screens/
├── services/
├── widgets/
└── main.dart
```

## Installation

1. Clone the repository

```bash
git clone https://github.com/yourusername/shelf.git
```

2. Navigate to the project

```bash
cd shelf
```

3. Install dependencies

```bash
flutter pub get
```

4. Run the application

```bash
flutter run
```

## Requirements

- Flutter SDK 3.x
- Dart SDK
- Android Studio or VS Code
- Android device or emulator

## Future Improvements

- Cloud backup and restore
- Export inventory to Excel/PDF
- Product categories
- Advanced search and filters
- Low stock alerts
- Barcode printing
- User authentication
- Inventory reports

## Author

**Melvin S S**

LinkedIn:
https://www.linkedin.com/in/melvin-s-s-914128339/

## License

This project is developed for learning and portfolio purposes.
