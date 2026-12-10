-- Lua 5.1 mock tests for minimap registration, fallback and callbacks.
local mode=arg[1] or "native"
local A={db={},L={title="Assignments"}}
local toggles,sends,frames,registrations=0,0,0,0
function A.ToggleUI() toggles=toggles+1 end
function A.Send() sends=sends+1 end
function GetLocale() return "enUS" end
function GetCursorPosition() return 200,100 end
function InCombatLockdown() return false end
local function obj()
    local o={scripts={}}
    setmetatable(o,{__index=function(_,k)
        if k=="dragging" or k=="normal" or k=="relative" or k=="parent" then return nil end
        if k=="GetCenter" then return function() return 100,100 end end
        if k=="GetEffectiveScale" then return function() return 1 end end
        if k=="GetFrameLevel" then return function() return 1 end end
        if k=="GetWidth" or k=="GetHeight" then return function() return 140 end end
        return function() end
    end})
    function o:SetScript(k,v) self.scripts[k]=v end
    function o:CreateTexture() return obj() end
    function o:SetNormalTexture() self.normal=obj() end
    function o:GetNormalTexture() return self.normal end
    function o:GetParent() return self.parent end
    function o:SetPoint(_,relative) self.relative=relative end
    function o:GetPoint() return "CENTER",self.relative end
    return o
end
Minimap=obj()
function CreateFrame(kind,name,parent)
    assert(kind=="Button" and name=="FantaRaidTotemsMinimapButton")
    frames=frames+1
    local b=obj()
    b.parent=parent
    _G[name]=b
    return b
end
local data
if mode=="broker" or mode=="ldb-only" then
    local broker={}
    function broker:GetDataObjectByName() return data end
    function broker:NewDataObject(key,value)
        assert(key=="FantaRaidTotems" and value.type=="launcher" and value.icon)
        data=value
        return value
    end
    local icon={}
    function icon:IsRegistered() return registrations>0 end
    function icon:Register(key,value,db)
        assert(key=="FantaRaidTotems" and value==data and db==A.db.minimap)
        registrations=registrations+1
    end
    LibStub={}
    function LibStub:GetLibrary(name)
        if name=="LibDataBroker-1.1" then return broker end
        if name=="LibDBIcon-1.0" and mode=="broker" then return icon end
    end
end
assert(loadfile("Minimap.lua"))("FantaRaidTotems",A)
A.InitMinimap()
A.InitMinimap()
assert(A.db.minimap.minimapPos==225 and A.db.minimap.hide==false)
if mode=="broker" then
    assert(registrations==1 and frames==0 and A.minimapMode=="LibDBIcon-1.0")
    data.OnClick(nil,"LeftButton")
    data.OnClick(nil,"RightButton")
    local count=0
    data.OnTooltipShow({AddLine=function() count=count+1 end})
    assert(count==5)
else
    assert(registrations==0 and frames==1)
    local b=FantaRaidTotemsMinimapButton
    assert(b.icon==b:GetNormalTexture() and b:GetParent()==Minimap)
    b.scripts.OnClick(b,"LeftButton")
    b.scripts.OnClick(b,"RightButton")
    b.scripts.OnDragStart(b)
    assert(type(b.scripts.OnUpdate)=="function")
    b.scripts.OnUpdate(b)
    assert(A.db.minimap.minimapPos==0)
    b.scripts.OnDragStop(b)
    assert(not b.scripts.OnUpdate)
    -- A collector owns the placement; drag must not take it back.
    b.parent=obj()
    b.scripts.OnDragStart(b)
    assert(not b.scripts.OnUpdate)
    if mode=="ldb-only" then assert(data and data.type=="launcher") end
end
assert(toggles==1 and sends==1)
print("Minimap test passed: "..mode)
