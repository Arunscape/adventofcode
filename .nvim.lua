-- 1. Ensure ocamllsp attaches in standalone script folders (no dune-project required)
-- Works on Neovim 0.11+ native vim.lsp.config or lspconfig
if vim.lsp.config then
  vim.lsp.config("ocamllsp", {
    root_markers = { ".nvim.lua", ".merlin", "dune-project", ".git" },
  })
  vim.lsp.enable("ocamllsp")
end

-- 2. OCaml buffer-local settings and convenient AoC runners
local group = vim.api.nvim_create_augroup("AocOcaml", { clear = true })

local function run_and_notify(title, cmd)
  vim.cmd("write")
  vim.system({ "sh", "-c", cmd }, { text = true }, function(res)
    vim.schedule(function()
      local stdout = vim.trim(res.stdout or "")
      local stderr = vim.trim(res.stderr or "")
      local level = (res.code == 0) and vim.log.levels.INFO or vim.log.levels.ERROR

      local msg
      if res.code ~= 0 then
        msg = stderr ~= "" and stderr or (stdout ~= "" and stdout or ("Exited with code " .. tostring(res.code)))
      elseif stdout ~= "" and stderr ~= "" then
        msg = stdout .. "\n\n[stderr]\n" .. stderr
      elseif stdout ~= "" then
        msg = stdout
      elseif stderr ~= "" then
        msg = stderr
      else
        msg = "(no output)"
      end

      vim.notify(msg, level, { title = title })
    end)
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "ocaml",
  callback = function(ev)
    -- Standard 2-space indentation for OCaml
    vim.bo[ev.buf].shiftwidth = 2
    vim.bo[ev.buf].tabstop = 2
    vim.bo[ev.buf].expandtab = true

    -- Run current script via ocaml toplevel (<leader>r)
    vim.keymap.set("n", "<leader>r", function()
      local file = vim.fn.expand("%:t")
      local dir = vim.fn.expand("%:p:h")
      local cmd = string.format(
        "cd %s && ocaml %s < input",
        vim.fn.shellescape(dir),
        vim.fn.shellescape(file)
      )
      run_and_notify("OCaml: " .. file, cmd)
    end, { buffer = ev.buf, desc = "Run OCaml script" })

    -- Compile with ocamlfind ocamlopt -O2 and run (<leader>R) for heavy inputs
    vim.keymap.set("n", "<leader>R", function()
      local file = vim.fn.expand("%:t")
      local dir = vim.fn.expand("%:p:h")
      local cmd = string.format(
        "cd %s && ocamlfind ocamlopt -O2 -package base,stdio -linkpkg -o /tmp/aoc_sol %s && /tmp/aoc_sol < input",
        vim.fn.shellescape(dir),
        vim.fn.shellescape(file)
      )
      run_and_notify("OCaml Native: " .. file, cmd)
    end, { buffer = ev.buf, desc = "Compile & run native OCaml" })
  end,
})
