-- Portable examples for trusted, validated state. No engine calls.
-- Use monotonic integer milliseconds and already ordered transitions.
local R = {}
R.radius, R.dashLength, R.dashCooldown = 20, 20, 8000
local price = {FlashStep = 10, DeadZone = 20, Dash = 0}
function R.quote(balance, owned, id)
    if not price[id] then return balance, "Unknown" end
    if owned[id] then return balance, "Owned" end
    if balance < price[id] then return balance, "Insufficient" end
    return balance - price[id], "Grant"
end
function R.speed(ordinary, flash, bomb, root)
    if root then return 0 end
    return ordinary * (flash and 1.5 or 1) * (bomb and 0.8 or 1)
end
function R.step(weapon, circle)
    if circle ~= "DeadZone" then return 0 end
    return weapon == "FlashStep" and 7 or 4
end
function R.inside(center, p)
    if center.match ~= p.match or not center.floor or center.floor ~= p.floor then return false end
    local x,z = center.x-p.x,center.z-p.z
    return x*x + z*z <= R.radius*R.radius
end
function R.view(flash, masked, grant)
    if masked then return "Black",false end
    return flash and "Enhanced" or "Standard", grant == true
end
function R.newLife()
    return {hp=28, nextAt=nil}
end
-- One chronological interval for one living actor. Caller splits the interval
-- at every crossing, shield, role, interruption or pending external event.
-- At the endpoint the new eligibility wins. A due time equal to deadline loses.
function R.advance(s, now, eligible, step, deadline)
    local hits = 0
    local function tick()
        s.hp=math.max(0,s.hp-step)
        hits=hits+1
        if s.hp == 0 then s.nextAt=nil else s.nextAt=s.nextAt+1000 end
    end
    if step == 0 or s.hp == 0 then s.nextAt=nil return 0 end
    while s.nextAt and s.nextAt < now and s.nextAt < deadline do tick() end
    if s.hp == 0 or now >= deadline or not eligible then
        s.nextAt=nil
    elseif not s.nextAt then
        s.nextAt=now+1000
    elseif s.nextAt == now then
        tick()
    end
    return hits
end
function R.dashReady(now, readyAt, canAct)
    return canAct and now >= readyAt
end
-- Flat supported lane ONLY. Intervals are already body-expanded,
-- conservatively validated, sorted and measured from a clear origin.
-- Each entry is {lo, hi, logicalGroupId, isHard}. Treat disconnected
-- intervals as separate blocks even if the author reused a group ID.
function R.route(intervals)
    local range,margin=R.dashLength,0.1
    local spans={}
    for _,v in ipairs(intervals) do
        local x,y,key,hard=v[1],v[2],v[3],v[4]
        if y < x or x <= 0 or key == nil then return 0,0 end
        if x <= range+margin then
            local last=spans[#spans]
            if last and last[3]==key and not hard and not last[4] and x <= last[2] then
                last[2]=math.max(last[2],y)
            else
                spans[#spans+1]={x,y,key,hard}
            end
        end
    end
    local first,second=spans[1],spans[2]
    if not first then return range,0 end
    local before=math.max(0,first[1]-margin)
    if before < 0.5 then before=0 end
    local finish=math.min(range,second and (second[1]-margin) or range)
    if first[4] or first[2]+margin > finish or finish < 0.5 then return before,0 end
    return finish,1
end
return R
