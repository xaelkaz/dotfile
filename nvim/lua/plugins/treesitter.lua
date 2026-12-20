return {
  {
    "nvim-treesitter/nvim-treesitter",
    -- Upstream cambió su rama principal a "main", una reescritura sin
    -- `nvim-treesitter.configs`. Esta config usa la API de "master".
    branch = "master",
    build = ":TSUpdate",
    -- Neovim 0.12 removed the `all = false` compatibility shape for query
    -- handlers: match[id] is now always a TSNode[], never a bare TSNode.
    -- nvim-treesitter's master branch still registers handlers written against
    -- the old shape (see lua/nvim-treesitter/query_predicates.lua), which makes
    -- markdown/hurl/html injections throw "attempt to call method 'range'".
    -- Normalize the match table at registration time until we move to `main`.
    init = function()
      local tsq = vim.treesitter.query
      local function compat(register)
        return function(name, handler, opts)
          if type(opts) == "table" and opts.all == false then
            local inner = handler
            handler = function(match, ...)
              local single = {}
              for id, nodes in pairs(match) do
                single[id] = type(nodes) == "table" and nodes[#nodes] or nodes
              end
              return inner(single, ...)
            end
          end
          return register(name, handler, opts)
        end
      end
      tsq.add_predicate = compat(tsq.add_predicate)
      tsq.add_directive = compat(tsq.add_directive)
    end,
    config = function()
      local config = require("nvim-treesitter.configs")
      config.setup({
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end
  }
}
