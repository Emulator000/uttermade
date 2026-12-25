// What the scripts say, in the language of the page. The sentences are written
// here in English; the page carries their translations (site/build.mjs).
const words = JSON.parse(document.querySelector('#words')?.textContent ?? '{}');

export function say(text, values = {}) {
  return (words[text] ?? text).replace(/\{(\w+)\}/g, (all, name) => values[name] ?? all);
}

const language = document.documentElement.lang;
const and = new Intl.ListFormat(language === 'en' ? 'en-GB' : language);
export const list = (parts) => and.format(parts);
