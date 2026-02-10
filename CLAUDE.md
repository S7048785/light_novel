# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A Flutter light novel reader application that scrapes content from www.wenku8.net. Built with Material 3 design and supports both light/dark themes.

## Common Commands

```bash
# Run in development
flutter run

# Build APK (Android)
flutter build apk --release

# Build iOS
flutter build ipa

# Run tests
flutter test

# Analyze code
flutter analyze
```

## Architecture

### Directory Structure

```
lib/
├── main.dart                 # App entry point, theme initialization
├── pages/                     # UI layer (GetX controllers + pages)
│   ├── frame/                 # Main scaffold with bottom navigation
│   ├── home/                  # Home page with book lists
│   ├── detail/                # Book detail page
│   ├── read/                  # Reader page with pagination/scroll modes
│   ├── shelf/                # Bookshelf
│   ├── login/                # Login page
│   └── my/                   # User profile
├── services/                  # HTML parsing services (wenku8.net)
├── models/                    # Data models (Book, Catalogue, BookContent)
├── stores/                    # State management (ReadSettingsStore with SharedPreferences)
├── theme/                     # AppTheme with light/dark themes
├── utils/                     # Utilities (dio request, image cache)
└── constant/                  # API constants, CSS selectors
```

### Key Dependencies

- **GetX**: State management and navigation (`Get.to()`, `Obx`)
- **Dio**: HTTP client for network requests
- **styled_widget**: Declarative widget composition
- **cached_network_image**: Image loading with caching
- **adaptive_theme**: Dark/light theme switching
- **scrollable_positioned_list**: Chapter navigation with scroll-to-position

### Data Flow

1. `dioRequest` (utils/request.dart) → HTTP requests to wenku8.net
2. `ParseHtmlService` (services/parse_html.dart) → Parse HTML responses
3. Models → Store parsed data
4. Controllers (GetX) → Manage UI state
5. Pages → Render UI with GetX reactive widgets

### Reader Features

- **Page Modes**: Slide (PageView) and Scroll (SingleChildScrollView)
- **Themes**: Light, Sepia, Dark, Green (ReadTheme enum)
- **Settings**: Font size, line height (persisted via SharedPreferences)

### wenku8.net Integration

- Base URL: `https://www.wenku8.net`
- Image URLs use pattern: `http://img.wenku8.com/image/{bookId[0]}/{bookId}/{bookId}s.jpg`
- Requires User-Agent and Referer headers for requests
