// The languages of the site. English is written in the pages themselves; every
// other language is a table in words/<code>.json, from each English sentence to
// its translation. words/README.md says how to add one.
export const LANGUAGES = [
  { code: 'en', dir: '', name: 'English', short: 'EN', og: 'en_GB' },
  { code: 'it', dir: 'it', name: 'Italiano', short: 'IT', og: 'it_IT' },
  { code: 'es', dir: 'es', name: 'Español', short: 'ES', og: 'es_ES' },
  { code: 'pt-BR', dir: 'pt-br', name: 'Português (Brasil)', short: 'PT', og: 'pt_BR' },
  { code: 'fr', dir: 'fr', name: 'Français', short: 'FR', og: 'fr_FR' },
  { code: 'de', dir: 'de', name: 'Deutsch', short: 'DE', og: 'de_DE' },
  { code: 'zh-CN', dir: 'zh-cn', name: '简体中文', short: '中文', og: 'zh_CN' },
  { code: 'ja', dir: 'ja', name: '日本語', short: '日本語', og: 'ja_JP' },
  { code: 'ar', dir: 'ar', name: 'العربية', short: 'ع', og: 'ar_AR', rtl: true },
];
