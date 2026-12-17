-- quarto-nvim only activates itself for quarto buffers; also use it (otter LSP
-- for chunks + the cell runner behind <c-cr>) in rmarkdown
require("quarto").activate()
