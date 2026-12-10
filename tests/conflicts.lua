-- Uses the real metadata and comparison engine with a synthetic raid roster.
local A={}
function GetLocale() return "enUS" end
assert(loadfile("Data.lua"))("FantaRaidTotems",A)
assert(loadfile("Conflicts.lua"))("FantaRaidTotems",A)
local ids={}
for _,element in ipairs(A.elements) do
    for _,id in ipairs(element.spells) do assert(A.totemScope[id]); ids[id]=true end
end
for id in pairs(A.totemScope) do assert(ids[id]) end
local count=0; for _ in pairs(ids) do count=count+1 end; assert(count==21)
A.db={warnParty=true,warnRaid=true,warnExclusive=true}
A.rosterOK=true
local one={key="One",short="One",group=1}
local two={key="Two",short="Two",group=2}
A.shamans={one,two}
local assigned={One={3599,8071,5675,0},Two={3599,8071,5675,0}}
function A.Assignment(key) return assigned[key] end
function A.SpellLabel(id) return tostring(id) end
local w,n=A.CheckConflicts(); assert(n==0 and not next(w))
two.group=1
w,n=A.CheckConflicts(); assert(n==2 and #w.One[2]==1 and #w.Two[3]==1 and not w.One[1])
assert(w.One[3][1]:find("Two",1,true))
A.db.warnParty=false; w,n=A.CheckConflicts(); assert(n==0)
A.db.warnParty=true; two.group=2
assigned.One={8227,8075,0,8512}; assigned.Two={8227,8075,0,8835}
w,n=A.CheckConflicts(); assert(n==4 and #w.One[1]==2 and #w.One[4]==2 and not w.Two[4])
A.db.warnRaid=false; w,n=A.CheckConflicts(); assert(n==2)
A.db.warnExclusive=false; w,n=A.CheckConflicts(); assert(n==0)
A.db.warnExclusive=true; assigned.Two={0,0,0,8835}; assigned.One={0,0,0,8512}
w,n=A.CheckConflicts(); assert(n==0)
assigned.One={8227,0,0,8835}; w,n=A.CheckConflicts(); assert(n==0)
assigned.Two={0,0,0,8512}; w,n=A.CheckConflicts(); assert(n==1)
A.rosterOK=false; w,n=A.CheckConflicts(); assert(n==0 and not next(w))
print("Conflict tests passed")
