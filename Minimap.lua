local _, A = ...
local KEY = "FantaRaidTotems"
local ICON = "Interface\\Icons\\Spell_Nature_StrengthOfEarthTotem02"
local BUTTON_NAME = KEY .. "MinimapButton"
local launcher
local fallback
local initialized = false
local defaultAngle = 225

local tips = {
    ruRU = {"ЛКМ — открыть / закрыть", "ПКМ — отправить назначения", "Перетащите для перемещения"},
    enUS = {"Left-click: open / close", "Right-click: send assignments", "Drag to move"},
    deDE = {"Linksklick: öffnen / schließen", "Rechtsklick: Zuweisungen senden", "Ziehen zum Verschieben"},
    frFR = {"Clic gauche : ouvrir / fermer", "Clic droit : envoyer les attributions", "Glisser pour déplacer"},
}
local lines = tips[GetLocale()] or tips.enUS

local function click(_, mouse)
    if mouse == "RightButton" then
        A.Send()
    elseif mouse == "LeftButton" or mouse == nil then
        A.ToggleUI()
    end
end

local function tooltip(t)
    t:AddLine(KEY)
    t:AddLine(A.L.title, 1, 1, 1)
    for _, line in ipairs(lines) do
        t:AddLine(line, 0.8, 0.8, 0.8, true)
    end
end

local function library(name)
    if not LibStub or not LibStub.GetLibrary then return nil end
    return LibStub:GetLibrary(name, true)
end

local function settings()
    local d = A.db.minimap
    if type(d) ~= "table" then d = {}; A.db.minimap = d end
    local angle = d.minimapPos
    if type(angle) ~= "number" or angle ~= angle or math.abs(angle) == math.huge then
        angle = defaultAngle
    end
    d.minimapPos = angle % 360
    if type(d.hide) ~= "boolean" then d.hide = false end
    return d
end

-- Shape-aware positioning for the standalone button only. Never reposition
-- a button that a minimap collector has reparented or reanchored.
local shapes = {
    ROUND = {true,true,true,true},
    SQUARE = {false,false,false,false},
    ["CORNER-TOPLEFT"] = {true,false,false,false},
    ["CORNER-TOPRIGHT"] = {false,false,true,false},
    ["CORNER-BOTTOMLEFT"] = {false,true,false,false},
    ["CORNER-BOTTOMRIGHT"] = {false,false,false,true},
    ["SIDE-LEFT"] = {true,true,false,false},
    ["SIDE-RIGHT"] = {false,false,true,true},
    ["SIDE-TOP"] = {true,false,true,false},
    ["SIDE-BOTTOM"] = {false,true,false,true},
    ["TRICORNER-TOPLEFT"] = {true,true,true,false},
    ["TRICORNER-TOPRIGHT"] = {true,false,true,true},
    ["TRICORNER-BOTTOMLEFT"] = {true,true,false,true},
    ["TRICORNER-BOTTOMRIGHT"] = {false,true,true,true},
}
local function isOnMinimap(b)
    if b:GetParent() ~= Minimap then return false end
    local _, relative = b:GetPoint(1)
    return relative == Minimap
end

local function position(b, angle)
    local x, y = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    local quad = 1 + (x < 0 and 1 or 0) + (y > 0 and 2 or 0)
    local shape = shapes[GetMinimapShape and GetMinimapShape() or "ROUND"] or shapes.ROUND
    if not shape[quad] then
        local factor = 1 / math.max(math.abs(x), math.abs(y))
        x, y = x * factor, y * factor
    end
    local rx, ry = Minimap:GetWidth() / 2 + 4, Minimap:GetHeight() / 2 + 4
    b:ClearAllPoints()
    b:SetPoint("CENTER", Minimap, "CENTER", x * rx, y * ry)
end

local function stopDrag(b)
    if not b.dragging then return end
    b:SetScript("OnUpdate", nil)
    b.dragging = nil
    b:UnlockHighlight()
end

local function dragUpdate(b)
    if not isOnMinimap(b) or (InCombatLockdown and InCombatLockdown()) then
        stopDrag(b)
        return
    end
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    if not mx or not my or not scale or scale <= 0 then return end
    local angle = math.deg(math.atan2(py / scale - my, px / scale - mx)) % 360
    b.db.minimapPos = angle
    position(b, angle)
end

local function createFallback(db)
    local b = CreateFrame("Button", BUTTON_NAME, Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    b:EnableMouse(true)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b.db = db

    -- A real named Button with a normal texture, icon field and ordinary
    -- scripts is discoverable by collectors that scan Minimap children.
    b:SetNormalTexture(ICON)
    b.icon = b:GetNormalTexture()
    b.icon:ClearAllPoints()
    b.icon:SetPoint("CENTER", 0, 0)
    b.icon:SetSize(20, 20)
    b.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")
    b.border = border
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:SetScript("OnClick", function(self, mouse)
        if not self.dragging then click(self, mouse) end
    end)
    b:SetScript("OnEnter", function(self)
        if not GameTooltip or self.dragging then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        tooltip(GameTooltip)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    b:SetScript("OnDragStart", function(self)
        if not isOnMinimap(self) or (InCombatLockdown and InCombatLockdown()) then return end
        self.dragging = true
        self:LockHighlight()
        if GameTooltip then GameTooltip:Hide() end
        self:SetScript("OnUpdate", dragUpdate)
    end)
    b:SetScript("OnDragStop", stopDrag)
    b:SetScript("OnHide", stopDrag)
    position(b, db.minimapPos)
    if db.hide then b:Hide() else b:Show() end
    return b
end

function A.InitMinimap()
    if initialized or not A.db or not Minimap then return end
    local db = settings()
    local broker = library("LibDataBroker-1.1")
    local dbicon = library("LibDBIcon-1.0")
    if broker and not launcher then
        launcher = broker:GetDataObjectByName(KEY)
        if not launcher then
            launcher = broker:NewDataObject(KEY, {
                type = "launcher",
                label = KEY,
                text = KEY,
                icon = ICON,
                OnClick = click,
                OnTooltipShow = tooltip,
            })
        end
    end
    if launcher and dbicon then
        if not dbicon:IsRegistered(KEY) then
            dbicon:Register(KEY, launcher, db)
        end
        if dbicon:IsRegistered(KEY) then
            A.minimapMode = "LibDBIcon-1.0"
            initialized = true
            return
        end
    end
    fallback = createFallback(db)
    A.minimapMode = "native: " .. BUTTON_NAME
    initialized = true
end
