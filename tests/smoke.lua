-- Run from repository root with Lua 5.1.
local A,frames,events={}, {}, {}
local addon="FantaRaidTotems"
local combat,grouped,raid=false,false,false
local members={
    player={name="Tester",class="SHAMAN",guid="Player-1",group=1},
    raid1={name="Tester",class="SHAMAN",guid="Player-1",group=1},
    raid2={name="Other",class="SHAMAN",guid="Player-2",group=2},
    raid3={name="Tank",class="WARRIOR",guid="Player-3",group=2,role="MAINTANK"},
}
function GetLocale() return "enUS" end
function InCombatLockdown() return combat end
function IsInRaid() return raid end
function IsInGroup() return grouped end
function GetNumGroupMembers() return grouped and 3 or 0 end
function UnitFullName(unit) local m=members[unit]; return m.name,"Realm" end
function UnitClass(unit) return members[unit].class,members[unit].class end
function UnitGUID(unit) return members[unit].guid end
function GetRaidRosterInfo(i)
    local m=members["raid"..i]
    return m.name,0,m.group,60,m.class,m.class,"",true,false,m.role
end
function GetPartyAssignment(role,unit) return members[unit].role==role end
function GetNormalizedRealmName() return "Realm" end
function CanInspect() return false end
function IsInInstance() return false end
function GetTime() return 0 end
function CreateFrame()
    local f={}
    function f:RegisterEvent(e) events[e]=true end
    function f:UnregisterEvent(e) events[e]=nil end
    function f:SetScript(k,fn) self[k]=fn end
    frames[#frames+1]=f
    return f
end
local known={[3599]="Searing Totem",[8227]="Flametongue Totem",[8075]="Strength of Earth Totem",
    [5394]="Healing Stream Totem",[8512]="Windfury Totem",[974]="Earth Shield",[3606]="Searing Totem"}
C_Spell={GetSpellInfo=function(id) if known[id] then return {name=known[id],iconID=id} end end}
local sends,chat,bar={},{},{}
Enum={SendAddonMessageResult={Success=0}}
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return 0 end,
    SendAddonMessage=function(...) sends[#sends+1]={...}; return 0 end,
    SendChatMessage=function(...) chat[#chat+1]={...} end,
}
local macro
function GetMacroIndexByName() return macro and 1 or 0 end
function GetMacroBody() return macro end
function CreateMacro(_,_,body) macro=body; return 1 end
function EditMacro(_,_,_,body) macro=body; return 1 end
function GetMultiCastTotemSpells(slot)
    if slot==1 then return 3606 end
    if slot==2 then return 8075 end
    if slot==3 then return 5394 end
    if slot==4 then return 8512 end
end
function SetMultiCastSpell(slot,id) assert(not combat); bar[slot]=id end
SlashCmdList={}
DEFAULT_CHAT_FRAME={AddMessage=function() end}
for _,file in ipairs({"Data.lua","Core.lua","Talents.lua","UI.lua"}) do
    assert(loadfile(file))
end
for _,file in ipairs({"Data.lua","Core.lua","Talents.lua"}) do
    assert(loadfile(file))(addon,A)
end
local f=frames[1]
local function fire(e,...) f.OnEvent(f,e,...) end
fire("ADDON_LOADED",addon)
fire("PLAYER_LOGIN")
assert(A.ready and A.rosterOK and #A.shamans==1 and A.selfKey=="Tester-Realm")
local me=A.selfKey
A.SetTotem(me,1,3599)
A.SetTotem(me,2,8075)
A.SetTotem(me,3,5394)
A.SetTotem(me,4,8512)
assert(A.Assignment(me)[1]==3599)
assert(A.SavePreset("Test",false))
A.SetTotem(me,1,0)
assert(A.LoadPreset("Test") and A.Assignment(me)[1]==3599)
assert(A.RenamePreset("Test","Raid"))
A.db.page=1
A.ApplySelf()
assert(macro and macro:find("Searing Totem",1,true))
assert(bar[133]==3606 and bar[134]==8075 and bar[135]==5394 and bar[136]==8512)
grouped,raid=true,true
fire("GROUP_ROSTER_UPDATE")
assert(A.rosterOK and #A.shamans==2 and #A.tanks==1)
A.SetTarget(me,"MT:1")
assert(A.Target(A.Assignment(me).es)=="Tank-Realm")
fire("CHAT_MSG_ADDON","FantaRT","HELLO\t1","RAID","Other-Realm")
assert(A.peers["Other-Realm"]=="Fanta")
fire("CHAT_MSG_ADDON","FantaRT","SET\tTester-Realm\t8227\t0\t0\t0\tMT:1","RAID","Other-Realm")
assert(A.Assignment(me)[1]==8227 and A.Assignment(me).es=="MT:1")
fire("CHAT_MSG_ADDON","FantaRT","SET\tTester-Realm\t8075\t0\t0\t0\t-","RAID","Other-Realm")
assert(A.Assignment(me)[1]==8227) -- wrong element rejected atomically
fire("CHAT_MSG_ADDON","FantaRT","SET\tTester-Realm\t3599\t0\t0\t0\t-","RAID","Stranger-Realm")
assert(A.Assignment(me)[1]==8227) -- not a group member
A.db.channel="GROUP"
A.Send()
assert(#sends>0 and #chat>0)
local oldSends,oldMacro=#sends,macro
combat=true
fire("PLAYER_REGEN_DISABLED")
A.Send()
A.ApplySelf()
assert(#sends==oldSends and macro==oldMacro)
combat=false
fire("PLAYER_REGEN_ENABLED")
assert(A.rosterOK)
fire("CHAT_MSG_ADDON","FantaRT","SET\tTester-Realm\t3599\t0\t0\t0\t-","RAID","Other-Realm")
assert(A.Assignment(me)[1]==3599 and A.Assignment(me).es==nil)
print("FantaRaidTotems core smoke test passed")
