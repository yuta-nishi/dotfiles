local function get_file_name()
  return vim.api.nvim_buf_get_name(0)
end

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        markdown = { "rumdl" },
        mysql = { "sqruff" },
        plsql = { "sqruff" },
        sh = { "shellcheck" },
        sql = { "sqruff" },
        swift = { "swiftlint" },
        xml = { "xmllint" },
        yaml = { "arbitre" },
      },
      linters = {
        -- rumdl writes JSON to stdout, but nvim-lint's bundled definition reads stderr.
        rumdl = {
          stream = "stdout",
        },
        shellcheck = {
          -- sourceされたファイルも解析対象にし、SC1091(source先未追跡)の誤検知や
          -- source先変数の未使用判定ミスを防ぐ
          prepend_args = { "-x", "-P", "SCRIPTDIR" },
        },
        arbitre = {
          condition = function(ctx)
            return ctx.filename:match("%.github/") ~= nil
          end,
          cmd = "arbitre",
          stdin = true,
          args = {
            "--format",
            "json",
            "--stdin-filename",
            get_file_name,
            "-",
          },
          ignore_exitcode = true,
          parser = function(output)
            if output == "" then
              return {}
            end
            local decoded = vim.json.decode(output)
            if decoded == nil then
              return {}
            end
            local severities = {
              error = vim.diagnostic.severity.ERROR,
              warn = vim.diagnostic.severity.WARN,
              info = vim.diagnostic.severity.INFO,
            }
            local diagnostics = {}
            for _, item in ipairs(decoded) do
              table.insert(diagnostics, {
                lnum = item.line - 1,
                end_lnum = item.end_line - 1,
                col = item.column - 1,
                end_col = item.end_column,
                severity = severities[item.severity] or vim.diagnostic.severity.WARN,
                source = "arbitre: " .. item.id,
                message = item.message,
              })
            end
            return diagnostics
          end,
        },
        xmllint = {
          cmd = "xmllint",
          args = { "--noout" },
          stream = "stderr",
          ignore_exitcode = true,
          parser = require("lint.parser").from_pattern(
            "^.-:(%d+): [^:]+ : (.+)$",
            { "lnum", "message" },
            nil,
            { source = "xmllint" }
          ),
        },
      },
    },
  },
}
