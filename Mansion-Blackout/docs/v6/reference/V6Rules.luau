-- Portable logic examples. No engine, networking, persistence or actual input.
-- The caller validates identities, current generations, maps, times and positions.
local R = {
    fuse = 5, warning = 3, radius = 18, flashFuse = 2, flashRadius = 26,
    black = 3.5, white = 3, hold = 0.14, slow = 0.8
}
local prices = {SelfDestruct = 15, Flashbang = 10}
function R.quote(balance, owned, id)
    local price = prices[id]
    if not price then return balance, "Unknown" end
    if owned[id] then return balance, "Owned" end
    if balance < price then return balance, "Insufficient" end
    return balance - price, "Purchase"
end
function R.inside(center, p, radius)
    if center.match ~= p.match or center.floor ~= p.floor then return false end
    local x, z = center.x - p.x, center.z - p.z
    return x*x + z*z <= radius*radius
end
-- Use once inside the server encounter mutation after all other eligibility checks.
function R.reserve(state, kind, actorKey, eligible, shielded)
    if not eligible then return false end
    if kind == "SelfDestruct" then
        if shielded or state.bombSpent then return false end
        state.bombSpent = true
        return true
    end
    if kind ~= "Flashbang" or state.flashSpent[actorKey] then return false end
    state.flashSpent[actorKey] = true
    return true
end
-- State at a single instant. Advance a late frame via nextEvent first.
function R.bombPhase(now, start, canceled)
    if canceled or now < start then return "Off" end
    if now >= start + R.fuse then return "Due" end
    if now >= start + R.fuse - R.warning then return "Warn" end
    return "Hidden"
end
function R.nextEvent(now, dueAt, deadline, terminal)
    if terminal then return "Done" end
    if dueAt < deadline and now >= dueAt then return "Resolve" end
    if now >= deadline then return "Deadline" end
    return "Wait"
end
function R.speed(ordinary, hardLock, activeField, inside, main)
    if hardLock then return 0 end
    if activeField and inside and main then return ordinary * R.slow end
    return ordinary
end
-- Feed a pre-blast snapshot. Never mutate the game before collecting all decisions.
function R.blast(role, isOwner, inside, shielded, hp, maxHP)
    if isOwner then return "SelfSacrifice", 0 end
    if not inside then return "Keep", hp end
    if role == "Beast" then return "BombDamage", math.max(0,hp-maxHP/2) end
    if role == "Mini" or (role == "Hider" and not shielded) then
        return "BlastCollateral", 0
    end
    return "Keep", hp
end
function R.winner(beastHP, aliveHiders, forfeit, deadlineReached)
    if beastHP <= 0 then return "Hiders" end
    if aliveHiders == 0 then return forfeit and "NoContest" or "Beast" end
    return deadlineReached and "Hiders" or "Continue"
end
function R.flash(role, inside, impact, previous)
    if not inside then return previous end
    if role ~= "Beast" and role ~= "Mini" and role ~= "Angel" and role ~= "Hider" then
        return previous
    end
    local color = role == "Beast" and "Black" or "White"
    local untilAt = impact + (role == "Beast" and R.black or R.white)
    if previous and previous.untilAt > impact then
        return {color = previous.color, untilAt = math.max(previous.untilAt,untilAt)}
    end
    return {color = color, untilAt = untilAt}
end
function R.view(mask, now)
    if mask and now < mask.untilAt then return mask.color end
    return "CurrentGrants"
end
-- Passive observer. Does not pan, sink, move, transmit or schedule server shots.
function R.touch(t, event, input, now, eligible)
    if event == "Reset" or (event == "End" and t.owner == input) then
        t.owner, t.start, t.fire = nil, nil, false
    elseif event == "Begin" and eligible and t.owner == nil then
        t.owner, t.start, t.fire = input, now, false
    elseif event == "Tick" and t.owner and now >= t.start + R.hold then
        t.fire = true
    end
    return t.fire == true
end
return R
