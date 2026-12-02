Config = {}

-- Colores de canales
Config.Colors = {
  ooc   = '#8f8f8f',
  me    = '#c084fc',
  do    = '#60a5fa',
  tw    = '#38bdf8',
  ad    = '#f59e0b',
  staff = '#ef4444',
  job   = '#22c55e',
  radio = '#22d3ee',
  ems   = '#ef4444',
  police= '#3b82f6'
}

-- Permisos por grupo QBCore
Config.Perms = {
  staff = 'admin', -- mínimo required group
}

-- Keybind para abrir/cerrar input
Config.OpenKey = 't' -- chat abierto

-- Límite de historial en UI
Config.MaxMessages = 200

-- Comandos habilitados
Config.Commands = {
  ooc   = true,
  me    = true,
  do    = true,
  tw    = true,
  ad    = true,
  ['911'] = true,
  ['311'] = true,
  staff = true,
  job   = true,
  pm    = true,
  r     = true,
  clear = true,
  mute  = true
}

-- Filtrado básico
Config.BlockedWords = {
}
