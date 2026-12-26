/* Run from doc with ooRexx and TextTools on PATH. The book name determines
   the master file, just as in TextTools/build.rexx. */
parse arg books
titles = 'simula_language_reference simula_programming_guide programming_guide_360'
if books = '' then books = titles
root = directory()
do b = 1 to words(books)
  title = word(books,b)
  if wordpos(title,titles) = 0 then exit 2
  call value 'SIMULA_VOLUME',title,'ENVIRONMENT'
  call must 'mkdir -p' title'/tex/book'
  if directory(root'/'title'/tex/book') = '' then exit 1
  call must 'cp ../../'title'.tex ../../structure.tex .'
  historical = title = 'programming_guide_360'
  if historical then do
    call must 'mkdir -p images'
    call must 'cp ../../images/SimulaRTSMap*.png images/'
    call must 'cp ../../hyphenation.tex ../../bibliography.bib .'
    chapters = 'appendices simula_today'
    options = ''
  end
  else do
    /* Reuse the NR styles without changing their relative input paths. */
    call must 'mkdir -p ../boilerplate'
    call must 'cp ../../../programming_guide_360/tex/boilerplate/*.tex ../../../programming_guide_360/tex/boilerplate/*.sty ../boilerplate/'
    call must 'cp ../../../programming_guide_360/hyphenation.tex . && cp ../../../boilerplate/simula.bib bibliography.bib'
    chapters = 'about'
    options = '--wrap=none --lua-filter=../../../print.lua'
  end
  do while lines('structure.tex')
    line = strip(linein('structure.tex'))
    if left(line,7) = '\input{' then do
      parse var line '\input{'file'}'
      chapters = chapters file
    end
  end
  call stream 'structure.tex','c','close'
  do i = 1 to words(chapters)
    file = word(chapters,i)
    say title':' file
    if stream('../../'file'.md','c','query exists') = '' then exit 1
    if file = '' | verify(file,'abcdefghijklmnopqrstuvwxyz_') > 0 then exit 2
    call must 'rm -f --' file'.md' file'.texin' file'.tex'
    call "preprocessMD" file'.md'
    call must 'pandoc -f markdown+latex_macros -t latex --top-level-division=chapter' options file'.md -o' file'.texin'
    call "preprocessTEX" file
  end
  if value('CHAPTERS_ONLY',,'ENVIRONMENT') <> '1' then do
    /* The NR template uses biblatex with Biber.
       Rerun MakeIndex whenever pagination changes. */
    typeset = 'xelatex --no-pdf -halt-on-error -interaction=nonstopmode' title'.tex'
    call must typeset
    call must 'biber' title
    do pass = 1 to 4
      call must 'makeindex' title
      call must typeset
      address system 'grep -qE "Rerun to get|Label.s. may have changed|undefined citations" 'title'.log'
      if pass >= 2 & rc = 1 then leave
    end
    call must 'xdvipdfmx -V 1.7' title'.xdv'
    if stream(title'.pdf','c','query exists') = '' then exit 1
    call must 'test' title'.pdf -nt structure.tex'
    call must 'test -s' title'.ind'
    call must 'if grep -E "^!|undefined references|undefined citations|multiply defined" 'title'.log; then exit 1; fi'
  end
  call directory root
end
exit 0
must: procedure
  parse arg command
  address system command
  if rc <> 0 then exit 1
  return
