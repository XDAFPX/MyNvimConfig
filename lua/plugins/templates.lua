local function get_csharp_namespace(config)
  -- 1. Grab the current file's absolute path from skel-nvim's config payload
  local filepath = config.filename or vim.api.nvim_buf_get_name(0)
  if filepath == "" then return "MyNamespace" end

  local file_dir = vim.fs.dirname(filepath)
  local current_dir = file_dir
  local sub_folders = {}
  local found_namespace = nil

  -- 2. Walk upwards through parent directories
  while current_dir and current_dir ~= "/" and current_dir ~= "." do
    -- Search for any existing C# files in the current directory level
    local cs_files = vim.fs.find(function(name, _)
      return name:match("%.cs$") and not name:match("cs%.skel$")
    end, { path = current_dir, limit = 5, type = "file" })

    -- Inspect found files to parse their declared namespace
    for _, cs_file in ipairs(cs_files) do
      local f = io.open(cs_file, "r")
      if f then
        for line in f:lines() do
          -- Matches: namespace DAFP.GAME; or namespace DAFP.GAME {
          local ns = line:match("^%s*namespace%s+([%w%.]+)")
          if ns then
            found_namespace = ns
            break
          end
        end
        f:close()
      end
      if found_namespace then break end
    end

    -- If a namespace is discovered, stop climbing the directory tree
    if found_namespace then
      break
    end

    -- If no C# namespace is found here, log the current folder name and step up
    local parent = vim.fs.dirname(current_dir)
    local base = vim.fs.basename(current_dir)
    if base and base ~= "" then
      table.insert(sub_folders, 1, base) -- Prepend folder name to preserve hierarchy
    end
    
    -- Stop climbing if we hit the root structure marker
    local root_marker = vim.fs.find({ "*.csproj", "*.sln" }, { path = current_dir, limit = 1, upward = false })
    if #root_marker > 0 or parent == current_dir then
      break
    end

    current_dir = parent
  end

  -- 3. Construct and format the final namespace output
  local final_namespace = ""
  if found_namespace then
    final_namespace = found_namespace
    if #sub_folders > 0 then
      final_namespace = final_namespace .. "." .. table.concat(sub_folders, ".")
    end
  else
    -- Fallback strategy: Construct namespace using the root .csproj directory anchor
    local root_match = vim.fs.find({ "*.csproj", "*.sln" }, { path = file_dir, upward = true })[1]
    if root_match then
      local project_root = vim.fs.dirname(root_match)
      local relative_dir = file_dir:sub(#project_root + 2)
      final_namespace = relative_dir:gsub("[/\\]", ".")
    else
      -- Absolute fallback: Use immediate parent folder name
      final_namespace = vim.fs.basename(file_dir) or "MyNamespace"
    end
  end

  -- Sanitize character errors (remove spaces or hyphens illegal in C# namespaces)
  final_namespace = final_namespace:gsub("[%s%-]", "")
  return final_namespace
end

return {
  {
    'motosir/skel-nvim',
    config = function()
      -- FIX: Import the defaults module so "skeld" is defined!
      local skeld = require("skel-nvim.defaults")

      require("skel-nvim").setup({
        -- file pattern -> template mappings
        mappings = {
          ['*.cs'] = "cs.skel",
          ['*.py'] = "py.skel",
        },

        substitutions = {
          ['FILENAME']             = skeld.get_filename,
          ['NAME']                 = skeld.get_author,
          ['DATE']                 = skeld.get_date,
          ['CPP_HDR_GUARD']        = skeld.get_cppheaderguard,
          ['CPP_TEST_HDR_GUARD']   = skeld.get_testheaderguard,
          ['CPP_HDR_INCLUDE']      = skeld.get_headerinclude,
          ['CLASS_NAME']           = skeld.get_classname2,
          ['NAMESPACE_OPEN']       = skeld.get_namespaceopen,
          ['NAMESPACE_CLOSE']      = skeld.get_namespaceclose,
          ['CS_NAMESPACE']         = get_csharp_namespace,
        },

        -- Misc global config available to substitution callback functions
        author = "DAFP"
      })
    end
  },
}
