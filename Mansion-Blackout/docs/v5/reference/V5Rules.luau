--!nonstrict
-- Portable domain examples for Claude Code to adapt into the actual server.
-- No Roblox dependencies. Call only after authoritative identity/geometry checks.
local Rules = {}
local catalog = {ShoutSlap = 5, Extractor = 40, Angel = 10}

function Rules.purchase(balance, owned, key)
    local cost = catalog[key]
    if not cost then return balance, "Unknown" end
    if owned[key] then return balance, "Owned" end
    if balance < cost then return balance, "Insufficient" end
    -- Caller must commit balance, ownership and receipt together.
    return balance - cost, "Purchased"
end

function Rules.scream(elapsed)
    return {
        speed = (elapsed >= 0 and elapsed < 5) and 2 or 1,
        exposed = elapsed >= 0 and elapsed < 3
    }
end

function Rules.punch(hp, hits, duel, contact)
    if hp <= 0 or not contact or (not duel and hits >= 3) then
        return hp, hits, false
    end
    return hp - 1, hits + 1, hp == 1
end

function Rules.inject(seat, id, tally, valid)
    if seat ~= nil or not valid or tally >= 3 then return seat, tally, false end
    if tally == 2 then return id, 3, true end
    return nil, tally + 1, false
end

function Rules.lethal(now, deadline, shieldEnd, armEnd)
    if now >= deadline then return "Expired" end
    if now < shieldEnd then return "Protected" end
    if now < armEnd then return "Angel" end
    return "Eliminated"
end

function Rules.cast(action, now, readyAt, validTarget)
    if now < readyAt or not validTarget then return nil, readyAt end
    if action == "Alert" then return now + 3, now + 5 end
    if action == "Protect" then return now + 5, now + 35 end
    return nil, readyAt
end

function Rules.outcome(hp, living, unaccounted, expired)
    -- The caller already rejected post-deadline hits and handled Beast abort.
    if hp == 0 then return "Hiders" end
    if living == 0 then
        if unaccounted > 0 then return "NoContest" end
        return "Beast"
    end
    if expired then return "Hiders" end
    return "Playing"
end

function Rules.personal(role, result)
    if result == "Hiders" then return role == "Hider" or role == "Angel" end
    if result == "Beast" then return role == "Beast" or role == "Mini" end
    return false
end

function Rules.wild(state, streak, decision)
    if state == "Complete" then return "Complete", 3 end
    if decision == "Activate" and (state == "Idle" or state == "Failed") then
        return "Active", 0
    end
    if state ~= "Active" then return state, streak end
    if decision == "Loss" or decision == "Quit" then return "Failed", 0 end
    if decision ~= "Win" then return state, streak end
    if streak == 2 then return "Complete", 3 end
    return "Active", streak + 1
end

function Rules.award(p)
    -- Completed, non-forfeiting individual. Caller supplies actual new-skin status.
    if not p.qualifying or not p.complete or p.forfeit then return 0, 0 end
    local bonus = (p.startedHider and p.king) and 1 or 0
    local wins = p.won and p.multiplier or 0
    return wins, (p.newSkin and 0 or wins) + bonus
end

function Rules.width(base, skull, duel)
    if skull and not duel then return base * 1.10 end
    return base
end

function Rules.projectile(origin, velocity, gravity, elapsed)
    return origin + velocity * elapsed - 0.5 * gravity * elapsed * elapsed
end

function Rules.visible(grants, now)
    for _, expires in pairs(grants) do
        if now < expires then return true end
    end
    return false
end
return Rules
