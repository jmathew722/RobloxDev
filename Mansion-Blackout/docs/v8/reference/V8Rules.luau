-- Portable math and decisions for fully validated, ordered inputs.
-- No real game services, replication, authentication or persistent storage.
local R = {}
R.shot=1000
R.scan=10000
R.arrow=3000
R.gems={Regular="None",Fire="Fire",Ice="Freeze",Electric="PlasmaMatter",DarkLord="RedCrystal"}
function R.phase(ms)
    if ms < 0 then return "Lobby" end
    if ms < 10000 then return "Hide" end
    if ms < 190000 then return "Hunt" end
    return "Done"
end
function R.accept(now, ready, period, eligible)
    if not eligible or now<ready then return false,ready end
    return true,now+period
end
function R.projectileSpeed(old)
    if old and old>0 and old<math.huge then return old*0.85 end
    return 120
end
function R.impact(wall,actor,dist)
    if wall and wall<=dist and (not actor or wall<=actor) then return "Cover" end
    if actor and actor<=dist then return "Actor" end
    return "Flight"
end
-- Relative XZ start and delta. Caller handles startup occupancy and invalid segments.
function R.enter(x,z,vx,vz,r)
    local a=vx*vx+vz*vz
    local b=2*(x*vx+z*vz)
    local c=x*x+z*z-r*r
    if c<0 or a<1e-12 then return nil end
    local d=b*b-4*a*c
    if d<=0 then return nil end
    local u=(-b-math.sqrt(d))/(2*a)
    if u>=0 and u<=1 then return u end
    return nil
end
function R.point(x,z,dx,dz,u,entryMs)
    return {x=x+u*dx,z=z+u*dz,untilMs=entryMs+R.arrow}
end
function R.canShow(p,now,regular,masked,valid)
    return p~=nil and now>=p.untilMs-R.arrow and now<p.untilMs and regular and not masked and valid
end
function R.lowArc(d,y,s,g)
    if d<0.0001 or g<=0 or s<=0 then return nil end
    local disc=s^4-g*(g*d*d+2*y*s*s)
    if disc<0 then return nil end
    local slope=(g*d*d+2*y*s*s)/(d*(s*s+math.sqrt(disc)))
    local vx=s/math.sqrt(1+slope*slope)
    return vx,vx*slope,d/vx
end
function R.height(vy,g,t) return vy*t-0.5*g*t*t end
function R.primary(w)
    return w=="Gun" or w=="Scythe" or w=="Flamethrower"
end
function R.effect(gem,beastRemoval,masked)
    if not beastRemoval or masked or gem=="None" then return nil end
    return gem
end
function R.transferable(item,paidOK)
    if item.bound or item.reserved or item.unknown then return false end
    if item.paid and not paidOK then return false end
    if item.kind=="Skin" then return item.id~="Regular" and R.gems[item.id]~=nil end
    if item.kind~="Gem" or item.id=="None" then return false end
    for _,v in pairs(R.gems) do if v==item.id then return true end end
    return false
end
-- Illustrative gate only. Persistent journal and reservations belong to stage 12.
function R.decide(t,now)
    if t.decision~="PREPARING" then return t.decision end
    if t.cancel or now>=t.expires or not t.allowed then return "ABORTED" end
    if t.a==t.revision and t.b==t.revision and t.locked and t.reserveA and t.reserveB
        and now>=t.reviewAt+3000 then return "COMMITTED" end
    return "PREPARING"
end
function R.touch(t,event,id,now,allowed)
    if event=="Reset" or (event=="End" and t.id==id) then
        t.id,t.start,t.active=nil,nil,false
    elseif event=="Begin" and allowed and not t.id then
        t.id,t.start,t.active=id,now,false
    elseif event=="Tick" and t.id and now>=t.start+140 then
        t.active=true
    end
    return t.active==true
end
return R
