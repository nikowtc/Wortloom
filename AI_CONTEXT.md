# Wortloom — AI Context

Trilingual personal language notebook (German `de`, English `en`, Spanish `es`) built with Flutter, Provider, Firebase Auth + Cloud Firestore, and offline local Guest storage (`SharedPreferences`).

## File Map (`lib/`)

- `lib/main.dart` — App bootstrap (`Firebase.initializeApp`, `tr_TR` & `en_US` date symbols), `ChangeNotifierProvider<AppProvider>`, reactive root switching (`Splash` / `EmailVerificationScreen` / `LoginScreen` / `HomeScreen`) with `AnimatedSwitcher`.
- `lib/models/entry_model.dart` — `EntryModel` (`id`, `language: de|en|es`, `type: word|grammar|sentence`, `mainText`, `subText`, `searchKey`, `tags`, `createdAt`). Supports both Firestore (`fromFirestore`/`toFirestore`) and local JSON (`fromJson`/`toJson`).
- `lib/utils/text_normalizer.dart` — Diacritic/umlaut/accent normalization for DE (`ä ö ü ß`), ES (`á é í ó ú ñ ü ¿ ¡`), TR (`ç ğ ı İ ö ş ü`).
- `lib/l10n/app_strings.dart` — Zero-dependency TR/EN localization (`AppStrings.of(context)` subscribing to `uiLocale`, `AppStrings.read(context)` for callbacks), including email verification, password reset, account deletion, and `requires-recent-login` auth messages.
- `lib/services/firebase_service.dart` — Email/password `signIn`, `signUp` (immediately triggers `sendEmailVerification()`), `sendVerificationEmail()`, `reloadUser()` (with forced ID token refresh for Firestore rules), `sendPasswordResetEmail(email)`, `deleteAccount()` (batch-deletes `users/{uid}/entries` + `users/{uid}` then deletes Auth user), `signOut`, localized auth errors, and user-isolated Firestore CRUD strictly under `users/{uid}/entries`.
- `lib/services/guest_storage_service.dart` — Local JSON persistence (`palabra_guest_entries_v1`) and guest session flag (`palabra_guest_mode`) via `SharedPreferences`. Zero Firestore calls.
- `lib/providers/app_provider.dart` — Central `ChangeNotifier`: auth + email-verification gate (`isEmailVerified`, `needsEmailVerification`) + guest state, in-memory memoized filtering (`filteredEntries`, `activeTabTags`, `stats`), study language (`de|en|es`), UI locale (`tr|en`), theme (`light|dark`), date filters, verification/password-reset/account-deletion actions, and transparent CRUD routing (Firestore vs Guest).
- `lib/theme/app_theme.dart` — `AppBreakpoints` (`desktop: 820`, `wideDesktop: 1140`, `maxContentWidth: 1220`), `WortloomColors` ThemeExtension (Warm Paper light / Warm Charcoal dark), Material 3 `AppTheme`.
- `lib/theme/app_motion.dart` — Centralized motion tokens (`fast: 150ms`, `normal: 200ms`, `emphasized: 230ms`, `easeOutCubic` / `easeOutQuart`) and primitives: `showWortloomDialog`, `showWortloomSheet`, `StaggeredEntrance`, `WortloomContentSwitcher`, `HoverInteractive`.
- `lib/screens/login_screen.dart` — Sign In / Sign Up segmented form + "Forgot password?" (`sendPasswordResetEmail`) dialog + Guest ("Misafir"/"Guest") button with offline-only confirmation dialog + top-right TR/EN toggle.
- `lib/screens/email_verification_screen.dart` — Localized (TR/EN) email verification gate shown to signed-in unverified users (guest mode exempt): displays user email, "I verified, continue" (`reloadUser`), "Resend email" with 60s cooldown timer, and "Sign out".
- `lib/screens/home_screen.dart` — Responsive shell:
  - Desktop (`>= 820px`): Single-row 32px-aligned top command bar (`Wortloom•`, stats badge, `DE|EN|ES` segment, search, day stepper, calendar, `TR/EN`, theme, logout, account menu with destructive "Delete Account" for authenticated users, `+ New`), underline tabs, single-row horizontally scrollable compact tag filter strip (`SizedBox(height: 34)`, wheel + drag scroll, intrinsic-width chips), 2–3 col balanced equal-height-per-row card grid (`IntrinsicHeight`).
  - Mobile (`< 820px`): Preserved ergonomic single-column layout (header with `DE/EN/ES` menu + `⋮` menu containing TR/EN toggle, date filter, sign out, and destructive "Delete Account" for authenticated users; full-width search, day stepper, horizontal pill tag strip, vertical list, bottom category dock + `+` CTA).
- `lib/widgets/entry_card.dart` — Reading card with desktop balanced layout (heading + quiet date top row, compact 2–3 line subText, bottom single-line `#tag` pills, top-right hover action bar) and preserved mobile layout (expandable subText + quick action strip).
- `lib/widgets/entry_editor_sheet.dart` — Add/edit dialog (desktop) / bottom sheet (mobile), category pills, compact tag chips, `SpecialCharBar` integration.
- `lib/widgets/special_char_bar.dart` — Tactile special-character bar with Shift (`↑`) for German (`ä ö ü ß`) and Spanish (`á é í ó ú ñ ü ¿ ¡`).
- `lib/widgets/quick_day_stepper.dart` — `< All days >` / `< Today >` / `< Yesterday >` stepper with `AnimatedSwitcher` label transitions.
- `lib/widgets/date_filter_dialog.dart` — Single-day (`onDay`/`before`/`after`) and date-range picker dialog synced to `provider.materialLocale`.
- `lib/widgets/stats_popover.dart` — Entry count pill opening DE/EN/ES and category breakdown dialog/sheet.
- `firestore.rules` — Firebase Console rules enforcing `request.auth != null && request.auth.uid == userId && request.auth.token.email_verified == true` on `users/{userId}` and `users/{userId}/entries/{entryId}`.

## Storage & Session Flow

1. **Startup (`AppProvider._init`)**: Loads `theme_dark`, `app_language` (`de|en|es`), `ui_locale` (`tr|en`), and `palabra_guest_mode` from `SharedPreferences`.
2. **Guest Mode**: If active (or entered via `enterGuestMode()`), entries load/save exclusively via `GuestStorageService` (JSON in `SharedPreferences`). Firestore is never initialized/subscribed/queried, and email verification is bypassed.
3. **Authenticated Mode & Verification Gate**:
   - Sign-up calls `createUserWithEmailAndPassword` followed immediately by `sendEmailVerification()`.
   - When `user != null && !user.emailVerified`, `WortloomApp` routes to `EmailVerificationScreen` and Firestore listeners remain paused until verification completes.
   - Pressing "I verified, continue" runs `reloadUser()` + `getIdToken(true)` so Cloud Firestore rules immediately observe `email_verified == true`, then activates `ensureFirestoreSettings()` and subscribes to `users/{uid}/entries` ordered by `createdAt desc`. All filtering stays in-memory (zero composite indexes needed).
4. **Password Reset**: `LoginScreen` exposes "Forgot password?" in Sign In mode, opening a dialog that sends a reset link via `sendPasswordResetEmail(email)` with localized confirmation/error feedback.
5. **Account Deletion**: Authenticated (non-guest) users can choose "Delete Account" from the Desktop account menu or Mobile `⋮` menu. After a two-step confirmation dialog (warning → explicit checkbox confirmation), `FirebaseService.deleteAccount()` batch-deletes all documents under `users/{uid}/entries` (chunked at 450 writes/batch) and `users/{uid}`, then deletes the Firebase Auth user and returns to `LoginScreen`. `requires-recent-login` surfaces a localized re-authentication instruction.

## Localization (`TR ↔ EN`)

- Persisted under `SharedPreferences` key `ui_locale` (`'tr'` default, `'en'` alternate).
- Toggled via `AppProvider.toggleUiLocale()` from LoginScreen top-right, Desktop top bar (`TR`/`EN` pill), or Mobile `⋮` menu.
- Updates `MaterialApp.locale` (`tr_TR` / `en_US`) and `intl` date formatting automatically.

## Design & Motion Tokens

- **Palette**: Warm Paper (`#FAF9F6` canvas, `#FFFFFF` surface, `#B54D35` terracotta accent) / Warm Charcoal (`#141413` canvas, `#1D1D1B` surface, `#D9775F` accent).
- **Motion**: Strictly `150–230ms`, zero bounce (`Curves.easeOutCubic` / `Curves.easeOutQuart`).
  - Cards: `StaggeredEntrance` (`22ms` step capped at index 7) + `HoverInteractive` (`1.5px` desktop lift).
  - View switches (language/category/day): `WortloomContentSwitcher` (`200ms` fade + micro vertical slide).
  - Modals: `showWortloomDialog` (scale `0.955 → 1.0` + fade) and `showWortloomSheet` (slide + scale `0.985 → 1.0` + fade).
- **Tags**: Compact `borderRadius: 999` single-line intrinsic-width pills (`11.5px` on desktop cards / `10.5px` on mobile cards; `12px` in desktop horizontal filter strip).
