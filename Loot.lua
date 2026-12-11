-- Fuente del loot: AtlasLoot (si está instalado) o la lista de respaldo de nuestros datos.
-- No copiamos datos de AtlasLoot: los leemos en el juego desde el addon que tú instalaste.
local _, TTF = ...
local Loot = {}
TTF.Loot = Loot

-- Módulos de AtlasLoot que traen mazmorras (se cargan bajo demanda).
local MODULES = { "AtlasLootClassic_DungeonsAndRaids", "AtlasLootForever_DungeonsAndRaids" }

local function loadModules()
  if Loot.loaded then return end
  Loot.loaded = true
  local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
  if not load then return end
  for _, name in ipairs(MODULES) do pcall(load, name) end
end

local function collectItems(bossTable, out)
  for key, diff in pairs(bossTable) do
    if type(key) == "number" and type(diff) == "table" then
      for _, entry in ipairs(diff) do
        local id = type(entry) == "table" and entry[2]
        if type(id) == "number" then out[#out + 1] = id end
      end
    end
  end
end

-- Busca en AtlasLoot la mazmorra (por clave) y el jefe (por npcID).
function Loot:FromAtlasLoot(contentKey, npcID)
  local AL = _G.AtlasLoot
  if not (AL and AL.ItemDB and AL.ItemDB.Storage and contentKey and npcID) then return nil end
  loadModules()
  for _, storage in pairs(AL.ItemDB.Storage) do
    local content = rawget(storage, contentKey) or storage[contentKey]
    if type(content) == "table" and type(content.items) == "table" then
      for _, boss in ipairs(content.items) do
        local ids = boss.npcID
        local match = ids == npcID
        if type(ids) == "table" then
          for _, id in ipairs(ids) do if id == npcID then match = true end end
        end
        if match then
          local out, seen, unique = {}, {}, {}
          collectItems(boss, out)
          for _, id in ipairs(out) do
            if not seen[id] then seen[id] = true; unique[#unique + 1] = id end
          end
          if #unique > 0 then return unique end
        end
      end
    end
  end
  return nil
end

-- Devuelve (lista de itemIDs, fuente) para un pack.
function Loot:ForPack(dungeon, pack)
  if pack.boss then
    local mob = dungeon.mobs[pack.boss]
    local ok, items = pcall(self.FromAtlasLoot, self, dungeon.atlasLootKey, mob and mob.npcID)
    if ok and items then return items, "AtlasLoot" end
  end
  return pack.loot or {}, "Trash Tactics"
end
