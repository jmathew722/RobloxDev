--!strict
-- Who is the Beast? In a round with bots, one person may reserve the seat; otherwise it is a fair draw
-- among everyone who did not ask to hide. With people only, wishes count for nothing.

local SeatRules = {}

export type Entry = { human: boolean, wish: string? }

-- Places in the roster that may be drawn.
function SeatRules.pool(entries: { Entry }): { number }
	local bots, auto, everyone = {}, {}, {}
	for index, entry in entries do
		table.insert(everyone, index)
		if not entry.human then
			table.insert(bots, index)
		else
			if entry.wish == "Beast" then
				if SeatRules.hasBot(entries) then
					return { index }
				end
			elseif entry.wish ~= "Hider" then
				table.insert(auto, index)
			end
		end
	end
	if #bots == 0 then
		return everyone
	end
	for _, index in bots do
		table.insert(auto, index)
	end
	return auto
end

function SeatRules.hasBot(entries: { Entry }): boolean
	for _, entry in entries do
		if not entry.human then
			return true
		end
	end
	return false
end

-- May this person ask for the seat? holder is whoever has it now.
function SeatRules.canReserve(bots: number, holder: string?, asker: string): boolean
	return bots > 0 and (holder == nil or holder == asker)
end

return SeatRules
