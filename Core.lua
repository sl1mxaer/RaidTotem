local name, A = ...
local L = A.L
local floor = math.floor
local roster, byName, shamans, tanks, peers = {}, {}, {}, {}, {}
A.roster, A.byName, A.shamans, A.tanks, A.peers = roster, byName, shamans, tanks, peers
A.ready = false
A.rosterOK = false

function A.Public(value)
    if issecretvalue and issecretvalue(value) then return false end
    if canaccessvalue and not canaccessvalue(value) then return false end
    if type(value) == "table" and canaccesstable and not canaccesstable(value) then return false end
    return true
end

function A.Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a,b,c,d,e,f,g,h,i,j,k = pcall(fn, ...)
    if not ok then return nil end
    local function readable(v) if A.Public(v) then return v end end
    return readable(a),readable(b),readable(c),readable(d),readable(e),readable(f),
        readable(g),readable(h),readable(i),readable(j),readable(k)
end

function A.InCombat()
    local state = A.Try(InCombatLockdown)
    return state ~= false -- fail closed if the API is unavailable
end

function A.Spell(id)
    if type(id) ~= "number" or id <= 0 then return nil end
    local s = C_Spell and A.Try(C_Spell.GetSpellInfo,id)
    if type(s) == "table" and A.Public(s.name) and A.Public(s.iconID) and type(s.name) == "string" then
        return s.name, s.iconID
    end
    local n,_,icon = A.Try(GetSpellInfo,id)
    return n,icon
end

function A.SpellLabel(id)
    if not id or id == 0 then return L.none end
    return A.Spell(id) or ("#" .. id)
end

function A.Notify(msg)
    A.status = msg
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff00bfffFantaRaidTotems:|r "..msg) end
    if A.Render then A.Render() end
end

local function redraw()
    if A.Render then A.Render() end
end

local function safeName(s)
    return type(s) == "string" and #s > 0 and #s <= 120 and not s:find("[%c|]")
end

local function identity(unit)
    local n,r = A.Try(UnitFullName,unit)
    if not safeName(n) then n,r = A.Try(UnitName,unit) end
    if not safeName(n) then return end
    if not safeName(r) then r = A.Try(GetNormalizedRealmName) end
    if safeName(r) then return n.."-"..r:gsub("%s",""),n end
    return n,n
end

function A.Resolve(n)
    if not safeName(n) then return end
    if byName[n] then return byName[n] end
    local found
    for _,m in ipairs(roster) do
        if m.short == n or m.key:lower() == n:lower() then
            if found then return nil end
            found=m
        end
    end
    return found
end

local function wipeTable(t) for k in pairs(t) do t[k]=nil end end

function A.Assignment(key)
    local v = A.db.assignments[key]
    if type(v) ~= "table" then v={}; A.db.assignments[key]=v end
    for i=1,4 do
        if type(v[i])~="number" or v[i]<0 or v[i]~=floor(v[i]) then v[i]=0 end
    end
    if type(v.es)~="string" then v.es=nil end
    return v
end

function A.RefreshRoster()
    if A.InCombat() then A.rosterOK=false; return false end
    local isRaid=A.Try(IsInRaid)
    local isGroup=A.Try(IsInGroup)
    local count=A.Try(GetNumGroupMembers)
    if type(isRaid)~="boolean" or type(isGroup)~="boolean" or type(count)~="number" then
        A.rosterOK=false; return false
    end
    local myKey=identity("player")
    if not myKey then A.rosterOK=false; return false end
    local nextRoster,nextBy,nextShamans,nextTanks={},{},{},{}
    local function add(unit,index)
        local key,short=identity(unit)
        local _,class=A.Try(UnitClass,unit)
        if not key or not class then return false end
        local group,role=1,nil
        if isRaid and index then
            local _,_,sg,_,_,_,_,_,_,assignedRole=A.Try(GetRaidRosterInfo,index)
            group=type(sg)=="number" and sg or 1
            role=assignedRole
            if A.Try(GetPartyAssignment,"MAINTANK",unit)==true then role="MAINTANK" end
        end
        local m={key=key,short=short,unit=unit,class=class,group=group,role=role,
            guid=A.Try(UnitGUID,unit)}
        if not nextBy[key] then
            nextRoster[#nextRoster+1]=m; nextBy[key]=m
            if class=="SHAMAN" then nextShamans[#nextShamans+1]=m end
            if role=="MAINTANK" then nextTanks[#nextTanks+1]=m end
        end
        return true
    end
    local complete=true
    if isRaid then
        for i=1,count do if not add("raid"..i,i) then complete=false end end
    else
        if not add("player") then complete=false end
        for i=1,math.max(0,count-1) do if not add("party"..i) then complete=false end end
    end
    if not complete or not nextBy[myKey] then
        A.rosterOK=false; return false
    end
    local function order(a,b)
        if a.group~=b.group then return a.group<b.group end
        return a.key<b.key
    end
    table.sort(nextShamans,order)
    table.sort(nextRoster,function(a,b) return a.key<b.key end)
    wipeTable(roster); wipeTable(byName); wipeTable(shamans); wipeTable(tanks)
    for i,m in ipairs(nextRoster) do roster[i]=m; byName[m.key]=m end
    for i,m in ipairs(nextShamans) do shamans[i]=m; A.Assignment(m.key) end
    for i,m in ipairs(nextTanks) do tanks[i]=m end
    for k in pairs(peers) do if not byName[k] then peers[k]=nil end end
    A.selfKey=myKey; A.grouped=isGroup; A.raid=isRaid; A.rosterOK=true
    return true
end

function A.Target(v)
    if not v then return nil end
    local slot=tonumber(v:match("^MT:(%d+)$"))
    if slot then
        local m=tanks[slot]
        return m and m.key or nil
    end
    local m=A.Resolve(v)
    return m and m.key or nil
end

function A.TargetLabel(v)
    if not v then return L.none end
    local slot=tonumber(v:match("^MT:(%d+)$"))
    local target=A.Target(v)
    local m=target and byName[target]
    if slot then return "MT"..slot..(m and (" ("..m.short..")") or " (?)") end
    return m and m.short or v.." (?)"
end

local function validTotem(slot,id)
    if id==0 then return 0 end
    if type(id)~="number" or id<1 or id~=floor(id) then return nil end
    local n=A.Spell(id)
    for _,base in ipairs(A.elements[slot].spells) do
        if base==id or (n and A.Spell(base)==n) then return base end
    end
end
A.ValidTotem=validTotem

function A.SetTotem(key,slot,id)
    if not byName[key] or byName[key].class~="SHAMAN" then return end
    local valid=validTotem(slot,id)
    if valid~=nil then A.Assignment(key)[slot]=valid; redraw() end
end

function A.SetTarget(key,target)
    if not byName[key] or byName[key].class~="SHAMAN" then return end
    if target and not A.Target(target) then return end
    A.Assignment(key).es=target
    redraw()
end

local function snapshot()
    local result={}
    for _,m in ipairs(shamans) do
        local s=A.Assignment(m.key)
        result[m.key]={s[1],s[2],s[3],s[4],es=s.es}
    end
    return result
end
function A.SavePreset(label,replace)
    if not safeName(label) then A.Notify(L.needName); return false end
    if replace and not A.db.presets[label] then A.Notify(L.notFound); return false end
    if not replace and A.db.presets[label] then A.Notify(L.exists); return false end
    if not A.rosterOK or #shamans==0 then A.Notify(L.noRoster); return false end
    A.db.presets[label]=snapshot()
    return true
end
function A.LoadPreset(label)
    local set=A.db.presets[label]
    if type(set)~="table" then A.Notify(L.notFound); return false end
    for _,m in ipairs(shamans) do
        local v=set[m.key]
        if type(v)=="table" then
            local s=A.Assignment(m.key)
            for i=1,4 do s[i]=validTotem(i,v[i]) or 0 end
            s.es=type(v.es)=="string" and v.es or nil
        end
    end
    redraw(); return true
end
function A.RenamePreset(old,new)
    if not A.db.presets[old] then A.Notify(L.notFound); return false end
    if not safeName(new) then A.Notify(L.needName); return false end
    if A.db.presets[new] then A.Notify(L.exists); return false end
    A.db.presets[new]=A.db.presets[old]; A.db.presets[old]=nil
    return true
end

local function addonSend(prefix,msg,distribution,target)
    if not A.rosterOK or not A.grouped or A.InCombat() or #msg>255 then return false end
    local fn=C_ChatInfo and C_ChatInfo.SendAddonMessage
    if type(fn)~="function" then return false end
    local ok,result=pcall(fn,prefix,msg,distribution,target)
    if not ok or not A.Public(result) then return false end
    if Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.Success~=nil then
        return result==Enum.SendAddonMessageResult.Success
    end
    return result==0 or result==true
end
local function groupDist() return A.raid and "RAID" or "PARTY" end
local function legacySafe(n) return safeName(n) and not n:find("%s") end

function A.Announce()
    if not A.grouped or not A.rosterOK or A.InCombat() then return end
    addonSend(A.protocol,"HELLO\t1",groupDist())
    if A.raid then
        addonSend(A.legacyProtocol,"protocol 103","RAID")
        addonSend(A.legacyProtocol,"getprotocol","RAID")
    end
end

local function chat(msg,kind,target)
    if A.InCombat() then return false end
    local fn=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if type(fn)~="function" or #msg>255 then return false end
    local ok,result=pcall(fn,msg,kind,nil,target and tostring(target) or nil)
    return ok and A.Public(result) and result~=false
end

function A.AssignmentText(m)
    local v=A.Assignment(m.key)
    local list={}
    for i=1,4 do if v[i]>0 then list[#list+1]=A.SpellLabel(v[i]) end end
    local desc=#list>0 and table.concat(list,", ") or L.none
    local target=A.Target(v.es)
    return m.short..": "..desc,target and ((A.Spell(974) or L.shield)..": "..m.short.." -> "..target) or nil
end

function A.Send()
    if A.InCombat() then A.Notify(L.blocked); return end
    if not A.RefreshRoster() then A.Notify(L.noRoster); return end
    if not A.grouped then A.Notify(L.noGroup); return end
    local channel=A.db.channel
    local kind,target
    if channel=="GROUP" then kind=groupDist()
    elseif type(channel)=="string" and channel:sub(1,8)=="CHANNEL:" then
        local id=A.Try(GetChannelName,channel:sub(9))
        if type(id)=="number" and id>0 then kind="CHANNEL"; target=id end
    end
    local good,bad=0,0
    local function count(ok) if ok then good=good+1 else bad=bad+1 end end
    for _,m in ipairs(shamans) do
        local v=A.Assignment(m.key)
        local es=A.Target(v.es) or ""
        local msg=table.concat({"SET",m.key,v[1],v[2],v[3],v[4],es~="" and v.es or "-"},"\t")
        count(addonSend(A.protocol,msg,groupDist()))
        -- Historical protocol cannot represent names containing whitespace.
        if A.raid and legacySafe(m.short) then
            count(addonSend(A.legacyProtocol,table.concat({"totems",m.short,v[1],v[2],v[3],v[4]}," "),"RAID"))
            local em=A.Resolve(es)
            if em and legacySafe(em.short) then
                count(addonSend(A.legacyProtocol,"es "..m.short.." "..em.short,"RAID"))
                local mt=v.es and v.es:match("^MT:(%d+)$")
                if mt then count(addonSend(A.legacyProtocol,"esmt "..m.short.." MT"..mt,"RAID")) end
            end
        end
        local text,shield=A.AssignmentText(m)
        if kind then
            count(chat(text,kind,target))
            if shield then count(chat(shield,kind,target)) end
        end
        if m.key~=A.selfKey and not peers[m.key] and (not kind or A.db.whisper) then
            count(chat("FantaRaidTotems: "..text,"WHISPER",m.key))
            if shield then count(chat(shield,"WHISPER",m.key)) end
        end
    end
    A.Notify(L.sent..": "..good.." / "..bad)
end

local function acceptTotems(member,parts,first)
    local values={}
    for i=1,4 do
        values[i]=validTotem(i,tonumber(parts[first+i-1]))
        if values[i]==nil then return false end
    end
    local dst=A.Assignment(member.key)
    for i=1,4 do dst[i]=values[i] end
    return true
end

local function fromMessage(prefix,msg,distribution,sender)
    if not A.ready or A.InCombat() or not A.rosterOK or not A.grouped then return end
    if not A.Public(prefix) or not A.Public(msg) or not A.Public(distribution) or not A.Public(sender) then return end
    if type(msg)~="string" or #msg>255 or (distribution~="RAID" and distribution~="PARTY" and distribution~="WHISPER") then return end
    local source=A.Resolve(sender)
    if not source or source.key==A.selfKey then return end
    if prefix==A.protocol then
        local parts={}
        for s in (msg.."\t"):gmatch("(.-)\t") do parts[#parts+1]=s end
        if parts[1]=="HELLO" and parts[2]=="1" then
            local new=not peers[source.key] or peers[source.key]~="Fanta"
            peers[source.key]="Fanta"
            if new then addonSend(A.protocol,"HELLO\t1","WHISPER",source.key) end
        elseif parts[1]=="SET" and #parts==7 and distribution~="WHISPER" then
            local m=A.Resolve(parts[2])
            local es=parts[7]~="-" and parts[7] or nil
            if m and m.class=="SHAMAN" and acceptTotems(m,parts,3) then
                peers[source.key]="Fanta"
                A.Assignment(m.key).es=es and A.Target(es) and es or nil
                if m.key==A.selfKey then A.Notify(L.received.." "..source.short) end
            end
        end
    elseif prefix==A.legacyProtocol then
        local p={}
        for s in msg:gmatch("%S+") do p[#p+1]=s end
        if p[1]=="protocol" and p[2]=="103" then
            peers[source.key]=peers[source.key] or "RTT 103"
        elseif p[1]=="getprotocol" then
            addonSend(A.legacyProtocol,"protocol 103","WHISPER",source.key)
        elseif p[1]=="gettotems" and byName[A.selfKey] and byName[A.selfKey].class=="SHAMAN" and legacySafe(byName[A.selfKey].short) then
            local v=A.Assignment(A.selfKey)
            addonSend(A.legacyProtocol,table.concat({"totems",byName[A.selfKey].short,v[1],v[2],v[3],v[4]}," "),"WHISPER",source.key)
        elseif peers[source.key]~="Fanta" then
            local m=A.Resolve(p[2])
            if m and m.class=="SHAMAN" then
                if p[1]=="totems" and #p==6 and (distribution~="WHISPER" or m.key==source.key) then
                    if acceptTotems(m,p,3) and m.key==A.selfKey then A.Notify(L.received.." "..source.short) end
                elseif p[1]=="es" and distribution~="WHISPER" then
                    local t=A.Resolve(p[3])
                    if t then A.Assignment(m.key).es=t.key end
                elseif p[1]=="esmt" and distribution~="WHISPER" then
                    local mt=p[3] and p[3]:match("^MT(%d+)$")
                    if mt and tanks[tonumber(mt)] then A.Assignment(m.key).es="MT:"..mt end
                end
            end
        end
    end
    redraw()
end

-- Apply requires an explicit click. We never modify protected buttons during combat.
local function localRank(slot,id)
    local spell=A.Spell(id)
    if not spell or type(GetMultiCastTotemSpells)~="function" then return nil end
    local values={pcall(GetMultiCastTotemSpells,slot)}
    if not values[1] then return nil end
    local best
    for i=2,#values do
        local v=values[i]
        if A.Public(v) and type(v)=="number" and A.Spell(v)==spell then best=v end
    end
    return best
end

function A.ApplySelf()
    if A.InCombat() then A.Notify(L.blocked); return end
    if not A.RefreshRoster() then A.Notify(L.noRoster); return end
    if not byName[A.selfKey] or byName[A.selfKey].class~="SHAMAN" then A.Notify(L.ownOnly); return end
    local v=A.Assignment(A.selfKey)
    local spells={}
    for i=1,4 do
        local n=A.Spell(v[i])
        if n and not n:find("[\n\r,;]") then spells[#spells+1]=n end
    end
    if #spells==0 then A.Notify(L.noAssignment); return end
    local good,bad=0,0
    if A.db.macro then
        local body="#showtooltip\n/castsequence reset=6 "..table.concat(spells,", ")
        local macroName="FantaRTT"
        local idx=A.Try(GetMacroIndexByName,macroName)
        local priorBody=A.db.macroBodies[A.selfKey]
        local ok,result
        if #body<=255 and not A.InCombat() then
            if type(idx)=="number" and idx>0 and type(EditMacro)=="function" then
                -- Only overwrite the macro previously written by this addon.
                local old=A.Try(GetMacroBody,idx)
                if old and (old==priorBody or old==body) then
                    ok,result=pcall(EditMacro,idx,macroName,nil,body)
                end
            elseif type(GetMacroIndexByName)=="function" and (idx==0 or idx==nil) and type(CreateMacro)=="function" then
                ok,result=pcall(CreateMacro,macroName,"INV_MISC_QUESTIONMARK",body,1)
            end
        end
        local afterIndex=A.Try(GetMacroIndexByName,macroName)
        if ok and type(afterIndex)=="number" and afterIndex>0 and A.Try(GetMacroBody,afterIndex)==body then
            A.db.macroBodies[A.selfKey]=body; good=good+1
        else
            bad=bad+1; A.Notify(L.noMacro)
        end
    end
    local page=A.db.page
    if page>=1 and page<=3 then
        local other=(C_AddOns and A.Try(C_AddOns.IsAddOnLoaded,"TotemTimers")) or A.Try(IsAddOnLoaded,"TotemTimers")
        if other==true then
            A.Notify("TotemTimers: "..L.noBar); bad=bad+1
        elseif type(SetMultiCastSpell)~="function" or type(GetMultiCastTotemSpells)~="function" then
            A.Notify(L.noBar); bad=bad+1
        else
            for i=1,4 do
                if v[i]>0 then
                    local id=localRank(i,v[i])
                    if id and not A.InCombat() then
                        local ok,result=pcall(SetMultiCastSpell,133+(page-1)*4+i-1,id)
                        if ok and A.Public(result) and result~=false then good=good+1 else bad=bad+1 end
                    else bad=bad+1 end
                end
            end
        end
    end
    A.Notify(L.applied..": "..good.." / "..bad..". "..L.emptySlots)
end

local function initDB()
    local d=FantaRaidTotemsDB
    if type(d)~="table" then d={} end
    local defaults={schemaVersion=1,assignments={},presets={},channel="NONE",whisper=true,
        macro=true,page=0,autoInspect=true,macroBodies={}}
    for k,v in pairs(defaults) do if type(d[k])~=type(v) then d[k]=v end end
    d.page=math.max(0,math.min(3,floor(d.page)))
    FantaRaidTotemsDB=d; A.db=d
end

local f=CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent",function(self,event,...)
    if event=="ADDON_LOADED" then
        if ...~=name then return end
        initDB()
        self:UnregisterEvent("ADDON_LOADED")
        for _,e in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","GROUP_ROSTER_UPDATE","PLAYER_REGEN_ENABLED",
            "PLAYER_REGEN_DISABLED","CHAT_MSG_ADDON","INSPECT_READY","TRAIT_CONFIG_UPDATED","ACTIVE_COMBAT_CONFIG_CHANGED","SPELLS_CHANGED"}) do
            pcall(self.RegisterEvent,self,e)
        end
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            A.Try(C_ChatInfo.RegisterAddonMessagePrefix,A.protocol)
            A.Try(C_ChatInfo.RegisterAddonMessagePrefix,A.legacyProtocol)
        end
        A.ready=true
        if A.InitUI then A.InitUI() end
        if A.InitMinimap then A.InitMinimap() end
    elseif event=="CHAT_MSG_ADDON" then fromMessage(...)
    elseif event=="PLAYER_REGEN_DISABLED" then
        A.rosterOK=false
        if A.StopInspect then A.StopInspect() end
        redraw()
    elseif event=="INSPECT_READY" then
        if A.InspectReady then A.InspectReady(...) end
    elseif event=="TRAIT_CONFIG_UPDATED" or event=="ACTIVE_COMBAT_CONFIG_CHANGED" or event=="SPELLS_CHANGED" then
        if A.RefreshOwnTalents then A.RefreshOwnTalents() end
        redraw()
    else
        if event=="PLAYER_LOGIN" and A.InitMinimap then A.InitMinimap() end
        local was=A.grouped
        local ok=A.RefreshRoster()
        if ok then
            if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" or not was then A.Announce() end
            if event~="GROUP_ROSTER_UPDATE" and A.RefreshOwnTalents then A.RefreshOwnTalents() end
            if A.MaybeInspect then A.MaybeInspect() end
        end
        redraw()
    end
end)

SLASH_FANTARAIDTOTEMS1="/rtt"
SLASH_FANTARAIDTOTEMS2="/raidtotems"
SLASH_FANTARAIDTOTEMS3="/fantaraidtotems"
SlashCmdList.FANTARAIDTOTEMS=function(msg)
    if not A.ready then return end
    if msg=="debug" then
        local v,b,_,toc=GetBuildInfo()
        print("FantaRaidTotems",v,b,toc,"project",WOW_PROJECT_ID)
        print("roster",A.rosterOK,#roster,#shamans,"multicast",type(SetMultiCastSpell),type(GetMultiCastTotemSpells))
        print("traits",type(C_Traits),type(NotifyInspect),"macro",type(CreateMacro),type(EditMacro))
        print("minimap",A.minimapMode or "not initialized")
        return
    end
    if A.ToggleUI then A.ToggleUI() end
end
