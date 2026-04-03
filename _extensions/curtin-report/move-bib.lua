local function stringify(el)
  if not el then return "" end
  return pandoc.utils.stringify(el)
end

local function get_bib_path(bib)
  if not bib then return nil end
  if type(bib) == 'table' and bib.t == 'MetaList' then
    local paths = {}
    for _, b in ipairs(bib) do
      table.insert(paths, '"' .. stringify(b) .. '"')
    end
    return "(" .. table.concat(paths, ", ") .. ")"
  else
    return '"' .. stringify(bib) .. '"'
  end
end

function Pandoc(doc)
  -- Only apply to Typst output
  if not FORMAT:match('typst') then return nil end

  local bib = doc.meta.bibliography
  if not bib then return nil end

  -- Use the consolidated citation-style parameter
  local style = doc.meta['citation-style'] or "ieee"
  local style_str = stringify(style)

  local refs_div_idx = nil
  local refs_header_idx = nil
  local appendix_header_idx = nil

  -- Scan for insertion points or placeholders
  for i, block in ipairs(doc.blocks) do
    if block.identifier == "refs" then
      refs_div_idx = i
    elseif block.t == "Header" then
      local txt = stringify(block.content):lower()
      if txt == "references" or txt == "bibliography" then
        refs_header_idx = i
      elseif txt:find("appendix") or txt:find("anhang") then
        if not appendix_header_idx then appendix_header_idx = i end
      end
    end
  end

  -- Construct the Typst bibliography command
  local bib_typst = "\n#set bibliography(style: \"" .. style_str .. "\", title: none)\n"
  bib_typst = bib_typst .. "#bibliography(" .. get_bib_path(bib) .. ")\n"
  local raw = pandoc.RawBlock('typst', bib_typst)

  -- Move the bibliography to the desired location
  local found = false
  if refs_div_idx then
    -- 1. Replace the ::: {#refs} ::: placeholder if it exists
    doc.blocks[refs_div_idx] = raw
    found = true
  elseif refs_header_idx then
    -- 2. Insert immediately after the "References" Level 1 header
    table.insert(doc.blocks, refs_header_idx + 1, raw)
    found = true
  elseif appendix_header_idx then
    -- 3. If no references header exists, insert before the first Appendix
    table.insert(doc.blocks, appendix_header_idx, raw)
    found = true
  end

  -- Only suppress the default bibliography if we successfully found a custom location for it.
  -- This prevents citations from being lost in documents that don't have these markers.
  if found then
    doc.meta.bibliography = nil
  end

  return doc
end
