import 'package:flutter/material.dart';

class I18n {
  final Locale locale;
  const I18n(this.locale);

  static I18n of(BuildContext context) {
    return Localizations.of<I18n>(context, I18n)!;
  }

  static const LocalizationsDelegate<I18n> delegate = _I18nDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'Hant'),
  ];

  bool get isEn => locale.languageCode == 'en';
  bool get isZhHant => locale.countryCode == 'Hant';

  String get title => isEn ? 'Markdown Tools' : (isZhHant ? 'Markdown 工具箱' : 'Markdown 工具箱');
  String get modeSheetToMd => isEn ? 'Sheets to Markdown' : (isZhHant ? '表格轉 Markdown' : '表格转 Markdown');
  String get modeFormatMd => isEn ? 'Format Markdown' : (isZhHant ? '格式化 Markdown' : '格式化 Markdown');
  String get inputSheetHint => isEn
      ? 'Paste text copied from spreadsheets (tabs/commas)'
      : (isZhHant ? '貼上從試算表複製的文字（Tab/逗號分隔）' : '粘贴包含 Tab 和换行的表格文本');
  String get inputMdHint => isEn
      ? 'Paste messy Markdown text'
      : (isZhHant ? '貼上格式雜亂的 Markdown 文字' : '粘贴格式杂乱的 Markdown 文本');
  String get inputSheetLabel => isEn
      ? 'Input (Google Sheets text)'
      : (isZhHant ? '輸入（Google 試算表複製文字）' : '输入（Google 表格复制文本）');
  String get inputMdLabel => isEn
      ? 'Input (Markdown text)'
      : (isZhHant ? '輸入（Markdown 文字）' : '输入（Markdown 文本）');
  String get btnConvert => isEn ? 'Convert' : (isZhHant ? '轉換' : '转换');
  String get btnFormat => isEn ? 'Format' : (isZhHant ? '格式化' : '格式化');
  String get btnCopy => isEn ? 'Copy Result' : (isZhHant ? '複製結果' : '复制结果');
  String get outputSheetLabel => isEn
      ? 'Output (Markdown table)'
      : (isZhHant ? '輸出（Markdown 表格）' : '输出（Markdown 表格）');
  String get outputMdLabel => isEn
      ? 'Output (Formatted Markdown)'
      : (isZhHant ? '輸出（格式化 Markdown）' : '输出（格式化 Markdown）');
  String get outputSheetHint => isEn
      ? 'Conversion result will appear here'
      : (isZhHant ? '轉換結果會顯示在這裡' : '转换结果会显示在这里');
  String get outputMdHint => isEn
      ? 'Formatting result will appear here'
      : (isZhHant ? '格式化結果會顯示在這裡' : '格式化结果会显示在这里');
  String get msgInputEmpty => isEn
      ? 'Please paste Google Sheets text.'
      : (isZhHant ? '請貼上從 Google 試算表複製的文字。' : '请输入从 Google 表格复制的文本。');
  String get msgMdInputEmpty => isEn
      ? 'Please enter Markdown text to format.'
      : (isZhHant ? '請輸入要格式化的 Markdown 文字。' : '请输入需要格式化的 Markdown 文本。');
  String get msgSuccess => isEn ? 'Conversion successful.' : (isZhHant ? '轉換成功。' : '转换成功。');
  String get msgFormatSuccess => isEn ? 'Formatting successful.' : (isZhHant ? '格式化成功。' : '格式化成功。');
  String get msgError => isEn
      ? 'Conversion failed, please check the input format.'
      : (isZhHant ? '轉換失敗，請檢查輸入格式。' : '转换失败，请检查输入格式。');
  String get msgFormatError => isEn
      ? 'Formatting failed, please check the input format.'
      : (isZhHant ? '格式化失敗，請檢查輸入格式。' : '格式化失败，请检查输入格式。');
  String get msgCopied => isEn
      ? 'Markdown copied to clipboard.'
      : (isZhHant ? 'Markdown 已複製到剪貼簿。' : 'Markdown 已复制到剪贴板。');
  String get msgNoContent => isEn
      ? 'Nothing to copy.'
      : (isZhHant ? '沒有可複製的內容。' : '没有可复制的内容。');
  String get msgAlreadyMd => isEn
      ? 'Input is already Markdown format.'
      : (isZhHant ? '輸入內容已經是 Markdown 格式。' : '输入内容已经是 Markdown 格式。');
  String get srcCode => isEn ? 'Source' : (isZhHant ? '源碼' : '源码');
  String get preview => isEn ? 'Preview' : (isZhHant ? '預覽' : '预览');
  String get themeTitle => isEn ? 'Theme' : (isZhHant ? '主題' : '主题');
  String get themeSystem => isEn ? 'Follow system' : (isZhHant ? '跟隨系統' : '跟随系统');
  String get themeLight => isEn ? 'Light mode' : (isZhHant ? '淺色模式' : '浅色模式');
  String get themeDark => isEn ? 'Dark mode' : (isZhHant ? '深色模式' : '深色模式');
  String get langTitle => isEn ? 'Language' : (isZhHant ? '語言' : '语言');
  String get langFollowSystem => isEn ? 'Follow system' : (isZhHant ? '跟隨系統' : '跟随系统');
  String get langZh => '简体中文';
  String get langZhTw => '繁體中文';
  String get langEn => 'English';
}

class _I18nDelegate extends LocalizationsDelegate<I18n> {
  const _I18nDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' ||
      locale.languageCode == 'zh';

  @override
  Future<I18n> load(Locale locale) => Future<I18n>.value(I18n(locale));

  @override
  bool shouldReload(_I18nDelegate old) => false;
}
