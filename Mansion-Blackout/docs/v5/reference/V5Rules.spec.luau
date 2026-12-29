-- Run from reference/ with texlua V5Rules.spec.luau or Lua 5.3+.
-- For Roblox use as a test Script with a sibling ModuleScript named V5Rules.
local r
if script then
    r = require(script.Parent.V5Rules)
else
    r = dofile("V5Rules.luau")
end
local n = 0
local function eq(actual, expected, label)
    assert(actual == expected, label .. " expected " .. tostring(expected) .. " got " .. tostring(actual))
    n = n + 1
end
local wallet, inventory = 55, {}
for _, key in ipairs({"ShoutSlap","Extractor","Angel"}) do
    local after, verdict = r.purchase(wallet, inventory, key)
    eq(verdict,"Purchased",key)
    inventory[key] = true
    wallet = after
    eq(r.purchase(wallet,inventory,key),wallet,"duplicate")
end
eq(wallet,0,"all cost 55")
local _, fail = r.purchase(4,{},"ShoutSlap")
eq(fail,"Insufficient","short")
eq(r.scream(0).speed,2,"starts")
eq(r.scream(2.999).exposed,true,"within")
eq(r.scream(3).exposed,false,"cutoff")
eq(r.scream(4.999).speed,2,"sprint continues")
eq(r.scream(5).speed,1,"sprint expires")
eq(r.visible({scan=15,scream=13},13),true,"union")
eq(r.visible({scan=15,scream=13},15),false,"union clear")
local hp,ko = 10,false
for player=1,4 do
    local hits = 0
    for i=1,3 do
        if hp > 0 then hp,hits,ko = r.punch(hp,hits,false,true) end
    end
    eq(hp,math.max(10-3*player,0),"budget")
    eq(r.punch(hp,hits,false,true),hp,"cap")
end
eq(ko,true,"knockout")
local hits=0
hp=10
for i=1,10 do hp,hits,ko=r.punch(hp,hits,true,true) end
eq(hp,0,"duel")
eq(hits,10,"unlimited")
eq(r.punch(10,0,false,false),10,"miss")
local seat,a,ok = r.inject(nil,"a",2,true)
eq(seat,"a","claim")
eq(ok,true,"converted")
local kept,b,late = r.inject(seat,"b",2,true)
eq(kept,"a","seat fixed")
eq(late,false,"loses race")
eq(b,2,"no fourth hit")
eq(r.lethal(14.999,180,0,15),"Angel","window")
eq(r.lethal(15,180,0,15),"Eliminated","expired")
eq(r.lethal(14,180,15,15),"Protected","priority")
eq(r.lethal(180,180,190,190),"Expired","deadline")
for _,c in ipairs({{"Alert",3,5},{"Protect",5,35}}) do
    local ends,ready = r.cast(c[1],10,10,true)
    eq(ends,10+c[2],"duration")
    eq(ready,10+c[3],"cooldown")
    eq(r.cast(c[1],ready-0.001,ready,true),nil,"early")
    eq(r.cast(c[1],ready,ready,true),ready+c[2],"ready")
    local empty,unchanged = r.cast(c[1],ready,ready,false)
    eq(empty,nil,"no target")
    eq(unchanged,ready,"no spend")
end
eq(r.outcome(10,0,0,false),"Beast","last conversion")
eq(r.outcome(10,0,1,false),"NoContest","forfeit")
eq(r.outcome(0,1,0,false),"Hiders","hp")
eq(r.outcome(10,1,0,true),"Hiders","survive")
eq(r.personal("Mini","Beast"),true,"mini win")
eq(r.personal("Mini","Hiders"),false,"mini loss")
eq(r.personal("Angel","Hiders"),true,"angel win")
eq(r.personal("Eliminated","Hiders"),false,"eliminated")
local state,streak = r.wild("Idle",0,"Activate")
for _,e in ipairs({"Win","Practice","Win","Loss"}) do state,streak=r.wild(state,streak,e) end
eq(state,"Failed","needs reset")
eq(streak,0,"reset")
state,streak=r.wild(state,streak,"Activate")
for _,e in ipairs({"Win","Abort","Win","Win","Loss"}) do state,streak=r.wild(state,streak,e) end
eq(state,"Complete","permanent")
eq(streak,3,"three")
for _,qualifying in ipairs({true,false}) do
 for _,complete in ipairs({true,false}) do
  for _,forfeit in ipairs({true,false}) do
   for _,won in ipairs({true,false}) do
    for _,newSkin in ipairs({true,false}) do
     for _,king in ipairs({true,false}) do
      for _,startedHider in ipairs({true,false}) do
       for m=1,5 do
        local wins,credit = r.award({qualifying=qualifying,complete=complete,forfeit=forfeit,won=won,newSkin=newSkin,king=king,startedHider=startedHider,multiplier=m})
        local eligible=qualifying and complete and not forfeit
        eq(wins,(eligible and won) and m or 0,"lifetime")
        local bonus=(eligible and startedHider and king) and 1 or 0
        eq(credit,bonus+((eligible and won and not newSkin) and m or 0),"credit")
       end
      end
     end
    end
   end
  end
 end
end
eq(r.width(4,true,false),4.4,"width")
eq(r.width(4,true,true),4,"duel width")
eq(r.projectile(10,0,64,0.5),2,"arc")
print("PASS " .. n .. " rule assertions")
