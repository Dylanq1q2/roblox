--!strict
-- Visual tiers only. Loot and crafting stay independent.
export type Entry = { icon: string, tier: string, hint: string }
local display: { [string]: Entry } = {}
local function add(name: string, icon: string, hint: string, tier: string?)
	display[name] = { icon = icon, tier = tier or "Común", hint = hint }
end
add("Madera", "🪵", "Tablas, paredes y fogatas")
add("Piedra", "🪨", "Material para fogatas")
add("Fibra", "🌿", "Cuerdas, tela y replantación")
add("Hoja de palma", "🍃", "Cubierta para tejados")
add("Arcilla", "🟤", "Recipientes y colectores")
add("Resina", "🟠", "Material para antorchas", "Poco común")
add("Corteza", "🪵", "Combínala con fibra para crear tela")
add("Cristal", "💎", "Mineral del pantano", "Raro")
add("Coco", "🥥", "Fruta de playa")
add("Mango", "🥭", "Fruta tropical")
add("Baya", "🍒", "Fruta silvestre")
add("Hongo", "🍄", "Alimento del pantano")
add("Agua limpia", "💧", "Bebida", "Poco común")
add("Vendaje", "🩹", "Recupera 35 de salud", "Poco común")
add("Cuerda", "🪢", "Fibras trenzadas")
add("Tabla", "🪵", "Cimientos, puertas, ventanas y cofres")
add("Tela", "🧵", "Material para vendajes")
add("Recipiente", "🏺", "Úsalo para fabricar agua limpia")
add("Antorcha", "🔥", "Objeto fabricado con madera y resina", "Poco común")
add("Núcleo de baliza", "✦", "Recurso del grupo para escapar", "Ancestral")
return display
