local _, A = ...
local L=A.L
local scopeKeys={raid="scopeRaid",party="scopeParty",utility="scopeUtility"}

function A.ScopeLabel(id)
    local key=scopeKeys[A.totemScope[id]]
    return key and L[key] or nil
end

function A.ScopeTip(id)
    local key=scopeKeys[A.totemScope[id]]
    return key and L[key.."Tip"] or nil
end

-- Pure comparison of planned assignments. No unit/aura/position polling.
-- Returns per-shaman/per-element warnings and number of unique pairs.
function A.CheckConflicts()
    local warnings,count={},0
    if not A.db or not A.rosterOK then return warnings,count end
    local items={}
    for _,m in ipairs(A.shamans) do
        local v=A.Assignment(m.key)
        for slot=1,4 do
            local id=v[slot]
            local scope=A.totemScope[id]
            if scope=="party" or scope=="raid" then
                items[#items+1]={m=m,slot=slot,id=id,scope=scope}
            end
        end
    end
    local function add(a,b,kind)
        warnings[a.m.key]=warnings[a.m.key] or {}
        local row=warnings[a.m.key]
        row[a.slot]=row[a.slot] or {}
        local text
        if kind=="party" then
            text=string.format(L.duplicateParty,a.m.group,b.m.short,A.SpellLabel(b.id))
        elseif kind=="raid" then
            text=string.format(L.duplicateRaid,b.m.short,b.m.group)
        else
            text=string.format(L.exclusive,A.SpellLabel(b.id),b.m.short,b.m.group)
        end
        row[a.slot][#row[a.slot]+1]=text
    end
    for i=1,#items do
        local a=items[i]
        for j=i+1,#items do
            local b=items[j]
            local kind
            if a.id==b.id and a.m.key~=b.m.key then
                if a.scope=="raid" and A.db.warnRaid then kind="raid"
                elseif a.scope=="party" and A.db.warnParty and a.m.group>0 and a.m.group==b.m.group then kind="party" end
            elseif A.db.warnExclusive and A.exclusiveTotems[a.id] and A.exclusiveTotems[a.id][b.id] then
                kind="exclusive"
            end
            if kind then
                count=count+1
                add(a,b,kind); add(b,a,kind)
            end
        end
    end
    return warnings,count
end
