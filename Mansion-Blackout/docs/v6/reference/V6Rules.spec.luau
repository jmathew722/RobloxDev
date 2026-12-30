-- Run in reference/ with texlua or Lua. Substitute require in a Studio test adapter.
local R = dofile("V6Rules.luau")
local count = 0
local function eq(a,b,label)
    count = count + 1
    if type(a) == "number" and type(b) == "number" and math.abs(a-b) < 1e-8 then return end
    assert(a == b, (label or "case").." #"..count.." expected "..tostring(b).." got "..tostring(a))
end
local function fresh() return {flashSpent={}} end
local owned = {}
for _, row in ipairs({{"SelfDestruct",15},{"Flashbang",10}}) do
    local id,price = row[1],row[2]
    local balance,status = R.quote(price-1,owned,id)
    eq(balance,price-1) eq(status,"Insufficient")
    balance,status=R.quote(price,owned,id)
    eq(balance,0) eq(status,"Purchase")
    owned[id]=true
    balance,status=R.quote(7,owned,id)
    eq(balance,7) eq(status,"Owned")
end
local b,s=R.quote(25,{},"SelfDestruct")
eq(b,10) eq(s,"Purchase") eq(R.quote(b,{},"Flashbang"),0)
local m=fresh()
eq(R.reserve(m,"SelfDestruct",1,false,false),false)
eq(R.reserve(m,"SelfDestruct",1,true,true),false)
eq(R.reserve(m,"SelfDestruct",1,true,false),true)
eq(R.reserve(m,"SelfDestruct",2,true,false),false)
eq(R.reserve(m,"SelfDestruct",1,true,false),false)
eq(R.reserve(m,"Flashbang",2,true,false),true)
eq(R.reserve(m,"Flashbang",2,true,false),false)
eq(R.reserve(m,"Flashbang",3,true,false),true)
eq(R.reserve(fresh(),"SelfDestruct",2,true,false),true)
local origin={match=1,floor=2,x=0,z=0}
eq(R.radius,18) eq(R.flashRadius,26) eq(R.flashFuse,2)
for _,rad in ipairs({18,26}) do
    for _,sign in ipairs({-1,1}) do
        for _,axis in ipairs({"x","z"}) do
            local p={match=1,floor=2,x=0,z=0}
            p[axis]=sign*rad
            eq(R.inside(origin,p,rad),true)
            p[axis]=sign*(rad+0.001)
            eq(R.inside(origin,p,rad),false)
            p[axis]=sign*(rad-0.001)
            eq(R.inside(origin,p,rad),true)
            p.floor=1 eq(R.inside(origin,p,rad),false)
            p.floor=2 p.match=2 eq(R.inside(origin,p,rad),false)
        end
    end
end
eq(R.inside(origin,{match=1,floor=2,x=13,z=13},18),false)
eq(R.bombPhase(100,100),"Hidden")
eq(R.bombPhase(101.999,100),"Hidden")
eq(R.bombPhase(102,100),"Warn")
eq(R.bombPhase(104.999,100),"Warn")
eq(R.bombPhase(105,100),"Due")
eq(R.bombPhase(106,100,true),"Off")
eq(R.nextEvent(110,105,106,false),"Resolve")
eq(R.nextEvent(110,105,105,false),"Deadline")
eq(R.nextEvent(100,105,120,false),"Wait")
eq(R.nextEvent(110,105,120,true),"Done")
for _,speed in ipairs({16,20,32,40}) do
    eq(R.speed(speed,false,true,true,true),speed*0.8)
    eq(R.speed(speed,false,false,true,true),speed)
    eq(R.speed(speed,false,true,false,true),speed)
    eq(R.speed(speed,false,true,true,false),speed)
    eq(R.speed(speed,true,true,true,true),0)
end
for hp=1,10 do
    local cause,left=R.blast("Beast",false,true,false,hp,10)
    eq(cause,"BombDamage") eq(left,math.max(0,hp-5))
    eq(R.winner(left,0,false,false),hp<=5 and "Hiders" or "Beast")
    eq(R.winner(left,1,false,false),hp<=5 and "Hiders" or "Continue")
    local outside,unchanged=R.blast("Beast",false,false,false,hp,10)
    eq(outside,"Keep") eq(unchanged,hp)
end
eq(R.blast("Hider",true,true,false,1,1),"SelfSacrifice")
eq(R.blast("Hider",false,true,true,1,1),"Keep")
eq(R.blast("Hider",false,true,false,1,1),"BlastCollateral")
eq(R.blast("Mini",false,true,false,1,1),"BlastCollateral")
eq(R.blast("Angel",false,true,false,1,1),"Keep")
eq(R.winner(2,0,true,false),"NoContest")
eq(R.winner(2,1,false,true),"Hiders")
local dark=R.flash("Beast",true,102)
eq(R.view(dark,105.499),"Black") eq(R.view(dark,105.5),"CurrentGrants")
for _,role in ipairs({"Hider","Angel","Mini"}) do
    local white=R.flash(role,true,102)
    eq(R.view(white,104.999),"White") eq(R.view(white,105),"CurrentGrants")
end
eq(R.flash("Spectator",true,102),nil) eq(R.flash("Hider",false,102),nil)
local overlap=R.flash("Beast",true,103,dark)
eq(overlap.untilAt,106.5) eq(R.view(overlap,105.5),"Black")
local t={}
eq(R.touch(t,"Begin","left",0,false),false)
eq(R.touch(t,"Begin","right",0,true),false)
eq(R.touch(t,"Tick",nil,0.139),false)
eq(R.touch(t,"Move","right",0.139,false),false)
eq(R.touch(t,"Tick",nil,0.14),true)
eq(R.touch(t,"Begin","third",0.2,true),true)
eq(R.touch(t,"End","left",0.3),true)
eq(R.touch(t,"End","right",0.31),false)
eq(R.touch(t,"Tick",nil,0.6),false)
R.touch(t,"Begin","quick",1,true) R.touch(t,"End","quick",1.1)
eq(R.touch(t,"Tick",nil,1.5),false)
R.touch(t,"Begin","new",2,true) eq(R.touch(t,"Tick",nil,2.2),true)
eq(R.touch(t,"Reset",nil,2.3),false)
eq(R.touch(t,"Tick",nil,3),false)
print("PASS "..count.." portable V6 assertions")
