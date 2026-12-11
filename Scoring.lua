-- Puntuación de equipo: compara cada pieza posible con lo que llevas puesto y lo que tienes en las bolsas.
local _, TTF = ...
local Scoring = {}
TTF.Scoring = Scoring

local slotsFor = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 },
  INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 },
  INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
  INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
  INVTYPE_SHIELD = { 17 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_HOLDABLE = { 17 },
  INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 },
}
Scoring.slotsFor = slotsFor

function Scoring:ScoreLink(link)
  if not link then return 0 end
  local stats = C_Item.GetItemStats(link)
  if not stats then return 0 end
  local weights = TTF.Profile:GetWeights()
  local score = 0
  for stat, value in pairs(stats) do
    local w = weights[stat]
    if w then score = score + w * value end
  end
  return score
end

local function equipLocOf(link)
  local _, _, _, equipLoc = C_Item.GetItemInfoInstant(link)
  return equipLoc
end

-- Mejor puntaje que ya tienes para el tipo de slot: el peor de los slots equipados
-- (en anillos y abalorios reemplazas el más débil) o lo mejor que tengas en las bolsas.
function Scoring:Baseline(equipLoc)
  local slots = slotsFor[equipLoc]
  if not slots then return nil end
  local best
  for _, slot in ipairs(slots) do
    local s = self:ScoreLink(GetInventoryItemLink("player", slot))
    if best == nil or s < best then best = s end
  end
  best = best or 0
  local targets = {}
  for _, slot in ipairs(slots) do targets[slot] = true end
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for i = 1, C_Container.GetContainerNumSlots(bag) do
      local link = C_Container.GetContainerItemLink(bag, i)
      if link then
        local loc = equipLocOf(link)
        local itemSlots = slotsFor[loc]
        if itemSlots and targets[itemSlots[1]] then
          local id = C_Item.GetItemInfoInstant(link)
          if TTF.Profile:CanUse(id, loc) then
            local s = self:ScoreLink(link)
            if s > best then best = s end
          end
        end
      end
    end
  end
  return best
end

function Scoring:Owns(itemID)
  for slot = 1, 19 do
    if GetInventoryItemID("player", slot) == itemID then return true end
  end
  return (C_Item.GetItemCount(itemID, true) or 0) > 0
end

-- Evalúa un ítem. Llama a callback(result) cuando el cliente tiene los datos del ítem.
-- result = { itemID, link, upgrade = bool, gain = %, reason = texto }
function Scoring:Evaluate(itemID, callback)
  local item = Item:CreateFromItemID(itemID)
  item:ContinueOnItemLoad(function()
    local link = item:GetItemLink()
    local equipLoc = equipLocOf(link)
    local result = { itemID = itemID, link = link, upgrade = false, gain = 0 }
    if self:Owns(itemID) then
      result.reason = "Ya lo tienes"
    elseif not slotsFor[equipLoc] then
      result.reason = "No es equipo"
    elseif not TTF.Profile:CanUse(itemID, equipLoc) then
      result.reason = "Tu perfil no lo usa"
    else
      local score = self:ScoreLink(link)
      local base = self:Baseline(equipLoc) or 0
      if score > base then
        result.upgrade = true
        result.gain = base > 0 and math.floor((score - base) / base * 100 + 0.5) or 100
        result.reason = base > 0 and string.format("+%d%% sobre lo tuyo", result.gain) or "Slot vacío"
      else
        result.reason = "No mejora lo tuyo"
      end
      -- Si Pawn está instalado y el perfil es el de tu personaje, también usamos su veredicto.
      local p = TTF.db.profile
      if PawnShouldItemLinkHaveUpgradeArrow and p.class == "AUTO" and p.role == "AUTO" then
        local ok, pawnSays = pcall(PawnShouldItemLinkHaveUpgradeArrow, link)
        if ok and pawnSays and not result.upgrade then
          result.upgrade = true
          result.reason = "Mejora según Pawn"
        end
      end
    end
    callback(result)
  end)
end
