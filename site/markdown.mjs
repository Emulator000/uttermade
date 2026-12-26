// A page of this site as Markdown, for assistants. It knows only the tags the
// pages use. What is drawn or pressed is left out.
const decode = (text) => text.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&');
const flat = (html) => html.replace(/<[^>]*>/g, '').replace(/\s+/g, ' ').trim();

/** Takes out a <div> with everything in it, and puts `instead` in its place. */
function without(html, start, instead = () => '') {
  for (let found = start.exec(html); found; found = start.exec(html)) {
    const tag = /<(\/?)div\b/g;
    let depth = 0;
    let end = html.length;
    tag.lastIndex = found.index;
    for (let one = tag.exec(html); one; one = tag.exec(html)) {
      depth += one[1] ? -1 : 1;
      if (depth === 0) { end = html.indexOf('>', one.index) + 1; break; }
    }
    html = `${html.slice(0, found.index)}${instead(html.slice(found.index, end))}${html.slice(end)}`;
  }
  return html;
}

export function toMarkdown(html, link) {
  const kept = [];
  const keep = (text) => `\u0000${kept.push(text) - 1}\u0000`;
  const small = (part) => part
    .replace(/<code[^>]*>([\s\S]*?)<\/code>/g, (_, code) => `\`${flat(code)}\``)
    .replace(/<b>([\s\S]*?)<\/b>/g, (_, text) => `**${flat(text)}** `)
    .replace(/<a [^>]*?href="([^"]*)"[^>]*>([\s\S]*?)<\/a>/g, (_, href, text) => `[${flat(text)}](${link(href)})`)
    .replace(/<br>/g, ', ');
  const files = Object.fromEntries([...html.matchAll(/name="file" value="(\w+)"[^>]*><span>([^<]*)<\/span><code>([^<]*)/g)].map(([, id, title, path]) => [id, `**${title}** (\`${path}\`)`]));
  const text = without(without(html, /<div class="phone"/), /<div class="bit/, (piece) => { const [, drawn] = /aria-label="([^"]*)"/.exec(piece); return `\n\n(${drawn})\n\n`; })
    .replace(/<label[^>]*><input[^>]*><img[^>]*><span>([\s\S]*?)<\/span><\/label>/g, '\n- $1')
    .replace(/<legend>([\s\S]*?)<\/legend>/g, '\n\n$1\n\n')
    .replace(/<b class="quiet">([\s\S]*?)<\/b>/g, '<b>$1:</b>')
    .replace(/<(svg|button|picture|noscript|canvas|form|output)[\s\S]*?<\/\1>/g, '')
    .replace(/<legend[\s\S]*?<\/legend>|<label[^>]*><input[\s\S]*?<\/label>/g, '')
    .replace(/<img[^>]*?alt="([^"]+)"[^>]*>/g, '\n\n$1\n\n')
    .replace(/<pre data-file="(\w+)">([\s\S]*?)<\/pre>/g, (_, id, code) => `\n\n${keep(files[id])}\n\n${keep(`\`\`\`\n${code.replace(/<[^>]*>/g, '')}\n\`\`\``)}\n\n`)
    .replace(/<h1[\s\S]*?<\/h1>/, (h1) => `\n\n${flat(h1)}\n\n`)
    .replace(/<h([23])[^>]*>([\s\S]*?)<\/h\1>/g, (_, level, title) => `\n\n${'#'.repeat(Number(level))} ${flat(title)}\n\n`)
    .replace(/<summary>([\s\S]*?)<\/summary>/g, (_, question) => `\n\n### ${flat(question)}\n\n`)
    .replace(/<div><dt>([\s\S]*?)<\/dt><dd>([\s\S]*?)<\/dd><\/div>/g, (_, term, meaning) => `\n- ${small(term)}: ${flat(meaning)}`)
    .replace(/<table[\s\S]*?<\/table>/g, (whole) => {
      const rows = [...whole.matchAll(/<tr[^>]*>([\s\S]*?)<\/tr>/g)].map(([, row]) => [...row.matchAll(/<t[hd][^>]*>([\s\S]*?)<\/t[hd]>/g)].map(([, cell]) => flat(small(cell))));
      return `\n\n| ${rows[0].join(' | ')} |\n|${' --- |'.repeat(rows[0].length)}\n${rows.slice(1).map((row) => `| ${row.join(' | ')} |`).join('\n')}\n\n`;
    })
    .replace(/<li>(?!\s*<(?:div|h2))([\s\S]*?)<\/li>/g, (_, item) => `\n- ${flat(small(item))}`)
    .replace(/<p[^>]*>([\s\S]*?)<\/p>/g, (_, words) => `\n\n${flat(small(words))}\n\n`);
  return decode(small(text).replace(/<[^>]*>/g, ' ').split('\n').map((line) => line.replace(/ {2,}/g, ' ').trim()).join('\n'))
    .replace(/\u0000(\d+)\u0000/g, (_, index) => decode(kept[Number(index)]))
    .replace(/\n{3,}/g, '\n\n').replace(/^(- .*)\n\n(?=- )/gm, '$1\n').trim();
}
