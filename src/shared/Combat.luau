--!strict
local Combat = {}
export type Guard = { kind: "Block" | "Dodge", expires: number, ready: number }

function Combat.defend(kind: string, now: number, energy: number, guard: Guard?): (Guard?, number)
	if (kind ~= "Dodge" and kind ~= "Block") or (guard and now < guard.ready) then
		return nil, energy
	end
	local dodge = kind == "Dodge"
	local cost = if dodge then 25 else 15
	if energy < cost then return nil, energy end
	return {
		kind = kind,
		expires = now + (if dodge then 0.65 else 1.4),
		ready = now + 2.5,
	}, energy - cost
end

function Combat.damage(amount: number, now: number, guard: Guard?): number
	if not guard or now >= guard.expires then return amount end
	return if guard.kind == "Dodge" then 0 else math.ceil(amount * 0.3)
end

function Combat.combo(previous: number, gap: number): (number, number)
	local step = if gap <= 1.2 then previous % 3 + 1 else 1
	return step, if step == 3 then 2 else 1
end
return Combat
