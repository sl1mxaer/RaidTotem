-- Structural/interaction checks for our UI, not a substitute for in-game rendering.
local A={}
function GetLocale() return "enUS" end
local all={}
local methods={}
local noop=function() end
local function obj(kind,parent,template)
    local f={kind=kind,parent=parent,template=template,shown=true,scripts={},width=0,height=0,txt=""}
    setmetatable(f,{__index=methods})
    all[#all+1]=f
    return f
end
function methods:SetSize(w,h) self.width=w; self.height=h end
function methods:SetWidth(w) self.width=w end
function methods:SetHeight(h) self.height=h end
function methods:GetHeight() return self.height end
function methods:GetWidth() return self.width end
function methods:GetBottom() return 500 end
function methods:SetPoint(...) self.anchor={...} end
function methods:ClearAllPoints() self.anchor=nil end
function methods:SetText(t) self.txt=t; if self.font then self.font:SetText(t) end end
function methods:GetText() return self.font and self.font:GetText() or self.txt end
function methods:GetStringWidth() return #self.txt*6 end
function methods:SetTextColor(...) self.textColor={...} end
function methods:SetColorTexture(...) self.color={...} end
function methods:SetTexture(t) self.texture=t end
function methods:SetVertexColor(...) self.vertex={...} end
function methods:SetBackdrop(b) self.backdrop=b end
function methods:SetBackdropColor(...) self.backdropColor={...} end
function methods:SetBackdropBorderColor(...) self.borderColor={...} end
function methods:SetScript(event,fn) self.scripts[event]=fn end
function methods:Show() if not self.shown then self.shown=true; if self.scripts.OnShow then self.scripts.OnShow(self) end end end
function methods:Hide() if self.shown then self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:IsShown() return self.shown end
function methods:SetEnabled(v) self.enabled=v; local fn=self.scripts[v and "OnEnable" or "OnDisable"]; if fn then fn(self) end end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:CreateFontString() return obj("FontString",self) end
function methods:CreateTexture() return obj("Texture",self) end
function methods:SetFontString(f) self.font=f end
function methods:GetFontString() return self.font end
function methods:SetNormalTexture(t)
    self.normal=self.normal or obj("Texture",self); self.normal:SetTexture(t)
end
function methods:GetNormalTexture() return self.normal end
for _,k in ipairs({"SetAllPoints","SetJustifyH","SetWordWrap","SetHitRectInsets","SetFrameStrata","SetClampedToScreen","EnableMouse","EnableMouseWheel","SetMovable","RegisterForDrag","StartMoving","StopMovingOrSizing","SetHighlightTexture","SetPushedTexture","SetAutoFocus","SetMaxLetters","ClearFocus"}) do methods[k]=noop end
function CreateFrame(kind,name,parent,template)
    local f=obj(kind,parent,template)
    if name then _G[name]=f end
    return f
end
UIParent=obj("Frame"); UIParent:SetSize(1920,1080)
UISpecialFrames={}
assert(loadfile("Data.lua"))("FantaRaidTotems",A)
assert(loadfile("Conflicts.lua"))("FantaRaidTotems",A)
A.db={channel="NONE",page=0,macro=true,whisper=true,warnParty=true,warnRaid=true,warnExclusive=true,presets={}}
A.shamans={{key="Shaman",short="Shaman",group=1}}
A.peers={}; A.selfKey="Shaman"; A.rosterOK=true
local values={3599,8075,5394,8512}
function A.Assignment() return values end
function A.Spell(id) if id and id>0 then return "Spell "..id,id end end
function A.SpellLabel(id) return A.Spell(id) or "None" end
function A.SetTotem(key,slot,id) assert(key=="Shaman"); values[slot]=id; A.Render() end
function A.InCombat() return false end
A.RefreshRoster=noop; A.Send=noop; A.Announce=noop; A.ApplySelf=noop
assert(loadfile("UI.lua"))("FantaRaidTotems",A)
A.InitUI(); A.ToggleUI()
local main=FantaRaidTotemsFrame
assert(main.template=="BackdropTemplate" and main.backdrop and main.backdropColor[1]==.055)
local choices={}
local menu,headingIcons
headingIcons=0
for _,f in ipairs(all) do
    if f.kind=="Button" and f.slot and f.row.key then choices[f.slot]=f end
    if f.kind=="Texture" and f.parent==main and f.width==36 and f.height==36 then headingIcons=headingIcons+1 end
    if f.items and f.heading then menu=f end
    assert(f.template~="UIPanelButtonTemplate")
end
assert(headingIcons==4 and menu and #choices==4)
for slot=1,4 do
    local b=choices[slot]
    assert(b.width==36 and b.height==36)
    b.scripts.OnClick(b)
    local expected=1+#A.elements[slot].spells
    local visibleCount,headerCount=0,0
    local last
    for _,item in ipairs(menu.items) do
        if item:IsShown() then
            assert(item.entry and not item.entry.header)
            visibleCount=visibleCount+1; last=item
        end
        if item.header:IsShown() then
            assert(item.entry.header and not item:IsShown())
            headerCount=headerCount+1
        end
    end
    assert(visibleCount==expected and headerCount>=2 and menu.counter==nil and menu.prev==nil and menu.next==nil)
    assert(menu.height==43+(visibleCount+headerCount)*28 and not menu.thumb:IsShown())
    local target=tonumber(last.entry.label:match("Spell (%d+)"))
    last.scripts.OnClick(last); assert(values[slot]==target and not menu:IsShown())
end
local presetButton
for _,f in ipairs(all) do if f.kind=="Button" and f:GetText()==A.L.choose then presetButton=f end end
assert(presetButton)
for i=1,25 do A.db.presets[string.format("Preset %02d",i)]={} end
presetButton.scripts.OnClick(presetButton)
assert(menu.thumb:IsShown() and menu.items[1].entry.label=="Preset 01")
menu.items[1].scripts.OnMouseWheel(menu.items[1],-1)
assert(menu.items[1].entry.label=="Preset 04")
menu:Hide()
local options
for _,f in ipairs(all) do if f.kind=="Button" and f:GetText()==A.L.options then options=f end end
assert(options); options.scripts.OnClick(options)
local checked=0
for _,f in ipairs(all) do
    if f.kind=="CheckButton" then
        checked=checked+1
        assert(f.template=="UICheckButtonTemplate" and f.scripts.OnEnter)
    end
end
assert(checked==5)
print("FantaTradeOrders-style UI structure and interactions passed")
