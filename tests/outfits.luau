--!strict
local Outfits = require("../src/shared/Outfits")

assert(Outfits.resolve("Auto", "Superviviente").id == "Guardabosques")
assert(Outfits.resolve("Auto", "Explorador").id == "Rastreador")
assert(Outfits.resolve("Auto", "Médico").id == "Socorrista")
assert(Outfits.resolve("Náufrago", "Superviviente").id == "Náufrago")
assert(Outfits.resolve("Desconocida", "Médico").id == "Socorrista")

assert(Outfits.label("Auto") == "Según clase")
assert(Outfits.label(nil) == "Según clase")
assert(Outfits.label("Rastreador") == "Rastreador")

local seen: { [string]: boolean } = {}
local mode: string = "Auto"
for _ = 1, #Outfits.modes do
	seen[mode] = true
	mode = Outfits.nextMode(mode)
end
assert(mode == "Auto")
for _, entry in Outfits.modes do
	assert(seen[entry], entry)
	assert(Outfits.validMode(entry), entry)
end

assert(Outfits.validMode("Auto"))
assert(Outfits.validMode("Náufrago"))
assert(not Outfits.validMode(""))
assert(not Outfits.validMode("Unknown"))
assert(not Outfits.validMode("Desconocida"))
assert(not Outfits.validMode(123))
assert(not Outfits.validMode(nil))
assert(not Outfits.validMode(true))

print("Aspectos de explorador por clase y selección manual verificados")
