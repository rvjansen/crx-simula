-- Keep the web navigation and headings in Markdown. Let TeX number the book.
local chapter = PANDOC_STATE.input_files[1]:gsub('%.md$', '')
local listing = 0
local stringify = pandoc.utils.stringify
local function label(file, section)
  return 'book-' .. file .. (section or ''):gsub('#','-')
end

-- The web index is also the source of the printed page references.
local terms = {}
local guide = os.getenv('SIMULA_VOLUME') == 'simula_programming_guide'
for row in io.lines('../../index.md') do
  local entry = row:match('^| (.-) |')
  if entry then
    for target in row:gmatch('%]%(([^%)]+)%)') do
      local file, fragment = target:match('^([%w_]+)%.md(.*)$')
      if file == chapter then
        local key = label(file, fragment)
        terms[key] = terms[key] or {}
        for term in entry:gsub(string.char(96),''):gmatch(guide and '.+' or '[^,]+') do
          term = term:match('^%s*(.-)%s*$'):gsub('&','\\&')
          table.insert(terms[key], '\\index{' .. term .. '}')
        end
      end
    end
  end
end

function Pandoc(doc)
  local body = pandoc.List()
  for _,block in ipairs(doc.blocks) do
    if block.t == 'HorizontalRule' then break end
    if block.t == 'Header' then
      if block.level == 1 then
        local title = stringify(block):gsub('^Chapter %d+%. ', ''):gsub('^Appendix %u%. ', '')
        block.content = pandoc.read(title).blocks[1].content
        block.identifier = label(chapter)
      else
        block.identifier = label(chapter, '#' .. block.identifier)
      end
      if chapter == 'simulation' and block.level == 3 then
        -- Keep the example heading, introduction and program together.
        body:insert(pandoc.RawBlock('latex', '\\Needspace{24\\baselineskip}'))
      elseif block.level == 2 then
        body:insert(pandoc.RawBlock('latex', '\\Needspace{7\\baselineskip}'))
      end
      body:insert(block)
      if terms[block.identifier] then
        body:insert(pandoc.RawBlock('latex', table.concat(terms[block.identifier])))
      end
    elseif block.t == 'Para' and stringify(block):match('^Simula 67 .+ · Contents · Index$') then
      -- Omit the browser toolbar.
    elseif block.t == 'Para' and stringify(block):match('^%%includesource=') then
      -- Give anonymous TextTools source files stable, space-free names.
      local caption, lang, file = stringify(block):match('^%%includesource=(.-):(%w+):?(.-)%%$')
      if file == '' then file = caption end
      listing = listing + 1
      local name = chapter .. '-' .. listing .. '.' .. lang
      assert(os.rename(file, name))
      -- Keep short examples together when a page ends mid-listing.
      local lines = 0
      for _ in io.lines(name) do lines = lines + 1 end
      if lines <= 10 then
        body:insert(pandoc.RawBlock('latex', '\\Needspace{'..(lines+2)..'\\baselineskip}'))
      end
      body:insert(pandoc.Para{pandoc.Str('%includesource='..name..':'..lang..'%')})
    else
      body:insert(block)
    end
  end
  doc.blocks = body
  return doc:walk({
    Link = function(link)
      local cite = link.target:match('^bibliography%.md#(%w+)$')
      if cite then return pandoc.RawInline('latex','\\textcite{'..cite..'}') end
      local file, fragment = link.target:match('^([%w_]+)%.md(.*)$')
      if file and file ~= 'README' and file ~= 'index' then
        local title = pandoc.write(pandoc.Pandoc{pandoc.Plain(link.content)}, 'latex')
        return pandoc.RawInline('latex','\\hyperref['..label(file,fragment)..']{'..title..'}')
      end
      if not link.target:match('^%a+:') then
        local target = link.target:gsub('^%.%./%.%./',''):gsub('^%.%./','doc/')
        link.target = 'https://github.com/rvjansen/crx-simula/blob/main/' .. target
      end
      return link
    end,
    Table = function(t)
      if #t.colspecs == 2 then
        t.colspecs = {{pandoc.AlignLeft,0.34},{pandoc.AlignLeft,0.66}}
      end
      return t
    end
  })
end
