-- author-map.lua
-- Standardizes author metadata for Curtin University report templates.
-- This filter ensures custom YAML fields (student-id, role, contribution-pc)
-- are robustly mapped to standard variables that Quarto passes to Typst templates.

function Meta(meta)
  local function process_authors(authors)
    if not authors or type(authors) ~= 'table' then return end

    for i = 1, #authors do
      local author = authors[i]
      if type(author) == 'table' then
        local sid, r, pc

        -- Extraction logic: check for custom fields in various possible Quarto AST locations
        local function extract(src)
          if not src or type(src) ~= 'table' then return end
          sid = sid or src['student-id'] or src['student_id']
          r = r or src['role'] or src['contribution']
          pc = pc or src['contribution-pc'] or src['contribution_pc'] or src['percentage']
        end

        -- Check double-nested metadata (often seen in Quarto's normalized output)
        if author.metadata and type(author.metadata) == 'table' then
          extract(author.metadata.metadata)
          extract(author.metadata)
        end

        -- Check top-level author fields
        extract(author)

        -- Mapping: Push found values into standard Pandoc/Typst fields
        -- id -> maps to Student ID (Only for report/assignment)
        -- orcid -> maps to Role
        -- email -> maps to Contribution %

        -- Logic: If doc-type is thesis, we typically use mat-number,
        -- but we still map id for consistency if needed.
        -- Description says "remove student-id from thesis template".

        local doc_type = meta['doc-type'] and pandoc.utils.stringify(meta['doc-type']) or "thesis"

        if sid and doc_type ~= "thesis" then
          author['id'] = sid
        end

        if r then author['orcid'] = r end
        if pc then author['email'] = pc end
      end
    end
  end

  -- Apply mappings
  process_authors(meta['by-author'])
  process_authors(meta['author'])

  -- Provide a root-level convenience variable for the first author's ID
  -- (used in single-author layouts for report/assignment)
  local doc_type = meta['doc-type'] and pandoc.utils.stringify(meta['doc-type']) or "thesis"
  if doc_type ~= "thesis" then
    local authors = meta['by-author'] or meta['author']
    if authors and type(authors) == 'table' and #authors > 0 then
      local first = authors[1]
      if type(first) == 'table' and first.id then
        meta['first-author-id'] = first.id
      end
    end
  end

  return meta
end
