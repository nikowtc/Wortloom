import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:provider/provider.dart';

/// Supported UI locales for Wortloom (10 languages).
enum AppLocale {
  az('az', 'AZ', 'Azərbaycanca', 'az_AZ', Locale('az', 'AZ')),
  tr('tr', 'TR', 'Türkçe', 'tr_TR', Locale('tr', 'TR')),
  en('en', 'EN', 'English', 'en_US', Locale('en', 'US')),
  de('de', 'DE', 'Deutsch', 'de_DE', Locale('de', 'DE')),
  ru('ru', 'RU', 'Русский', 'ru_RU', Locale('ru', 'RU')),
  es('es', 'ES', 'Español', 'es_ES', Locale('es', 'ES')),
  fr('fr', 'FR', 'Français', 'fr_FR', Locale('fr', 'FR')),
  it('it', 'IT', 'Italiano', 'it_IT', Locale('it', 'IT')),
  zh('zh', 'ZH', '中文', 'zh_CN', Locale('zh', 'CN')),
  ja('ja', 'JA', '日本語', 'ja_JP', Locale('ja', 'JP'));

  final String code;
  final String shortCode;
  final String nativeName;
  final String intlLocale;
  final Locale materialLocale;

  const AppLocale(
    this.code,
    this.shortCode,
    this.nativeName,
    this.intlLocale,
    this.materialLocale,
  );

  static AppLocale fromCode(String? code) {
    final lower = code?.trim().toLowerCase();
    for (final loc in values) {
      if (loc.code == lower) return loc;
    }
    return AppLocale.tr;
  }

  static bool isSupported(String? code) {
    final lower = code?.trim().toLowerCase();
    return values.any((loc) => loc.code == lower);
  }
}

/// Lightweight, zero-dependency localization layer supporting 10 UI languages.
class AppStrings {
  final AppLocale locale;

  const AppStrings(this.locale);

  bool get isTr => locale == AppLocale.tr;
  String get code => locale.code;
  String get shortCode => locale.shortCode;
  String get nativeName => locale.nativeName;
  String get intlLocale => locale.intlLocale;
  Locale get materialLocale => locale.materialLocale;

  static AppStrings fromCode(String? code) => AppStrings(AppLocale.fromCode(code));

  /// Subscribes to [AppProvider.uiLocale] so widgets rebuild immediately on change.
  static AppStrings of(BuildContext context) {
    final code = context.select<AppProvider, String>((p) => p.uiLocale);
    return fromCode(code);
  }

  /// Non-listening lookup for callbacks, dialogs, and snackbars.
  static AppStrings read(BuildContext context) =>
      fromCode(appProviderOf(context).uiLocale);

  String _t({
    required String az,
    required String tr,
    required String en,
    required String de,
    required String ru,
    required String es,
    required String fr,
    required String it,
    required String zh,
    required String ja,
  }) {
    switch (locale) {
      case AppLocale.az:
        return az;
      case AppLocale.tr:
        return tr;
      case AppLocale.en:
        return en;
      case AppLocale.de:
        return de;
      case AppLocale.ru:
        return ru;
      case AppLocale.es:
        return es;
      case AppLocale.fr:
        return fr;
      case AppLocale.it:
        return it;
      case AppLocale.zh:
        return zh;
      case AppLocale.ja:
        return ja;
    }
  }

  // ---- Study Languages ----
  String studyLanguageName(String code) {
    switch (code) {
      case 'az':
        return _t(
          az: 'Azərbaycanca',
          tr: 'Azerbaycanca',
          en: 'Azerbaijani',
          de: 'Aserbaidschanisch',
          ru: 'Азербайджанский',
          es: 'Azerbaiyano',
          fr: 'Azéri',
          it: 'Azero',
          zh: '阿塞拜疆语',
          ja: 'アゼルバイジャン語',
        );
      case 'de':
        return _t(
          az: 'Almanca',
          tr: 'Almanca',
          en: 'German',
          de: 'Deutsch',
          ru: 'Немецкий',
          es: 'Alemán',
          fr: 'Allemand',
          it: 'Tedesco',
          zh: '德语',
          ja: 'ドイツ語',
        );
      case 'en':
        return _t(
          az: 'İngiliscə',
          tr: 'İngilizce',
          en: 'English',
          de: 'Englisch',
          ru: 'Английский',
          es: 'Inglés',
          fr: 'Anglais',
          it: 'Inglese',
          zh: '英语',
          ja: '英語',
        );
      case 'es':
        return _t(
          az: 'İspanca',
          tr: 'İspanyolca',
          en: 'Spanish',
          de: 'Spanisch',
          ru: 'Испанский',
          es: 'Español',
          fr: 'Espagnol',
          it: 'Spagnolo',
          zh: '西班牙语',
          ja: 'スペイン語',
        );
      case 'fr':
        return _t(
          az: 'Fransızca',
          tr: 'Fransızca',
          en: 'French',
          de: 'Französisch',
          ru: 'Французский',
          es: 'Francés',
          fr: 'Français',
          it: 'Francese',
          zh: '法语',
          ja: 'フランス語',
        );
      case 'ru':
        return _t(
          az: 'Rusca',
          tr: 'Rusça',
          en: 'Russian',
          de: 'Russisch',
          ru: 'Русский',
          es: 'Ruso',
          fr: 'Russe',
          it: 'Russo',
          zh: '俄语',
          ja: 'ロシア語',
        );
      case 'it':
        return _t(
          az: 'İtalyanca',
          tr: 'İtalyanca',
          en: 'Italian',
          de: 'Italienisch',
          ru: 'Итальянский',
          es: 'Italiano',
          fr: 'Italien',
          it: 'Italiano',
          zh: '意大利语',
          ja: 'イタリア語',
        );
      case 'pt':
        return _t(
          az: 'Portuqalca',
          tr: 'Portekizce',
          en: 'Portuguese',
          de: 'Portugiesisch',
          ru: 'Португальский',
          es: 'Portugués',
          fr: 'Portugais',
          it: 'Portoghese',
          zh: '葡萄牙语',
          ja: 'ポルトガル語',
        );
      case 'tr':
        return _t(
          az: 'Türkcə',
          tr: 'Türkçe',
          en: 'Turkish',
          de: 'Türkisch',
          ru: 'Турецкий',
          es: 'Turco',
          fr: 'Turc',
          it: 'Turco',
          zh: '土耳其语',
          ja: 'トルコ語',
        );
      case 'pl':
        return _t(
          az: 'Polyakca',
          tr: 'Lehçe',
          en: 'Polish',
          de: 'Polnisch',
          ru: 'Польский',
          es: 'Polaco',
          fr: 'Polonais',
          it: 'Polacco',
          zh: '波兰语',
          ja: 'ポーランド語',
        );
      case 'el':
        return _t(
          az: 'Yunanca',
          tr: 'Yunanca',
          en: 'Greek',
          de: 'Griechisch',
          ru: 'Греческий',
          es: 'Griego',
          fr: 'Grec',
          it: 'Greco',
          zh: '希腊语',
          ja: 'ギリシャ語',
        );
      case 'sv':
        return _t(
          az: 'İsveçcə',
          tr: 'İsveççe',
          en: 'Swedish',
          de: 'Schwedisch',
          ru: 'Шведский',
          es: 'Sueco',
          fr: 'Suédois',
          it: 'Svedese',
          zh: '瑞典语',
          ja: 'スウェーデン語',
        );
      case 'no':
        return _t(
          az: 'Norveçcə',
          tr: 'Norveççe',
          en: 'Norwegian',
          de: 'Norwegisch',
          ru: 'Норвежский',
          es: 'Noruego',
          fr: 'Norvégien',
          it: 'Norvegese',
          zh: '挪威语',
          ja: 'ノルウェー語',
        );
      case 'zh':
        return _t(
          az: 'Çincə',
          tr: 'Çince',
          en: 'Chinese',
          de: 'Chinesisch',
          ru: 'Китайский',
          es: 'Chino',
          fr: 'Chinois',
          it: 'Cinese',
          zh: '中文',
          ja: '中国語',
        );
      case 'ja':
        return _t(
          az: 'Yaponca',
          tr: 'Japonca',
          en: 'Japanese',
          de: 'Japanisch',
          ru: 'Японский',
          es: 'Japonés',
          fr: 'Japonais',
          it: 'Giapponese',
          zh: '日语',
          ja: '日本語',
        );
      default:
        return code.toUpperCase();
    }
  }

  String studyLanguageWithCode(String code, {String? displayName, String? shortCode}) {
    final label = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : studyLanguageName(code);
    final short = (shortCode != null && shortCode.isNotEmpty)
        ? shortCode.toUpperCase()
        : code.toUpperCase();
    return '$label ($short)';
  }

  // ---- Language Manager & Custom Languages ----
  String get languagesTitle => _t(
        az: 'Dil dəftərlərim',
        tr: 'Dil Defterlerim',
        en: 'My Languages',
        de: 'Meine Sprachen',
        ru: 'Мои языки',
        es: 'Mis idiomas',
        fr: 'Mes langues',
        it: 'Le mie lingue',
        zh: '我的语言',
        ja: 'マイ言語',
      );
  String get languagesSubtitle => _t(
        az: 'İstədiyin dilləri əlavə et, xüsusi simvolları və ya mini klaviaturanı tənzimlə.',
        tr: 'İstediğin dilleri ekle, özel karakter veya mini klavye tuşlarını ayarla.',
        en: 'Add any language you study and customize its special characters or mini-keyboard.',
        de: 'Füge beliebige Lernsprachen hinzu und passe Sonderzeichen oder die Mini-Tastatur an.',
        ru: 'Добавляйте изучаемые языки и настраивайте спецсимволы или мини-клавиатуру.',
        es: 'Añade los idiomas que estudias y personaliza sus caracteres especiales o miniteclado.',
        fr: 'Ajoutez vos langues d’étude et personnalisez les caractères spéciaux ou le mini-clavier.',
        it: 'Aggiungi le lingue che studi e personalizza caratteri speciali o mini-tastiera.',
        zh: '添加任意学习语言，并自定义特殊字符或迷你键盘。',
        ja: '学習する言語を追加し、特殊文字やミニキーボードを自由に設定できます。',
      );
  String get addLanguage => _t(
        az: 'Dil əlavə et',
        tr: 'Dil Ekle',
        en: 'Add Language',
        de: 'Sprache hinzufügen',
        ru: 'Добавить язык',
        es: 'Añadir idioma',
        fr: 'Ajouter une langue',
        it: 'Aggiungi lingua',
        zh: '添加语言',
        ja: '言語を追加',
      );
  String get manageLanguages => _t(
        az: 'Dilləri idarə et',
        tr: 'Dilleri Yönet',
        en: 'Manage Languages',
        de: 'Sprachen verwalten',
        ru: 'Управление языками',
        es: 'Gestionar idiomas',
        fr: 'Gérer les langues',
        it: 'Gestisci lingue',
        zh: '管理语言',
        ja: '言語を管理',
      );
  String get editLanguage => _t(
        az: 'Dili redaktə et',
        tr: 'Dili Düzenle',
        en: 'Edit Language',
        de: 'Sprache bearbeiten',
        ru: 'Редактировать язык',
        es: 'Editar idioma',
        fr: 'Modifier la langue',
        it: 'Modifica lingua',
        zh: '编辑语言',
        ja: '言語を編集',
      );
  String get newLanguageTitle => _t(
        az: 'Yeni dil əlavə et',
        tr: 'Yeni Dil Ekle',
        en: 'Add New Language',
        de: 'Neue Sprache',
        ru: 'Новый язык',
        es: 'Nuevo idioma',
        fr: 'Nouvelle langue',
        it: 'Nuova lingua',
        zh: '添加新语言',
        ja: '新しい言語を追加',
      );
  String get quickPresetsHeading => _t(
        az: 'HAZIR ŞABLONLAR',
        tr: 'HAZIR ŞABLONLAR',
        en: 'QUICK TEMPLATES',
        de: 'VORLAGEN',
        ru: 'ШАБЛОНЫ',
        es: 'PLANTILLAS',
        fr: 'MODÈLES',
        it: 'MODELLI RAPIDI',
        zh: '快速模板',
        ja: 'テンプレート',
      );
  String get customLanguageHeading => _t(
        az: 'DİL AYARLARI',
        tr: 'DİL AYARLARI',
        en: 'LANGUAGE DETAILS',
        de: 'SPRACHDETAILS',
        ru: 'НАСТРОЙКИ ЯЗЫКА',
        es: 'DETALLES DEL IDIOMA',
        fr: 'DÉTAILS DE LA LANGUE',
        it: 'DETTAGLI LINGUA',
        zh: '语言设置',
        ja: '言語設定',
      );
  String get languageNameLabel => _t(
        az: 'Dil adı',
        tr: 'Dil Adı',
        en: 'Language Name',
        de: 'Sprachname',
        ru: 'Название языка',
        es: 'Nombre del idioma',
        fr: 'Nom de la langue',
        it: 'Nome della lingua',
        zh: '语言名称',
        ja: '言語名',
      );
  String get languageNameHint => _t(
        az: 'Məs: Rusca, Fransızca, Çincə',
        tr: 'Örn: Rusça, Fransızca, Çince',
        en: 'e.g. Russian, French, Chinese',
        de: 'z. B. Russisch, Französisch, Chinesisch',
        ru: 'Напр.: Немецкий, Испанский, Китайский',
        es: 'Ej.: Ruso, Francés, Chino',
        fr: 'Ex. : Russe, Espagnol, Chinois',
        it: 'Es.: Russo, Francese, Cinese',
        zh: '例如：德语、日语、法语',
        ja: '例：ドイツ語、ロシア語、中国語',
      );
  String get languageCodeLabel => _t(
        az: 'Qısa kod',
        tr: 'Kısa Kod',
        en: 'Short Code',
        de: 'Kürzel',
        ru: 'Код',
        es: 'Código',
        fr: 'Code',
        it: 'Codice',
        zh: '简码',
        ja: 'コード',
      );
  String get languageCodeHint => _t(
        az: 'Məs: RU',
        tr: 'Örn: RU',
        en: 'e.g. RU',
        de: 'z. B. RU',
        ru: 'Напр.: DE',
        es: 'Ej.: RU',
        fr: 'Ex. : RU',
        it: 'Es.: RU',
        zh: '如：DE',
        ja: '例：DE',
      );
  String get specialCharsFieldLabel => _t(
        az: 'Xüsusi simvollar / Klaviatura düymələri',
        tr: 'Özel Karakterler / Klavye Tuşları',
        en: 'Special Characters / Keyboard Keys',
        de: 'Sonderzeichen / Tastaturtasten',
        ru: 'Спецсимволы / Клавиши',
        es: 'Caracteres especiales / Teclas',
        fr: 'Caractères spéciaux / Touches',
        it: 'Caratteri speciali / Tasti',
        zh: '特殊字符 / 键盘按键',
        ja: '特殊文字 / キーボードキー',
      );
  String get specialCharsFieldHint => _t(
        az: 'Boşluqla və ya bitişik yazın (məs. ä ö ü ß və ya абвгдеё...)',
        tr: 'Boşlukla veya bitişik yazın (ör. ä ö ü ß veya абвгдеё...)',
        en: 'Type separated or together (e.g. ä ö ü ß or абвгдеё...)',
        de: 'Getrennt oder zusammen eingeben (z. B. ä ö ü ß oder абвгдеё...)',
        ru: 'Через пробел или слитно (напр. ä ö ü ß или абвгдеё...)',
        es: 'Separados o juntos (ej. ä ö ü ß o абвгдеё...)',
        fr: 'Séparés ou collés (ex. ä ö ü ß ou абвгдеё...)',
        it: 'Separati o uniti (es. ä ö ü ß o абвгдеё...)',
        zh: '可空格分隔或直接输入（如 ä ö ü ß 或 ā á ǎ à）',
        ja: 'スペース区切りまたは連続入力（例：ä ö ü ß など）',
      );
  String get specialCharsHelper => _t(
        az: 'Qeyd əlavə edərkən bir toxunuşla yazmaq istədiyin hərfləri əlavə et; boş qalsın istəsən düymə zolağı gizlənər.',
        tr: 'Kayıt eklerken tek tıkla yazmak istediğin harfleri ekle; boş bırakırsan tuş çubuğu gizlenir.',
        en: 'Add characters you want to insert with one tap; leave empty to hide the key bar.',
        de: 'Füge Zeichen zum schnellen Einfügen hinzu; leer lassen, um die Leiste auszublenden.',
        ru: 'Добавьте символы для быстрой вставки; оставьте пустым, чтобы скрыть панель.',
        es: 'Añade caracteres para insertar con un toque; déjalo vacío para ocultar la barra.',
        fr: 'Ajoutez des caractères à insérer en un clic ; laissez vide pour masquer la barre.',
        it: 'Aggiungi caratteri da inserire con un tocco; lascia vuoto per nascondere la barra.',
        zh: '添加可一键输入的字符；留空则隐藏按键栏。',
        ja: 'ワンタップで入力したい文字を追加します。空欄にするとバーは非表示になります。',
      );
  String get clearChars => clear;
  String get errLanguageNameEmpty => _t(
        az: 'Zəhmət olmasa dil adını daxil edin.',
        tr: 'Lütfen bir dil adı girin.',
        en: 'Please enter a language name.',
        de: 'Bitte gib einen Sprachnamen ein.',
        ru: 'Пожалуйста, введите название языка.',
        es: 'Introduce un nombre de idioma.',
        fr: 'Veuillez saisir un nom de langue.',
        it: 'Inserisci il nome della lingua.',
        zh: '请输入语言名称。',
        ja: '言語名を入力してください。',
      );
  String get errLanguageDuplicate => _t(
        az: 'Bu dil artıq əlavə edilib.',
        tr: 'Bu dil zaten ekli.',
        en: 'This language is already added.',
        de: 'Diese Sprache wurde bereits hinzugefügt.',
        ru: 'Этот язык уже добавлен.',
        es: 'Este idioma ya está añadido.',
        fr: 'Cette langue est déjà ajoutée.',
        it: 'Questa lingua è già stata aggiunta.',
        zh: '该语言已添加。',
        ja: 'この言語はすでに追加されています。',
      );
  String get languageAdded => _t(
        az: 'Dil dəftəri əlavə edildi',
        tr: 'Dil defteri eklendi',
        en: 'Language notebook added',
        de: 'Sprachnotizbuch hinzugefügt',
        ru: 'Языковой блокнот добавлен',
        es: 'Cuaderno de idioma añadido',
        fr: 'Carnet de langue ajouté',
        it: 'Quaderno lingua aggiunto',
        zh: '已添加语言笔记本',
        ja: '言語ノートを追加しました',
      );
  String get languageUpdated => _t(
        az: 'Dil ayarları yeniləndi',
        tr: 'Dil ayarları güncellendi',
        en: 'Language updated',
        de: 'Sprache aktualisiert',
        ru: 'Настройки языка обновлены',
        es: 'Idioma actualizado',
        fr: 'Langue mise à jour',
        it: 'Lingua aggiornata',
        zh: '已更新语言设置',
        ja: '言語設定を更新しました',
      );
  String get languageDeleted => _t(
        az: 'Dil dəftəri silindi',
        tr: 'Dil defteri silindi',
        en: 'Language notebook deleted',
        de: 'Sprachnotizbuch gelöscht',
        ru: 'Языковой блокнот удалён',
        es: 'Cuaderno de idioma eliminado',
        fr: 'Carnet de langue supprimé',
        it: 'Quaderno lingua eliminato',
        zh: '已删除语言笔记本',
        ja: '言語ノートを削除しました',
      );
  String get deleteLanguageTitle => _t(
        az: 'Dil dəftəri silinsin?',
        tr: 'Dil defterini sil?',
        en: 'Delete language notebook?',
        de: 'Sprachnotizbuch löschen?',
        ru: 'Удалить языковой блокнот?',
        es: '¿Eliminar cuaderno de idioma?',
        fr: 'Supprimer le carnet de langue ?',
        it: 'Eliminare il quaderno lingua?',
        zh: '删除语言笔记本？',
        ja: '言語ノートを削除しますか？',
      );
  String deleteLanguageWithEntriesBody(String name, int count) => _t(
        az: '“$name” dəftəri və bu dildəki $count qeyd həmişəlik silinəcək. Bu əməliyyat geri qaytarıla bilməz.',
        tr: '“$name” defteri ve bu dildeki $count kayıt kalıcı olarak silinecek. Bu işlem geri alınamaz.',
        en: 'The “$name” notebook and all $count ${count == 1 ? 'entry' : 'entries'} in it will be permanently deleted. This cannot be undone.',
        de: 'Das Notizbuch „$name“ und alle $count Einträge darin werden dauerhaft gelöscht. Dies kann nicht rückgängig gemacht werden.',
        ru: 'Блокнот «$name» и все записи ($count) в нём будут удалены навсегда. Это действие нельзя отменить.',
        es: 'El cuaderno «$name» y sus $count registros se eliminarán de forma permanente. Esta acción no se puede deshacer.',
        fr: 'Le carnet « $name » et ses $count entrées seront définitivement supprimés. Cette action est irréversible.',
        it: 'Il quaderno “$name” e tutte le $count voci al suo interno verranno eliminati definitivamente. L’azione non è reversibile.',
        zh: '“$name”笔记本及其中的 $count 条记录将被永久删除，且无法恢复。',
        ja: '「$name」ノートと含まれる $count 件の記録が完全に削除されます。元に戻せません。',
      );
  String get noLanguagesTitle => _t(
        az: 'İlk dil dəftərini yarat',
        tr: 'İlk dil defterini oluştur',
        en: 'Create your first language notebook',
        de: 'Erstelle dein erstes Sprachnotizbuch',
        ru: 'Создайте первый языковой блокнот',
        es: 'Crea tu primer cuaderno de idioma',
        fr: 'Créez votre premier carnet de langue',
        it: 'Crea il tuo primo quaderno di lingua',
        zh: '创建你的第一个语言笔记本',
        ja: '最初の言語ノートを作成',
      );
  String get noLanguagesBody => _t(
        az: 'Öyrəndiyin dili hazır şablonlardan seç və ya öz simvollarınla sıfırdan dil dəftəri əlavə et.',
        tr: 'Çalışmak istediğin dili seç veya kendi özel alfabenle sıfırdan bir dil defteri ekle.',
        en: 'Pick a template or add any custom language with your own keyboard characters to get started.',
        de: 'Wähle eine Vorlage oder lege eine eigene Sprache mit individuellen Tasten an.',
        ru: 'Выберите готовый шаблон или добавьте любой язык со своей клавиатурой.',
        es: 'Elige una plantilla o añade cualquier idioma con tus propios caracteres.',
        fr: 'Choisissez un modèle ou ajoutez une langue personnalisée avec vos propres touches.',
        it: 'Scegli un modello o aggiungi una lingua personalizzata con i tuoi caratteri.',
        zh: '从模板中选择或自定义任意语言及按键，立即开始记录。',
        ja: 'テンプレートから選ぶか、独自の文字セットで新しい言語ノートを作成しましょう。',
      );
  String get addFirstLanguage => _t(
        az: 'İlk dili əlavə et',
        tr: 'İlk Dili Ekle',
        en: 'Add First Language',
        de: 'Erste Sprache hinzufügen',
        ru: 'Добавить первый язык',
        es: 'Añadir primer idioma',
        fr: 'Ajouter une première langue',
        it: 'Aggiungi prima lingua',
        zh: '添加第一种语言',
        ja: '最初の言語を追加',
      );
  String keysCountLabel(int count) => _t(
        az: '$count düymə',
        tr: '$count tuş',
        en: '$count ${count == 1 ? 'key' : 'keys'}',
        de: '$count ${count == 1 ? 'Taste' : 'Tasten'}',
        ru: '$count кл.',
        es: '$count ${count == 1 ? 'tecla' : 'teclas'}',
        fr: '$count ${count == 1 ? 'touche' : 'touches'}',
        it: '$count ${count == 1 ? 'tasto' : 'tasti'}',
        zh: '$count 个按键',
        ja: '$count キー',
      );
  String get noSpecialKeysLabel => _t(
        az: 'Xüsusi düymə yoxdur',
        tr: 'Özel tuş yok',
        en: 'No special keys',
        de: 'Keine Sondertasten',
        ru: 'Без спецсимволов',
        es: 'Sin teclas especiales',
        fr: 'Sans touches spéciales',
        it: 'Nessun tasto speciale',
        zh: '无特殊按键',
        ja: '特殊キーなし',
      );
  String get keyboardToggleLabel => _t(
        az: 'Mini klaviatura',
        tr: 'Mini Klavye',
        en: 'Mini Keyboard',
        de: 'Mini-Tastatur',
        ru: 'Мини-клавиатура',
        es: 'Miniteclado',
        fr: 'Mini-clavier',
        it: 'Mini-tastiera',
        zh: '迷你键盘',
        ja: 'ミニキーボード',
      );
  String get showKeyboard => _t(
        az: 'Klaviaturanı göstər',
        tr: 'Klavyeyi göster',
        en: 'Show keyboard',
        de: 'Tastatur zeigen',
        ru: 'Показать',
        es: 'Mostrar teclado',
        fr: 'Afficher',
        it: 'Mostra tastiera',
        zh: '展开键盘',
        ja: 'キーボードを表示',
      );
  String get hideKeyboard => _t(
        az: 'Klaviaturanı gizlət',
        tr: 'Klavyeyi gizle',
        en: 'Hide keyboard',
        de: 'Tastatur ausblenden',
        ru: 'Скрыть',
        es: 'Ocultar teclado',
        fr: 'Masquer',
        it: 'Nascondi tastiera',
        zh: '收起键盘',
        ja: 'キーボードを隠す',
      );

  // ---- Categories ----
  String categoryPlural(String type) {
    switch (type) {
      case 'grammar':
        return _t(
          az: 'Qrammatika',
          tr: 'Gramer',
          en: 'Grammar',
          de: 'Grammatik',
          ru: 'Грамматика',
          es: 'Gramática',
          fr: 'Grammaire',
          it: 'Grammatica',
          zh: '语法',
          ja: '文法',
        );
      case 'sentence':
        return _t(
          az: 'Cümlələr',
          tr: 'Cümleler',
          en: 'Sentences',
          de: 'Sätze',
          ru: 'Предложения',
          es: 'Frases',
          fr: 'Phrases',
          it: 'Frasi',
          zh: '例句',
          ja: '例文',
        );
      default:
        return _t(
          az: 'Sözlər',
          tr: 'Kelimeler',
          en: 'Words',
          de: 'Wörter',
          ru: 'Слова',
          es: 'Palabras',
          fr: 'Mots',
          it: 'Parole',
          zh: '词汇',
          ja: '単語',
        );
    }
  }

  String categorySingular(String type) {
    switch (type) {
      case 'grammar':
        return _t(
          az: 'Qrammatika',
          tr: 'Gramer',
          en: 'Grammar',
          de: 'Grammatik',
          ru: 'Грамматика',
          es: 'Gramática',
          fr: 'Grammaire',
          it: 'Grammatica',
          zh: '语法',
          ja: '文法',
        );
      case 'sentence':
        return _t(
          az: 'Cümlə',
          tr: 'Cümle',
          en: 'Sentence',
          de: 'Satz',
          ru: 'Предложение',
          es: 'Frase',
          fr: 'Phrase',
          it: 'Frase',
          zh: '例句',
          ja: '例文',
        );
      default:
        return _t(
          az: 'Söz',
          tr: 'Kelime',
          en: 'Word',
          de: 'Wort',
          ru: 'Слово',
          es: 'Palabra',
          fr: 'Mot',
          it: 'Parola',
          zh: '词汇',
          ja: '単語',
        );
    }
  }

  String categoryNounLower(String type) {
    switch (type) {
      case 'grammar':
        return _t(
          az: 'qrammatika qeydi',
          tr: 'gramer notu',
          en: 'grammar note',
          de: 'Grammatiknotiz',
          ru: 'заметку по грамматике',
          es: 'nota de gramática',
          fr: 'note de grammaire',
          it: 'nota di grammatica',
          zh: '语法笔记',
          ja: '文法ノート',
        );
      case 'sentence':
        return _t(
          az: 'nümunə cümlə',
          tr: 'örnek cümle',
          en: 'example sentence',
          de: 'Beispielsatz',
          ru: 'пример предложения',
          es: 'frase de ejemplo',
          fr: 'phrase d’exemple',
          it: 'frase di esempio',
          zh: '例句',
          ja: '例文',
        );
      default:
        return _t(
          az: 'söz',
          tr: 'kelime',
          en: 'word',
          de: 'Wort',
          ru: 'слово',
          es: 'palabra',
          fr: 'mot',
          it: 'parola',
          zh: '词汇',
          ja: '単語',
        );
    }
  }

  // ---- App UI Language Switch ----
  String get switchUiLanguageTooltip => _t(
        az: 'İnterfeys dili',
        tr: 'Arayüz dili',
        en: 'Interface language',
        de: 'Oberflächensprache',
        ru: 'Язык интерфейса',
        es: 'Idioma de la interfaz',
        fr: 'Langue de l’interface',
        it: 'Lingua interfaccia',
        zh: '界面语言',
        ja: '表示言語',
      );
  String get uiLanguageMenuLabel => '$switchUiLanguageTooltip ($shortCode)';

  // ---- Auth & Guest ----
  String get appTagline => _t(
        az: 'Öyrəndiyin bütün dillər üçün şəxsi söz, qrammatika və cümlə dəftəri.',
        tr: 'İstediğin diller için kişisel kelime, gramer ve cümle defteri.',
        en: 'Personal word, grammar, and sentence notebook for any language you study.',
        de: 'Persönliches Wort-, Grammatik- und Satznotizbuch für jede Sprache.',
        ru: 'Личный блокнот слов, грамматики и примеров для любых языков.',
        es: 'Cuaderno personal de vocabulario, gramática y frases para cualquier idioma.',
        fr: 'Carnet personnel de vocabulaire, grammaire et phrases pour toutes vos langues.',
        it: 'Quaderno personale di parole, grammatica e frasi per qualsiasi lingua.',
        zh: '适用于任意语言的个人词汇、语法与例句笔记本。',
        ja: 'あらゆる言語のためのパーソナル単語・文法・例文ノート。',
      );

  String get signIn => _t(
        az: 'Daxil ol',
        tr: 'Giriş Yap',
        en: 'Sign In',
        de: 'Anmelden',
        ru: 'Войти',
        es: 'Iniciar sesión',
        fr: 'Se connecter',
        it: 'Accedi',
        zh: '登录',
        ja: 'ログイン',
      );
  String get signUp => _t(
        az: 'Qeydiyyat',
        tr: 'Kayıt Ol',
        en: 'Sign Up',
        de: 'Registrieren',
        ru: 'Регистрация',
        es: 'Registrarse',
        fr: 'S’inscrire',
        it: 'Registrati',
        zh: '注册',
        ja: '新規登録',
      );
  String get createAccount => _t(
        az: 'Hesab yarat',
        tr: 'Hesap Oluştur',
        en: 'Create Account',
        de: 'Konto erstellen',
        ru: 'Создать аккаунт',
        es: 'Crear cuenta',
        fr: 'Créer un compte',
        it: 'Crea account',
        zh: '创建账户',
        ja: 'アカウント作成',
      );
  String get emailLabel => _t(
        az: 'E-poçt',
        tr: 'E-posta',
        en: 'Email',
        de: 'E-Mail',
        ru: 'Эл. почта',
        es: 'Correo electrónico',
        fr: 'E-mail',
        it: 'Email',
        zh: '邮箱',
        ja: 'メールアドレス',
      );
  String get emailHint => _t(
        az: 'ad@email.com',
        tr: 'ornek@email.com',
        en: 'name@email.com',
        de: 'name@beispiel.de',
        ru: 'name@email.com',
        es: 'nombre@correo.com',
        fr: 'nom@email.com',
        it: 'nome@email.com',
        zh: 'name@email.com',
        ja: 'name@email.com',
      );
  String get passwordLabel => _t(
        az: 'Şifrə',
        tr: 'Şifre',
        en: 'Password',
        de: 'Passwort',
        ru: 'Пароль',
        es: 'Contraseña',
        fr: 'Mot de passe',
        it: 'Password',
        zh: '密码',
        ja: 'パスワード',
      );
  String get confirmPasswordLabel => _t(
        az: 'Şifrə təkrarı',
        tr: 'Şifre Tekrar',
        en: 'Confirm Password',
        de: 'Passwort bestätigen',
        ru: 'Повторите пароль',
        es: 'Confirmar contraseña',
        fr: 'Confirmer le mot de passe',
        it: 'Conferma password',
        zh: '确认密码',
        ja: 'パスワード確認',
      );
  String get showPassword => _t(
        az: 'Göstər',
        tr: 'Göster',
        en: 'Show',
        de: 'Anzeigen',
        ru: 'Показать',
        es: 'Mostrar',
        fr: 'Afficher',
        it: 'Mostra',
        zh: '显示',
        ja: '表示',
      );
  String get hidePassword => _t(
        az: 'Gizlət',
        tr: 'Gizle',
        en: 'Hide',
        de: 'Verbergen',
        ru: 'Скрыть',
        es: 'Ocultar',
        fr: 'Masquer',
        it: 'Nascondi',
        zh: '隐藏',
        ja: '非表示',
      );
  String get orDivider => _t(
        az: 'və ya',
        tr: 'veya',
        en: 'or',
        de: 'oder',
        ru: 'или',
        es: 'o',
        fr: 'ou',
        it: 'oppure',
        zh: '或',
        ja: 'または',
      );
  String get guestButton => _t(
        az: 'Qonaq',
        tr: 'Misafir',
        en: 'Guest',
        de: 'Gast',
        ru: 'Гость',
        es: 'Invitado',
        fr: 'Invité',
        it: 'Ospite',
        zh: '访客',
        ja: 'ゲスト',
      );

  String get guestDialogTitle => _t(
        az: 'Qonaq rejimi',
        tr: 'Misafir Modu',
        en: 'Guest Mode',
        de: 'Gastmodus',
        ru: 'Гостевой режим',
        es: 'Modo invitado',
        fr: 'Mode invité',
        it: 'Modalità ospite',
        zh: '访客模式',
        ja: 'ゲストモード',
      );
  String get guestDialogBody => _t(
        az: 'Qonaq rejimində məlumatlar yalnız bu cihazda saxlanılır; oflayn işləyir və cihazlar arasında sinxronizasiya olunmur.',
        tr: 'Misafir modunda veriler yalnızca bu cihazda saklanır; çevrimdışı çalışır ve telefon–bilgisayar arasında senkronizasyon yapılmaz.',
        en: 'In guest mode, data is stored only on this device; it works offline and does not sync between devices.',
        de: 'Im Gastmodus werden Daten nur lokal auf diesem Gerät gespeichert; offline nutzbar, ohne Synchronisation.',
        ru: 'В гостевом режиме данные хранятся только на этом устройстве, работают офлайн и не синхронизируются.',
        es: 'En modo invitado los datos se guardan solo en este dispositivo; funciona sin conexión y no se sincroniza.',
        fr: 'En mode invité, les données restent uniquement sur cet appareil ; hors ligne et sans synchronisation.',
        it: 'In modalità ospite i dati restano solo su questo dispositivo; funziona offline senza sincronizzazione.',
        zh: '在访客模式下，数据仅保存在当前设备，可离线使用且不会跨设备同步。',
        ja: 'ゲストモードではデータはこの端末のみに保存され、オフラインで動作し同期されません。',
      );
  String get continueAsGuest => _t(
        az: 'Qonaq kimi davam et',
        tr: 'Misafir Olarak Devam Et',
        en: 'Continue as Guest',
        de: 'Als Gast fortfahren',
        ru: 'Продолжить как гость',
        es: 'Continuar como invitado',
        fr: 'Continuer en invité',
        it: 'Continua come ospite',
        zh: '以访客身份继续',
        ja: 'ゲストとして続行',
      );
  String get guestBadge => guestButton;

  String get errEmptyCredentials => _t(
        az: 'Zəhmət olmasa e-poçt və şifrənizi daxil edin.',
        tr: 'Lütfen e-posta ve şifrenizi girin.',
        en: 'Please enter your email and password.',
        de: 'Bitte gib E-Mail und Passwort ein.',
        ru: 'Введите эл. почту и пароль.',
        es: 'Introduce tu correo y contraseña.',
        fr: 'Veuillez saisir votre e-mail et votre mot de passe.',
        it: 'Inserisci email e password.',
        zh: '请输入邮箱和密码。',
        ja: 'メールアドレスとパスワードを入力してください。',
      );
  String get errInvalidEmailFormat => _t(
        az: 'Düzgün e-poçt ünvanı daxil edin.',
        tr: 'Lütfen geçerli bir e-posta adresi girin.',
        en: 'Please enter a valid email address.',
        de: 'Bitte gib eine gültige E-Mail-Adresse ein.',
        ru: 'Введите корректный адрес эл. почты.',
        es: 'Introduce una dirección de correo válida.',
        fr: 'Veuillez saisir une adresse e-mail valide.',
        it: 'Inserisci un indirizzo email valido.',
        zh: '请输入有效的邮箱地址。',
        ja: '有効なメールアドレスを入力してください。',
      );
  String get errPasswordTooShort => _t(
        az: 'Şifrə ən azı 6 simvoldan ibarət olmalıdır.',
        tr: 'Şifre en az 6 karakter olmalıdır.',
        en: 'Password must be at least 6 characters.',
        de: 'Das Passwort muss mindestens 6 Zeichen lang sein.',
        ru: 'Пароль должен содержать не менее 6 символов.',
        es: 'La contraseña debe tener al menos 6 caracteres.',
        fr: 'Le mot de passe doit contenir au moins 6 caractères.',
        it: 'La password deve contenere almeno 6 caratteri.',
        zh: '密码至少需要 6 个字符。',
        ja: 'パスワードは6文字以上にしてください。',
      );
  String get errPasswordMismatch => _t(
        az: 'Şifrələr bir-biri ilə uyğun gəlmir.',
        tr: 'Şifreler birbiriyle eşleşmiyor.',
        en: 'Passwords do not match.',
        de: 'Die Passwörter stimmen nicht überein.',
        ru: 'Пароли не совпадают.',
        es: 'Las contraseñas no coinciden.',
        fr: 'Les mots de passe ne correspondent pas.',
        it: 'Le password non coincidono.',
        zh: '两次输入的密码不一致。',
        ja: 'パスワードが一致しません。',
      );

  String authError(String code) {
    switch (code) {
      case 'invalid-email':
        return errInvalidEmailFormat;
      case 'user-disabled':
        return _t(
          az: 'Bu hesab deaktiv edilib.',
          tr: 'Bu hesap devre dışı bırakılmış.',
          en: 'This account has been disabled.',
          de: 'Dieses Konto wurde deaktiviert.',
          ru: 'Этот аккаунт отключён.',
          es: 'Esta cuenta ha sido deshabilitada.',
          fr: 'Ce compte a été désactivé.',
          it: 'Questo account è stato disabilitato.',
          zh: '此账户已被停用。',
          ja: 'このアカウントは無効になっています。',
        );
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return _t(
          az: 'E-poçt və ya şifrə yanlışdır.',
          tr: 'E-posta veya şifre hatalı.',
          en: 'Incorrect email or password.',
          de: 'E-Mail oder Passwort ist falsch.',
          ru: 'Неверная почта или пароль.',
          es: 'Correo o contraseña incorrectos.',
          fr: 'E-mail ou mot de passe incorrect.',
          it: 'Email o password non corretti.',
          zh: '邮箱或密码错误。',
          ja: 'メールアドレスまたはパスワードが正しくありません。',
        );
      case 'email-already-in-use':
        return _t(
          az: 'Bu e-poçt ünvanı artıq qeydiyyatdadır.',
          tr: 'Bu e-posta adresi zaten kayıtlı.',
          en: 'This email address is already registered.',
          de: 'Diese E-Mail-Adresse ist bereits registriert.',
          ru: 'Эта эл. почта уже зарегистрирована.',
          es: 'Este correo ya está registrado.',
          fr: 'Cette adresse e-mail est déjà utilisée.',
          it: 'Questo indirizzo email è già registrato.',
          zh: '该邮箱已被注册。',
          ja: 'このメールアドレスはすでに登録されています。',
        );
      case 'weak-password':
        return errPasswordTooShort;
      case 'operation-not-allowed':
        return _t(
          az: 'E-poçt/şifrə qeydiyyatı hazırda aktiv deyil.',
          tr: 'E-posta/şifre kaydı şu anda etkin değil.',
          en: 'Email/password sign-up is currently disabled.',
          de: 'Registrierung per E-Mail/Passwort ist derzeit deaktiviert.',
          ru: 'Регистрация по эл. почте временно недоступна.',
          es: 'El registro con correo/contraseña está desactivado.',
          fr: 'L’inscription par e-mail/mot de passe est désactivée.',
          it: 'La registrazione con email/password è disabilitata.',
          zh: '当前未启用邮箱密码注册。',
          ja: 'メール/パスワード登録は現在無効です。',
        );
      case 'too-many-requests':
        return _t(
          az: 'Çox sayda cəhd edildi. Bir az sonra yenidən yoxlayın.',
          tr: 'Çok fazla deneme yapıldı. Lütfen biraz bekleyin.',
          en: 'Too many attempts. Please wait a moment.',
          de: 'Zu viele Versuche. Bitte warte einen Moment.',
          ru: 'Слишком много попыток. Подождите немного.',
          es: 'Demasiados intentos. Espera un momento.',
          fr: 'Trop de tentatives. Veuillez patienter.',
          it: 'Troppi tentativi. Attendi un momento.',
          zh: '尝试次数过多，请稍后再试。',
          ja: '試行回数が多すぎます。しばらくしてから再試行してください。',
        );
      case 'network-request-failed':
        return _t(
          az: 'İnternet bağlantısı qurula bilmədi.',
          tr: 'İnternet bağlantısı kurulamadı.',
          en: 'Could not connect to the internet.',
          de: 'Keine Internetverbindung.',
          ru: 'Нет подключения к интернету.',
          es: 'No se pudo conectar a internet.',
          fr: 'Connexion internet impossible.',
          it: 'Impossibile connettersi a internet.',
          zh: '无法连接到网络。',
          ja: 'インターネットに接続できませんでした。',
        );
      case 'requires-recent-login':
        return _t(
          az: 'Təhlükəsizlik üçün çıxış edib yenidən daxil olduqdan sonra yoxlayın.',
          tr: 'Güvenlik için lütfen çıkış yapıp tekrar giriş yaptıktan sonra deneyin.',
          en: 'For security, please sign out and sign back in before trying again.',
          de: 'Melde dich aus Sicherheitsgründen erneut an und versuche es wieder.',
          ru: 'В целях безопасности выйдите и войдите снова, затем повторите.',
          es: 'Por seguridad, cierra sesión y vuelve a entrar antes de intentarlo.',
          fr: 'Par sécurité, déconnectez-vous puis reconnectez-vous avant de réessayer.',
          it: 'Per sicurezza, esci e accedi di nuovo prima di riprovare.',
          zh: '出于安全考虑，请退出并重新登录后再试。',
          ja: 'セキュリティのため、一度ログアウトして再ログインしてからお試しください。',
        );
      default:
        return _t(
          az: 'Əməliyyat tamamlana bilmədi. Yenidən cəhd edin.',
          tr: 'İşlem tamamlanamadı. Lütfen tekrar deneyin.',
          en: 'Authentication failed. Please try again.',
          de: 'Anmeldung fehlgeschlagen. Bitte versuche es erneut.',
          ru: 'Ошибка авторизации. Попробуйте ещё раз.',
          es: 'No se pudo completar la autenticación. Inténtalo de nuevo.',
          fr: 'Échec de l’authentification. Veuillez réessayer.',
          it: 'Autenticazione non riuscita. Riprova.',
          zh: '验证失败，请重试。',
          ja: '認証に失敗しました。もう一度お試しください。',
        );
    }
  }

  String get authUnexpectedError => _t(
        az: 'Gözlənilməz xəta baş verdi. Yenidən cəhd edin.',
        tr: 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
        en: 'An unexpected error occurred. Please try again.',
        de: 'Ein unerwarteter Fehler ist aufgetreten. Bitte versuche es erneut.',
        ru: 'Произошла непредвиденная ошибка. Попробуйте ещё раз.',
        es: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
        fr: 'Une erreur inattendue est survenue. Veuillez réessayer.',
        it: 'Si è verificato un errore imprevisto. Riprova.',
        zh: '发生意外错误，请重试。',
        ja: '予期しないエラーが発生しました。もう一度お試しください。',
      );

  // ---- Email Verification ----
  String get verifyEmailTitle => _t(
        az: 'E-poçt ünvanınızı təsdiqləyin',
        tr: 'E-posta adresinizi doğrulayın',
        en: 'Verify your email address',
        de: 'E-Mail-Adresse bestätigen',
        ru: 'Подтвердите эл. почту',
        es: 'Verifica tu correo electrónico',
        fr: 'Vérifiez votre adresse e-mail',
        it: 'Verifica il tuo indirizzo email',
        zh: '验证您的邮箱地址',
        ja: 'メールアドレスを確認',
      );
  String get verifyEmailBody => _t(
        az: 'Davam etmək üçün aşağıdakı ünvana göndərdiyimiz təsdiq linkinə klikləyin, sonra aşağıdakı düyməyə basın.',
        tr: 'Devam edebilmek için aşağıdaki adrese gönderdiğimiz doğrulama bağlantısına tıklayın. Ardından aşağıdaki butonla devam edin.',
        en: 'Click the verification link we sent to the address below to continue, then tap the button below.',
        de: 'Klicke auf den Bestätigungslink, den wir an die folgende Adresse gesendet haben, und fahre dann fort.',
        ru: 'Перейдите по ссылке подтверждения, отправленной на указанный адрес, затем нажмите кнопку ниже.',
        es: 'Haz clic en el enlace de verificación enviado a la siguiente dirección y luego pulsa continuar.',
        fr: 'Cliquez sur le lien de vérification envoyé à l’adresse ci-dessous, puis continuez.',
        it: 'Clicca sul link di verifica inviato all’indirizzo qui sotto, poi premi continua.',
        zh: '请点击发送至下方邮箱的验证链接，然后点击下方按钮继续。',
        ja: '以下のアドレスに送信された確認リンクをクリックし、下のボタンで続行してください。',
      );
  String get verifyEmailContinue => _t(
        az: 'Təsdiqlədim, davam et',
        tr: 'Doğruladım, devam et',
        en: 'I verified, continue',
        de: 'Bestätigt, weiter',
        ru: 'Подтвердил, продолжить',
        es: 'Ya verifiqué, continuar',
        fr: 'C’est vérifié, continuer',
        it: 'Verificato, continua',
        zh: '我已验证，继续',
        ja: '確認完了、続行',
      );
  String get verifyEmailResend => _t(
        az: 'Yenidən göndər',
        tr: 'Tekrar gönder',
        en: 'Resend email',
        de: 'Erneut senden',
        ru: 'Отправить снова',
        es: 'Reenviar correo',
        fr: 'Renvoyer l’e-mail',
        it: 'Invia di nuovo',
        zh: '重新发送',
        ja: 'メールを再送',
      );
  String verifyEmailResendWait(int seconds) => '$verifyEmailResend (${seconds}s)';
  String get verifyEmailNotYet => _t(
        az: 'E-poçt hələ təsdiqlənməyib. Gələnlər və spam qovluğunu yoxlayın.',
        tr: 'E-posta henüz doğrulanmamış. Lütfen gelen kutunuzu ve spam klasörünü kontrol edin.',
        en: 'Email is not verified yet. Please check your inbox and spam folder.',
        de: 'E-Mail noch nicht bestätigt. Prüfe Posteingang und Spam-Ordner.',
        ru: 'Почта ещё не подтверждена. Проверьте входящие и папку «Спам».',
        es: 'El correo aún no está verificado. Revisa tu bandeja de entrada y spam.',
        fr: 'L’e-mail n’est pas encore vérifié. Vérifiez votre boîte de réception et les spams.',
        it: 'Email non ancora verificata. Controlla posta in arrivo e spam.',
        zh: '邮箱尚未验证，请检查收件箱和垃圾邮件。',
        ja: 'メールがまだ確認されていません。受信トレイと迷惑メールを確認してください。',
      );
  String get verifyEmailResent => _t(
        az: 'Təsdiq e-poçtu yenidən göndərildi.',
        tr: 'Doğrulama e-postası tekrar gönderildi.',
        en: 'Verification email resent.',
        de: 'Bestätigungs-E-Mail erneut gesendet.',
        ru: 'Письмо подтверждения отправлено повторно.',
        es: 'Correo de verificación reenviado.',
        fr: 'E-mail de vérification renvoyé.',
        it: 'Email di verifica inviata nuovamente.',
        zh: '验证邮件已重新发送。',
        ja: '確認メールを再送しました。',
      );

  // ---- Forgot Password ----
  String get forgotPassword => _t(
        az: 'Şifrəni unutdum',
        tr: 'Şifremi unuttum',
        en: 'Forgot password?',
        de: 'Passwort vergessen?',
        ru: 'Забыли пароль?',
        es: '¿Olvidaste tu contraseña?',
        fr: 'Mot de passe oublié ?',
        it: 'Password dimenticata?',
        zh: '忘记密码？',
        ja: 'パスワードを忘れた場合',
      );
  String get forgotPasswordTitle => _t(
        az: 'Şifrənin bərpası',
        tr: 'Şifre Sıfırlama',
        en: 'Reset Password',
        de: 'Passwort zurücksetzen',
        ru: 'Сброс пароля',
        es: 'Restablecer contraseña',
        fr: 'Réinitialiser le mot de passe',
        it: 'Reimposta password',
        zh: '重置密码',
        ja: 'パスワードをリセット',
      );
  String get forgotPasswordBody => _t(
        az: 'Hesabınıza bağlı e-poçt ünvanını daxil edin. Şifrə bərpa linkini göndərəcəyik.',
        tr: 'Hesabınıza kayıtlı e-posta adresini girin. Size şifre sıfırlama bağlantısı gönderelim.',
        en: 'Enter the email address associated with your account and we will send you a password reset link.',
        de: 'Gib deine Konto-E-Mail ein, und wir senden dir einen Link zum Zurücksetzen.',
        ru: 'Введите эл. почту вашего аккаунта, и мы отправим ссылку для сброса пароля.',
        es: 'Introduce el correo de tu cuenta y te enviaremos un enlace para restablecerla.',
        fr: 'Saisissez l’e-mail de votre compte pour recevoir un lien de réinitialisation.',
        it: 'Inserisci l’email del tuo account per ricevere il link di ripristino.',
        zh: '输入与您账户关联的邮箱，我们将发送密码重置链接。',
        ja: '登録済みのメールアドレスを入力してください。再設定リンクを送信します。',
      );
  String get sendResetLink => _t(
        az: 'Link göndər',
        tr: 'Bağlantı Gönder',
        en: 'Send Reset Link',
        de: 'Link senden',
        ru: 'Отправить ссылку',
        es: 'Enviar enlace',
        fr: 'Envoyer le lien',
        it: 'Invia link',
        zh: '发送重置链接',
        ja: 'リンクを送信',
      );
  String get resetEmailSent => _t(
        az: 'Şifrə bərpa linki e-poçt ünvanınıza göndərildi.',
        tr: 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.',
        en: 'Password reset link has been sent to your email.',
        de: 'Der Link zum Zurücksetzen wurde an deine E-Mail gesendet.',
        ru: 'Ссылка для сброса пароля отправлена на вашу почту.',
        es: 'El enlace de restablecimiento se ha enviado a tu correo.',
        fr: 'Le lien de réinitialisation a été envoyé à votre e-mail.',
        it: 'Il link di ripristino è stato inviato alla tua email.',
        zh: '密码重置链接已发送至您的邮箱。',
        ja: 'パスワード再設定リンクをメールに送信しました。',
      );

  // ---- Account Menu & Deletion ----
  String get accountMenuTooltip => _t(
        az: 'Hesab',
        tr: 'Hesap',
        en: 'Account',
        de: 'Konto',
        ru: 'Аккаунт',
        es: 'Cuenta',
        fr: 'Compte',
        it: 'Account',
        zh: '账户',
        ja: 'アカウント',
      );
  String get deleteAccount => _t(
        az: 'Hesabı sil',
        tr: 'Hesabı Sil',
        en: 'Delete Account',
        de: 'Konto löschen',
        ru: 'Удалить аккаунт',
        es: 'Eliminar cuenta',
        fr: 'Supprimer le compte',
        it: 'Elimina account',
        zh: '删除账户',
        ja: 'アカウントを削除',
      );
  String get deleteAccountStep1Title => _t(
        az: 'Hesab həmişəlik silinsin?',
        tr: 'Hesabı kalıcı olarak sil?',
        en: 'Delete account permanently?',
        de: 'Konto dauerhaft löschen?',
        ru: 'Удалить аккаунт навсегда?',
        es: '¿Eliminar cuenta permanentemente?',
        fr: 'Supprimer le compte définitivement ?',
        it: 'Eliminare definitivamente l’account?',
        zh: '永久删除账户？',
        ja: 'アカウントを完全に削除しますか？',
      );
  String deleteAccountStep1Body(String email) => _t(
        az: '$email hesabı və bu hesaba bağlı bütün söz, qrammatika və cümlə qeydləri həmişəlik silinəcək. Bu əməliyyat geri qaytarıla bilməz.',
        tr: '$email hesabı ve bu hesaba bağlı tüm kelime, gramer ve cümle kayıtları kalıcı olarak silinecektir. Bu işlem geri alınamaz.',
        en: 'The account $email and all saved words, grammar notes, and sentences will be permanently deleted. This action cannot be undone.',
        de: 'Das Konto $email sowie alle gespeicherten Einträge werden dauerhaft gelöscht. Dies kann nicht rückgängig gemacht werden.',
        ru: 'Аккаунт $email и все сохранённые записи будут удалены навсегда. Это действие необратимо.',
        es: 'La cuenta $email y todos tus registros guardados se eliminarán permanentemente. Esta acción no se puede deshacer.',
        fr: 'Le compte $email et toutes vos entrées enregistrées seront définitivement supprimés. Cette action est irréversible.',
        it: 'L’account $email e tutte le voci salvate verranno eliminati definitivamente. L’azione è irreversibile.',
        zh: '账户 $email 及其保存的所有词汇、语法和例句将被永久删除，且无法恢复。',
        ja: 'アカウント $email と保存されたすべての記録が完全に削除されます。元に戻せません。',
      );
  String get continueAction => _t(
        az: 'Davam et',
        tr: 'Devam Et',
        en: 'Continue',
        de: 'Weiter',
        ru: 'Продолжить',
        es: 'Continuar',
        fr: 'Continuer',
        it: 'Continua',
        zh: '继续',
        ja: '続行',
      );
  String get backAction => _t(
        az: 'Geri',
        tr: 'Geri',
        en: 'Back',
        de: 'Zurück',
        ru: 'Назад',
        es: 'Atrás',
        fr: 'Retour',
        it: 'Indietro',
        zh: '返回',
        ja: '戻る',
      );
  String get deleteAccountStep2Title => _t(
        az: 'Son təsdiq',
        tr: 'Son Onay',
        en: 'Final Confirmation',
        de: 'Letzte Bestätigung',
        ru: 'Окончательное подтверждение',
        es: 'Confirmación final',
        fr: 'Confirmation finale',
        it: 'Conferma finale',
        zh: '最终确认',
        ja: '最終確認',
      );
  String get deleteAccountStep2Body => _t(
        az: 'Bu əməliyyatdan sonra məlumatlarınız bərpa edilə bilməz. Davam etmək istədiyinizə əminsiniz?',
        tr: 'Bu işlemden sonra verileriniz kurtarılamaz. Devam etmek istediğinize emin misiniz?',
        en: 'Once deleted, your data cannot be recovered. Are you sure you want to proceed?',
        de: 'Nach dem Löschen können deine Daten nicht wiederhergestellt werden. Wirklich fortfahren?',
        ru: 'После удаления данные восстановить невозможно. Вы уверены?',
        es: 'Una vez eliminados, tus datos no se podrán recuperar. ¿Seguro que quieres continuar?',
        fr: 'Une fois supprimées, vos données ne pourront plus être récupérées. Continuer ?',
        it: 'Una volta eliminati, i dati non potranno essere recuperati. Vuoi continuare?',
        zh: '删除后数据将无法恢复，确定要继续吗？',
        ja: '削除後のデータは復元できません。本当に続行しますか？',
      );
  String get deleteAccountCheckboxLabel => _t(
        az: 'Bütün qeydlərimin və hesabımın həmişəlik silinəcəyini təsdiqləyirəm.',
        tr: 'Tüm kayıtlarımın ve hesabımın kalıcı olarak silineceğini onaylıyorum.',
        en: 'I understand that my account and all my entries will be permanently deleted.',
        de: 'Ich verstehe, dass mein Konto und alle Einträge dauerhaft gelöscht werden.',
        ru: 'Я понимаю, что аккаунт и все записи будут удалены навсегда.',
        es: 'Entiendo que mi cuenta y todos mis registros se eliminarán permanentemente.',
        fr: 'Je comprends que mon compte et toutes mes entrées seront supprimés définitivement.',
        it: 'Comprendo che il mio account e tutte le voci verranno eliminati definitivamente.',
        zh: '我了解我的账户和所有记录将被永久删除。',
        ja: 'アカウントとすべての記録が完全に削除されることを理解しました。',
      );
  String get deleteAccountPasswordLabel => _t(
        az: 'Təsdiqləmək üçün şifrənizi daxil edin',
        tr: 'Onaylamak için şifrenizi girin',
        en: 'Enter your password to confirm',
        de: 'Passwort zur Bestätigung eingeben',
        ru: 'Введите пароль для подтверждения',
        es: 'Introduce tu contraseña para confirmar',
        fr: 'Saisissez votre mot de passe pour confirmer',
        it: 'Inserisci la password per confermare',
        zh: '请输入密码以确认',
        ja: '確認のためパスワードを入力',
      );
  String get deleteAccountConfirmButton => _t(
        az: 'Hesabı həmişəlik sil',
        tr: 'Hesabı Kalıcı Olarak Sil',
        en: 'Permanently Delete Account',
        de: 'Konto dauerhaft löschen',
        ru: 'Удалить аккаунт навсегда',
        es: 'Eliminar cuenta definitivamente',
        fr: 'Supprimer définitivement',
        it: 'Elimina definitivamente',
        zh: '永久删除账户',
        ja: 'アカウントを完全削除',
      );
  String get deleteAccountSuccess => _t(
        az: 'Hesabınız və bütün məlumatlarınız həmişəlik silindi.',
        tr: 'Hesabınız ve tüm verileriniz kalıcı olarak silindi.',
        en: 'Your account and all data have been permanently deleted.',
        de: 'Dein Konto und alle Daten wurden dauerhaft gelöscht.',
        ru: 'Ваш аккаунт и все данные удалены навсегда.',
        es: 'Tu cuenta y todos tus datos han sido eliminados.',
        fr: 'Votre compte et toutes vos données ont été supprimés.',
        it: 'Il tuo account e tutti i dati sono stati eliminati.',
        zh: '您的账户及所有数据已永久删除。',
        ja: 'アカウントとすべてのデータが削除されました。',
      );
  String get deleteAccountError => _t(
        az: 'Hesab silinərkən xəta baş verdi. Yenidən cəhd edin.',
        tr: 'Hesap silinirken bir hata oluştu. Lütfen tekrar deneyin.',
        en: 'Failed to delete account. Please try again.',
        de: 'Konto konnte nicht gelöscht werden. Bitte erneut versuchen.',
        ru: 'Не удалось удалить аккаунт. Попробуйте ещё раз.',
        es: 'No se pudo eliminar la cuenta. Inténtalo de nuevo.',
        fr: 'Impossible de supprimer le compte. Veuillez réessayer.',
        it: 'Impossibile eliminare l’account. Riprova.',
        zh: '删除账户失败，请重试。',
        ja: 'アカウントの削除に失敗しました。もう一度お試しください。',
      );

  String syncErrorMessage(SyncErrorKind kind) {
    switch (kind) {
      case SyncErrorKind.authVerifyFailed:
        return _t(
          az: 'Sessiya statusu təsdiqlənə bilmədi.',
          tr: 'Oturum durumu doğrulanamadı.',
          en: 'Could not verify session status.',
          de: 'Sitzungsstatus konnte nicht überprüft werden.',
          ru: 'Не удалось проверить статус сессии.',
          es: 'No se pudo verificar el estado de la sesión.',
          fr: 'Impossible de vérifier l’état de la session.',
          it: 'Impossibile verificare lo stato della sessione.',
          zh: '无法验证会话状态。',
          ja: 'セッション状態を確認できませんでした。',
        );
      case SyncErrorKind.offlineCache:
        return _t(
          az: 'Məlumatlar sinxronizasiya olunmadı. Oflayn keş istifadə olunur.',
          tr: 'Veriler senkronize edilemedi. Çevrimdışı önbellek kullanılıyor.',
          en: 'Could not sync data. Using local offline cache.',
          de: 'Synchronisation fehlgeschlagen. Offline-Cache wird genutzt.',
          ru: 'Не удалось синхронизировать данные. Используется офлайн-кэш.',
          es: 'No se pudo sincronizar. Usando caché sin conexión.',
          fr: 'Synchronisation impossible. Cache hors ligne utilisé.',
          it: 'Sincronizzazione non riuscita. Uso della cache offline.',
          zh: '无法同步数据，正在使用本地离线缓存。',
          ja: '同期できませんでした。ローカルキャッシュを使用しています。',
        );
    }
  }

  String guestImportSkippedNotice(int count) => _t(
        az: '$count qonaq qeydi ölçü limitini aşdığı üçün köçürülmədi və cihazda qaldı.',
        tr: '$count misafir kaydı boyut sınırını aştığı için aktarılamadı ve cihazda saklandı.',
        en: '$count guest ${count == 1 ? 'entry' : 'entries'} exceeded size limits and stayed on this device.',
        de: '$count Gasteinträge überschritten das Größenlimit und blieben lokal gespeichert.',
        ru: 'Записи гостя ($count) превысили лимит размера и остались на устройстве.',
        es: '$count registros de invitado superaron el límite y permanecieron en este dispositivo.',
        fr: '$count entrées invité dépassaient la limite et sont restées sur cet appareil.',
        it: '$count voci ospite hanno superato il limite e sono rimaste sul dispositivo.',
        zh: '有 $count 条访客记录超出大小限制，已保留在当前设备。',
        ja: '$count 件のゲスト記録がサイズ上限を超えたため端末に保持されました。',
      );

  // ---- Top Bar & Navigation ----
  String get searchHintDesktop => _t(
        az: 'Söz, qeyd və ya teq axtar...',
        tr: 'Kelime, not veya etiket ara...',
        en: 'Search words, notes, or tags...',
        de: 'Wörter, Notizen oder Tags suchen...',
        ru: 'Поиск слов, заметок или тегов...',
        es: 'Buscar palabras, notas o etiquetas...',
        fr: 'Rechercher mots, notes ou tags...',
        it: 'Cerca parole, note o tag...',
        zh: '搜索词汇、笔记或标签...',
        ja: '単語・メモ・タグを検索...',
      );
  String get searchHintMobile => searchHintDesktop;
  String get clearSearchTooltip => _t(
        az: 'Axtarışı təmizlə',
        tr: 'Aramayı temizle',
        en: 'Clear search',
        de: 'Suche löschen',
        ru: 'Очистить поиск',
        es: 'Limpiar búsqueda',
        fr: 'Effacer la recherche',
        it: 'Cancella ricerca',
        zh: '清除搜索',
        ja: '検索をクリア',
      );
  String get dateFilterTooltip => _t(
        az: 'Tarix filtri',
        tr: 'Tarih filtresi',
        en: 'Date filter',
        de: 'Datumsfilter',
        ru: 'Фильтр по дате',
        es: 'Filtro de fecha',
        fr: 'Filtre de date',
        it: 'Filtro data',
        zh: '日期筛选',
        ja: '日付フィルター',
      );
  String get dateRangeMenuLabel => _t(
        az: 'Tarix aralığı seç',
        tr: 'Tarih Aralığı Seç',
        en: 'Select Date Range',
        de: 'Zeitraum wählen',
        ru: 'Выбрать период',
        es: 'Elegir rango de fechas',
        fr: 'Choisir une période',
        it: 'Seleziona periodo',
        zh: '选择日期范围',
        ja: '日付範囲を選択',
      );
  String get lightThemeTooltip => _t(
        az: 'İşıqlı mövzu',
        tr: 'Aydınlık tema',
        en: 'Light theme',
        de: 'Helles Design',
        ru: 'Светлая тема',
        es: 'Tema claro',
        fr: 'Thème clair',
        it: 'Tema chiaro',
        zh: '浅色主题',
        ja: 'ライトテーマ',
      );
  String get darkThemeTooltip => _t(
        az: 'Qaranlıq mövzu',
        tr: 'Koyu tema',
        en: 'Dark theme',
        de: 'Dunkles Design',
        ru: 'Тёмная тема',
        es: 'Tema oscuro',
        fr: 'Thème sombre',
        it: 'Tema scuro',
        zh: '深色主题',
        ja: 'ダークテーマ',
      );
  String get signOutTooltip => _t(
        az: 'Çıxış',
        tr: 'Çıkış yap',
        en: 'Sign out',
        de: 'Abmelden',
        ru: 'Выйти',
        es: 'Cerrar sesión',
        fr: 'Déconnexion',
        it: 'Esci',
        zh: '退出登录',
        ja: 'ログアウト',
      );
  String get exitGuestTooltip => _t(
        az: 'Qonaq rejimindən çıx',
        tr: 'Misafir modundan çık',
        en: 'Exit guest mode',
        de: 'Gastmodus verlassen',
        ru: 'Выйти из гостевого режима',
        es: 'Salir del modo invitado',
        fr: 'Quitter le mode invité',
        it: 'Esci dalla modalità ospite',
        zh: '退出访客模式',
        ja: 'ゲストモードを終了',
      );
  String get newButton => _t(
        az: 'Yeni',
        tr: 'Yeni',
        en: 'New',
        de: 'Neu',
        ru: 'Новая',
        es: 'Nuevo',
        fr: 'Nouveau',
        it: 'Nuovo',
        zh: '新建',
        ja: '新規',
      );
  String get addNewEntryTooltip => _t(
        az: 'Yeni qeyd əlavə et',
        tr: 'Yeni kayıt ekle',
        en: 'Add new entry',
        de: 'Neuen Eintrag hinzufügen',
        ru: 'Добавить запись',
        es: 'Añadir registro',
        fr: 'Ajouter une entrée',
        it: 'Aggiungi voce',
        zh: '添加新记录',
        ja: '新しい記録を追加',
      );

  // ---- Filters & Empty State ----
  String get all => _t(
        az: 'Hamısı',
        tr: 'Tümü',
        en: 'All',
        de: 'Alle',
        ru: 'Все',
        es: 'Todos',
        fr: 'Tous',
        it: 'Tutti',
        zh: '全部',
        ja: 'すべて',
      );
  String get clear => _t(
        az: 'Təmizlə',
        tr: 'Temizle',
        en: 'Clear',
        de: 'Leeren',
        ru: 'Сбросить',
        es: 'Limpiar',
        fr: 'Effacer',
        it: 'Cancella',
        zh: '清除',
        ja: 'クリア',
      );
  String get clearFilters => _t(
        az: 'Filtrləri təmizlə',
        tr: 'Filtreleri Temizle',
        en: 'Clear Filters',
        de: 'Filter zurücksetzen',
        ru: 'Сбросить фильтры',
        es: 'Limpiar filtros',
        fr: 'Effacer les filtres',
        it: 'Cancella filtri',
        zh: '清除筛选',
        ja: 'フィルターをクリア',
      );
  String resultsCount(int count) => _t(
        az: '$count nəticə',
        tr: '$count sonuç',
        en: '$count ${count == 1 ? 'result' : 'results'}',
        de: '$count ${count == 1 ? 'Ergebnis' : 'Ergebnisse'}',
        ru: '$count найд.',
        es: '$count ${count == 1 ? 'resultado' : 'resultados'}',
        fr: '$count ${count == 1 ? 'résultat' : 'résultats'}',
        it: '$count ${count == 1 ? 'risultato' : 'risultati'}',
        zh: '$count 条结果',
        ja: '$count 件',
      );
  String entriesCount(int count) => _t(
        az: '$count qeyd',
        tr: '$count kayıt',
        en: '$count ${count == 1 ? 'entry' : 'entries'}',
        de: '$count ${count == 1 ? 'Eintrag' : 'Einträge'}',
        ru: '$count зап.',
        es: '$count ${count == 1 ? 'registro' : 'registros'}',
        fr: '$count ${count == 1 ? 'entrée' : 'entrées'}',
        it: '$count ${count == 1 ? 'voce' : 'voci'}',
        zh: '$count 条记录',
        ja: '$count 件',
      );
  String get noMatchingEntriesTitle => _t(
        az: 'Uyğun qeyd tapılmadı',
        tr: 'Eşleşen kayıt bulunamadı',
        en: 'No matching entries',
        de: 'Keine passenden Einträge',
        ru: 'Совпадений не найдено',
        es: 'No hay resultados',
        fr: 'Aucune entrée correspondante',
        it: 'Nessuna voce trovata',
        zh: '未找到匹配记录',
        ja: '一致する記録がありません',
      );
  String get noMatchingEntriesBody => _t(
        az: 'Bütün qeydləri görmək üçün axtarış mətnini və ya aktiv tarix/teq filtrlərini təmizləyin.',
        tr: 'Arama metnini veya aktif tarih/etiket filtrelerini temizleyerek tüm kayıtları görebilirsiniz.',
        en: 'Clear your search query or active date/tag filters to see all entries.',
        de: 'Setze Suche oder aktive Datums-/Tag-Filter zurück, um alle Einträge zu sehen.',
        ru: 'Очистите поиск или активные фильтры по дате и тегам, чтобы увидеть все записи.',
        es: 'Limpia la búsqueda o los filtros activos para ver todos los registros.',
        fr: 'Effacez la recherche ou les filtres actifs pour voir toutes les entrées.',
        it: 'Cancella la ricerca o i filtri attivi per vedere tutte le voci.',
        zh: '清除搜索词或日期/标签筛选即可查看全部记录。',
        ja: '検索語や日付・タグのフィルターを解除するとすべて表示されます。',
      );
  String emptyCategoryTitle(String type) => _t(
        az: 'Hələ ${categoryNounLower(type)} əlavə edilməyib',
        tr: 'Henüz ${categoryNounLower(type)} eklenmemiş',
        en: 'No ${categoryPlural(type).toLowerCase()} yet',
        de: 'Noch keine ${categoryPlural(type)}',
        ru: 'Здесь пока нет записей',
        es: 'Aún no hay ${categoryPlural(type).toLowerCase()}',
        fr: 'Aucun contenu dans ${categoryPlural(type)}',
        it: 'Ancora nessuna voce in ${categoryPlural(type)}',
        zh: '暂无${categoryPlural(type)}记录',
        ja: 'まだ${categoryPlural(type)}がありません',
      );
  String emptyCategoryBody(String type) => _t(
        az: 'Dəftərinizi yaratmağa başlamaq üçün yeni bir ${categoryNounLower(type)} əlavə edin.',
        tr: 'Yeni bir ${categoryNounLower(type)} ekleyerek defterinizi oluşturmaya başlayın.',
        en: 'Start building your notebook by adding your first ${categoryNounLower(type)}.',
        de: 'Beginne dein Notizbuch mit deinem ersten Eintrag.',
        ru: 'Начните вести блокнот, добавив первую запись.',
        es: 'Empieza tu cuaderno añadiendo tu primera entrada.',
        fr: 'Commencez votre carnet en ajoutant votre première entrée.',
        it: 'Inizia il tuo quaderno aggiungendo la prima voce.',
        zh: '添加你的第一条${categoryNounLower(type)}，开始整理笔记本。',
        ja: '最初の${categoryNounLower(type)}を追加してノートを始めましょう。',
      );
  String get addFirstEntry => _t(
        az: 'İlk qeydi əlavə et',
        tr: 'İlk Kaydı Ekle',
        en: 'Add First Entry',
        de: 'Ersten Eintrag hinzufügen',
        ru: 'Добавить первую запись',
        es: 'Añadir primer registro',
        fr: 'Ajouter la première entrée',
        it: 'Aggiungi prima voce',
        zh: '添加第一条记录',
        ja: '最初の記録を追加',
      );

  // ---- Cards & Actions ----
  String get showLess => _t(
        az: 'Daha az göstər',
        tr: 'Daha az göster',
        en: 'Show less',
        de: 'Weniger anzeigen',
        ru: 'Свернуть',
        es: 'Ver menos',
        fr: 'Voir moins',
        it: 'Mostra meno',
        zh: '收起',
        ja: '折りたたむ',
      );
  String get readMore => _t(
        az: 'Davamını oxu',
        tr: 'Devamını oku',
        en: 'Read more',
        de: 'Mehr lesen',
        ru: 'Читать далее',
        es: 'Leer más',
        fr: 'Lire plus',
        it: 'Leggi tutto',
        zh: '展开',
        ja: '続きを読む',
      );
  String get copy => _t(
        az: 'Kopyala',
        tr: 'Kopyala',
        en: 'Copy',
        de: 'Kopieren',
        ru: 'Копировать',
        es: 'Copiar',
        fr: 'Copier',
        it: 'Copia',
        zh: '复制',
        ja: 'コピー',
      );
  String get edit => _t(
        az: 'Redaktə et',
        tr: 'Düzenle',
        en: 'Edit',
        de: 'Bearbeiten',
        ru: 'Изменить',
        es: 'Editar',
        fr: 'Modifier',
        it: 'Modifica',
        zh: '编辑',
        ja: '編集',
      );
  String get delete => _t(
        az: 'Sil',
        tr: 'Sil',
        en: 'Delete',
        de: 'Löschen',
        ru: 'Удалить',
        es: 'Eliminar',
        fr: 'Supprimer',
        it: 'Elimina',
        zh: '删除',
        ja: '削除',
      );
  String get cancel => _t(
        az: 'Ləğv et',
        tr: 'Vazgeç',
        en: 'Cancel',
        de: 'Abbrechen',
        ru: 'Отмена',
        es: 'Cancelar',
        fr: 'Annuler',
        it: 'Annulla',
        zh: '取消',
        ja: 'キャンセル',
      );
  String get close => _t(
        az: 'Bağla',
        tr: 'Kapat',
        en: 'Close',
        de: 'Schließen',
        ru: 'Закрыть',
        es: 'Cerrar',
        fr: 'Fermer',
        it: 'Chiudi',
        zh: '关闭',
        ja: '閉じる',
      );

  // ---- Snackbars & Confirm Dialogs ----
  String get entryAdded => _t(
        az: 'Qeyd əlavə edildi',
        tr: 'Kayıt eklendi',
        en: 'Entry added',
        de: 'Eintrag hinzugefügt',
        ru: 'Запись добавлена',
        es: 'Registro añadido',
        fr: 'Entrée ajoutée',
        it: 'Voce aggiunta',
        zh: '已添加记录',
        ja: '記録を追加しました',
      );
  String get entryUpdated => _t(
        az: 'Qeyd yeniləndi',
        tr: 'Kayıt güncellendi',
        en: 'Entry updated',
        de: 'Eintrag aktualisiert',
        ru: 'Запись обновлена',
        es: 'Registro actualizado',
        fr: 'Entrée mise à jour',
        it: 'Voce aggiornata',
        zh: '已更新记录',
        ja: '記録を更新しました',
      );
  String get entryDeleted => _t(
        az: 'Qeyd silindi',
        tr: 'Kayıt silindi',
        en: 'Entry deleted',
        de: 'Eintrag gelöscht',
        ru: 'Запись удалена',
        es: 'Registro eliminado',
        fr: 'Entrée supprimée',
        it: 'Voce eliminata',
        zh: '已删除记录',
        ja: '記録を削除しました',
      );
  String get copiedToClipboard => _t(
        az: 'Kopyalandı',
        tr: 'Panoya kopyalandı',
        en: 'Copied to clipboard',
        de: 'In die Zwischenablage kopiert',
        ru: 'Скопировано',
        es: 'Copiado al portapapeles',
        fr: 'Copié dans le presse-papiers',
        it: 'Copiato negli appunti',
        zh: '已复制到剪贴板',
        ja: 'コピーしました',
      );
  String get deleteError => _t(
        az: 'Silinərkən xəta baş verdi.',
        tr: 'Silinirken bir hata oluştu.',
        en: 'Failed to delete entry.',
        de: 'Löschen fehlgeschlagen.',
        ru: 'Не удалось удалить.',
        es: 'No se pudo eliminar.',
        fr: 'Échec de la suppression.',
        it: 'Eliminazione non riuscita.',
        zh: '删除失败。',
        ja: '削除に失敗しました。',
      );
  String get signOutError => _t(
        az: 'Çıxış zamanı xəta baş verdi.',
        tr: 'Çıkış yapılırken bir hata oluştu.',
        en: 'Failed to sign out.',
        de: 'Abmeldung fehlgeschlagen.',
        ru: 'Не удалось выйти.',
        es: 'Error al cerrar sesión.',
        fr: 'Échec de la déconnexion.',
        it: 'Errore durante l’uscita.',
        zh: '退出登录失败。',
        ja: 'ログアウトに失敗しました。',
      );

  String get deleteDialogTitle => _t(
        az: 'Qeyd silinsin?',
        tr: 'Kaydı sil?',
        en: 'Delete entry?',
        de: 'Eintrag löschen?',
        ru: 'Удалить запись?',
        es: '¿Eliminar registro?',
        fr: 'Supprimer l’entrée ?',
        it: 'Eliminare la voce?',
        zh: '删除这条记录？',
        ja: '記録を削除しますか？',
      );
  String deleteDialogBody(String mainText) => _t(
        az: '“$mainText” həmişəlik silinəcək.',
        tr: '“$mainText” kalıcı olarak silinecek.',
        en: '“$mainText” will be permanently deleted.',
        de: '„$mainText“ wird dauerhaft gelöscht.',
        ru: '«$mainText» будет удалено навсегда.',
        es: '«$mainText» se eliminará permanentemente.',
        fr: '« $mainText » sera définitivement supprimé.',
        it: '“$mainText” verrà eliminato definitivamente.',
        zh: '“$mainText”将被永久删除。',
        ja: '「$mainText」を完全に削除します。',
      );

  String get signOutDialogTitle => _t(
        az: 'Hesabdan çıxılsın?',
        tr: 'Oturumu kapat?',
        en: 'Sign out?',
        de: 'Abmelden?',
        ru: 'Выйти из аккаунта?',
        es: '¿Cerrar sesión?',
        fr: 'Se déconnecter ?',
        it: 'Uscire dall’account?',
        zh: '退出登录？',
        ja: 'ログアウトしますか？',
      );
  String get signOutDialogBody => _t(
        az: 'Hesabınızdan çıxış ediləcək. İstədiyiniz vaxt yenidən daxil ola bilərsiniz.',
        tr: 'Hesabınızdan çıkış yapılacak. İstediğiniz zaman tekrar giriş yapabilirsiniz.',
        en: 'You will be signed out of your account. You can sign back in anytime.',
        de: 'Du wirst abgemeldet und kannst dich jederzeit wieder anmelden.',
        ru: 'Вы выйдете из аккаунта и сможете войти снова в любое время.',
        es: 'Cerrarás sesión en tu cuenta. Podrás volver a entrar cuando quieras.',
        fr: 'Vous serez déconnecté et pourrez vous reconnecter à tout moment.',
        it: 'Uscirai dal tuo account. Potrai accedere di nuovo quando vuoi.',
        zh: '您将退出当前账户，随时可以重新登录。',
        ja: 'アカウントからログアウトします。いつでも再ログインできます。',
      );
  String get signOutConfirm => signOutTooltip;

  String get exitGuestDialogTitle => _t(
        az: 'Qonaq rejimindən çıxılsın?',
        tr: 'Misafir modundan çık?',
        en: 'Leave guest mode?',
        de: 'Gastmodus verlassen?',
        ru: 'Выйти из гостевого режима?',
        es: '¿Salir del modo invitado?',
        fr: 'Quitter le mode invité ?',
        it: 'Uscire dalla modalità ospite?',
        zh: '退出访客模式？',
        ja: 'ゲストモードを終了しますか？',
      );
  String get exitGuestDialogBody => _t(
        az: 'Giriş ekranına qayıdacaqsınız. Qonaq qeydləriniz bu cihazda saxlanmağa davam edəcək.',
        tr: 'Giriş ekranına döneceksiniz. Misafir kayıtlarınız bu cihazda saklanmaya devam eder.',
        en: 'You will return to the sign-in screen. Your guest entries will remain saved on this device.',
        de: 'Du kehrst zum Login zurück. Deine Gasteinträge bleiben auf diesem Gerät gespeichert.',
        ru: 'Вы вернётесь на экран входа. Гостевые записи останутся на этом устройстве.',
        es: 'Volverás al inicio de sesión. Tus registros de invitado seguirán guardados en este dispositivo.',
        fr: 'Vous reviendrez à l’écran de connexion. Vos entrées invité resteront sur cet appareil.',
        it: 'Tornerai alla schermata di accesso. Le voci ospite resteranno salvate sul dispositivo.',
        zh: '您将返回登录页，访客记录仍会保存在当前设备上。',
        ja: 'ログイン画面に戻ります。ゲストの記録はこの端末に保存されたままです。',
      );
  String get exitGuestConfirm => _t(
        az: 'Çıxış',
        tr: 'Çıkış Yap',
        en: 'Leave',
        de: 'Verlassen',
        ru: 'Выйти',
        es: 'Salir',
        fr: 'Quitter',
        it: 'Esci',
        zh: '退出',
        ja: '終了',
      );

  // ---- Dates & Stepper ----
  String get allDays => _t(
        az: 'Bütün günlər',
        tr: 'Tüm günler',
        en: 'All days',
        de: 'Alle Tage',
        ru: 'Все дни',
        es: 'Todos los días',
        fr: 'Tous les jours',
        it: 'Tutti i giorni',
        zh: '全部日期',
        ja: 'すべての日',
      );
  String get today => _t(
        az: 'Bu gün',
        tr: 'Bugün',
        en: 'Today',
        de: 'Heute',
        ru: 'Сегодня',
        es: 'Hoy',
        fr: 'Aujourd’hui',
        it: 'Oggi',
        zh: '今天',
        ja: '今日',
      );
  String get yesterday => _t(
        az: 'Dünən',
        tr: 'Dün',
        en: 'Yesterday',
        de: 'Gestern',
        ru: 'Вчера',
        es: 'Ayer',
        fr: 'Hier',
        it: 'Ieri',
        zh: '昨天',
        ja: '昨日',
      );
  String get previousDay => _t(
        az: 'Əvvəlki gün',
        tr: 'Önceki gün',
        en: 'Previous day',
        de: 'Vorheriger Tag',
        ru: 'Предыдущий день',
        es: 'Día anterior',
        fr: 'Jour précédent',
        it: 'Giorno precedente',
        zh: '前一天',
        ja: '前の日',
      );
  String get nextDay => _t(
        az: 'Növbəti gün',
        tr: 'Sonraki gün',
        en: 'Next day',
        de: 'Nächster Tag',
        ru: 'Следующий день',
        es: 'Día siguiente',
        fr: 'Jour suivant',
        it: 'Giorno successivo',
        zh: '后一天',
        ja: '次の日',
      );

  static const List<String> _azShortMonths = [
    'Yan', 'Fev', 'Mar', 'Apr', 'May', 'İyn',
    'İyl', 'Avq', 'Sen', 'Okt', 'Noy', 'Dek',
  ];

  static final Map<String, DateFormat> _dateFormatCache = <String, DateFormat>{};

  static DateFormat _cachedDateFormat(String pattern, String intlLocale) {
    final key = '$pattern|$intlLocale';
    return _dateFormatCache.putIfAbsent(
      key,
      () => DateFormat(pattern, intlLocale),
    );
  }

  String formatShortDate(DateTime date) {
    if (locale == AppLocale.az) {
      return '${date.day} ${_azShortMonths[date.month - 1]}';
    }
    if (locale == AppLocale.zh || locale == AppLocale.ja) {
      return '${date.month}月${date.day}日';
    }
    return _cachedDateFormat('d MMM', intlLocale).format(date);
  }

  String formatFullDate(DateTime date) {
    if (locale == AppLocale.az) {
      return '${date.day} ${_azShortMonths[date.month - 1]} ${date.year}';
    }
    if (locale == AppLocale.zh || locale == AppLocale.ja) {
      return '${date.year}年${date.month}月${date.day}日';
    }
    return _cachedDateFormat('d MMM yyyy', intlLocale).format(date);
  }

  String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final t = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(date.year, date.month, date.day);
    if (entryDay == t) return today;
    if (entryDay == t.subtract(const Duration(days: 1))) return yesterday;
    if (date.year == now.year) return formatShortDate(date);
    return formatFullDate(date);
  }

  String dateOnOrBefore(String formatted) => _t(
        az: '$formatted və əvvəli',
        tr: '$formatted ve öncesi',
        en: 'On or before $formatted',
        de: 'Bis $formatted',
        ru: 'До $formatted',
        es: 'Hasta $formatted',
        fr: 'Jusqu’au $formatted',
        it: 'Fino al $formatted',
        zh: '$formatted 及之前',
        ja: '$formatted以前',
      );
  String dateOnOrAfter(String formatted) => _t(
        az: '$formatted və sonrası',
        tr: '$formatted ve sonrası',
        en: 'On or after $formatted',
        de: 'Ab $formatted',
        ru: 'С $formatted',
        es: 'Desde $formatted',
        fr: 'Depuis le $formatted',
        it: 'Dal $formatted',
        zh: '$formatted 及之后',
        ja: '$formatted以降',
      );

  // ---- Date Filter Dialog ----
  String get dateFilterTitle => dateFilterTooltip;
  String get singleDate => _t(
        az: 'Tək tarix',
        tr: 'Tek Tarih',
        en: 'Single Date',
        de: 'Einzeldatum',
        ru: 'Одна дата',
        es: 'Fecha única',
        fr: 'Date unique',
        it: 'Data singola',
        zh: '单个日期',
        ja: '単一日付',
      );
  String get dateRange => _t(
        az: 'Tarix aralığı',
        tr: 'Tarih Aralığı',
        en: 'Date Range',
        de: 'Zeitraum',
        ru: 'Диапазон дат',
        es: 'Rango de fechas',
        fr: 'Plage de dates',
        it: 'Intervallo',
        zh: '日期范围',
        ja: '日付範囲',
      );
  String get comparison => _t(
        az: 'Müqayisə',
        tr: 'Karşılaştırma',
        en: 'Comparison',
        de: 'Vergleich',
        ru: 'Условие',
        es: 'Comparación',
        fr: 'Comparaison',
        it: 'Confronto',
        zh: '筛选方式',
        ja: '条件',
      );
  String get onlyThisDay => _t(
        az: 'Yalnız bu gün',
        tr: 'Sadece bu gün',
        en: 'Only this day',
        de: 'Nur dieser Tag',
        ru: 'Только этот день',
        es: 'Solo este día',
        fr: 'Ce jour uniquement',
        it: 'Solo questo giorno',
        zh: '仅当天',
        ja: 'この日のみ',
      );
  String get thisDayAndBefore => _t(
        az: 'Bu gün və əvvəli',
        tr: 'Bu gün ve öncesi',
        en: 'This day & before',
        de: 'Bis zu diesem Tag',
        ru: 'Этот день и ранее',
        es: 'Este día y antes',
        fr: 'Ce jour et avant',
        it: 'Questo giorno e prima',
        zh: '当天及之前',
        ja: 'この日以前',
      );
  String get thisDayAndAfter => _t(
        az: 'Bu gün və sonrası',
        tr: 'Bu gün ve sonrası',
        en: 'This day & after',
        de: 'Ab diesem Tag',
        ru: 'Этот день и позже',
        es: 'Este día y después',
        fr: 'Ce jour et après',
        it: 'Questo giorno e dopo',
        zh: '当天及之后',
        ja: 'この日以降',
      );
  String get rangeDescription => _t(
        az: 'İki tarix arasındakı qeydləri göstər',
        tr: 'İki tarih arasındaki kayıtları listele',
        en: 'List entries between two dates',
        de: 'Einträge zwischen zwei Daten anzeigen',
        ru: 'Показать записи между двумя датами',
        es: 'Mostrar registros entre dos fechas',
        fr: 'Afficher les entrées entre deux dates',
        it: 'Mostra le voci tra due date',
        zh: '列出两个日期之间的记录',
        ja: '2つの日付の間の記録を表示',
      );
  String get startDate => _t(
        az: 'Başlanğıc',
        tr: 'Başlangıç',
        en: 'Start',
        de: 'Start',
        ru: 'Начало',
        es: 'Inicio',
        fr: 'Début',
        it: 'Inizio',
        zh: '开始日期',
        ja: '開始日',
      );
  String get endDate => _t(
        az: 'Bitiş',
        tr: 'Bitiş',
        en: 'End',
        de: 'Ende',
        ru: 'Конец',
        es: 'Fin',
        fr: 'Fin',
        it: 'Fine',
        zh: '结束日期',
        ja: '終了日',
      );
  String get selectDatePlaceholder => _t(
        az: 'Seçin',
        tr: 'Seçin',
        en: 'Select',
        de: 'Wählen',
        ru: 'Выбрать',
        es: 'Elegir',
        fr: 'Choisir',
        it: 'Seleziona',
        zh: '选择',
        ja: '選択',
      );
  String get clearDateFilter => _t(
        az: 'Filtri təmizlə',
        tr: 'Filtreyi Temizle',
        en: 'Clear Filter',
        de: 'Filter löschen',
        ru: 'Сбросить фильтр',
        es: 'Quitar filtro',
        fr: 'Effacer le filtre',
        it: 'Rimuovi filtro',
        zh: '清除筛选',
        ja: 'フィルターを解除',
      );
  String get applyRange => _t(
        az: 'Aralığı tətbiq et',
        tr: 'Aralığı Uygula',
        en: 'Apply Range',
        de: 'Zeitraum anwenden',
        ru: 'Применить',
        es: 'Aplicar rango',
        fr: 'Appliquer',
        it: 'Applica intervallo',
        zh: '应用范围',
        ja: '範囲を適用',
      );
  String get apply => _t(
        az: 'Tətbiq et',
        tr: 'Uygula',
        en: 'Apply',
        de: 'Anwenden',
        ru: 'Применить',
        es: 'Aplicar',
        fr: 'Appliquer',
        it: 'Applica',
        zh: '应用',
        ja: '適用',
      );

  // ---- Entry Editor ----
  String get newEntryTitle => _t(
        az: 'Yeni qeyd',
        tr: 'Yeni Kayıt',
        en: 'New Entry',
        de: 'Neuer Eintrag',
        ru: 'Новая запись',
        es: 'Nuevo registro',
        fr: 'Nouvelle entrée',
        it: 'Nuova voce',
        zh: '新建记录',
        ja: '新しい記録',
      );
  String get editEntryTitle => _t(
        az: 'Qeydi redaktə et',
        tr: 'Kaydı Düzenle',
        en: 'Edit Entry',
        de: 'Eintrag bearbeiten',
        ru: 'Редактировать запись',
        es: 'Editar registro',
        fr: 'Modifier l’entrée',
        it: 'Modifica voce',
        zh: '编辑记录',
        ja: '記録を編集',
      );
  String get optionalLabel => _t(
        az: 'istəyə bağlı',
        tr: 'isteğe bağlı',
        en: 'optional',
        de: 'optional',
        ru: 'необязательно',
        es: 'opcional',
        fr: 'facultatif',
        it: 'facoltativo',
        zh: '可选',
        ja: '任意',
      );
  String get tagsLabel => _t(
        az: 'Teqlər',
        tr: 'Etiketler',
        en: 'Tags',
        de: 'Tags',
        ru: 'Теги',
        es: 'Etiquetas',
        fr: 'Tags',
        it: 'Tag',
        zh: '标签',
        ja: 'タグ',
      );
  String get tagsInputHint => _t(
        az: 'Teq yazın (boşluq, vergül və ya Enter)',
        tr: 'Etiket yazın (boşluk, virgül veya enter)',
        en: 'Type a tag (space, comma, or enter)',
        de: 'Tag eingeben (Leerzeichen, Komma oder Enter)',
        ru: 'Введите тег (пробел, запятая или Enter)',
        es: 'Escribe una etiqueta (espacio, coma o Enter)',
        fr: 'Tapez un tag (espace, virgule ou Entrée)',
        it: 'Scrivi un tag (spazio, virgola o Invio)',
        zh: '输入标签（空格、逗号或回车确认）',
        ja: 'タグを入力（スペース・カンマ・Enter）',
      );
  String get addTagTooltip => _t(
        az: 'Teq əlavə et',
        tr: 'Etiket Ekle',
        en: 'Add Tag',
        de: 'Tag hinzufügen',
        ru: 'Добавить тег',
        es: 'Añadir etiqueta',
        fr: 'Ajouter un tag',
        it: 'Aggiungi tag',
        zh: '添加标签',
        ja: 'タグを追加',
      );
  String get editorCancel => cancel;
  String get save => _t(
        az: 'Yadda saxla',
        tr: 'Kaydet',
        en: 'Save',
        de: 'Speichern',
        ru: 'Сохранить',
        es: 'Guardar',
        fr: 'Enregistrer',
        it: 'Salva',
        zh: '保存',
        ja: '保存',
      );
  String get update => _t(
        az: 'Yenilə',
        tr: 'Güncelle',
        en: 'Update',
        de: 'Aktualisieren',
        ru: 'Обновить',
        es: 'Actualizar',
        fr: 'Mettre à jour',
        it: 'Aggiorna',
        zh: '更新',
        ja: '更新',
      );
  String get errMainFieldEmpty => _t(
        az: 'Zəhmət olmasa əsas sahəni boş qoymayın.',
        tr: 'Lütfen ana alanı boş bırakmayın.',
        en: 'Please fill in the main field.',
        de: 'Bitte fülle das Hauptfeld aus.',
        ru: 'Пожалуйста, заполните основное поле.',
        es: 'Por favor, completa el campo principal.',
        fr: 'Veuillez remplir le champ principal.',
        it: 'Compila il campo principale.',
        zh: '请填写主要内容。',
        ja: 'メイン項目を入力してください。',
      );
  String errMainTextTooLong(int max) => _t(
        az: 'Əsas sahə ən çoxu $max simvol ola bilər.',
        tr: 'Ana alan en fazla $max karakter olabilir.',
        en: 'Main field can be at most $max characters.',
        de: 'Maximal $max Zeichen erlaubt.',
        ru: 'Максимум $max символов.',
        es: 'Máximo $max caracteres.',
        fr: 'Maximum $max caractères.',
        it: 'Massimo $max caratteri.',
        zh: '最多输入 $max 个字符。',
        ja: '最大 $max 文字まで入力できます。',
      );
  String errSubTextTooLong(int max) => _t(
        az: 'İzah sahəsi ən çoxu $max simvol ola bilər.',
        tr: 'Açıklama alanı en fazla $max karakter olabilir.',
        en: 'Notes field can be at most $max characters.',
        de: 'Notizfeld darf höchstens $max Zeichen lang sein.',
        ru: 'Поле заметок: не более $max символов.',
        es: 'Las notas pueden tener como máximo $max caracteres.',
        fr: 'Les notes ne peuvent dépasser $max caractères.',
        it: 'Le note possono contenere al massimo $max caratteri.',
        zh: '说明内容最多 $max 个字符。',
        ja: 'メモは最大 $max 文字までです。',
      );
  String errTooManyTags(int max) => _t(
        az: 'Ən çoxu $max teq əlavə etmək olar.',
        tr: 'En fazla $max etiket eklenebilir.',
        en: 'You can add at most $max tags.',
        de: 'Maximal $max Tags erlaubt.',
        ru: 'Можно добавить не более $max тегов.',
        es: 'Puedes añadir como máximo $max etiquetas.',
        fr: 'Vous pouvez ajouter au maximum $max tags.',
        it: 'Puoi aggiungere al massimo $max tag.',
        zh: '最多添加 $max 个标签。',
        ja: 'タグは最大 $max 個まで追加できます。',
      );
  String get errSaveFailed => _t(
        az: 'Yadda saxlanarkən xəta baş verdi.',
        tr: 'Kaydedilirken bir hata oluştu.',
        en: 'Failed to save entry.',
        de: 'Speichern fehlgeschlagen.',
        ru: 'Не удалось сохранить.',
        es: 'Error al guardar.',
        fr: 'Échec de l’enregistrement.',
        it: 'Salvataggio non riuscito.',
        zh: '保存失败。',
        ja: '保存に失敗しました。',
      );

  String editorMainLabel(String category) {
    switch (category) {
      case 'grammar':
        return _t(
          az: 'Mövzu / Qayda başlığı',
          tr: 'Konu / Kural Başlığı',
          en: 'Topic / Rule Title',
          de: 'Thema / Regel',
          ru: 'Тема / Правило',
          es: 'Tema / Regla',
          fr: 'Sujet / Règle',
          it: 'Argomento / Regola',
          zh: '语法主题 / 规则',
          ja: '文法トピック・ルール',
        );
      case 'sentence':
        return _t(
          az: 'Nümunə cümlə',
          tr: 'Örnek Cümle',
          en: 'Example Sentence',
          de: 'Beispielsatz',
          ru: 'Пример предложения',
          es: 'Frase de ejemplo',
          fr: 'Phrase d’exemple',
          it: 'Frase di esempio',
          zh: '例句',
          ja: '例文',
        );
      default:
        return categorySingular('word');
    }
  }

  String editorMainHint(String lang, String category) {
    final prefix = _t(
      az: 'Məs: ',
      tr: 'Örn: ',
      en: 'e.g. ',
      de: 'z. B. ',
      ru: 'Напр.: ',
      es: 'Ej.: ',
      fr: 'Ex. : ',
      it: 'Es.: ',
      zh: '例：',
      ja: '例：',
    );
    switch (category) {
      case 'grammar':
        if (lang == 'de') return '${prefix}Dativ + Verben';
        if (lang == 'es') return '${prefix}Por vs Para';
        if (lang == 'ru') return '$prefixПадежи (Cases)';
        if (lang == 'fr') return '${prefix}Passé composé vs Imparfait';
        if (lang == 'zh') return '$prefix把字句 (bǎ structure)';
        if (lang == 'ja') return '$prefixは vs が';
        return '${prefix}Present Perfect vs Past Simple';
      case 'sentence':
        if (lang == 'de') return '${prefix}Ich möchte einen Kaffee bestellen.';
        if (lang == 'es') return '$prefix¿Dónde está la estación de tren?';
        if (lang == 'ru') return '$prefixЯ изучаю русский язык каждый день.';
        if (lang == 'fr') return '${prefix}Je voudrais un café, s’il vous plaît.';
        if (lang == 'zh') return '$prefix我每天都学习中文。';
        if (lang == 'ja') return '$prefix毎日少しずつ勉強しています。';
        if (lang == 'az') return '${prefix}Hər gün yeni sözlər öyrənirəm.';
        return '${prefix}It takes time to master a craft.';
      default:
        if (lang == 'de') return '${prefix}die Gelassenheit';
        if (lang == 'es') return '${prefix}el amanecer';
        if (lang == 'ru') return '$prefixвдохновение';
        if (lang == 'fr') return '${prefix}la sérénité';
        if (lang == 'zh') return '$prefix灵感 (línggǎn)';
        if (lang == 'ja') return '$prefix木漏れ日 (こもれび)';
        if (lang == 'az') return '${prefix}ilham';
        return '${prefix}serendipity';
    }
  }

  String editorSubLabel(String category) {
    switch (category) {
      case 'grammar':
        return _t(
          az: 'İzah və qeydlər',
          tr: 'Açıklama ve Notlar',
          en: 'Explanation & Notes',
          de: 'Erklärung & Notizen',
          ru: 'Пояснение и заметки',
          es: 'Explicación y notas',
          fr: 'Explication et notes',
          it: 'Spiegazione e note',
          zh: '说明与笔记',
          ja: '解説・メモ',
        );
      case 'sentence':
        return _t(
          az: 'Tərcüməsi',
          tr: 'Çevirisi',
          en: 'Translation',
          de: 'Übersetzung',
          ru: 'Перевод',
          es: 'Traducción',
          fr: 'Traduction',
          it: 'Traduzione',
          zh: '翻译',
          ja: '翻訳',
        );
      default:
        return _t(
          az: 'Mənası / Qeyd',
          tr: 'Anlamı / Not',
          en: 'Meaning / Notes',
          de: 'Bedeutung / Notiz',
          ru: 'Значение / Заметка',
          es: 'Significado / Notas',
          fr: 'Sens / Notes',
          it: 'Significato / Note',
          zh: '释义 / 笔记',
          ja: '意味・メモ',
        );
    }
  }

  String editorSubHint(String category) {
    switch (category) {
      case 'grammar':
        return _t(
          az: 'Qaydanı öz sözlərinizlə və qısa nümunələrlə izah edin...',
          tr: 'Kuralı kendi cümlelerinizle ve kısa örneklerle açıklayın...',
          en: 'Explain the rule in your own words with short examples...',
          de: 'Erkläre die Regel mit eigenen Worten und kurzen Beispielen...',
          ru: 'Объясните правило своими словами с краткими примерами...',
          es: 'Explica la regla con tus palabras y ejemplos cortos...',
          fr: 'Expliquez la règle avec vos propres mots et des exemples...',
          it: 'Spiega la regola con parole tue e brevi esempi...',
          zh: '用自己的话解释规则并附上简短例子...',
          ja: '自分の言葉でルールと短い例文を書いてください...',
        );
      case 'sentence':
        return _t(
          az: 'Cümlənin tərcüməsini yazın...',
          tr: 'Cümlenin karşılığını yazın...',
          en: 'Write the translation of the sentence...',
          de: 'Übersetzung des Satzes eingeben...',
          ru: 'Напишите перевод предложения...',
          es: 'Escribe la traducción de la frase...',
          fr: 'Écrivez la traduction de la phrase...',
          it: 'Scrivi la traduzione della frase...',
          zh: '写下该例句的翻译...',
          ja: '例文の翻訳を入力してください...',
        );
      default:
        return _t(
          az: 'Mənasını, cinsini və ya istifadə ipucunu əlavə edin...',
          tr: 'Anlamını, cinsiyetini veya kullanım ipucunu ekleyin...',
          en: 'Add meaning, gender, or a usage tip...',
          de: 'Bedeutung, Artikel oder Nutzungshinweis hinzufügen...',
          ru: 'Добавьте значение, род или заметку по употреблению...',
          es: 'Añade significado, género o nota de uso...',
          fr: 'Ajoutez le sens, le genre ou une remarque d’usage...',
          it: 'Aggiungi significato, genere o nota d’uso...',
          zh: '添加释义、词性或用法提示...',
          ja: '意味、品詞、使い方のメモを追加...',
        );
    }
  }

  // ---- Special Character Bar ----
  String get lowercaseTooltip => _t(
        az: 'Kiçik hərf',
        tr: 'Küçük harf',
        en: 'Lowercase',
        de: 'Kleinbuchstaben',
        ru: 'Строчные',
        es: 'Minúsculas',
        fr: 'Minuscules',
        it: 'Minuscole',
        zh: '小写',
        ja: '小文字',
      );
  String get uppercaseTooltip => _t(
        az: 'Böyük hərf',
        tr: 'Büyük harf',
        en: 'Uppercase',
        de: 'Großbuchstaben',
        ru: 'Заглавные',
        es: 'Mayúsculas',
        fr: 'Majuscules',
        it: 'Maiuscole',
        zh: '大写',
        ja: '大文字',
      );
  String insertCharTooltip(String ch) => _t(
        az: '$ch əlavə et',
        tr: '$ch ekle',
        en: 'Insert $ch',
        de: '$ch einfügen',
        ru: 'Вставить $ch',
        es: 'Insertar $ch',
        fr: 'Insérer $ch',
        it: 'Inserisci $ch',
        zh: '输入 $ch',
        ja: '$ch を入力',
      );
  String specialCharsLabel(String lang) => _t(
        az: '${lang.toUpperCase()} simvollar',
        tr: '${lang.toUpperCase()} karakterler',
        en: '${lang.toUpperCase()} chars',
        de: '${lang.toUpperCase()} Zeichen',
        ru: '${lang.toUpperCase()} символы',
        es: 'Caracteres ${lang.toUpperCase()}',
        fr: 'Caractères ${lang.toUpperCase()}',
        it: 'Caratteri ${lang.toUpperCase()}',
        zh: '${lang.toUpperCase()} 字符',
        ja: '${lang.toUpperCase()} 文字',
      );

  // ---- Stats Popover & Summary Pill ----
  String get statsTooltip => _t(
        az: 'Dəftər xülasəsi və bölgüsü',
        tr: 'Defter özeti ve dağılımı',
        en: 'Notebook summary & breakdown',
        de: 'Notizbuch-Übersicht',
        ru: 'Сводка по блокноту',
        es: 'Resumen del cuaderno',
        fr: 'Résumé du carnet',
        it: 'Riepilogo del quaderno',
        zh: '笔记本统计概览',
        ja: 'ノート概要',
      );
  String get statsTitle => _t(
        az: 'Dəftər xülasəsi',
        tr: 'Defter Özeti',
        en: 'Notebook Summary',
        de: 'Notizbuch-Übersicht',
        ru: 'Сводка блокнота',
        es: 'Resumen del cuaderno',
        fr: 'Résumé du carnet',
        it: 'Riepilogo quaderno',
        zh: '笔记本概览',
        ja: 'ノート概要',
      );
  String get statsSubtitle => _t(
        az: 'İndiyədək əlavə edilmiş bütün qeydlərin bölgüsü',
        tr: 'Şimdiye kadar eklenen tüm kayıtların dağılımı',
        en: 'Overview of all entries added so far',
        de: 'Übersicht aller bisherigen Einträge',
        ru: 'Распределение всех добавленных записей',
        es: 'Resumen de todos los registros añadidos',
        fr: 'Vue d’ensemble de toutes vos entrées',
        it: 'Panoramica di tutte le voci aggiunte',
        zh: '已添加的全部记录分布',
        ja: 'これまで追加された全記録の内訳',
      );
  String get totalEntriesLabel => _t(
        az: 'Ümumi qeyd',
        tr: 'Toplam Kayıt',
        en: 'Total Entries',
        de: 'Gesamt',
        ru: 'Всего записей',
        es: 'Total registros',
        fr: 'Total entrées',
        it: 'Totale voci',
        zh: '总记录数',
        ja: '総記録数',
      );
  String get totalWordsLabel => _t(
        az: 'Ümumi söz',
        tr: 'Toplam Kelime',
        en: 'Total Words',
        de: 'Wörter gesamt',
        ru: 'Всего слов',
        es: 'Total palabras',
        fr: 'Total mots',
        it: 'Totale parole',
        zh: '总词汇数',
        ja: '総単語数',
      );
  String get languageSplitHeading => _t(
        az: 'DİL BÖLGÜSÜ',
        tr: 'DİL DAĞILIMI',
        en: 'LANGUAGE BREAKDOWN',
        de: 'SPRACHVERTEILUNG',
        ru: 'ПО ЯЗЫКАМ',
        es: 'POR IDIOMA',
        fr: 'PAR LANGUE',
        it: 'PER LINGUA',
        zh: '语言分布',
        ja: '言語別内訳',
      );
  String activeLanguageCategoriesHeading(String lang, {String? displayName}) {
    final name = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : studyLanguageName(lang);
    return _t(
      az: '$name KATEQORİYALARI'.toUpperCase(),
      tr: '$name KATEGORİLERİ'.toUpperCase(),
      en: '$name CATEGORIES'.toUpperCase(),
      de: '$name KATEGORIEN'.toUpperCase(),
      ru: '$name — КАТЕГОРИИ'.toUpperCase(),
      es: 'CATEGORÍAS DE $name'.toUpperCase(),
      fr: 'CATÉGORIES — $name'.toUpperCase(),
      it: 'CATEGORIE $name'.toUpperCase(),
      zh: '$name 分类',
      ja: '$name カテゴリ',
    );
  }

  String activeLanguagesCount(int count) => _t(
        az: '$count aktiv dil',
        tr: '$count aktif dil',
        en: '$count active ${count == 1 ? 'language' : 'languages'}',
        de: '$count aktive ${count == 1 ? 'Sprache' : 'Sprachen'}',
        ru: '$count яз.',
        es: '$count ${count == 1 ? 'idioma activo' : 'idiomas activos'}',
        fr: '$count ${count == 1 ? 'langue active' : 'langues actives'}',
        it: '$count ${count == 1 ? 'lingua attiva' : 'lingue attive'}',
        zh: '$count 种语言',
        ja: '$count 言語',
      );
  String todayAddedBadge(int count) => '$today +$count';
  String get todayEmptyBadge => '$today 0';
  String totalSummaryLabel(int count) => _t(
        az: 'Cəmi $count',
        tr: 'Toplam $count',
        en: 'Total $count',
        de: 'Gesamt $count',
        ru: 'Всего $count',
        es: 'Total $count',
        fr: 'Total $count',
        it: 'Totale $count',
        zh: '共 $count 条',
        ja: '合計 $count',
      );
}
