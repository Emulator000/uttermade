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
  adding symbols. The people in the example are Amina, Joe, Lena, Marco and Ines.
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
| `Make real products by talking.` | 34 letters, no word longer than 12: it is the big headline, on three lines |
| `Uttermade: make real apps and games by talking to an AI agent` | 70 letters, half in Chinese and Japanese |
| The descriptions of the pages | 180 letters, 95 in Chinese and Japanese |
| `How it works`, `Commands`, `Questions`, `First time here?` | 65 letters together |
| `An app`, `A game` | 14 letters |
| `Rough`, `Your look`, `Your ideas` | 34 letters together |
| `The door`, `Sorting`, `The van` | 12 letters |
| `{day} April` | the name of the month, short if it is longer than 7 letters |
| `Ready`, `{n} missing` | 9 letters with the number: on a phone four of them stand side by side |
| `Food bank rota` | 24 letters |
| `Copy`, `Copied`, `Selected` | 12 letters |
| `Copy the list`, `April so far` | 20 letters |
| `Play`, `Play again`, `Start again`, `Sound on`, `Sound off` | 16 letters |
| The two conversations | about as long as the English, a fifth longer at most |

In Chinese a headline breaks only after its punctuation. In a part longer than
six characters, put a zero-width space (U+200B) between two words where it may
break too.

The numbers in `{n} missing` and `{n} of {total}` change, so write them in a way
that is right for one, two and five.
