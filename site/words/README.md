# The languages of the website

English is written in the pages (`pages/`) and in the scripts (`public/js/`).
Every other language is one file here: a list from each English sentence to its
translation. When an English sentence changes, its translations are dropped,
and the check says so until they are written again.

```sh
node site/build.mjs --sentences   # every sentence, with nothing next to it
node site/check.mjs it            # what is missing or wrong in one language
node --test site/check.mjs        # every check of the website
```

**Adding a language:** a line in `languages.mjs`, a complete file here, its
quotation marks (and its system fonts, when it has no Latin letters) at the end
of `public/styles.css`, and its picture for sharing (`node site/share.mjs`).

## How it should sound

Whoever reads this does not program, and may never have heard of an agent or a
skill. The voice is warm, plain and exact, like a friend who is good at this.

- **Write it again, do not translate it.** Say what a native speaker would say.
  A sentence that smells of English is wrong even when it is correct.
- **Speak to one person**, in the friendly form that good websites use in that
  language: `tu` in Italian, Spanish and French, `você` in Brazilian Portuguese,
  `du` in German, polite and simple (です・ます) in Japanese, `你` in Chinese.
- **Nobody is left out.** Do not assume whether the reader, the volunteers or
  the agent are men or women. Choose words that avoid the question instead of
  adding symbols. The people in the examples are Amina, Joe, Lena, Marco and Ines, then
  Rosa, Theo and Nina, and Ada, Tom, Paul and Mia.
- **No jargon, no advertising**, no exclamation marks that are not in the
  English, no long dashes (—).
- **Say no more and no less than the English.** What it cannot do, what it
  costs and who decides stay as clear as they are.
- The conversations are spoken: short, natural, a little personal.

## What stays as it is

Uttermade, the names of products and companies, addresses, everything in
`<code>`, every tag, and every value in curly brackets (`{n}`), which can move
to where the language wants it. *Skill* and *Product Owner* are names of things:
keep them. File excerpts are always in English, because the files of a project
are. For that reason, the translation of the note that begins with "Excerpts
from the food bank example" ends with one more sentence: that the files are
written in English, and the agent explains them in the reader's language.

`This page is also in English.`, `Read it in English` and `No, thank you` are
the offer that a visitor sees on a page in another language: write the name of
**your** language in the place of English.

Names of people are written in the letters of the language: as they are in
Latin letters, by sound in Arabic, Chinese and Japanese.

## What has little space

| Sentence | Room for |
|---|---|
| `Say what you need.`, `Get an app.` | 20 letters each: they are the big headline, on two lines |
| The titles of the pages | 70 letters, half in Chinese and Japanese |
| The descriptions of the pages | 180 letters, 95 in Chinese and Japanese |
| `How it goes`, `Examples`, `Questions`, `Start here` | 50 letters together |
| The five sentences on the table | 34 letters |
| The sentences on the five pictures | 56 letters |
| `Food bank rota`, `The house in August`, `Repairs`, `Thursday’s rehearsal` | 24 letters: they are titles in the phone |
| `The door`, `Sorting`, `The van` | 11 letters |
| `Ready`, `{n} missing` | 10 letters with the number: four of them stand side by side |
| `I’d like it`, `Not any more` | 13 letters |
| `In repair`, `Part ordered` | 18 letters |
| `Copy`, `Copied`, `Selected`, `Play`, `Play again`, `Start again` | 16 letters |
| `Copy the list`, `Copy it for my AI` | 24 letters |
| What is said in “It starts like a chat” | about as long as the English, a fifth longer at most |

In Chinese a headline breaks only after its punctuation. In a part longer than
eight characters, put a zero-width space (U+200B) between two words where it may
break too.

The numbers in `{n} missing` and `{n} of {total}` change, so write them in a way
that is right for one, two and five.
