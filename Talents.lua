local _,A=...
local L=A.L
A.talentInfo={}
local queue={}
local active
local nextRequest=0
local timerPending=false

local function readConfig(configID)
    if A.InCombat() or not configID or not C_Traits then return nil end
    local ok,result=pcall(function()
        local cfg=C_Traits.GetConfigInfo(configID)
        if not A.Public(cfg) or type(cfg)~="table" or not A.Public(cfg.treeIDs) then return nil end
        local tree=cfg.treeIDs[1]
        if not A.Public(tree) or not tree then return nil end
        local groups=C_Traits.GetGroupDisplayInfoByTreeID(tree)
        if not A.Public(groups) or type(groups)~="table" or #groups==0 then return nil end
        local ids,byGroup={},{}
        for _,g in ipairs(groups) do
            if not A.Public(g) or not A.Public(g.groupID) or not A.Public(g.displayName) then return nil end
            ids[#ids+1]=g.groupID
            byGroup[g.groupID]={name=g.displayName,points=0,order=g.orderIndex}
        end
        local nodes=C_Traits.GetTreeNodes(tree)
        if not A.Public(nodes) or type(nodes)~="table" then return nil end
        local learned={}
        for _,id in ipairs(nodes) do
            local n=C_Traits.GetNodeInfo(configID,id)
            if not A.Public(n) then return nil end
            if n then
                if not A.Public(n.ranksPurchased) or not A.Public(n.groupIDs) or not A.Public(n.activeEntry) then return nil end
                local ranks=n.ranksPurchased
                if type(ranks)=="number" and ranks>0 then
                    for _,gid in ipairs(n.groupIDs or {}) do
                        if not A.Public(gid) then return nil end
                        local g=byGroup[gid]
                        if g then g.points=g.points+ranks end
                    end
                    local entry=n.activeEntry
                    if entry and A.Public(entry.entryID) then
                        local e=C_Traits.GetEntryInfo(configID,entry.entryID)
                        if A.Public(e) and e and A.Public(e.definitionID) and e.definitionID then
                            local def=C_Traits.GetDefinitionInfo(e.definitionID)
                            if A.Public(def) and def and A.Public(def.spellID) and A.Public(def.overrideName) then
                                local label=def.overrideName or A.Spell(def.spellID)
                                if type(label)=="string" then learned[#learned+1]=label.." ("..ranks..")" end
                            end
                        end
                    end
                end
            end
        end
        local tabs={}
        for _,g in pairs(byGroup) do tabs[#tabs+1]=g end
        table.sort(tabs,function(a,b) return a.order<b.order end)
        table.sort(learned)
        local counts={}
        for i,g in ipairs(tabs) do counts[i]=tostring(g.points) end
        return {summary=table.concat(counts,"/"),tabs=tabs,learned=learned}
    end)
    if ok then return result end
end

function A.RefreshOwnTalents()
    if A.InCombat() or not A.selfKey or not C_ClassTalents then return end
    local m=A.byName[A.selfKey]
    if not m or m.class~="SHAMAN" then return end
    local id=A.Try(C_ClassTalents.GetActiveConfigID)
    if not id and C_SpecializationInfo then
        local group=A.Try(C_SpecializationInfo.GetActiveSpecGroup)
        if group then id=A.Try(C_SpecializationInfo.GetCombatConfigIDForSpecGroup,group) end
    end
    A.talentInfo[m.key]=readConfig(id)
end

local function otherInspectOpen()
    if InspectFrame and InspectFrame:IsShown() then return true end
    if PlayerSpellsFrame and PlayerSpellsFrame.IsInspecting and PlayerSpellsFrame:IsShown() then
        return A.Try(PlayerSpellsFrame.IsInspecting,PlayerSpellsFrame)==true
    end
    return false
end

local pump
local function schedule(delay)
    if timerPending or not C_Timer or not C_Timer.After then return end
    timerPending=true
    C_Timer.After(delay,function() timerPending=false; pump() end)
end

pump=function()
    if active or #queue==0 or A.InCombat() or not A.rosterOK then return end
    if otherInspectOpen() then queue={}; return end
    local now=GetTime()
    if now<nextRequest then schedule(nextRequest-now); return end
    while #queue>0 do
        local key=table.remove(queue,1)
        local m=A.byName[key]
        if m and m.guid and A.Try(UnitGUID,m.unit)==m.guid and A.Try(CanInspect,m.unit)==true then
            local ticket={key=key,guid=m.guid}
            active=ticket; nextRequest=now+3
            local ok=pcall(NotifyInspect,m.unit)
            if not ok then active=nil; A.talentInfo[key]=nil
            else
                C_Timer.After(5,function()
                    if active==ticket then
                        active=nil
                        A.talentInfo[key]=nil
                        if A.Render then A.Render() end
                        pump()
                    end
                end)
                return
            end
            schedule(3); return
        end
    end
end

function A.QueueInspect(key)
    if A.InCombat() or not A.rosterOK or type(NotifyInspect)~="function" or otherInspectOpen() then
        A.Notify(L.inspectBusy); return
    end
    if key==A.selfKey then A.RefreshOwnTalents(); if A.Render then A.Render() end; return end
    local m=A.byName[key]
    if not m or not m.guid or A.Try(CanInspect,m.unit)~=true then A.Notify(L.inspectBusy); return end
    if active and active.key==key then return end
    for _,v in ipairs(queue) do if v==key then return end end
    queue[#queue+1]=key
    pump()
end

function A.InspectReady(guid)
    if not active or not A.Public(guid) or guid~=active.guid then return end
    local ticket=active; active=nil
    if A.InCombat() or otherInspectOpen() then queue={}; return end
    local m=A.byName[ticket.key]
    if m and A.Try(UnitGUID,m.unit)==guid and C_Traits and A.Try(C_Traits.HasValidInspectData)==true then
        local config=Constants and Constants.TraitConsts and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
        A.talentInfo[ticket.key]=readConfig(config)
    else A.talentInfo[ticket.key]=nil end
    if not otherInspectOpen() and type(ClearInspectPlayer)=="function" then A.Try(ClearInspectPlayer) end
    if A.Render then A.Render() end
    pump()
end

function A.StopInspect() queue={}; active=nil end

function A.MaybeInspect()
    if not A.db or not A.db.autoInspect or not A.UIVisible or not A.UIVisible() then return end
    local inside=A.Try(IsInInstance)
    if inside~=true or A.InCombat() or not A.rosterOK or otherInspectOpen() then return end
    for _,m in ipairs(A.shamans) do
        if m.key~=A.selfKey and not A.talentInfo[m.key] and A.Try(CanInspect,m.unit)==true then
            A.QueueInspect(m.key)
        end
    end
end
