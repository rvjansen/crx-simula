# Typesetting the Simula 67 books

The [IBM System 360/370 guide](programming_guide_360/README.md) supplies
the [series styles](programming_guide_360/tex/boilerplate/). Its master
retains the original edition and ISBN. Each new book has a master named
after its directory. Set `\volumeisbn` in that file to enable its ISBN
and barcode. The two new volumes share [front matter](boilerplate/simula.tex)
and [bibliography data](boilerplate/simula.bib). Keep the Markdown
bibliographies in sync with those records. A Markdown link such as
`[Hoare (1965)](bibliography.md#hoare1965)` produces a citation in print.

## Build

Run from the repository root. The default installation places TextTools
at `~/apps/TextTools` and ooRexx at `~/apps/oorexx_release/bin/rexx`.
Set `TEXTTOOLS` and `OOREXX` to override those paths. The driver loads preprocessors from `$TEXTTOOLS/oorexx`. Use ooRexx for
the TextTools scripts even if another Rexx interpreter is on PATH.

```sh
doc/buildbooks
```

Run `doc/buildbooks -copy` to rebuild the series and copy the PDFs to
the TextTools `CLOUDDRIVE` directory for crxviewer. The driver compares
each copy with the local PDF. iCloud handles syncing to other devices.
Without `-copy`, the PDFs stay in the local build directories.

To select one volume, pass its directory name. You can also use
`-copy` with a single volume.

```sh
doc/buildbooks simula_language_reference
doc/buildbooks simula_programming_guide
doc/buildbooks programming_guide_360
```

Use Pandoc and a full TeX Live installation providing XeLaTeX, MakeIndex,
Biber and xdvipdfmx. The original styles use Georgia Pro, Avenir Light,
IBM Plex Mono, Doulos SIL and 1403 Vintage Mono Pro. The fonts must be
available to XeLaTeX. They are not distributed with this project.

The output of each build stays in its own working directory.

- [IBM System 360/370 PDF](programming_guide_360/tex/book/programming_guide_360.pdf)
- [Language Reference PDF](simula_language_reference/tex/book/simula_language_reference.pdf)
- [Programming Guide PDF](simula_programming_guide/tex/book/simula_programming_guide.pdf)

The directories under `tex/book` are ignored by Git. The links above
work after a local build. Edit the sources two levels above each output
directory. Rebuilding replaces the generated files.

## Processing

[The driver](buildbooks.rexx) runs from each book's `tex/book` directory.
It reads the explicit chapter order from `structure.tex`, with `about.md`
in the front matter of the two new volumes. The historical template adds
its own appendices and closing chapter. It invokes TextTools' `preprocessMD`, Pandoc and
TextTools' `preprocessTEX`. For the new volumes a [Pandoc filter](print.lua) removes browser
navigation and duplicate chapter numbers, names listings, converts local
chapter links to PDF references and derives MakeIndex entries from the
Markdown index. Use one `\input{chapter}` per line in the structure and
lowercase chapter filenames with letters and underscores.

The driver stages the shared styles in each new volume’s generated
`tex/boilerplate` directory. XeLaTeX produces the initial cross-references.
Biber processes the citations, then MakeIndex and XeLaTeX run until the
page references settle. Finally xdvipdfmx writes the PDF.

To inspect the generated chapters without typesetting, use
`CHAPTERS_ONLY=1 doc/buildbooks`.
