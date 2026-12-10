local _,A=...
local L=A.L
local main,menu,settings,status,empty,scrollText,presetField,presetSelect
local rows={}
local offset=0
local selectedPreset
local deletePending
local pageLabel,channelLabel,whisperButton,macroButton,inspectButton
local VISIBLE=10
local WIDTH=708
local ROW=38
local menuEntries,menuOffset,menuTitle={},0,""

local function button(parent,text,w,h,callback)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w,h)
    b:SetText(text)
    if callback then b:SetScript("OnClick",callback) end
    return b
end
local function label(parent,text,x,y,w,font)
    local f=parent:CreateFontString(nil,"OVERLAY",font or "GameFontNormal")
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    if w then f:SetWidth(w); f:SetJustifyH("LEFT") end
    f:SetText(text or "")
    return f
end
local function decorate(frame,alpha)
    local bg=frame:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.055,0.055,0.075,alpha or 0.96)
    local border=frame:CreateTexture(nil,"BORDER")
    border:SetPoint("TOPLEFT",2,-2)
    border:SetPoint("BOTTOMRIGHT",-2,2)
    border:SetColorTexture(0.13,0.13,0.17,0.8)
end
local function tip(owner,heading,detail)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
    GameTooltip:SetText(heading)
    if detail then GameTooltip:AddLine(detail,0.9,0.9,0.9,true) end
    GameTooltip:Show()
end
local function leave() if GameTooltip then GameTooltip:Hide() end end

local function menuRender()
    local count=#menuEntries
    local maxOffset=math.max(0,count-12)
    menuOffset=math.max(0,math.min(menuOffset,maxOffset))
    menu.heading:SetText(menuTitle)
    local shown=math.min(12,count)
    for i,b in ipairs(menu.items) do
        local e=menuEntries[i+menuOffset]
        if e then
            b.entry=e
            b:SetText(e.label)
            b.icon:SetTexture(e.icon or nil)
            b.icon:SetShown(e.icon~=nil)
            b:Show()
        else b.entry=nil; b:Hide() end
    end
    menu:SetHeight(59+shown*24)
    menu.prev:SetEnabled(menuOffset>0)
    menu.next:SetEnabled(menuOffset<maxOffset)
    menu.counter:SetText(count>0 and ((menuOffset+1).."-"..math.min(count,menuOffset+12).." / "..count) or "0")
end
local function openMenu(anchor,title,entries)
    if menu:IsShown() and menu.anchor==anchor then menu:Hide(); return end
    menu.anchor=anchor
    menuEntries=entries
    menuOffset=0
    menuTitle=title
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT",anchor,"BOTTOMLEFT",0,-2)
    menuRender()
    menu:Show()
end
local function makeMenu()
    menu=CreateFrame("Frame",nil,main)
    menu:SetSize(284,320)
    menu:SetFrameStrata("TOOLTIP")
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:EnableMouseWheel(true)
    decorate(menu)
    menu.heading=label(menu,"",10,-8,235)
    local close=button(menu,"X",24,22,function() menu:Hide() end)
    close:SetPoint("TOPRIGHT",-4,-4)
    menu.items={}
    for i=1,12 do
        local b=button(menu,"",264,24,function(self)
            local e=self.entry
            menu:Hide()
            if e and e.run then e.run() end
        end)
        b:SetPoint("TOPLEFT",10,-28-(i-1)*24)
        b:GetFontString():SetJustifyH("LEFT")
        b.icon=b:CreateTexture(nil,"OVERLAY")
        b.icon:SetSize(18,18)
        b.icon:SetPoint("LEFT",4,0)
        b:GetFontString():ClearAllPoints()
        b:GetFontString():SetPoint("LEFT",b,"LEFT",28,0)
        b:GetFontString():SetPoint("RIGHT",b,"RIGHT",-5,0)
        b:SetScript("OnEnter",function(self)
            if self.entry and self.entry.tooltip then tip(self,self.entry.label,self.entry.tooltip) end
        end)
        b:SetScript("OnLeave",leave)
        menu.items[i]=b
    end
    menu.prev=button(menu,"<",38,23,function() menuOffset=menuOffset-1; menuRender() end)
    menu.prev:SetPoint("BOTTOMLEFT",10,5)
    menu.next=button(menu,">",38,23,function() menuOffset=menuOffset+1; menuRender() end)
    menu.next:SetPoint("BOTTOMRIGHT",-10,5)
    menu.counter=menu:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    menu.counter:SetPoint("BOTTOM",0,10)
    menu:SetScript("OnMouseWheel",function(_,delta) menuOffset=menuOffset-delta*3; menuRender() end)
    menu:Hide()
end

local function totemMenu(b)
    local key,slot=b.row.key,b.slot
    if not key then return end
    local entries={{label=L.none,icon=A.questionIcon,run=function() A.SetTotem(key,slot,0) end}}
    for _,id in ipairs(A.elements[slot].spells) do
        local spell,icon=A.Spell(id)
        if spell then
            local value=id
            entries[#entries+1]={label=spell,icon=icon,run=function() A.SetTotem(key,slot,value) end}
        end
    end
    openMenu(b,L[A.elements[slot].key],entries)
end
local function targetMenu(b)
    local key=b.row.key
    if not key then return end
    local entries={{label=L.none,run=function() A.SetTarget(key,nil) end}}
    for i,m in ipairs(A.tanks) do
        local value="MT:"..i
        entries[#entries+1]={label=L.mainTank.." "..i.." ("..m.short..")",run=function() A.SetTarget(key,value) end}
    end
    local classes={}
    for _,m in ipairs(A.roster) do classes[m.class]=classes[m.class] or {}; table.insert(classes[m.class],m) end
    local classKeys={}
    for class in pairs(classes) do classKeys[#classKeys+1]=class end
    table.sort(classKeys)
    for _,class in ipairs(classKeys) do
        for _,m in ipairs(classes[class]) do
            local value=m.key
            local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
            local color=c and c.colorStr
            if not color and c then color=string.format("ff%02x%02x%02x",math.floor(c.r*255),math.floor(c.g*255),math.floor(c.b*255)) end
            local text=color and ("|c"..color..m.short.."|r") or m.short
            entries[#entries+1]={label=text,tooltip=value,run=function() A.SetTarget(key,value) end}
        end
    end
    openMenu(b,L.shield,entries)
end
local function talentTip(b)
    local key=b.row.key
    if not key then return end
    local t=A.talentInfo[key]
    if not GameTooltip then return end
    GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
    GameTooltip:SetText(L.talents)
    if t then
        for _,g in ipairs(t.tabs) do GameTooltip:AddLine(g.name..": "..g.points,1,0.82,0.3) end
        for _,s in ipairs(t.learned) do GameTooltip:AddLine(s,0.9,0.9,0.9) end
    else GameTooltip:AddLine(L.noData,0.8,0.8,0.8) end
    GameTooltip:AddLine(L.inspectTip,0.7,0.7,0.7,true)
    GameTooltip:Show()
end
local function makeRow(i)
    local r=CreateFrame("Frame",nil,main)
    r:SetSize(WIDTH-30,ROW)
    r:SetPoint("TOPLEFT",15,-100-(i-1)*ROW)
    local shade=r:CreateTexture(nil,"BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0.22,0.23,0.27,i%2==0 and 0.4 or 0.16)
    r.dot=CreateFrame("Frame",nil,r)
    r.dot:SetSize(10,10)
    r.dot:SetPoint("LEFT",7,0)
    r.dot:EnableMouse(true)
    r.dot.color=r.dot:CreateTexture(nil,"ARTWORK")
    r.dot.color:SetAllPoints()
    r.dot:SetScript("OnEnter",function()
        local key=r.key
        if key then tip(r.dot,(A.peers[key] or key==A.selfKey) and L.knownPeer or L.unknownPeer,A.peers[key]) end
    end)
    r.dot:SetScript("OnLeave",leave)
    r.name=label(r,"",24,-11,159,"GameFontHighlight")
    r.name:SetWordWrap(false)
    r.talents=button(r,"?",93,27,function() if r.key then A.QueueInspect(r.key) end end)
    r.talents:SetPoint("LEFT",184,0)
    r.talents.row=r
    r.talents:SetScript("OnEnter",talentTip)
    r.talents:SetScript("OnLeave",leave)
    r.totems={}
    for slot=1,4 do
        local b=CreateFrame("Button",nil,r)
        b:SetSize(30,30)
        b:SetPoint("LEFT",293+(slot-1)*51,0)
        b:SetNormalTexture(A.questionIcon)
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
        b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
        b.slot=slot; b.row=r
        b:SetScript("OnClick",totemMenu)
        b:SetScript("OnEnter",function(self)
            if not r.key then return end
            local id=A.Assignment(r.key)[self.slot]
            local text=A.SpellLabel(id)
            tip(self,text,L[A.elements[self.slot].key])
        end)
        b:SetScript("OnLeave",leave)
        r.totems[slot]=b
    end
    r.es=button(r,L.none,170,27,targetMenu)
    r.es:SetPoint("LEFT",491,0)
    r.es.row=r
    r.es:SetScript("OnEnter",function(self)
        if r.key then tip(self,A.TargetLabel(A.Assignment(r.key).es),L.esHint) end
    end)
    r.es:SetScript("OnLeave",leave)
    r:Hide()
    return r
end

local function refreshOptions()
    local channel=A.db.channel
    channelLabel:SetText(channel=="GROUP" and L.group or channel=="NONE" and L.noChannel or channel:sub(9))
    whisperButton:SetText((A.db.whisper and "[x] " or "[ ] ")..L.alwaysWhisper)
    macroButton:SetText((A.db.macro and "[x] " or "[ ] ")..L.macro)
    inspectButton:SetText((A.db.autoInspect and "[x] " or "[ ] ")..L.autoInspect)
    local page=A.db.page
    pageLabel:SetText(page==0 and L.page..": "..L.none or (A.Spell(A.callSpells[page]) or L.page.." "..page))
end

function A.Render()
    if not main or not main:IsShown() or not A.db then return end
    local total=#A.shamans
    offset=math.max(0,math.min(offset,math.max(0,total-VISIBLE)))
    local count=math.max(1,math.min(VISIBLE,total))
    local bottom=100+count*ROW
    for i,r in ipairs(rows) do
        local m=A.shamans[i+offset]
        if m then
            r.key=m.key
            local v=A.Assignment(m.key)
            r.name:SetText(m.short.." ["..m.group.."]")
            r.name:SetTextColor(0,0.72,0.93)
            local peer=A.peers[m.key] or m.key==A.selfKey
            if peer then r.dot.color:SetColorTexture(0.2,0.9,0.35,1)
            else r.dot.color:SetColorTexture(0.4,0.4,0.4,0.9) end
            local t=A.talentInfo[m.key]
            r.talents:SetText(t and t.summary or "?")
            for slot,b in ipairs(r.totems) do
                local _,icon=A.Spell(v[slot])
                b:SetNormalTexture(icon or A.questionIcon)
                b:GetNormalTexture():SetVertexColor(1,1,1,v[slot]==0 and 0.45 or 1)
            end
            r.es:SetText(A.TargetLabel(v.es))
            r:Show()
        else r.key=nil; r:Hide() end
    end
    empty:SetShown(total==0)
    if total==0 then empty:SetText(A.rosterOK and L.noShamans or L.noRoster) end
    local h=bottom+94+(settings:IsShown() and 108 or 0)
    main:SetHeight(h)
    main.footer:ClearAllPoints()
    main.footer:SetPoint("TOPLEFT",main,"TOPLEFT",15,-bottom)
    main.footer:SetPoint("TOPRIGHT",main,"TOPRIGHT",-15,-bottom)
    scrollText:SetText(total>0 and ((offset+1).."-"..math.min(offset+VISIBLE,total).." / "..total) or "0")
    main.prev:SetEnabled(offset>0)
    main.next:SetEnabled(offset<math.max(0,total-VISIBLE))
    status:SetText(A.InCombat() and L.blocked or not A.rosterOK and L.noRoster or A.status or L.statusReady)
    if selectedPreset and not A.db.presets[selectedPreset] then selectedPreset=nil end
    presetSelect:SetText(selectedPreset or L.choose)
    refreshOptions()
end

function A.UIVisible() return main and main:IsShown() end
function A.ToggleUI()
    if not main then return end
    if main:IsShown() then main:Hide(); return end
    A.RefreshRoster()
    A.RefreshOwnTalents()
    main:Show()
    A.MaybeInspect()
end

local function selectPresetMenu(self)
    local names={}
    for k in pairs(A.db.presets) do names[#names+1]=k end
    table.sort(names)
    local entries={}
    for _,name in ipairs(names) do
        local value=name
        entries[#entries+1]={label=value,run=function()
            selectedPreset=value
            presetField:SetText(value)
            deletePending=nil
            A.Render()
        end}
    end
    openMenu(self,L.sets,entries)
end
local function presetName()
    return (presetField:GetText() or ""):match("^%s*(.-)%s*$")
end
local function presetAction(action)
    local value=presetName()
    if action=="new" then
        if A.SavePreset(value,false) then selectedPreset=value end
    elseif action=="rename" then
        if A.RenamePreset(selectedPreset,value) then selectedPreset=value end
    elseif action=="update" then
        A.SavePreset(selectedPreset,true)
    elseif action=="load" then A.LoadPreset(selectedPreset)
    elseif action=="delete" then
        if not selectedPreset then A.Notify(L.notFound); return end
        if deletePending~=selectedPreset then
            deletePending=selectedPreset; A.Notify(L.confirmDelete); return
        end
        A.db.presets[selectedPreset]=nil
        selectedPreset=nil
        presetField:SetText("")
    end
    deletePending=nil
    A.Render()
end
local function channelMenu(self)
    local entries={
        {label=L.noChannel,run=function() A.db.channel="NONE"; A.Render() end},
        {label=L.group,run=function() A.db.channel="GROUP"; A.Render() end},
    }
    if type(GetChannelList)=="function" then
        local data={pcall(GetChannelList)}
        if data[1] then
            for i=2,#data,3 do
                local id,channel=data[i],data[i+1]
                if A.Public(id) and A.Public(channel) and type(id)=="number" and type(channel)=="string" then
                    local value=channel
                    entries[#entries+1]={label=value,run=function() A.db.channel="CHANNEL:"..value; A.Render() end}
                end
            end
        end
    end
    openMenu(self,L.channel,entries)
end
local function barMenu(self)
    local entries={{label=L.none,run=function() A.db.page=0; A.Render() end}}
    for i,id in ipairs(A.callSpells) do
        local index=i
        entries[#entries+1]={label=A.Spell(id) or L.page.." "..i,run=function() A.db.page=index; A.Render() end}
    end
    openMenu(self,L.page,entries)
end
local function makeSettings(parent)
    local f=CreateFrame("Frame",nil,parent)
    f:SetPoint("TOPLEFT",parent,"BOTTOMLEFT",0,-2)
    f:SetPoint("TOPRIGHT",parent,"BOTTOMRIGHT",0,-2)
    f:SetHeight(104)
    decorate(f,0.8)
    label(f,L.channel,12,-10,90)
    channelLabel=button(f,"",186,25,channelMenu)
    channelLabel:SetPoint("TOPLEFT",105,-5)
    whisperButton=button(f,"",170,25,function() A.db.whisper=not A.db.whisper; A.Render() end)
    whisperButton:SetPoint("TOPLEFT",300,-5)
    inspectButton=button(f,"",190,25,function() A.db.autoInspect=not A.db.autoInspect; A.MaybeInspect(); A.Render() end)
    inspectButton:SetPoint("TOPLEFT",476,-5)
    label(f,L.page,12,-45,90)
    pageLabel=button(f,"",186,25,barMenu)
    pageLabel:SetPoint("TOPLEFT",105,-39)
    macroButton=button(f,"",170,25,function() A.db.macro=not A.db.macro; A.Render() end)
    macroButton:SetPoint("TOPLEFT",300,-39)
    local apply=button(f,L.apply,190,25,A.ApplySelf)
    apply:SetPoint("TOPLEFT",476,-39)
    label(f,L.optionsHint,12,-79,646,"GameFontHighlightSmall")
    f:Hide()
    return f
end

function A.InitUI()
    if main then return end
    main=CreateFrame("Frame","FantaRaidTotemsFrame",UIParent)
    main:SetSize(WIDTH,268)
    main:SetPoint("CENTER")
    main:SetFrameStrata("DIALOG")
    main:SetClampedToScreen(true)
    main:SetMovable(true)
    main:EnableMouse(true)
    main:EnableMouseWheel(true)
    main:RegisterForDrag("LeftButton")
    main:SetScript("OnDragStart",function(self) self:StartMoving() end)
    main:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    main:SetScript("OnMouseWheel",function(_,delta) offset=offset-delta*3; if menu then menu:Hide() end; A.Render() end)
    decorate(main)
    main:Hide()
    local title=label(main,"FantaRaidTotems",18,-12,350,"GameFontNormalLarge")
    label(main,L.title,18,-34,350,"GameFontHighlightSmall")
    local close=CreateFrame("Button",nil,main,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-2,-2)
    local send=button(main,L.send,107,25,A.Send)
    send:SetPoint("TOPRIGHT",-38,-10)
    local refresh=button(main,L.refresh,96,25,function()
        A.RefreshRoster(); A.RefreshOwnTalents(); A.Announce(); A.MaybeInspect(); A.Render()
    end)
    refresh:SetPoint("RIGHT",send,"LEFT",-5,0)
    local opts=button(main,L.options,105,25,function()
        if menu then menu:Hide() end
        settings:SetShown(not settings:IsShown())
        A.Render()
    end)
    opts:SetPoint("RIGHT",refresh,"LEFT",-5,0)
    label(main,L.shaman,37,-72,160)
    label(main,L.talents,204,-72,95)
    for slot,element in ipairs(A.elements) do
        local x=15+293+(slot-1)*51
        local icon=main:CreateTexture(nil,"ARTWORK")
        icon:SetSize(24,24)
        icon:SetPoint("TOPLEFT",main,"TOPLEFT",x+3,-49)
        icon:SetTexture(element.icon)
        local txt=label(main,L[element.key],x-8,-75,51,"GameFontHighlightSmall")
        txt:SetJustifyH("CENTER")
    end
    label(main,L.shield,518,-72,165)
    for i=1,VISIBLE do rows[i]=makeRow(i) end
    empty=label(main,"",27,-111,640,"GameFontHighlight")
    main.footer=CreateFrame("Frame",nil,main)
    main.footer:SetSize(WIDTH-30,90)
    main.footer:SetPoint("TOPLEFT",15,-138)
    main.prev=button(main.footer,"<",33,22,function() offset=offset-1; menu:Hide(); A.Render() end)
    main.prev:SetPoint("TOPLEFT",0,0)
    main.next=button(main.footer,">",33,22,function() offset=offset+1; menu:Hide(); A.Render() end)
    main.next:SetPoint("LEFT",main.prev,"RIGHT",3,0)
    scrollText=label(main.footer,"",77,-5,90,"GameFontHighlightSmall")
    status=label(main.footer,L.statusReady,157,-5,517,"GameFontHighlightSmall")
    status:SetWordWrap(false)
    label(main.footer,L.sets,0,-34,68)
    presetSelect=button(main.footer,L.choose,174,25,selectPresetMenu)
    presetSelect:SetPoint("TOPLEFT",65,-29)
    presetField=CreateFrame("EditBox",nil,main.footer,"InputBoxTemplate")
    presetField:SetSize(191,25)
    presetField:SetAutoFocus(false)
    presetField:SetMaxLetters(80)
    presetField:SetPoint("TOPLEFT",253,-29)
    presetField:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    presetField:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    label(main.footer,L.presetName,452,-35,200,"GameFontHighlightSmall")
    local widths={90,112,105,105,90}
    local actions={"new","rename","update","load","delete"}
    local x=0
    for i,action in ipairs(actions) do
        local a=action
        local b=button(main.footer,L[a],widths[i],24,function() presetAction(a) end)
        b:SetPoint("TOPLEFT",x,-60)
        x=x+widths[i]+5
    end
    local apply=button(main.footer,L.apply,112,24,A.ApplySelf)
    apply:SetPoint("TOPRIGHT",0,-60)
    settings=makeSettings(main.footer)
    makeMenu()
    main:SetScript("OnShow",function() A.Render() end)
    main:SetScript("OnHide",function() menu:Hide(); leave(); A.StopInspect() end)
    if type(UISpecialFrames)=="table" then table.insert(UISpecialFrames,"FantaRaidTotemsFrame") end
    -- Optional broker launcher when a separately installed broker library is present.
    if LibStub then
        local ok,broker=pcall(function() return LibStub:GetLibrary("LibDataBroker-1.1",true) end)
        if ok and broker then
            pcall(function()
                broker:NewDataObject("FantaRaidTotems",{type="launcher",icon=A.elements[4].icon,
                    OnClick=function(_,mouse) if mouse=="RightButton" then A.Send() else A.ToggleUI() end end,
                    OnTooltipShow=function(tooltip) tooltip:AddLine("FantaRaidTotems"); tooltip:AddLine(L.title) end})
            end)
        end
    end
end
