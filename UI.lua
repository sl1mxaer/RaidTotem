local _,A=...
local L=A.L
local main,menu,settings,status,empty,scrollText,presetField,presetSelect
local rows={}
local offset=0
local selectedPreset
local deletePending
local pageLabel,channelLabel,whisperButton,macroButton
local warningChecks={}
local warningStatus
local scopes={"raid","party","utility"}
local scopeKeys={raid="scopeRaid",party="scopeParty",utility="scopeUtility"}
local scopeColors={raid={0.45,0.75,1},party={0.4,0.85,0.65},utility={0.88,0.73,0.46}}
local VISIBLE=10
local WIDTH=700
local ROW=44
local COL=242
local STEP=108
local ELEMENT_COLORS={{0.93,0.40,0.20},{0.75,0.59,0.32},{0.30,0.70,0.96},{0.65,0.83,0.91}}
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
    bg:SetColorTexture(0.025,0.035,0.045,alpha or 0.98)
    local border=frame:CreateTexture(nil,"BORDER")
    border:SetPoint("TOPLEFT",2,-2)
    border:SetPoint("BOTTOMRIGHT",-2,2)
    border:SetColorTexture(0.075,0.105,0.13,0.95)
end
local function tip(owner,heading,detail)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
    GameTooltip:SetText(heading)
    if detail then GameTooltip:AddLine(detail,0.9,0.9,0.9,true) end
    GameTooltip:Show()
end
local function leave() if GameTooltip then GameTooltip:Hide() end end

local function addTip(b,heading,detail)
    b:SetScript("OnEnter",function(self) tip(self,heading,detail) end)
    b:SetScript("OnLeave",leave)
end

local function checkbox(parent,caption,key,detail)
    local b=CreateFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
    b:SetSize(26,26)
    local text=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    text:SetPoint("LEFT",b,"RIGHT",5,0)
    text:SetText(caption)
    b:SetHitRectInsets(0,-(text:GetStringWidth()+9),0,0)
    b:SetScript("OnClick",function(self) A.db[key]=self:GetChecked() and true or false; A.Render() end)
    addTip(b,caption,detail)
    return b
end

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
            if e.header then
                b:Hide(); b.header:SetText(e.label)
                local c=scopeColors[e.scope]; b.header:SetTextColor(c[1],c[2],c[3]); b.header:Show()
            else b.header:Hide(); b:Show() end
        else b.entry=nil; b:Hide(); b.header:Hide() end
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
    menu:SetSize(336,320)
    menu:SetFrameStrata("TOOLTIP")
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:EnableMouseWheel(true)
    decorate(menu)
    menu.heading=label(menu,"",10,-8,286)
    local close=button(menu,"X",24,22,function() menu:Hide() end)
    close:SetPoint("TOPRIGHT",-4,-4)
    menu.items={}
    for i=1,12 do
        local b=button(menu,"",316,24,function(self)
            local e=self.entry
            menu:Hide()
            if e and e.run then e.run() end
        end)
        b:SetPoint("TOPLEFT",10,-28-(i-1)*24)
        b.header=label(menu,"",13,-33-(i-1)*24,310,"GameFontNormalSmall")
        b.header:Hide()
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
    for _,scope in ipairs(scopes) do
        local group={}
        for _,id in ipairs(A.elements[slot].spells) do
            if A.totemScope[id]==scope then
                local spell,icon=A.Spell(id)
                if spell then
                    local value=id
                    group[#group+1]={label=spell,icon=icon,tooltip=A.ScopeTip(id),run=function() A.SetTotem(key,slot,value) end}
                end
            end
        end
        if #group>0 then
            entries[#entries+1]={header=true,label=L[scopeKeys[scope]],scope=scope}
            for _,e in ipairs(group) do entries[#entries+1]=e end
        end
    end
    openMenu(b,L[A.elements[slot].key],entries)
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
    r.name=label(r,"",24,-15,205,"GameFontHighlight")
    r.name:SetWordWrap(false)
    r.totems={}
    for slot=1,4 do
        local b=CreateFrame("Button",nil,r)
        b:SetSize(36,36)
        b:SetPoint("LEFT",COL+(slot-1)*STEP,0)
        local edge=b:CreateTexture(nil,"BACKGROUND")
        edge:SetPoint("TOPLEFT",-2,2); edge:SetPoint("BOTTOMRIGHT",2,-2)
        local c=ELEMENT_COLORS[slot]; edge:SetColorTexture(c[1],c[2],c[3],0.7)
        b.edge=edge
        b.alert=b:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        b.alert:SetPoint("TOPRIGHT",5,5); b.alert:SetText("!"); b.alert:SetTextColor(1,0.35,0.2); b.alert:Hide()
        b:SetNormalTexture(A.questionIcon)
        b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
        b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
        b.slot=slot; b.row=r
        b:SetScript("OnClick",totemMenu)
        b:SetScript("OnEnter",function(self)
            if not r.key then return end
            local id=A.Assignment(r.key)[self.slot]
            local text=A.SpellLabel(id)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(text)
            local scope=A.ScopeLabel(id)
            if scope then GameTooltip:AddLine(scope,0.65,0.85,1); GameTooltip:AddLine(A.ScopeTip(id),0.9,0.9,0.9,true) end
            if self.warnings then
                GameTooltip:AddLine(L.conflictHeading,1,0.45,0.2)
                for _,line in ipairs(self.warnings) do GameTooltip:AddLine(line,1,0.75,0.45,true) end
                GameTooltip:AddLine(L.potential,0.8,0.8,0.8,true)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",leave)
        r.totems[slot]=b
    end
    r:Hide()
    return r
end

local function refreshOptions()
    local channel=A.db.channel
    channelLabel:SetText(channel=="GROUP" and L.group or channel=="NONE" and L.noChannel or channel:sub(9))
    whisperButton:SetChecked(A.db.whisper)
    macroButton:SetChecked(A.db.macro)
    for key,b in pairs(warningChecks) do b:SetChecked(A.db[key]) end
    local page=A.db.page
    pageLabel:SetText(page==0 and L.page..": "..L.none or (A.Spell(A.callSpells[page]) or L.page.." "..page))
end

function A.Render()
    if not main or not main:IsShown() or not A.db then return end
    local warnings,warningCount=A.CheckConflicts()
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
            for slot,b in ipairs(r.totems) do
                local _,icon=A.Spell(v[slot])
                b:SetNormalTexture(icon or A.questionIcon)
                b:GetNormalTexture():SetVertexColor(1,1,1,v[slot]==0 and 0.45 or 1)
                b.warnings=warnings[m.key] and warnings[m.key][slot]
                local c=ELEMENT_COLORS[slot]
                if b.warnings then b.edge:SetColorTexture(1,0.25,0.18,1) else b.edge:SetColorTexture(c[1],c[2],c[3],0.7) end
                b.alert:SetShown(b.warnings~=nil)
            end
            r:Show()
        else r.key=nil; r:Hide() end
    end
    empty:SetShown(total==0)
    if total==0 then empty:SetText(A.rosterOK and L.noShamans or L.noRoster) end
    local h=bottom+124+(settings:IsShown() and 208 or 0)
    main:SetHeight(h)
    main.footer:ClearAllPoints()
    main.footer:SetPoint("TOPLEFT",main,"TOPLEFT",15,-bottom)
    main.footer:SetPoint("TOPRIGHT",main,"TOPRIGHT",-15,-bottom)
    scrollText:SetText(total>0 and ((offset+1).."-"..math.min(offset+VISIBLE,total).." / "..total) or "0")
    main.prev:SetEnabled(offset>0)
    main.next:SetEnabled(offset<math.max(0,total-VISIBLE))
    status:SetText(A.InCombat() and L.blocked or not A.rosterOK and L.noRoster or A.status or L.statusReady)
    warningStatus:SetText(not A.rosterOK and L.conflictUnknown or warningCount>0 and string.format(L.conflictCount,warningCount) or L.conflictNone)
    if warningCount>0 then warningStatus:SetTextColor(1,0.6,0.3) else warningStatus:SetTextColor(0.65,0.75,0.8) end
    if selectedPreset and not A.db.presets[selectedPreset] then selectedPreset=nil end
    presetSelect:SetText(selectedPreset or L.choose)
    refreshOptions()
end

function A.UIVisible() return main and main:IsShown() end
function A.ToggleUI()
    if not main then return end
    if main:IsShown() then main:Hide(); return end
    A.RefreshRoster()
    main:Show()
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
    f:SetHeight(204)
    decorate(f,0.95)
    local heading=label(f,L.options,12,-9,640,"GameFontNormal")
    heading:SetTextColor(0.55,0.83,0.94)
    label(f,L.channel,12,-35,115)
    channelLabel=button(f,"",208,26,channelMenu)
    channelLabel:SetPoint("TOPLEFT",130,-29)
    addTip(channelLabel,L.channel,L.channelTip)
    whisperButton=checkbox(f,L.alwaysWhisper,"whisper",L.whisperTip)
    whisperButton:SetPoint("TOPLEFT",364,-29)
    label(f,L.page,12,-72,115)
    pageLabel=button(f,"",208,26,barMenu)
    pageLabel:SetPoint("TOPLEFT",130,-66)
    addTip(pageLabel,L.page,L.pageTip)
    macroButton=checkbox(f,L.macro,"macro",L.macroTip)
    macroButton:SetPoint("TOPLEFT",364,-66)
    local divider=f:CreateTexture(nil,"ARTWORK")
    divider:SetPoint("TOPLEFT",12,-100); divider:SetPoint("TOPRIGHT",-12,-100); divider:SetHeight(1); divider:SetColorTexture(0.27,0.45,0.53,0.8)
    local warningHeading=label(f,L.conflictHeading,12,-108,640,"GameFontNormal")
    warningHeading:SetTextColor(0.55,0.83,0.94)
    local positions={{"warnParty",12,-130},{"warnRaid",350,-130},{"warnExclusive",12,-166}}
    for _,entry in ipairs(positions) do
        local key=entry[1]
        local check=checkbox(f,L[key],key,L[key.."Tip"])
        check:SetPoint("TOPLEFT",entry[2],entry[3]); warningChecks[key]=check
    end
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
        A.RefreshRoster(); A.Announce(); A.Render()
    end)
    refresh:SetPoint("RIGHT",send,"LEFT",-5,0)
    local opts=button(main,L.options,105,25,function()
        if menu then menu:Hide() end
        settings:SetShown(not settings:IsShown())
        A.Render()
    end)
    opts:SetPoint("RIGHT",refresh,"LEFT",-5,0)
    addTip(send,L.send,L.sendTip)
    addTip(refresh,L.refresh,L.refreshTip)
    addTip(opts,L.options,L.optionsTip)
    local rule=main:CreateTexture(nil,"ARTWORK")
    rule:SetPoint("TOPLEFT",15,-45); rule:SetPoint("TOPRIGHT",-15,-45); rule:SetHeight(1)
    rule:SetColorTexture(0.27,0.45,0.53,0.8)
    label(main,L.shaman,37,-72,200)
    for slot,element in ipairs(A.elements) do
        local x=15+COL+(slot-1)*STEP
        local icon=main:CreateTexture(nil,"ARTWORK")
        icon:SetSize(24,24)
        icon:SetPoint("TOPLEFT",main,"TOPLEFT",x+3,-49)
        icon:SetTexture(element.icon)
        local txt=label(main,L[element.key],x-34,-78,104,"GameFontHighlightSmall")
        txt:SetJustifyH("CENTER")
        local c=ELEMENT_COLORS[slot]; txt:SetTextColor(c[1],c[2],c[3])
    end
    for i=1,VISIBLE do rows[i]=makeRow(i) end
    empty=label(main,"",27,-111,640,"GameFontHighlight")
    main.footer=CreateFrame("Frame",nil,main)
    main.footer:SetSize(WIDTH-30,114)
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
    addTip(apply,L.apply,L.applyTip)
    warningStatus=label(main.footer,"",0,-91,WIDTH-30,"GameFontHighlightSmall")
    settings=makeSettings(main.footer)
    makeMenu()
    main:SetScript("OnShow",function() A.Render() end)
    main:SetScript("OnHide",function() menu:Hide(); leave() end)
    if type(UISpecialFrames)=="table" then table.insert(UISpecialFrames,"FantaRaidTotemsFrame") end
end
