# Typesetting the Simula 67 books

The two manuals follow the cREXX book layout. Each book directory contains
the Markdown chapters, a TeX master named after the directory and a
`structure.tex` specifying the parts, chapter order and appendices.
The shared files in [boilerplate](boilerplate/) come from
`crexx-fork/docs/books/boilerplate`. The three `simula*.tex` files select
the title, publication data, conventions and listing language for this series.
The cREXX ISBNs and publisher data do not apply to the drafts.

## Build

Run from the repository root. The default installation places TextTools
at `~/apps/TextTools` and ooRexx at `~/apps/oorexx_release/bin/rexx`.
Set `TEXTTOOLS` and `OOREXX` to override those paths. Use ooRexx for
the TextTools scripts even if another Rexx interpreter is on PATH.

```sh
doc/buildbooks
```

To select one volume, pass its directory name.

```sh
doc/buildbooks simula_language_reference
doc/buildbooks simula_programming_guide
```

Use Pandoc and a full TeX Live installation providing XeLaTeX, MakeIndex,
Biber and xdvipdfmx. The original styles use Minion Pro, Avenir Next,
IBM Plex Mono, TeX Gyre Pagella and Bodoni URW Light. The fonts must be
available to XeLaTeX. They are not distributed with this project.

The output of each build stays in its own working directory.

- [Language Reference PDF](simula_language_reference/tex/book/simula_language_reference.pdf)
- [Programming Guide PDF](simula_programming_guide/tex/book/simula_programming_guide.pdf)

The directories under `tex/book` are ignored by Git. The links above
work after a local build. Edit the sources two levels above each output
directory. Rebuilding replaces the generated files.

## Processing

[The driver](buildbooks.rexx) runs from each book's `tex/book` directory.
It reads the explicit chapter order from `structure.tex`, with `about.md`
in the front matter. It invokes TextTools' `preprocessMD`, Pandoc and
TextTools' `preprocessTEX`. A [Pandoc filter](print.lua) removes browser
navigation and duplicate chapter numbers, names listings, converts local
chapter links to PDF references and derives MakeIndex entries from the
Markdown index. Use one `\input{chapter}` per line in the structure and
lowercase chapter filenames with letters and underscores.

After a preliminary XeLaTeX pass, the driver calls the TextTools
`builddocument` procedure for typesetting, indexing, bibliography
processing and PDF production. A further pass is made if the contents
or references need to settle. The standard TextTools procedure enables
shell escape, so build from trusted inputs. No upload or cloud copy is run.

To inspect the generated chapter files without typesetting, use
`CHAPTERS_ONLY=1 doc/buildbooks`. The front matter uses the project's
[hello program](../examples/hello.sim), so keep the book directories
in their original positions.
