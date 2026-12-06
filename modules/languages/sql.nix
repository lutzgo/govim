{lib, ...}: {
  vim.languages.sql.enable = true;

  # sqls must never format.  conform falls back to the attached LSP whenever
  # no CLI formatter is available, and sqlfluff (the formatter nvf configures
  # for SQL) is only available in a project that carries a `.sqlfluff`.  In
  # every other project the fallback therefore landed on sqls, whose formatter
  # does not know Jinja: on save it upper-cased `{{ ref('x') }}` to
  # `{{REF('x') }}` and glued clauses it does not know (`qualify`) onto the
  # previous token, breaking dbt models silently.
  #
  # Dropping the capability on attach keeps everything else sqls offers
  # (completion, hover) and leaves sqlfluff in charge of formatting where a
  # project opts in with a config (templater = jinja handles dbt).
  vim.autocmds = [
    {
      event = ["LspAttach"];
      desc = "sqls: never format (not Jinja-aware, breaks dbt models)";
      callback = lib.generators.mkLuaInline ''
        function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client and client.name == "sqls" then
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end
        end
      '';
    }
  ];
}
