-- Perfil del jugador: raza, clase y rol, y qué equipo puede usar.
local _, TTF = ...
local Profile = {}
TTF.Profile = Profile

Profile.races = {
  { key = "AUTO", label = "Automático" },
  { key = "Orc", label = "Orco" }, { key = "Troll", label = "Trol" },
  { key = "Tauren", label = "Tauren" }, { key = "Scourge", label = "No-muerto" },
  { key = "Human", label = "Humano" }, { key = "Dwarf", label = "Enano" },
  { key = "NightElf", label = "Elfo de la noche" }, { key = "Gnome", label = "Gnomo" },
}

Profile.classes = {
  { key = "AUTO", label = "Automático" },
  { key = "WARRIOR", label = "Guerrero" }, { key = "PALADIN", label = "Paladín" },
  { key = "HUNTER", label = "Cazador" }, { key = "ROGUE", label = "Pícaro" },
  { key = "PRIEST", label = "Sacerdote" }, { key = "SHAMAN", label = "Chamán" },
  { key = "MAGE", label = "Mago" }, { key = "WARLOCK", label = "Brujo" },
  { key = "DRUID", label = "Druida" },
}

Profile.roles = {
  { key = "AUTO", label = "Automático" },
  { key = "TANK", label = "Tanque" }, { key = "HEALER", label = "Sanador" },
  { key = "MELEE", label = "DPS cuerpo a cuerpo" }, { key = "RANGED", label = "DPS a distancia (físico)" },
  { key = "CASTER", label = "DPS de hechizos" },
}

local defaultRole = {
  WARRIOR = "TANK", PALADIN = "HEALER", HUNTER = "RANGED", ROGUE = "MELEE", PRIEST = "HEALER",
  SHAMAN = "HEALER", MAGE = "CASTER", WARLOCK = "CASTER", DRUID = "HEALER",
}

-- Pesos por estadística (estimaciones propias para niveles bajos/medios; editables en el futuro).
-- Las claves son las que devuelve C_Item.GetItemStats.
Profile.weights = {
  TANK = {
    ITEM_MOD_STAMINA_SHORT = 1.0, RESISTANCE0_NAME = 0.06, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 1.2,
    ITEM_MOD_AGILITY_SHORT = 0.6, ITEM_MOD_STRENGTH_SHORT = 0.5, ITEM_MOD_DODGE_RATING_SHORT = 1.2,
    ITEM_MOD_PARRY_RATING_SHORT = 1.1, ITEM_MOD_BLOCK_RATING_SHORT = 0.8, ITEM_MOD_BLOCK_VALUE_SHORT = 0.3,
    ITEM_MOD_HIT_RATING_SHORT = 0.4, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 0.8,
  },
  MELEE = {
    ITEM_MOD_STRENGTH_SHORT = 1.0, ITEM_MOD_AGILITY_SHORT = 1.0, ITEM_MOD_ATTACK_POWER_SHORT = 0.5,
    ITEM_MOD_CRIT_RATING_SHORT = 0.9, ITEM_MOD_HIT_RATING_SHORT = 0.9, ITEM_MOD_STAMINA_SHORT = 0.3,
    ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 3.0, RESISTANCE0_NAME = 0.01,
  },
  RANGED = {
    ITEM_MOD_AGILITY_SHORT = 1.0, ITEM_MOD_ATTACK_POWER_SHORT = 0.4, ITEM_MOD_RANGED_ATTACK_POWER_SHORT = 0.4,
    ITEM_MOD_CRIT_RATING_SHORT = 0.8, ITEM_MOD_HIT_RATING_SHORT = 0.8, ITEM_MOD_INTELLECT_SHORT = 0.2,
    ITEM_MOD_STAMINA_SHORT = 0.3, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 2.0,
  },
  CASTER = {
    ITEM_MOD_INTELLECT_SHORT = 1.0, ITEM_MOD_SPELL_POWER_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 0.4,
    ITEM_MOD_CRIT_RATING_SHORT = 0.6, ITEM_MOD_HIT_RATING_SHORT = 0.6, ITEM_MOD_STAMINA_SHORT = 0.3,
  },
  HEALER = {
    ITEM_MOD_INTELLECT_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 0.8, ITEM_MOD_SPELL_POWER_SHORT = 0.9,
    ITEM_MOD_MANA_REGENERATION_SHORT = 1.5, ITEM_MOD_STAMINA_SHORT = 0.3,
  },
}

-- Armaduras: 1 tela, 2 cuero, 3 malla, 4 placas, 6 escudo (Enum.ItemArmorSubclass).
-- El nivel indica desde cuándo la clase puede usar ese tipo.
local armor = {
  WARRIOR = { [1] = 1, [2] = 1, [3] = 1, [4] = 40, [6] = 1 },
  PALADIN = { [1] = 1, [2] = 1, [3] = 1, [4] = 40, [6] = 1 },
  HUNTER  = { [1] = 1, [2] = 1, [3] = 40 },
  SHAMAN  = { [1] = 1, [2] = 1, [3] = 40, [6] = 1 },
  ROGUE   = { [1] = 1, [2] = 1 },
  DRUID   = { [1] = 1, [2] = 1 },
  PRIEST  = { [1] = 1 }, MAGE = { [1] = 1 }, WARLOCK = { [1] = 1 },
}

-- Armas (Enum.ItemWeaponSubclass) que cada clase puede aprender.
local function set(list) local t = {} for _, v in ipairs(list) do t[v] = true end return t end
local weapons = {
  WARRIOR = set({ 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18 }),
  PALADIN = set({ 0, 1, 4, 5, 6, 7, 8 }),
  HUNTER  = set({ 0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18 }),
  ROGUE   = set({ 2, 3, 4, 7, 13, 15, 16, 18 }),
  PRIEST  = set({ 4, 10, 15, 19 }),
  SHAMAN  = set({ 0, 1, 4, 5, 10, 13, 15 }),
  MAGE    = set({ 7, 10, 15, 19 }),
  WARLOCK = set({ 7, 10, 15, 19 }),
  DRUID   = set({ 4, 5, 10, 13, 15 }),
}

function Profile:GetClass()
  local c = TTF.db.profile.class
  if c == "AUTO" then local _, token = UnitClass("player"); return token end
  return c
end

function Profile:GetRace()
  local r = TTF.db.profile.race
  if r == "AUTO" then local _, token = UnitRace("player"); return token end
  return r
end

function Profile:GetRole()
  local r = TTF.db.profile.role
  if r ~= "AUTO" then return r end
  -- Intenta leer el rol de la especialización; si la API no existe en Forever, usa el rol típico de la clase.
  if GetSpecialization and GetSpecializationRole then
    local ok, role = pcall(function() return GetSpecializationRole(GetSpecialization()) end)
    if ok and role == "TANK" then return "TANK" end
    if ok and role == "HEALER" then return "HEALER" end
  end
  return defaultRole[self:GetClass()] or "MELEE"
end

function Profile:GetWeights()
  return self.weights[self:GetRole()] or self.weights.MELEE
end

function Profile:LabelFor(list, key)
  for _, e in ipairs(list) do if e.key == key then return e.label end end
  return key
end

function Profile:Describe()
  return string.format("%s · %s · %s",
    self:LabelFor(self.races, self:GetRace()),
    self:LabelFor(self.classes, self:GetClass()),
    self:LabelFor(self.roles, self:GetRole()))
end

-- ¿Puede este perfil usar el ítem? classID 4 = armadura, 2 = arma.
function Profile:CanUse(itemID, equipLoc)
  local _, _, _, _, _, classID, subclassID = C_Item.GetItemInfoInstant(itemID)
  local class = self:GetClass()
  local level = UnitLevel("player") or 1
  if classID == 4 then
    if subclassID == 0 then return true end -- miscelánea: anillos, collares, abalorios, capas
    if equipLoc == "INVTYPE_CLOAK" then return true end
    local minLevel = armor[class] and armor[class][subclassID]
    return minLevel ~= nil and level >= minLevel
  elseif classID == 2 then
    if not (weapons[class] and weapons[class][subclassID]) then return false end
    if self:GetRole() == "TANK" and equipLoc == "INVTYPE_2HWEAPON" then return false end
    return true
  end
  return true
end
