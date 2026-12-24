# Wortloom

**[English](README.md) | [Türkçe](README.tr.md)**

A minimal, cross-platform language notebook built with Flutter for organizing vocabulary, grammar notes, and example sentences in German, English, and Spanish.

**Live Web App:** [wortloom.nicat.dev](https://wortloom.nicat.dev)\
**Downloads (Windows / Android):** [GitHub Releases](https://github.com/nikowtc/Wortloom/releases)

## Features

* **Multi-Language & Categories:** Track entries across German (`de`), English (`en`), and Spanish (`es`), organized by words, grammar notes, and sentences.
* **Guest Mode & Cloud Sync:** Use offline with local storage (`SharedPreferences`) or sign in with Firebase to sync notes across devices.
* **Secure Data Isolation:** Email-verified Firebase Authentication with user-scoped Cloud Firestore security rules (`users/{userId}/entries/{entryId}`).
* **Date Filtering & Stats:** Quickly step between days, filter by date range, and review progress summaries.
* **Special Character Bar:** Insert language-specific characters (e.g., `ä, ö, ü, ß, ñ`) with one tap.
* **Themes & Localization:** Warm Paper (light) and Warm Charcoal (dark) themes, with English and Turkish UI options.

## Tech Stack

* **Framework:** Flutter & Dart
* **Backend & Auth:** Firebase Authentication, Cloud Firestore
* **Local Storage:** SharedPreferences (guest mode and preferences)
* **Web Hosting:** Vercel

## Getting Started

```bash
git clone https://github.com/nikowtc/Wortloom.git
cd Wortloom
flutter pub get
flutter run
```

To build for the web:

```bash
flutter build web --release
```

## License

Developed as a personal and educational project.