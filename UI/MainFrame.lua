-- Ventana principal: perfil, mapa esquemático de la mazmorra y detalle del pack.
local _, TTF = ...
local UI = {}
TTF.UI = UI

local MAP_W, MAP_H = 260, 330
local MAX_LOOT = 8

local function dungeon() return TTF.dungeons[TTF.db.ui.dungeon] or TTF.dungeons[TTF.dungeonOrder[1]] end

local function makeDropdown(parent, list, field, width)
  local dd = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
  dd:SetWidth(width)
  dd:SetupMenu(function(_, root)
    for _, e in ipairs(list) do
      root:CreateRadio(e.label,
        function() return TTF.db.profile[field] == e.key end,
        function() TTF.db.profile[field] = e.key; UI:Refresh() end)
    end
  end)
  return dd
end

function UI:Build()
  local f = CreateFrame("Frame", "TrashTacticsForeverFrame", UIParent, "BasicFrameTemplateWithInset")
  f:SetSize(640, 470)
  f:SetPoint("CENTER")
  f:SetMovable(true); f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  tinsert(UISpecialFrames, f:GetName())
  f.TitleText:SetText("Trash Tactics Forever")
  f:Hide()

  -- Perfil
  local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  label:SetPoint("TOPLEFT", 14, -32)
  label:SetText("Perfil:")
  local race = makeDropdown(f, TTF.Profile.races, "race", 130)
  race:SetPoint("LEFT", label, "RIGHT", 8, 0)
  local class = makeDropdown(f, TTF.Profile.classes, "class", 130)
  class:SetPoint("LEFT", race, "RIGHT", 6, 0)
  local role = makeDropdown(f, TTF.Profile.roles, "role", 170)
  role:SetPoint("LEFT", class, "RIGHT", 6, 0)
  f.profileText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.profileText:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -10)

  -- Mapa esquemático
  local map = CreateFrame("Frame", nil, f, "InsetFrameTemplate")
  map:SetSize(MAP_W, MAP_H)
  map:SetPoint("TOPLEFT", 12, -80)
  f.map = map
  f.dungeonName = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  f.dungeonName:SetPoint("TOP", map, "BOTTOM", 0, -6)
  local prev = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  prev:SetSize(110, 22); prev:SetPoint("TOPLEFT", map, "BOTTOMLEFT", 0, -24)
  prev:SetText("< Anterior")
  prev:SetScript("OnClick", function() UI:Select(TTF.db.ui.pack - 1) end)
  local nextB = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  nextB:SetSize(110, 22); nextB:SetPoint("TOPRIGHT", map, "BOTTOMRIGHT", 0, -24)
  nextB:SetText("Siguiente >")
  nextB:SetScript("OnClick", function() UI:Select(TTF.db.ui.pack + 1) end)

  -- Detalle
  local detail = CreateFrame("Frame", nil, f)
  detail:SetPoint("TOPLEFT", map, "TOPRIGHT", 14, 0)
  detail:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 14)
  f.detail = detail
  local title = detail:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT"); title:SetJustifyH("LEFT")
  detail.title = title
  local body = detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
  body:SetWidth(330); body:SetJustifyH("LEFT"); body:SetSpacing(2)
  detail.body = body
  local lootTitle = detail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  lootTitle:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -10)
  detail.lootTitle = lootTitle
  detail.lootRows = {}
  for i = 1, MAX_LOOT do
    local row = CreateFrame("Button", nil, detail)
    row:SetSize(330, 18)
    row:SetPoint("TOPLEFT", lootTitle, "BOTTOMLEFT", 0, -4 - (i - 1) * 19)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT")
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 4, 0); row.text:SetJustifyH("LEFT")
    row:SetScript("OnEnter", function(self)
      if self.link then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink(self.link); GameTooltip:Show() end
    end)
    row:SetScript("OnLeave", GameTooltip_Hide)
    row:Hide()
    detail.lootRows[i] = row
  end

  f.nodes = {}
  f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
  f:RegisterEvent("BAG_UPDATE_DELAYED")
  f:SetScript("OnEvent", function() if f:IsShown() then UI:Refresh() end end)
  self.frame = f
end

function UI:BuildMap()
  local f, d = self.frame, dungeon()
  if f.builtFor == d then return end
  f.builtFor = d
  local lastX, lastY
  for i, pack in ipairs(d.packs) do
    local x, y = pack.x * (MAP_W - 30) + 15, -(pack.y * (MAP_H - 30) + 15)
    if lastX then
      local line = f.map:CreateLine(nil, "BACKGROUND")
      line:SetThickness(2)
      line:SetColorTexture(0.6, 0.5, 0.3, 0.6)
      line:SetStartPoint("TOPLEFT", lastX, lastY)
      line:SetEndPoint("TOPLEFT", x, y)
    end
    lastX, lastY = x, y
    local node = CreateFrame("Button", nil, f.map)
    local size = pack.boss and 20 or 14
    node:SetSize(size, size)
    node:SetPoint("CENTER", f.map, "TOPLEFT", x, y)
    node.tex = node:CreateTexture(nil, "ARTWORK"); node.tex:SetAllPoints()
    node.mark = node:CreateTexture(nil, "OVERLAY"); node.mark:SetSize(8, 8)
    node.mark:SetPoint("TOPRIGHT", 4, 4); node.mark:SetColorTexture(0.2, 1, 0.3, 1); node.mark:Hide()
    node.num = node:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    node.num:SetPoint("CENTER"); node.num:SetText(i)
    node:SetScript("OnClick", function() UI:Select(i) end)
    node:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(pack.name); GameTooltip:Show()
    end)
    node:SetScript("OnLeave", GameTooltip_Hide)
    f.nodes[i] = node
  end
end

local roleColor = { Sanador = "|cff33ff99", Lanzador = "|cff66aaff", Jefe = "|cffff8000", Melee = "|cffdddddd" }

function UI:Select(i)
  local d = dungeon()
  if i < 1 then i = #d.packs elseif i > #d.packs then i = 1 end
  TTF.db.ui.pack = i
  self:Refresh()
end

function UI:Refresh()
  local f, d = self.frame, dungeon()
  if not f then return end
  self:BuildMap()
  f.profileText:SetText("Comparando como: " .. TTF.Profile:Describe())
  f.dungeonName:SetText(string.format("%s (niv. %s)", d.name, d.levels))
  local current = TTF.db.ui.pack
  if current > #d.packs then current = 1; TTF.db.ui.pack = 1 end
  for i, node in ipairs(f.nodes) do
    if i == current then node.tex:SetColorTexture(1, 0.82, 0, 1)
    elseif d.packs[i].boss then node.tex:SetColorTexture(0.8, 0.3, 0.1, 1)
    else node.tex:SetColorTexture(0.45, 0.45, 0.5, 1) end
  end

  self:UpdateMarks()

  local pack = d.packs[current]
  local det = f.detail
  det.title:SetText(string.format("%d. %s", current, pack.name))
  local lines, myLevel = {}, UnitLevel("player")
  lines[#lines + 1] = "|cffffd100Mobs:|r"
  for _, key in ipairs(pack.mobs) do
    local m = d.mobs[key]
    local radius = math.max(5, math.min(45, 20 + (m.level - myLevel)))
    lines[#lines + 1] = string.format("%s%s|r (niv. %d, te ve a ~%d yd): %s",
      roleColor[m.role] or "|cffdddddd", m.name, m.level, radius, m.notes)
  end
  lines[#lines + 1] = " "
  lines[#lines + 1] = "|cffffd100Táctica:|r " .. pack.tactics
  lines[#lines + 1] = "|cffffd100Si cargas, se viene:|r " .. pack.linked
  det.body:SetText(table.concat(lines, "\n"))

  for _, row in ipairs(det.lootRows) do row:Hide() end
  local items, source = TTF.Loot:ForPack(d, pack)
  if #items == 0 then
    det.lootTitle:SetText("Loot: sin drops destacados registrados")
    return
  end
  det.lootTitle:SetText(string.format("Loot (fuente: %s):", source))
  local token = {}
  self.refreshToken = token
  local results = {}
  for idx, id in ipairs(items) do
    TTF.Scoring:Evaluate(id, function(r)
      if self.refreshToken ~= token then return end
      results[idx] = r
      self:RenderLoot(items, results, current)
    end)
  end
end

function UI:RenderLoot(items, results, packIndex)
  local det = self.frame.detail
  local sorted = {}
  for i = 1, #items do if results[i] then sorted[#sorted + 1] = results[i] end end
  table.sort(sorted, function(a, b)
    if a.upgrade ~= b.upgrade then return a.upgrade end
    return a.gain > b.gain
  end)
  local anyUpgrade = false
  for i, row in ipairs(det.lootRows) do
    local r = sorted[i]
    if r then
      row.link = r.link
      row.icon:SetTexture(C_Item.GetItemIconByID(r.itemID))
      local color = r.upgrade and "|cff33ff33" or "|cff999999"
      row.text:SetText(string.format("%s  %s%s|r", r.link or ("item " .. r.itemID), color, r.reason or ""))
      row:Show()
      if r.upgrade then anyUpgrade = true end
    else
      row:Hide()
    end
  end
  local node = self.frame.nodes[packIndex]
  if node and anyUpgrade then node.mark:Show() end
end

-- Marca en verde los nodos del mapa que tienen alguna mejora para tu perfil.
function UI:UpdateMarks()
  local d = dungeon()
  local token = {}
  self.marksToken = token
  for i, pack in ipairs(d.packs) do
    local node = self.frame.nodes[i]
    if node then node.mark:Hide() end
    local items = TTF.Loot:ForPack(d, pack)
    for _, id in ipairs(items) do
      TTF.Scoring:Evaluate(id, function(r)
        if self.marksToken == token and r.upgrade and node then node.mark:Show() end
      end)
    end
  end
end

function UI:Toggle()
  if not self.frame then self:Build() end
  if self.frame:IsShown() then self.frame:Hide() else self.frame:Show(); self:Refresh() end
end
