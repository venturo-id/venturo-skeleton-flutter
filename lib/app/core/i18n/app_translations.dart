import 'package:get/get.dart';

/// GetX translations. Reference keys via `'key'.tr` inside views, never raw
/// strings — that way switching language via [LocaleService.setLocale] works
/// across the whole app.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en': _en,
    'id': _id,
    'ja': _ja,
  };

  static const Map<String, String> _en = {
    'app.name': 'Venturo Skeleton',

    // Generic
    'common.loading': 'Loading…',
    'common.retry': 'Try again',
    'common.cancel': 'Cancel',
    'common.confirm': 'Confirm',
    'common.save': 'Save',
    'common.delete': 'Delete',
    'common.edit': 'Edit',
    'common.done': 'Done',
    'common.search': 'Search',
    'common.apply': 'Apply',
    'common.clear': 'Clear',

    // Gallery index
    'gallery.title': 'Feature gallery',
    'gallery.subtitle': '17 production-ready feature demos',

    // i18n demo
    'i18n.title': 'Language',
    'i18n.subtitle': 'Switch between supported languages on the fly.',
    'i18n.currentLanguage': 'Current language',
    'i18n.sampleHeadline': 'Hello, traveler!',
    'i18n.sampleBody':
        'Every label on this screen is loaded from the active locale. Pick another language to see it update instantly.',

    // Color palette demo
    'palette.title': 'Color palette',
    'palette.subtitle': 'Pick a brand preset for primary & secondary colors.',
    'palette.preview': 'Live preview',
    'palette.applied': 'Theme applied',

    // Font demo
    'font.title': 'Dynamic font',
    'font.subtitle': 'Pick a font family and adjust the text scale.',
    'font.family': 'Font family',
    'font.scale': 'Text scale',
    'font.sample': 'The quick brown fox jumps over the lazy dog.',
  };

  static const Map<String, String> _id = {
    'app.name': 'Venturo Skeleton',

    'common.loading': 'Memuat…',
    'common.retry': 'Coba lagi',
    'common.cancel': 'Batal',
    'common.confirm': 'Konfirmasi',
    'common.save': 'Simpan',
    'common.delete': 'Hapus',
    'common.edit': 'Ubah',
    'common.done': 'Selesai',
    'common.search': 'Cari',
    'common.apply': 'Terapkan',
    'common.clear': 'Bersihkan',

    'gallery.title': 'Galeri fitur',
    'gallery.subtitle': '17 contoh fitur siap pakai',

    'i18n.title': 'Bahasa',
    'i18n.subtitle': 'Ganti bahasa yang didukung secara langsung.',
    'i18n.currentLanguage': 'Bahasa saat ini',
    'i18n.sampleHeadline': 'Halo, petualang!',
    'i18n.sampleBody':
        'Setiap label di layar ini diambil dari lokal aktif. Pilih bahasa lain untuk melihat perubahannya seketika.',

    'palette.title': 'Palet warna',
    'palette.subtitle': 'Pilih preset warna primer & sekunder.',
    'palette.preview': 'Pratinjau langsung',
    'palette.applied': 'Tema diterapkan',

    'font.title': 'Font dinamis',
    'font.subtitle': 'Pilih jenis huruf dan atur skala teks.',
    'font.family': 'Jenis huruf',
    'font.scale': 'Skala teks',
    'font.sample': 'Jaga kesehatan jasmani dan rohani agar tetap bugar.',
  };

  static const Map<String, String> _ja = {
    'app.name': 'Venturo Skeleton',

    'common.loading': '読み込み中…',
    'common.retry': '再試行',
    'common.cancel': 'キャンセル',
    'common.confirm': '確認',
    'common.save': '保存',
    'common.delete': '削除',
    'common.edit': '編集',
    'common.done': '完了',
    'common.search': '検索',
    'common.apply': '適用',
    'common.clear': 'クリア',

    'gallery.title': '機能ギャラリー',
    'gallery.subtitle': '17 個の実用デモ',

    'i18n.title': '言語',
    'i18n.subtitle': '対応言語をその場で切り替えます。',
    'i18n.currentLanguage': '現在の言語',
    'i18n.sampleHeadline': 'こんにちは、旅人！',
    'i18n.sampleBody': 'この画面のラベルはすべて現在のロケールから読み込まれます。他の言語を選ぶと即座に切り替わります。',

    'palette.title': 'カラーパレット',
    'palette.subtitle': 'プライマリ／セカンダリ色のプリセットを選んでください。',
    'palette.preview': 'ライブプレビュー',
    'palette.applied': 'テーマを適用しました',

    'font.title': 'ダイナミックフォント',
    'font.subtitle': 'フォントとテキスト倍率を選びます。',
    'font.family': 'フォント',
    'font.scale': 'テキスト倍率',
    'font.sample': 'いろはにほへと ちりぬるを わかよたれそ。',
  };
}
