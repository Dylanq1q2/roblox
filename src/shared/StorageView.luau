--!strict
local Bag = require("./Bag")
local View = {}

type Entry = { stack: Bag.Stack, token: string }
export type State = { revision: number, entries: { [number]: Entry } }
export type Result = "Moved" | "Changed" | "Full"

function View.new(): State
	return { revision = 0, entries = {} }
end

-- Bag replaces stacks on change. Publish the revision and the displayed
-- contents in one attribute so they cannot arrive in different frames.
function View.update(state: State, index: number, stack: Bag.Stack?): string?
	local previous = state.entries[index]
	if not stack then
		state.entries[index] = nil
		return nil
	end
	if previous and previous.stack == stack then return previous.token end
	state.revision += 1
	local token = `{state.revision}/{stack.count}/{stack.uses or 0}/{stack.name}`
	state.entries[index] = { stack = stack, token = token }
	return token
end

function View.read(token: string): (string?, number?, number?)
	local count, uses, name = string.match(token, "^%d+/(%d+)/(%d+)/(.+)$")
	if not name then return nil, nil, nil end
	return name, tonumber(count), if uses ~= "0" then tonumber(uses) else nil
end

-- Never reconstruct an item from the client's token. Only move a live stack.
function View.transfer(source: Bag.Bag, target: Bag.Bag, state: State, index: number, expected: unknown): Result
	if index % 1 ~= 0 or index < 1 or index > Bag.capacity(source) then return "Changed" end
	local entry = state.entries[index]
	if not entry or entry.stack ~= source[index] or entry.token ~= expected then return "Changed" end
	return if Bag.transfer(source, target, index) then "Moved" else "Full"
end

return View
