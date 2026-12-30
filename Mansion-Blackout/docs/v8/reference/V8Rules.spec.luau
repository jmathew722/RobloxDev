-- Terminal runner. Replace dofile with the actual ModuleScript loader in Studio.
local R=dofile("V8Rules.luau")
local n=0
local function eq(x,y)
    n=n+1
    if type(x)=="number" and type(y)=="number" and math.abs(x-y)<0.000001 then return end
    assert(x==y,"case "..n.." expected "..tostring(y).." got "..tostring(x))
end
eq(R.phase(-1),"Lobby")
eq(R.phase(0),"Hide")
eq(R.phase(9999),"Hide")
eq(R.phase(10000),"Hunt")
eq(R.phase(189999),"Hunt")
eq(R.phase(190000),"Done")
for _,pair in ipairs({{R.shot,1000},{R.scan,10000}}) do
    local ok,ready=R.accept(10000,10000,pair[1],true)
    eq(ok,true) eq(ready,10000+pair[2])
    eq(R.accept(ready-1,ready,pair[1],true),false)
    eq(R.accept(ready,ready,pair[1],true),true)
    eq(R.accept(ready,ready,pair[1],false),false)
end
local count,nextAt=0,0
for now=0,9999 do
    local ok
    ok,nextAt=R.accept(now,nextAt,R.shot,true)
    if ok then count=count+1 end
end
eq(count,10)
local ok,restart=R.accept(15000,nextAt,R.shot,true)
eq(restart,16000)
eq(R.projectileSpeed(200),170) eq(R.projectileSpeed(nil),120)
eq(R.impact(10,11,12),"Cover")
eq(R.impact(10,10,12),"Cover")
eq(R.impact(10,9,12),"Actor")
eq(R.impact(nil,nil,12),"Flight")
eq(R.impact(10,11,9),"Flight")
eq(R.impact(0,8,10),"Cover")
local u=R.enter(25,0,-10,0,20)
eq(u,0.5)
eq(R.enter(-30,0,60,0,20),1/6)
eq(R.enter(21,0,0,0,20),nil)
eq(R.enter(21,0,1,0,20),nil)
eq(R.enter(-10,20,20,0,20),nil)
local p=R.point(25,0,-10,0,u,800)
eq(p.x,20) eq(p.z,0)
eq(R.canShow(p,3799,true,false,true),true)
eq(R.canShow(p,3800,true,false,true),false)
eq(R.canShow(p,900,false,false,true),false)
eq(R.canShow(p,900,true,true,true),false)
eq(R.canShow(p,900,true,false,false),false)
for _,d in ipairs({8,20,35,48}) do
    for _,y in ipairs({-4,0,3}) do
        local x,v,t=R.lowArc(d,y,80,100)
        eq(x*t,d) eq(R.height(v,100,t),y) eq(x*x+v*v,6400)
        if y==0 then eq(R.height(v,100,t/2)>0,true) end
    end
end
eq(R.lowArc(85,0,80,100),nil)
eq(R.lowArc(0,0,80,100),nil)
for _,w in ipairs({"Gun","Flamethrower","Scythe"}) do eq(R.primary(w),true) end
eq(R.primary("Fist"),false) eq(R.primary("FlashStep"),false)
local t={}
eq(R.touch(t,"Begin",1,0,false),false)
eq(R.touch(t,"Begin",2,0,true),false)
eq(R.touch(t,"Tick",0,139),false)
eq(R.touch(t,"Tick",0,140),true)
eq(R.touch(t,"End",1,145),true)
eq(R.touch(t,"Begin",3,146,true),true)
eq(R.touch(t,"End",2,147),false)
eq(R.touch(t,"Tick",0,600),false)
R.touch(t,"Begin",4,1000,true)
eq(R.touch(t,"Reset",0,1300),false)
local catalog={Regular="None",Fire="Fire",Ice="Freeze",Electric="PlasmaMatter",DarkLord="RedCrystal"}
for skin,paired in pairs(catalog) do
    eq(R.gems[skin],paired)
    eq(R.transferable({kind="Skin",id=skin},true),skin~="Regular")
    eq(R.transferable({kind="Gem",id=paired},true),paired~="None")
    for _,gem in pairs(catalog) do
        local expect=nil
        if gem~="None" then expect=gem end
        eq(R.effect(gem,true,false),expect)
        eq(R.effect(gem,false,false),nil)
        eq(R.effect(gem,true,true),nil)
    end
end
for _,flag in ipairs({"bound","unknown","reserved","paid"}) do
    eq(R.transferable({kind="Gem",id="Fire",[flag]=true},false),false)
end
eq(R.transferable({kind="Weapon",id="Fire"},true),false)
local j={decision="PREPARING",allowed=true,expires=90000,reviewAt=1000,
    locked=true,reserveA=true,reserveB=true,revision=4,a=4,b=4}
eq(R.decide(j,3999),"PREPARING")
eq(R.decide(j,4000),"COMMITTED")
for _,flag in ipairs({"reserveA","reserveB","locked"}) do
    j[flag]=false eq(R.decide(j,4000),"PREPARING") j[flag]=true
end
j.a=3 eq(R.decide(j,4000),"PREPARING") j.a=4
j.b=3 eq(R.decide(j,4000),"PREPARING") j.b=4
eq(R.decide(j,90000),"ABORTED")
j.allowed=false eq(R.decide(j,4000),"ABORTED") j.allowed=true
j.cancel=true eq(R.decide(j,4000),"ABORTED")
j.decision="COMMITTED" eq(R.decide(j,99000),"COMMITTED")
j.decision="ABORTED" eq(R.decide(j,4000),"ABORTED")
print("PASS "..n.." portable V8 assertions")
