local M = {}

local actions = {
  { label = "Build le modèle", command = "build" },
  { label = "Tester le modèle", command = "test" },
  { label = "Compiler le modèle", command = "compile" },
  { label = "Prévisualiser le modèle", command = "show" },
  { label = "Afficher le lineage (+modèle+)", command = "ls", lineage = true },
}

local function project_root(file)
  local project_file = vim.fs.find("dbt_project.yml", {
    path = vim.fs.dirname(file),
    upward = true,
    type = "file",
  })[1]

  return project_file and vim.fs.dirname(project_file) or nil
end

local function context()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.fn.fnamemodify(file, ":e") ~= "sql" then
    return nil, "Le buffer courant n'est pas un modèle SQL"
  end

  local root = project_root(file)
  if not root then
    return nil, "Aucun dbt_project.yml trouvé"
  end

  return {
    cwd = root,
    model = vim.fn.fnamemodify(file, ":t:r"),
  }
end

local function call_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local column = vim.api.nvim_win_get_cursor(0)[2] + 1
  local patterns = {
    { kind = "source", pattern = "source%s*%(%s*[\"']([^\"']+)[\"']%s*,%s*[\"']([^\"']+)[\"']%s*%)" },
    { kind = "ref", pattern = "ref%s*%(%s*[\"'][^\"']+[\"']%s*,%s*[\"']([^\"']+)[\"']%s*%)" },
    { kind = "ref", pattern = "ref%s*%(%s*[\"']([^\"']+)[\"']%s*%)" },
  }

  for _, candidate in ipairs(patterns) do
    local offset = 1
    while true do
      local start_col, end_col, first, second = line:find(candidate.pattern, offset)
      if not start_col then
        break
      end
      if column >= start_col and column <= end_col then
        if candidate.kind == "source" then
          return { kind = "source", source = first, name = second }
        end
        return { kind = "ref", name = first }
      end
      offset = end_col + 1
    end
  end
end

local function dbt_files(root, extension)
  return vim.fs.find(function(name, path)
    local full_path = path .. "/" .. name
    return name:match(extension) ~= nil and not full_path:find("/target/", 1, true)
  end, { path = root, type = "file", limit = math.huge })
end

local function ref_locations(root, model)
  local filename = model .. ".sql"
  return vim.fs.find(function(name, path)
    return name == filename and not (path .. "/"):find("/target/", 1, true)
  end, { path = root, type = "file", limit = math.huge })
end

local function yaml_value(value)
  value = vim.trim(value):gsub("%s+#.*$", "")
  return value:gsub("^[\"']", ""):gsub("[\"']$", "")
end

local function source_locations(root, source, table_name)
  local locations = {}

  for _, path in ipairs(dbt_files(root, "%.ya?ml$")) do
    local ok, lines = pcall(vim.fn.readfile, path)
    if ok then
      for line_number, line in ipairs(lines) do
        local indent, name = line:match("^(%s*)%-%s*name:%s*(.-)%s*$")
        if name and yaml_value(name) == source then
          local source_indent = #indent
          local tables_indent

          for index = line_number + 1, #lines do
            local nested_line = lines[index]
            local nested_indent = #(nested_line:match("^(%s*)") or "")
            local nested_name = nested_line:match("^%s*%-%s*name:%s*(.-)%s*$")

            if nested_name and nested_indent <= source_indent then
              break
            end
            if nested_line:match("^%s*tables:%s*$") and nested_indent > source_indent then
              tables_indent = nested_indent
            elseif tables_indent and nested_name and nested_indent > tables_indent then
              if yaml_value(nested_name) == table_name then
                table.insert(locations, { path = path, line = index })
                break
              end
            end
          end
        end
      end
    end
  end

  return locations
end

local function open_location(location)
  vim.cmd.edit(vim.fn.fnameescape(location.path or location))
  if location.line then
    vim.api.nvim_win_set_cursor(0, { location.line, 0 })
    vim.cmd("normal! zz")
  end
end

local function choose_location(locations, root)
  if #locations == 0 then
    return false
  end
  if #locations == 1 then
    open_location(locations[1])
    return true
  end

  vim.ui.select(locations, {
    prompt = "Plusieurs définitions dbt",
    format_item = function(location)
      return vim.fs.relpath(root, location.path or location) or (location.path or location)
    end,
  }, function(location)
    if location then
      open_location(location)
    end
  end)
  return true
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

function M.goto_definition()
  local call = call_under_cursor()
  if not call then
    return false
  end

  local file = vim.api.nvim_buf_get_name(0)
  local root = project_root(file)
  if not root then
    vim.notify("Aucun dbt_project.yml trouvé", vim.log.levels.WARN)
    return true
  end

  local locations
  if call.kind == "ref" then
    locations = ref_locations(root, call.name)
  else
    locations = source_locations(root, call.source, call.name)
  end

  if not choose_location(locations, root) then
    vim.notify("Définition dbt introuvable : " .. call.name, vim.log.levels.WARN)
  end
  return true
end

function M.setup()
  vim.api.nvim_create_user_command("DbtModel", M.menu, {
    desc = "Actions dbt sur le modèle courant",
  })
end

return M
