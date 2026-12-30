-- Terminal harness. In Roblox tests substitute the project's module loader.
local R=dofile("V7Rules.luau")
local checks=0
local function eq(a,b)
    checks=checks+1
    if type(a)=="number" and type(b)=="number" and math.abs(a-b)<1e-7 then return end
    assert(a==b,"assertion "..checks.." expected "..tostring(b)..", got "..tostring(a))
end
for _,p in ipairs({{"FlashStep",10},{"DeadZone",20},{"Dash",0}}) do
    local id,price=p[1],p[2]
    local b,status=R.quote(price,{},id)
    eq(b,0) eq(status,"Grant")
    b,status=R.quote(12,{[id]=true},id)
    eq(b,12) eq(status,"Owned")
    if price>0 then
        b,status=R.quote(price-1,{},id)
        eq(b,price-1) eq(status,"Insufficient")
    end
end
local b=R.quote(30,{},"FlashStep")
eq(R.quote(b,{},"DeadZone"),0)
eq(R.speed(16,true,false,false),24)
eq(R.speed(16,true,true,false),19.2)
eq(R.speed(20,true,false,false),30)
eq(R.speed(16,true,false,true),0)
eq(R.speed(16,false,false,false),16)
eq(R.step("FlashStep","DeadZone"),7)
eq(R.step("FlashStep","Freeze"),0)
eq(R.step("FlashStep","Default"),0)
for _,w in ipairs({"Gun","Fist","Scythe","Flamethrower"}) do eq(R.step(w,"DeadZone"),4) end
local c={match="M",floor=1,x=2,z=3}
local p={match="M",floor=1,x=14,z=19}
eq(R.inside(c,p),true)
p.z=19.001 eq(R.inside(c,p),false)
p.z=3 p.floor=2 eq(R.inside(c,p),false)
p.floor=1 p.match="D" eq(R.inside(c,p),false)
for _,enhanced in ipairs({false,true}) do
    for _,mask in ipairs({false,true}) do
        for _,grant in ipairs({false,true}) do
            local map,target=R.view(enhanced,mask,grant)
            eq(map,mask and "Black" or (enhanced and "Enhanced" or "Standard"))
            eq(target,grant and not mask)
        end
    end
end
local limit=180000
for _,step in ipairs({4,7}) do
    local n=28/step
    for _,fps in ipairs({15,30,60,120}) do
        local s=R.newLife()
        local hits=0
        for frame=0,fps*(n+1) do
            local t=math.floor(frame*1000/fps)
            hits=hits+R.advance(s,350+t,true,step,limit)
            if frame%fps==0 then
                eq(s.hp,math.max(0,28-step*math.floor(t/1000)))
            end
        end
        eq(hits,n) eq(s.nextAt,nil)
    end
    local s=R.newLife()
    eq(R.advance(s,0,true,step,limit),0)
    eq(R.advance(s,999,true,step,limit),0)
    eq(R.advance(s,1000,true,step,limit),1)
    eq(R.advance(s,1000,true,step,limit),0)
    eq(R.advance(s,2000,false,step,limit),0)
    eq(s.hp,28-step)
    R.advance(s,2600,true,step,limit)
    eq(R.advance(s,3599,true,step,limit),0)
    eq(R.advance(s,3600,true,step,limit),1)
    eq(s.hp,28-2*step)
    local shield=R.newLife()
    R.advance(shield,500,true,step,limit)
    R.advance(shield,1200,false,step,limit)
    R.advance(shield,6200,true,step,limit)
    eq(R.advance(shield,7199,true,step,limit),0)
    eq(R.advance(shield,7200,true,step,limit),1)
    local late=R.newLife()
    R.advance(late,0,true,step,4000)
    eq(R.advance(late,5000,true,step,4000),3)
    eq(late.hp,28-3*step) eq(late.nextAt,nil)
    local last=R.newLife()
    R.advance(last,0,true,step,limit)
    eq(R.advance(last,n*1000-1,true,step,limit),n-1)
    eq(last.hp,step)
    eq(R.advance(last,n*1000,true,step,limit),1)
    eq(last.hp,0) eq(R.advance(last,n*1000+5,true,step,limit),0)
end
local function route(xs,want,passes)
    local d,k=R.route(xs)
    eq(d,want) eq(k,passes)
end
route({},20,0)
route({{4,7,"A"}},20,1)
route({{4,7,"A"},{12,15,"B"}},11.9,1)
route({{4,8,"A"},{8.05,12,"B"}},3.9,0)
route({{5,22,"A"}},4.9,0)
route({{7,8,"shell",true}},6.9,0)
route({{3,6,"A"},{5,9,"shell",true}},2.9,0)
route({{4,7,"A"},{6,8,"A"}},20,1)
route({{0.4,22,"prop"}},0,0)
route({{4,7,"A"},{11,13,"A"}},10.9,1)
route({{8,10,"wall"},{8,10,"guard",true}},7.9,0)
route({{2,3,"door"},{5,7,"prop"},{11,12,"wall"}},4.9,1)
route({{-1,2,"bad"}},0,0)
eq(R.dashReady(7999,R.dashCooldown,true),false)
eq(R.dashReady(8000,R.dashCooldown,true),true)
eq(R.dashReady(8001,R.dashCooldown,false),false)
print("PASS "..checks.." portable V7 assertions")
