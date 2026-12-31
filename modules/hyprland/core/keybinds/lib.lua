local lib = {}

local names = {
  Return = "ENTER",
  Tab = "TAB",
  Escape = "ESC",
  BackSpace = "RETROCESO",
  PRINT = "IMPR PANT",
  space = "ESPACIO",
  comma = ",",
  period = ".",
  left = "←",
  right = "→",
  up = "↑",
  down = "↓",
}

local function readable(keys)
  local parts = {}
  for part in keys:gmatch("[^%s+]+") do
    parts[#parts + 1] = names[part] or part
  end
  return table.concat(parts, " + ")
end

function lib.section(name)
  return function(keys, label, action, options)
    local flags = {}
    for key, value in pairs(options or {}) do
      flags[key] = value
    end
    if label then
      flags.description = table.concat({ name, flags.shown or readable(keys), label }, " | ")
    end
    flags.shown = nil
    hl.bind(keys, action, flags)
  end
end

function lib.run(command)
  return hl.dsp.exec_cmd(command)
end

function lib.panel(action)
  return hl.dsp.exec_cmd("quickshell ipc call uiState " .. action)
end

function lib.notice(kind, command)
  return function()
    if command then
      hl.dispatch(hl.dsp.exec_cmd(command))
    end
    hl.dispatch(hl.dsp.event("osd " .. kind))
  end
end

return lib
