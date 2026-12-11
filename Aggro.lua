-- Rango de aggro antes del pull.
-- Límites de la API de Forever: los addons no pueden dibujar en el mundo 3D ni saber dónde están los enemigos.
-- Solo pueden saber, fuera de combate, si un enemigo está dentro de ciertos tramos de distancia.
-- Por eso: un indicador en pantalla bajo tu personaje y un brillo en los nameplates, aproximados por tramos.
local _, TTF = ...
local Aggro = {}
TTF.Aggro = Aggro

local CHARGE_SPELL = 100 -- Carga (Guerrero), alcance 8-25 yardas
local plates = {}        -- unit -> true
local glows = {}         -- nameplate frame -> texture

local function readable(v) return TTF:Readable(v) end

-- Radio de aggro clásico: unas 20 yardas a igual nivel, 1 yarda más o menos por nivel de diferencia.
function Aggro:Radius(unit)
  local mob = readable(UnitLevel(unit))
  local me = UnitLevel("player")
  if not mob then return 20 end
  if mob < 0 then return 45 end -- nivel ?? (jefe calavera)
  return math.max(5, math.min(45, 20 + (mob - me)))
end

local function safe(fn, ...)
  local ok, res = pcall(fn, ...)
  if ok then return readable(res) end
  return nil
end

-- Devuelve el tramo de distancia (mín, máx) en yardas, o nil si no se puede medir.
function Aggro:DistanceBand(unit)
  local near = safe(CheckInteractDistance, unit, 3) -- unas 10 yardas
  if near then return 0, 10 end
  if C_Spell and C_Spell.IsSpellInRange and IsPlayerSpell and IsPlayerSpell(CHARGE_SPELL) then
    local inCharge = safe(C_Spell.IsSpellInRange, CHARGE_SPELL, unit)
    if inCharge then return 8, 25 end
  end
  local mid = safe(CheckInteractDistance, unit, 4) -- unas 28 yardas
  if mid then return 10, 28 end
  if near == nil and mid == nil then return nil end
  return 28, 100
end

-- "IN" te atacaría, "NEAR" puede que sí, "OUT" no.
function Aggro:Status(unit)
  local lo, hi = self:DistanceBand(unit)
  if not lo then return nil end
  local r = self:Radius(unit)
  if hi <= r then return "IN" end
  if lo >= r then return "OUT" end
  return "NEAR"
end

local colors = { IN = { 1, 0.15, 0.1 }, NEAR = { 1, 0.8, 0.1 }, OUT = { 0.2, 0.9, 0.3 } }

local function glowFor(plate)
  local tex = glows[plate]
  if not tex then
    tex = plate:CreateTexture(nil, "BACKGROUND")
    tex:SetPoint("TOPLEFT", plate, "TOPLEFT", -4, 4)
    tex:SetPoint("BOTTOMRIGHT", plate, "BOTTOMRIGHT", 4, -4)
    tex:SetColorTexture(1, 0, 0, 0.35)
    glows[plate] = tex
  end
  return tex
end

local function hideGlows()
  for _, tex in pairs(glows) do tex:Hide() end
end

function Aggro:BuildHUD()
  local hud = CreateFrame("Frame", "TrashTacticsForeverAggroHUD", UIParent)
  hud:SetSize(90, 90)
  hud:SetPoint("CENTER", UIParent, "CENTER", 0, -120)
  hud:SetFrameStrata("BACKGROUND")
  local ring = hud:CreateTexture(nil, "ARTWORK")
  ring:SetAllPoints()
  ring:SetColorTexture(0.2, 0.9, 0.3, 0.25)
  local mask = hud:CreateMaskTexture()
  mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  mask:SetAllPoints(ring)
  ring:AddMaskTexture(mask)
  local text = hud:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  text:SetPoint("TOP", hud, "BOTTOM", 0, -2)
  hud.ring, hud.text = ring, text
  self.hud = hud
end

function Aggro:Refresh()
  local db = TTF.db and TTF.db.aggro
  if not self.hud then return end
  if not db or not db.enabled then
    self.hud:Hide(); hideGlows(); return
  end
  if InCombatLockdown() or UnitAffectingCombat("player") then
    -- En combate el juego bloquea las mediciones de distancia.
    self.hud:Hide(); hideGlows(); return
  end
  local inCount, nearCount = 0, 0
  hideGlows()
  for unit in pairs(plates) do
    local hostile = readable(UnitCanAttack("player", unit))
    local dead = readable(UnitIsDead(unit))
    if hostile and not dead then
      local status = self:Status(unit)
      if status == "IN" then inCount = inCount + 1 elseif status == "NEAR" then nearCount = nearCount + 1 end
      if db.nameplates and status and status ~= "OUT" then
        local plate = C_NamePlate.GetNamePlateForUnit(unit)
        if plate then
          local tex = glowFor(plate)
          local c = colors[status]
          tex:SetColorTexture(c[1], c[2], c[3], 0.35)
          tex:Show()
        end
      end
    end
  end
  if not db.hud then self.hud:Hide(); return end
  local state = inCount > 0 and "IN" or (nearCount > 0 and "NEAR" or "OUT")
  local c = colors[state]
  self.hud.ring:SetColorTexture(c[1], c[2], c[3], 0.25)
  if state == "IN" then
    self.hud.text:SetText(string.format("%d enemigo(s) te atacarían", inCount))
  elseif state == "NEAR" then
    self.hud.text:SetText(string.format("%d enemigo(s) al borde del aggro", nearCount))
  else
    self.hud.text:SetText("")
  end
  self.hud:Show()
end

function Aggro:Init()
  if self.frame then return end
  self:BuildHUD()
  local f = CreateFrame("Frame")
  f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
  f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
  f:RegisterEvent("PLAYER_REGEN_DISABLED")
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:SetScript("OnEvent", function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then plates[unit] = true
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
      plates[unit] = nil
      local plate = C_NamePlate.GetNamePlateForUnit(unit)
      if plate and glows[plate] then glows[plate]:Hide() end
    end
    Aggro:Refresh()
  end)
  self.frame = f
  C_Timer.NewTicker(0.3, function() Aggro:Refresh() end)
end
