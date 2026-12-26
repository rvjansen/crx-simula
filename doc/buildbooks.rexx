/* Run from doc with ooRexx and TextTools on PATH. The book name determines
   the master file, just as in TextTools/build.rexx. */
parse arg books
if books = '' then books = 'simula_language_reference simula_programming_guide'
root = directory()
do b = 1 to words(books)
  title = word(books,b)
  if wordpos(title,'simula_language_reference simula_programming_guide') = 0 then exit 2
  call value 'SIMULA_VOLUME',title,'ENVIRONMENT'
  call must 'mkdir -p' title'/tex/book'
  if directory(root'/'title'/tex/book') = '' then exit 1
  call must 'cp ../../'title'.tex ../../structure.tex .'
  chapters = 'about'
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
    call must 'pandoc -f markdown+latex_macros -t latex --wrap=none --top-level-division=chapter --lua-filter=../../../print.lua' file'.md -o' file'.texin'
    call "preprocessTEX" file
  end
  if value('CHAPTERS_ONLY',,'ENVIRONMENT') <> '1' then do
    /* Prime the contents before TextTools runs its two passes. */
    call must 'xelatex --no-pdf -halt-on-error -interaction=nonstopmode' title'.tex'
    call "builddocument" title
    /* Rebuild from the last index if front matter changed the pagination. */
    address system 'grep -q "Rerun to get" 'title'.log'
    if rc = 0 then do
      call must 'xelatex --no-pdf -halt-on-error -interaction=nonstopmode' title'.tex'
      call must 'xdvipdfmx -V 1.7' title'.xdv'
    end
    if stream(title'.pdf','c','query exists') = '' then exit 1
    call must 'test' title'.pdf -nt structure.tex'
    call must 'test -s' title'.ind'
    call must 'if grep -E "^!|undefined references|multiply defined" 'title'.log; then exit 1; fi'
  end
  call directory root
end
exit 0
must: procedure
  parse arg command
  address system command
  if rc <> 0 then exit 1
  return
