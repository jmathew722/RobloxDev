--!strict
-- Who may spectate, and which living player comes next.

local SpectatorRules = {}

-- Only someone who is not actively playing a running round may watch it.
function SpectatorRules.eligible(phase: string, status: string?): boolean
	return (phase == "HidePhase" or phase == "HuntPhase") and status ~= "Active"
end

-- `targets` is in display order (Hunter first). step is 1 or -1; 0 keeps the current one if still there.
function SpectatorRules.pick(targets: { string }, current: string?, step: number): string?
	if #targets == 0 then
		return nil
	end
	local index = current and table.find(targets, current)
	if not index then
		return targets[1]
	end
	return targets[(index - 1 + step) % #targets + 1]
end

return SpectatorRules
