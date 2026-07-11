local M = {}

local actions = {
  { label = "Build le modèle", command = "build" },
  { label = "Tester le modèle", command = "test" },
  { label = "Compiler le modèle", command = "compile" },
  { label = "Prévisualiser le modèle", command = "show" },
  { label = "Afficher le lineage (+modèle+)", command = "ls", lineage = true },
}

local function context()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.fn.fnamemodify(file, ":e") ~= "sql" then
    return nil, "Le buffer courant n'est pas un modèle SQL"
  end

  local project_file = vim.fs.find("dbt_project.yml", {
    path = vim.fs.dirname(file),
    upward = true,
    type = "file",
  })[1]
  if not project_file then
    return nil, "Aucun dbt_project.yml trouvé"
  end

  return {
    cwd = vim.fs.dirname(project_file),
    model = vim.fn.fnamemodify(file, ":t:r"),
  }
end

local function dbt_command()
  if vim.fn.executable("dbt") == 1 then
    return { "dbt" }
  end
  if vim.fn.executable("uv") == 1 then
    return { "uv", "run", "dbt" }
  end
end

local function run(action, ctx)
  local command = dbt_command()
  if not command then
    vim.notify("dbt est introuvable dans le PATH", vim.log.levels.ERROR)
    return
  end

  local selector = action.lineage and ("+" .. ctx.model .. "+") or ctx.model
  vim.list_extend(command, { action.command, "--select", selector })

  Snacks.terminal.open(command, {
    cwd = ctx.cwd,
    auto_close = false,
    win = { position = "bottom", height = 0.4 },
  })
end

function M.menu()
  local ctx, err = context()
  if not ctx then
    vim.notify(err, vim.log.levels.WARN)
    return
  end

  vim.ui.select(actions, {
    prompt = "dbt · " .. ctx.model,
    format_item = function(action)
      return action.label
    end,
  }, function(action)
    if action then
      run(action, ctx)
    end
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("DbtModel", M.menu, {
    desc = "Actions dbt sur le modèle courant",
  })
end

return M
