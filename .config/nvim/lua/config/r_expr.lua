-- Replacement for jet.ark's `get_expr()`: finds the R expression to send for <s-cr>, `Qie`, `]e`.
--
-- The unit is the innermost statement around the cursor: the statement inside the
-- nearest enclosing `{ ... }` block, or the top-level expression outside any block.
-- So inside a function body, only the current line (or the multi-line call /
-- if-block / loop starting on it) runs; on the `function(...) {` or closing `}` line,
-- the whole enclosing statement runs.
--
-- jet.ark does almost the same, but looks up the node at the exact cursor column.
-- With the cursor in the indentation, that node is the `{ }` block itself, so it
-- walks up to the whole function.
local M = {}

local block_types = { program = true, braced_expression = true }

---@param pos jet.send.Pos
---@return jet.send.Range?
function M.get_expr(pos)
	local buf = pos.buf or vim.api.nvim_get_current_buf()
	local txt = vim.api.nvim_buf_get_lines(buf, pos.row, pos.row + 1, false)[1]
	if not txt then
		return
	end
	local first = txt:find("%S")
	if not first then
		return
	end
	-- clamp the column to the line's text, skipping indentation and trailing space
	local last = #txt:match("^(.-)%s*$")
	local col = math.min(math.max(pos.col, first - 1), last - 1)

	local node = vim.treesitter.get_node({
		bufnr = buf,
		pos = { pos.row, col },
		-- needed for code chunks in quarto/markdown
		ignore_injections = false,
	})
	if not node then
		return
	end
	if node:type() == "program" then
		-- (zero-width lookup at the very start of an injected chunk returns `program` itself)
		node = node:named_descendant_for_range(pos.row, col, pos.row, col + 1) or node:child(0)
	end

	-- a `{` or `}` alone isn't a statement: treat it as part of its block
	if (node:type() == "{" or node:type() == "}") and node:parent() then
		node = node:parent()
	end

	for _ = 1, 200 do
		local parent = node:parent()
		if not parent or block_types[parent:type()] then
			break
		end
		node = parent
	end
	if node:type() == "program" then
		return
	end

	local start_row, start_col, end_row, end_col = node:range(false)
	return require("jet.core.send.range").new({
		buf = buf,
		start_row = start_row,
		start_col = start_col,
		end_row = end_row,
		end_col = end_col,
	})
end

return M
