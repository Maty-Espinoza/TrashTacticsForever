-- Pruebas fuera del juego con una API simulada mínima. Ejecutar: lua5.1 tests/run.lua (desde la raíz).
local TTF = { dungeons = {}, dungeonOrder = {} }
function TTF:RegisterDungeon(k, d) self.dungeons[k] = d; table.insert(self.dungeonOrder, k) end
function TTF:Readable(v) return v end
TTF.db = { profile = { race = "AUTO", class = "AUTO", role = "AUTO" }, aggro = { enabled = true } }

local levels = { player = 15 }
function UnitLevel(u) return levels[u] end
function UnitClass() return "Guerrero", "WARRIOR" end
function UnitRace() return "Trol", "Troll" end
function CreateFrame() return { RegisterEvent = function() end, SetScript = function() end } end

local function load(path) local chunk = assert(loadfile(path)); chunk("TrashTacticsForever", TTF) end
load("Profile.lua"); load("Loot.lua"); load("Aggro.lua"); load("Data/RagefireChasm.lua")

local fails = 0
local function check(name, cond) if cond then print("ok   " .. name) else fails = fails + 1; print("FAIL " .. name) end end

-- Radio de aggro
levels.mob = 16
check("radio +1 nivel = 21", TTF.Aggro:Radius("mob") == 21)
levels.mob = -1
check("jefe calavera = 45", TTF.Aggro:Radius("mob") == 45)
levels.mob = 1; levels.player = 30
check("radio mínimo 5", TTF.Aggro:Radius("mob") == 5)

levels.player = 15
-- Estado según tramo de distancia
levels.mob = 15
local band
TTF.Aggro.DistanceBand = function() return band[1], band[2] end
band = { 0, 10 };   check("a 10 yd te ataca", TTF.Aggro:Status("mob") == "IN")
band = { 10, 28 };  check("entre 10 y 28 es incierto", TTF.Aggro:Status("mob") == "NEAR")
band = { 28, 100 }; check("más de 28 no te ataca", TTF.Aggro:Status("mob") == "OUT")

-- Perfil
check("rol automático de guerrero = tanque", TTF.Profile:GetRole() == "TANK")
TTF.db.profile.role = "MELEE"
check("rol elegido en el menú manda", TTF.Profile:GetRole() == "MELEE")

-- Loot desde AtlasLoot simulado
local d = TTF.dungeons.RFC
local packOgg = d.packs[3]
local items, src = TTF.Loot:ForPack(d, packOgg)
check("sin AtlasLoot usa respaldo", src == "Trash Tactics" and #items == 3)
AtlasLoot = { ItemDB = { Storage = { AtlasLootClassic_DungeonsAndRaids = {
  RagefireChasm = { items = { { npcID = 11517, [1] = { { 1, 111 }, { 2, 222 }, { 3, 111 } } } } },
} } } }
items, src = TTF.Loot:ForPack(d, packOgg)
check("con AtlasLoot lee sus ítems sin duplicados", src == "AtlasLoot" and #items == 2)
items, src = TTF.Loot:ForPack(d, d.packs[1])
check("pack de trash sin loot", #items == 0)

-- Datos
for i, p in ipairs(d.packs) do
  for _, key in ipairs(p.mobs) do check("pack " .. i .. " mob " .. key .. " existe", d.mobs[key] ~= nil) end
end

if fails > 0 then print(fails .. " fallos"); os.exit(1) end
print("todo ok")
