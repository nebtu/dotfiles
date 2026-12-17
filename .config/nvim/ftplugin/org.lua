vim.wo.conceallevel = 2

-- Emacs-style C-RET: insert a heading at the same level after the current subtree
vim.keymap.set({ "n", "i" }, "<c-cr>", function()
	require("orgmode").action("org_mappings.insert_heading_respect_content")
end, { buffer = true, silent = true, desc = "Insert heading after subtree" })

-- Emacs-style M-RET: new heading/list item/checkbox below, depending on context
vim.keymap.set({ "n", "i" }, "<s-cr>", function()
	require("orgmode").action("org_mappings.meta_return")
end, { buffer = true, silent = true, desc = "Insert heading/item below" })
