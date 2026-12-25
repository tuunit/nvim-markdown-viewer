-- Highlight queries for the Markdown view, derived from nvim-treesitter's Markdown queries
-- (Apache-2.0) and MDeiml/tree-sitter-markdown.
--
-- Differences from the upstream queries: link targets are hidden, heading markers take
-- their trailing space with them, setext underlines are hidden, and code block bodies get
-- the default code color instead of `markup.raw.block`.
local M = {}

M.markdown = [[
(setext_heading
  (paragraph) @markup.heading.1
  (setext_h1_underline) @markup.heading.1)

(setext_heading
  (paragraph) @markup.heading.2
  (setext_h2_underline) @markup.heading.2)

(setext_heading
  [(setext_h1_underline) (setext_h2_underline)] @conceal
  (#set! conceal_lines ""))

((atx_heading (atx_h1_marker)) @markup.heading.1 (#set! priority 90))
((atx_heading (atx_h2_marker)) @markup.heading.2 (#set! priority 90))
((atx_heading (atx_h3_marker)) @markup.heading.3 (#set! priority 90))
((atx_heading (atx_h4_marker)) @markup.heading.4 (#set! priority 90))
((atx_heading (atx_h5_marker)) @markup.heading.5 (#set! priority 90))
((atx_heading (atx_h6_marker)) @markup.heading.6 (#set! priority 90))

(atx_heading
  [
    (atx_h1_marker)
    (atx_h2_marker)
    (atx_h3_marker)
    (atx_h4_marker)
    (atx_h5_marker)
    (atx_h6_marker)
  ] @conceal
  (#offset! @conceal 0 0 0 1)
  (#set! conceal ""))

(pipe_table_header (pipe_table_cell) @markup.heading)
(pipe_table_header "|" @punctuation.special)
(pipe_table_row "|" @punctuation.special)
(pipe_table_delimiter_row "|" @punctuation.special)
(pipe_table_delimiter_cell) @punctuation.special

((indented_code_block) @default (#set! priority 90))

(fenced_code_block
  (code_fence_content) @default
  (#set! priority 90))

(fenced_code_block
  (fenced_code_block_delimiter) @markup.raw.block
  (#set! conceal_lines ""))

(fenced_code_block (info_string) @label)

(link_destination) @markup.link.url

[
  (link_title)
  (link_label)
] @markup.link.label

((link_label) . ":" @punctuation.delimiter)

[
  (list_marker_plus)
  (list_marker_minus)
  (list_marker_star)
  (list_marker_dot)
  (list_marker_parenthesis)
] @markup.list

(thematic_break) @punctuation.special

(task_list_marker_unchecked) @markup.list.unchecked
(task_list_marker_checked) @markup.list.checked

((block_quote) @markup.quote (#set! priority 90))

([
  (plus_metadata)
  (minus_metadata)
] @keyword.directive
  (#set! priority 90))

[
  (block_continuation)
  (block_quote_marker)
] @punctuation.special

(backslash_escape) @string.escape
]]

M.markdown_inline = [[
(code_span) @markup.raw.inline

(emphasis) @markup.italic

(strong_emphasis) @markup.strong

(strikethrough) @markup.strikethrough

[
  (backslash_escape)
  (hard_line_break)
] @string.escape

([
  (code_span_delimiter)
  (emphasis_delimiter)
] @conceal
  (#set! conceal ""))

(inline_link ["[" "(" ")"] @markup.link)

((inline_link "[" @conceal) (#set! conceal ""))

(image
  [
    "!"
    "["
    "]"
    "("
    (link_destination)
    ")"
  ] @markup.link
  (#set! conceal ""))

(full_reference_link
  [
    "["
    "]"
    (link_label)
  ] @markup.link
  (#set! conceal ""))

(collapsed_reference_link
  [
    "["
    "]"
  ] @markup.link
  (#set! conceal ""))

(shortcut_link
  [
    "["
    "]"
  ] @markup.link
  (#set! conceal ""))

[
  (link_destination)
  (uri_autolink)
] @markup.link.url

[
  (link_label)
  (link_text)
  (link_title)
  (image_description)
] @markup.link.label

((entity_reference) @character.special
  (#eq? @character.special "&nbsp;")
  (#set! conceal " "))

((entity_reference) @character.special
  (#eq? @character.special "&lt;")
  (#set! conceal "<"))

((entity_reference) @character.special
  (#eq? @character.special "&gt;")
  (#set! conceal ">"))

((entity_reference) @character.special
  (#eq? @character.special "&amp;")
  (#set! conceal "&"))

((entity_reference) @character.special
  (#eq? @character.special "&quot;")
  (#set! conceal "\""))

((entity_reference) @character.special
  (#any-of? @character.special "&ensp;" "&emsp;")
  (#set! conceal " "))
]]

-- Links: the label stays, everything after it is hidden, and the label carries the target.
M.links = [[
(inline_link (link_text) @text (link_destination) @dest) @link
(image (image_description) @text (link_destination) @dest) @link
(full_reference_link (link_text) @text (link_label) @ref) @link
(collapsed_reference_link (link_text) @text) @link
(shortcut_link (link_text) @text) @link
(uri_autolink) @auto
]]

M.definitions = [[
(link_reference_definition (link_label) @ref (link_destination) @dest)
]]

-- Blocks that are drawn instead of highlighted, and list items, whose wrapped rows hang.
M.structure = [[
(pipe_table) @table
(thematic_break) @rule
(list_item) @item
]]

return M
