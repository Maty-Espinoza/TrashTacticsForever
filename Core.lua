-- Trash Tactics Forever: núcleo del addon (namespace, base de datos guardada, comandos).
local ADDON_NAME, TTF = ...
_G.TrashTacticsForever = TTF

TTF.dungeons = {}       -- se llena desde Data\*.lua
TTF.dungeonOrder = {}

local defaults = {
  profile = { race = "AUTO", class = "AUTO", role = "AUTO" },
  aggro = { enabled = true, hud = true, nameplates = true },
  ui = { dungeon = "RFC", pack = 1 },
}

local function copyDefaults(src, dst)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      copyDefaults(v, dst[k])
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

function TTF:RegisterDungeon(key, data)
  self.dungeons[key] = data
  table.insert(self.dungeonOrder, key)
end

function TTF:Print(msg)
  print("|cffff8000Trash Tactics|r: " .. tostring(msg))
end

-- En Forever (API de Midnight) muchos valores pueden ser "secretos" en combate o en instancias.
-- Esta función devuelve el valor solo si se puede usar en cálculos.
function TTF:Readable(value)
  if value == nil then return nil end
  if issecretvalue and issecretvalue(value) then return nil end
  return value
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
    TrashTacticsForeverDB = TrashTacticsForeverDB or {}
    copyDefaults(defaults, TrashTacticsForeverDB)
    TTF.db = TrashTacticsForeverDB
  elseif event == "PLAYER_LOGIN" then
    if TTF.Aggro then TTF.Aggro:Init() end
  end
end)

SLASH_TRASHTACTICSFOREVER1 = "/ttf"
SLASH_TRASHTACTICSFOREVER2 = "/trashtactics"
SlashCmdList.TRASHTACTICSFOREVER = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "aggro" then
    TTF.db.aggro.enabled = not TTF.db.aggro.enabled
    TTF:Print("Rango de aggro: " .. (TTF.db.aggro.enabled and "activado" or "desactivado"))
    if TTF.Aggro then TTF.Aggro:Refresh() end
  elseif msg == "help" then
    TTF:Print("/ttf abre la ventana. /ttf aggro activa o desactiva el rango de aggro.")
  else
    TTF.UI:Toggle()
  end
end
