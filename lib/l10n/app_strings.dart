import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:provider/provider.dart';

/// Supported UI locales for Wortloom.
enum AppLocale { tr, en }

/// Lightweight, zero-dependency localization layer for Turkish and English.
class AppStrings {
  final AppLocale locale;

  const AppStrings(this.locale);

  bool get isTr => locale == AppLocale.tr;
  String get code => isTr ? 'tr' : 'en';
  String get intlLocale => isTr ? 'tr_TR' : 'en_US';
  Locale get materialLocale => isTr ? const Locale('tr', 'TR') : const Locale('en', 'US');

  static AppStrings fromCode(String? code) =>
      code == 'en' ? const AppStrings(AppLocale.en) : const AppStrings(AppLocale.tr);

  /// Subscribes to [AppProvider.uiLocale] so widgets rebuild immediately on toggle.
  static AppStrings of(BuildContext context) {
    final code = context.select<AppProvider, String>((p) => p.uiLocale);
    return fromCode(code);
  }

  /// Non-listening lookup for callbacks, dialogs, and snackbars.
  static AppStrings read(BuildContext context) =>
      fromCode(appProviderOf(context).uiLocale);

  // ---- Study Languages ----
  String studyLanguageName(String code) {
    switch (code) {
      case 'en':
        return isTr ? 'İngilizce' : 'English';
      case 'es':
        return isTr ? 'İspanyolca' : 'Spanish';
      default:
        return isTr ? 'Almanca' : 'German';
    }
  }

  String studyLanguageWithCode(String code) =>
      '${studyLanguageName(code)} (${code.toUpperCase()})';

  // ---- Categories ----
  String categoryPlural(String type) {
    switch (type) {
      case 'grammar':
        return isTr ? 'Gramer' : 'Grammar';
      case 'sentence':
        return isTr ? 'Cümleler' : 'Sentences';
      default:
        return isTr ? 'Kelimeler' : 'Words';
    }
  }

  String categorySingular(String type) {
    switch (type) {
      case 'grammar':
        return isTr ? 'Gramer' : 'Grammar';
      case 'sentence':
        return isTr ? 'Cümle' : 'Sentence';
      default:
        return isTr ? 'Kelime' : 'Word';
    }
  }

  String categoryNounLower(String type) {
    switch (type) {
      case 'grammar':
        return isTr ? 'gramer notu' : 'grammar note';
      case 'sentence':
        return isTr ? 'örnek cümle' : 'example sentence';
      default:
        return isTr ? 'kelime' : 'word';
    }
  }

  // ---- App UI Language Switch ----
  String get switchUiLanguageTooltip =>
      isTr ? 'Switch to English (EN)' : 'Türkçe\'ye geç (TR)';
  String get uiLanguageMenuLabel =>
      isTr ? 'Dil: Türkçe → EN' : 'Language: English → TR';

  // ---- Auth & Guest ----
  String get appTagline => isTr
      ? 'Almanca, İngilizce ve İspanyolca kişisel kelime, gramer ve cümle defteri.'
      : 'Personal word, grammar, and sentence notebook for German, English, and Spanish.';

  String get signIn => isTr ? 'Giriş Yap' : 'Sign In';
  String get signUp => isTr ? 'Kayıt Ol' : 'Sign Up';
  String get createAccount => isTr ? 'Hesap Oluştur' : 'Create Account';
  String get emailLabel => isTr ? 'E-posta' : 'Email';
  String get emailHint => isTr ? 'ornek@email.com' : 'name@email.com';
  String get passwordLabel => isTr ? 'Şifre' : 'Password';
  String get confirmPasswordLabel => isTr ? 'Şifre Tekrar' : 'Confirm Password';
  String get showPassword => isTr ? 'Göster' : 'Show';
  String get hidePassword => isTr ? 'Gizle' : 'Hide';
  String get orDivider => isTr ? 'veya' : 'or';
  String get guestButton => isTr ? 'Misafir' : 'Guest';

  String get guestDialogTitle => isTr ? 'Misafir Modu' : 'Guest Mode';
  String get guestDialogBody => isTr
      ? 'Misafir modunda veriler yalnızca bu cihazda saklanır; çevrimdışı çalışır ve telefon–bilgisayar arasında senkronizasyon yapılmaz.'
      : 'In guest mode, data is stored only on this device; it works offline and does not sync between phone and computer.';
  String get continueAsGuest => isTr ? 'Misafir Olarak Devam Et' : 'Continue as Guest';
  String get guestBadge => isTr ? 'Misafir' : 'Guest';

  String get errEmptyCredentials => isTr
      ? 'Lütfen e-posta ve şifrenizi girin.'
      : 'Please enter your email and password.';
  String get errInvalidEmailFormat => isTr
      ? 'Lütfen geçerli bir e-posta adresi girin.'
      : 'Please enter a valid email address.';
  String get errPasswordTooShort => isTr
      ? 'Şifre en az 6 karakter olmalıdır.'
      : 'Password must be at least 6 characters.';
  String get errPasswordMismatch => isTr
      ? 'Şifreler birbiriyle eşleşmiyor.'
      : 'Passwords do not match.';

  String authError(String code) {
    switch (code) {
      case 'invalid-email':
        return isTr
            ? 'Geçerli bir e-posta adresi girin.'
            : 'Please enter a valid email address.';
      case 'user-disabled':
        return isTr
            ? 'Bu hesap devre dışı bırakılmış.'
            : 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return isTr
            ? 'E-posta veya şifre hatalı.'
            : 'Incorrect email or password.';
      case 'email-already-in-use':
        return isTr
            ? 'Bu e-posta adresi zaten kayıtlı.'
            : 'This email address is already registered.';
      case 'weak-password':
        return isTr
            ? 'Şifre çok zayıf. En az 6 karakter kullanın.'
            : 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return isTr
            ? 'E-posta/şifre kaydı şu anda etkin değil.'
            : 'Email/password sign-up is currently disabled.';
      case 'too-many-requests':
        return isTr
            ? 'Çok fazla deneme yapıldı. Lütfen biraz bekleyin.'
            : 'Too many attempts. Please wait a moment.';
      case 'network-request-failed':
        return isTr
            ? 'İnternet bağlantısı kurulamadı.'
            : 'Could not connect to the internet.';
      case 'requires-recent-login':
        return isTr
            ? 'Güvenlik için lütfen çıkış yapıp tekrar giriş yaptıktan sonra deneyin.'
            : 'For security, please sign out and sign back in before trying again.';
      default:
        return isTr
            ? 'İşlem tamamlanamadı. Lütfen tekrar deneyin.'
            : 'Authentication failed. Please try again.';
    }
  }

  String get authUnexpectedError => isTr
      ? 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.'
      : 'An unexpected error occurred. Please try again.';

  // ---- Email Verification ----
  String get verifyEmailTitle =>
      isTr ? 'E-posta adresinizi doğrulayın' : 'Verify your email address';
  String get verifyEmailBody => isTr
      ? 'Devam edebilmek için aşağıdaki adrese gönderdiğimiz doğrulama bağlantısına tıklayın. Ardından aşağıdaki butonla devam edin.'
      : 'Click the verification link we sent to the address below to continue, then tap the button below.';
  String get verifyEmailContinue =>
      isTr ? 'Doğruladım, devam et' : 'I verified, continue';
  String get verifyEmailResend =>
      isTr ? 'Tekrar gönder' : 'Resend email';
  String verifyEmailResendWait(int seconds) =>
      isTr ? 'Tekrar gönder (${seconds}s)' : 'Resend email (${seconds}s)';
  String get verifyEmailNotYet => isTr
      ? 'E-posta henüz doğrulanmamış. Lütfen gelen kutunuzu ve spam klasörünü kontrol edin.'
      : 'Email is not verified yet. Please check your inbox and spam folder.';
  String get verifyEmailResent => isTr
      ? 'Doğrulama e-postası tekrar gönderildi.'
      : 'Verification email resent.';

  // ---- Forgot Password ----
  String get forgotPassword =>
      isTr ? 'Şifremi unuttum' : 'Forgot password?';
  String get forgotPasswordTitle =>
      isTr ? 'Şifre Sıfırlama' : 'Reset Password';
  String get forgotPasswordBody => isTr
      ? 'Hesabınıza kayıtlı e-posta adresini girin. Size şifre sıfırlama bağlantısı gönderelim.'
      : 'Enter the email address associated with your account and we will send you a password reset link.';
  String get sendResetLink =>
      isTr ? 'Bağlantı Gönder' : 'Send Reset Link';
  String get resetEmailSent => isTr
      ? 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.'
      : 'Password reset link has been sent to your email.';

  // ---- Account Menu & Deletion ----
  String get accountMenuTooltip => isTr ? 'Hesap' : 'Account';
  String get deleteAccount => isTr ? 'Hesabı Sil' : 'Delete Account';
  String get deleteAccountStep1Title =>
      isTr ? 'Hesabı kalıcı olarak sil?' : 'Delete account permanently?';
  String deleteAccountStep1Body(String email) => isTr
      ? '$email hesabı ve bu hesaba bağlı tüm kelime, gramer ve cümle kayıtları kalıcı olarak silinecektir. Bu işlem geri alınamaz.'
      : 'The account $email and all saved words, grammar notes, and sentences will be permanently deleted. This action cannot be undone.';
  String get continueAction => isTr ? 'Devam Et' : 'Continue';
  String get backAction => isTr ? 'Geri' : 'Back';
  String get deleteAccountStep2Title =>
      isTr ? 'Son Onay' : 'Final Confirmation';
  String get deleteAccountStep2Body => isTr
      ? 'Bu işlemden sonra verileriniz kurtarılamaz. Devam etmek istediğinize emin misiniz?'
      : 'Once deleted, your data cannot be recovered. Are you sure you want to proceed?';
  String get deleteAccountCheckboxLabel => isTr
      ? 'Tüm kayıtlarımın ve hesabımın kalıcı olarak silineceğini onaylıyorum.'
      : 'I understand that my account and all my entries will be permanently deleted.';
  String get deleteAccountPasswordLabel =>
      isTr ? 'Onaylamak için şifrenizi girin' : 'Enter your password to confirm';
  String get deleteAccountConfirmButton =>
      isTr ? 'Hesabı Kalıcı Olarak Sil' : 'Permanently Delete Account';
  String get deleteAccountSuccess => isTr
      ? 'Hesabınız ve tüm verileriniz kalıcı olarak silindi.'
      : 'Your account and all data have been permanently deleted.';
  String get deleteAccountError => isTr
      ? 'Hesap silinirken bir hata oluştu. Lütfen tekrar deneyin.'
      : 'Failed to delete account. Please try again.';

  String syncErrorMessage(SyncErrorKind kind) {
    switch (kind) {
      case SyncErrorKind.authVerifyFailed:
        return isTr
            ? 'Oturum durumu doğrulanamadı.'
            : 'Could not verify session status.';
      case SyncErrorKind.offlineCache:
        return isTr
            ? 'Veriler senkronize edilemedi. Çevrimdışı önbellek kullanılıyor.'
            : 'Could not sync data. Using local offline cache.';
    }
  }

  String guestImportSkippedNotice(int count) => isTr
      ? '$count misafir kaydı boyut sınırını aştığı için aktarılamadı ve cihazda saklandı.'
      : '$count guest ${count == 1 ? 'entry' : 'entries'} exceeded size limits and stayed on this device.';

  // ---- Top Bar & Navigation ----
  String get searchHintDesktop =>
      isTr ? 'Kelime, not veya etiket ara...' : 'Search words, notes, or tags...';
  String get searchHintMobile =>
      isTr ? 'Kelime, kural veya etiket ara...' : 'Search words, rules, or tags...';
  String get clearSearchTooltip => isTr ? 'Aramayı temizle' : 'Clear search';
  String get dateFilterTooltip => isTr ? 'Tarih filtresi' : 'Date filter';
  String get dateRangeMenuLabel => isTr ? 'Tarih Aralığı Seç' : 'Select Date Range';
  String get lightThemeTooltip => isTr ? 'Aydınlık tema' : 'Light theme';
  String get darkThemeTooltip => isTr ? 'Koyu tema' : 'Dark theme';
  String get signOutTooltip => isTr ? 'Çıkış yap' : 'Sign out';
  String get exitGuestTooltip => isTr ? 'Misafir modundan çık' : 'Exit guest mode';
  String get newButton => isTr ? 'Yeni' : 'New';
  String get addNewEntryTooltip => isTr ? 'Yeni kayıt ekle' : 'Add new entry';

  // ---- Filters & Empty State ----
  String get all => isTr ? 'Tümü' : 'All';
  String get clear => isTr ? 'Temizle' : 'Clear';
  String get clearFilters => isTr ? 'Filtreleri Temizle' : 'Clear Filters';
  String resultsCount(int count) =>
      isTr ? '$count sonuç' : '$count ${count == 1 ? 'result' : 'results'}';
  String entriesCount(int count) =>
      isTr ? '$count kayıt' : '$count ${count == 1 ? 'entry' : 'entries'}';
  String get noMatchingEntriesTitle =>
      isTr ? 'Eşleşen kayıt bulunamadı' : 'No matching entries';
  String get noMatchingEntriesBody => isTr
      ? 'Arama metnini veya aktif tarih/etiket filtrelerini temizleyerek tüm kayıtları görebilirsiniz.'
      : 'Clear your search query or active date/tag filters to see all entries.';
  String emptyCategoryTitle(String type) => isTr
      ? 'Henüz ${categoryNounLower(type)} eklenmemiş'
      : 'No ${categoryPlural(type).toLowerCase()} yet';
  String emptyCategoryBody(String type) => isTr
      ? 'Yeni bir ${categoryNounLower(type)} ekleyerek defterinizi oluşturmaya başlayın.'
      : 'Start building your notebook by adding your first ${categoryNounLower(type)}.';
  String get addFirstEntry => isTr ? 'İlk Kaydı Ekle' : 'Add First Entry';

  // ---- Cards & Actions ----
  String get showLess => isTr ? 'Daha az göster' : 'Show less';
  String get readMore => isTr ? 'Devamını oku' : 'Read more';
  String get copy => isTr ? 'Kopyala' : 'Copy';
  String get edit => isTr ? 'Düzenle' : 'Edit';
  String get delete => isTr ? 'Sil' : 'Delete';
  String get cancel => isTr ? 'Vazgeç' : 'Cancel';
  String get close => isTr ? 'Kapat' : 'Close';

  // ---- Snackbars & Confirm Dialogs ----
  String get entryAdded => isTr ? 'Kayıt eklendi' : 'Entry added';
  String get entryUpdated => isTr ? 'Kayıt güncellendi' : 'Entry updated';
  String get entryDeleted => isTr ? 'Kayıt silindi' : 'Entry deleted';
  String get copiedToClipboard => isTr ? 'Panoya kopyalandı' : 'Copied to clipboard';
  String get deleteError => isTr ? 'Silinirken bir hata oluştu.' : 'Failed to delete entry.';
  String get signOutError =>
      isTr ? 'Çıkış yapılırken bir hata oluştu.' : 'Failed to sign out.';

  String get deleteDialogTitle => isTr ? 'Kaydı sil?' : 'Delete entry?';
  String deleteDialogBody(String mainText) => isTr
      ? '“$mainText” kalıcı olarak silinecek.'
      : '“$mainText” will be permanently deleted.';

  String get signOutDialogTitle => isTr ? 'Oturumu kapat?' : 'Sign out?';
  String get signOutDialogBody => isTr
      ? 'Hesabınızdan çıkış yapılacak. İstediğiniz zaman tekrar giriş yapabilirsiniz.'
      : 'You will be signed out of your account. You can sign back in anytime.';
  String get signOutConfirm => isTr ? 'Çıkış Yap' : 'Sign Out';

  String get exitGuestDialogTitle => isTr ? 'Misafir modundan çık?' : 'Leave guest mode?';
  String get exitGuestDialogBody => isTr
      ? 'Giriş ekranına döneceksiniz. Misafir kayıtlarınız bu cihazda saklanmaya devam eder.'
      : 'You will return to the sign-in screen. Your guest entries will remain saved on this device.';
  String get exitGuestConfirm => isTr ? 'Çıkış Yap' : 'Leave';

  // ---- Dates & Stepper ----
  String get allDays => isTr ? 'Tüm günler' : 'All days';
  String get today => isTr ? 'Bugün' : 'Today';
  String get yesterday => isTr ? 'Dün' : 'Yesterday';
  String get previousDay => isTr ? 'Önceki gün' : 'Previous day';
  String get nextDay => isTr ? 'Sonraki gün' : 'Next day';

  String formatShortDate(DateTime date) => DateFormat('d MMM', intlLocale).format(date);
  String formatFullDate(DateTime date) => DateFormat('d MMM yyyy', intlLocale).format(date);

  String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final t = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(date.year, date.month, date.day);
    if (entryDay == t) return today;
    if (entryDay == t.subtract(const Duration(days: 1))) return yesterday;
    if (date.year == now.year) return formatShortDate(date);
    return formatFullDate(date);
  }

  String dateOnOrBefore(String formatted) =>
      isTr ? '$formatted ve öncesi' : 'On or before $formatted';
  String dateOnOrAfter(String formatted) =>
      isTr ? '$formatted ve sonrası' : 'On or after $formatted';

  // ---- Date Filter Dialog ----
  String get dateFilterTitle => isTr ? 'Tarih Filtresi' : 'Date Filter';
  String get singleDate => isTr ? 'Tek Tarih' : 'Single Date';
  String get dateRange => isTr ? 'Tarih Aralığı' : 'Date Range';
  String get comparison => isTr ? 'Karşılaştırma' : 'Comparison';
  String get onlyThisDay => isTr ? 'Sadece bu gün' : 'Only this day';
  String get thisDayAndBefore => isTr ? 'Bu gün ve öncesi' : 'This day & before';
  String get thisDayAndAfter => isTr ? 'Bu gün ve sonrası' : 'This day & after';
  String get rangeDescription => isTr
      ? 'İki tarih arasındaki kayıtları listele'
      : 'List entries between two dates';
  String get startDate => isTr ? 'Başlangıç' : 'Start';
  String get endDate => isTr ? 'Bitiş' : 'End';
  String get selectDatePlaceholder => isTr ? 'Seçin' : 'Select';
  String get clearDateFilter => isTr ? 'Filtreyi Temizle' : 'Clear Filter';
  String get applyRange => isTr ? 'Aralığı Uygula' : 'Apply Range';
  String get apply => isTr ? 'Uygula' : 'Apply';

  // ---- Entry Editor ----
  String get newEntryTitle => isTr ? 'Yeni Kayıt' : 'New Entry';
  String get editEntryTitle => isTr ? 'Kaydı Düzenle' : 'Edit Entry';
  String get optionalLabel => isTr ? 'isteğe bağlı' : 'optional';
  String get tagsLabel => isTr ? 'Etiketler' : 'Tags';
  String get tagsInputHint => isTr
      ? 'Etiket yazın (boşluk, virgül veya enter)'
      : 'Type a tag (space, comma, or enter)';
  String get addTagTooltip => isTr ? 'Etiket Ekle' : 'Add Tag';
  String get editorCancel => isTr ? 'İptal' : 'Cancel';
  String get save => isTr ? 'Kaydet' : 'Save';
  String get update => isTr ? 'Güncelle' : 'Update';
  String get errMainFieldEmpty => isTr
      ? 'Lütfen ana alanı boş bırakmayın.'
      : 'Please fill in the main field.';
  String errMainTextTooLong(int max) => isTr
      ? 'Ana alan en fazla $max karakter olabilir.'
      : 'Main field can be at most $max characters.';
  String errSubTextTooLong(int max) => isTr
      ? 'Açıklama alanı en fazla $max karakter olabilir.'
      : 'Notes field can be at most $max characters.';
  String errTooManyTags(int max) => isTr
      ? 'En fazla $max etiket eklenebilir.'
      : 'You can add at most $max tags.';
  String get errSaveFailed =>
      isTr ? 'Kaydedilirken bir hata oluştu.' : 'Failed to save entry.';

  String editorMainLabel(String category) {
    switch (category) {
      case 'grammar':
        return isTr ? 'Konu / Kural Başlığı' : 'Topic / Rule Title';
      case 'sentence':
        return isTr ? 'Örnek Cümle' : 'Example Sentence';
      default:
        return isTr ? 'Kelime' : 'Word';
    }
  }

  String editorMainHint(String lang, String category) {
    final prefix = isTr ? 'Örn: ' : 'e.g. ';
    switch (category) {
      case 'grammar':
        if (lang == 'de') {
          return isTr
              ? '${prefix}Dativ ile kullanılan fiiller'
              : '${prefix}Verbs that take the dative case';
        }
        if (lang == 'es') {
          return isTr
              ? '${prefix}Por ve Para farkı'
              : '${prefix}Por vs Para usage';
        }
        return '${prefix}Present Perfect vs Past Simple';
      case 'sentence':
        if (lang == 'de') return '${prefix}Ich möchte einen Kaffee bestellen.';
        if (lang == 'es') return '$prefix¿Dónde está la estación de tren?';
        return '${prefix}It takes time to master a craft.';
      default:
        if (lang == 'de') return '${prefix}die Gelassenheit';
        if (lang == 'es') return '${prefix}el amanecer';
        return '${prefix}serendipity';
    }
  }

  String editorSubLabel(String category) {
    switch (category) {
      case 'grammar':
        return isTr ? 'Açıklama ve Notlar' : 'Explanation & Notes';
      case 'sentence':
        return isTr ? 'Çevirisi' : 'Translation';
      default:
        return isTr ? 'Anlamı / Not' : 'Meaning / Notes';
    }
  }

  String editorSubHint(String category) {
    switch (category) {
      case 'grammar':
        return isTr
            ? 'Kuralı kendi cümlelerinizle ve kısa örneklerle açıklayın...'
            : 'Explain the rule in your own words with short examples...';
      case 'sentence':
        return isTr
            ? 'Cümlenin karşılığını yazın...'
            : 'Write the translation of the sentence...';
      default:
        return isTr
            ? 'Anlamını, cinsiyetini veya kullanım ipucunu ekleyin...'
            : 'Add meaning, gender, or a usage tip...';
    }
  }

  // ---- Special Character Bar ----
  String get lowercaseTooltip => isTr ? 'Küçük harf' : 'Lowercase';
  String get uppercaseTooltip => isTr ? 'Büyük harf' : 'Uppercase';
  String insertCharTooltip(String ch) => isTr ? '$ch ekle' : 'Insert $ch';
  String specialCharsLabel(String lang) =>
      isTr ? '${lang.toUpperCase()} karakterler' : '${lang.toUpperCase()} chars';

  // ---- Stats Popover ----
  String get statsTooltip =>
      isTr ? 'Defter özeti ve dağılımı' : 'Notebook summary & breakdown';
  String get statsTitle => isTr ? 'Defter Özeti' : 'Notebook Summary';
  String get statsSubtitle => isTr
      ? 'Şimdiye kadar eklenen tüm kayıtların dağılımı'
      : 'Overview of all entries added so far';
  String get totalEntriesLabel => isTr ? 'Toplam Kayıt' : 'Total Entries';
  String get totalWordsLabel => isTr ? 'Toplam Kelime' : 'Total Words';
  String get languageSplitHeading => isTr ? 'DİL DAĞILIMI' : 'LANGUAGE BREAKDOWN';
  String activeLanguageCategoriesHeading(String lang) {
    final name = studyLanguageName(lang);
    return isTr ? '$name KATEGORİLERİ'.toUpperCase() : '$name CATEGORIES'.toUpperCase();
  }
}
