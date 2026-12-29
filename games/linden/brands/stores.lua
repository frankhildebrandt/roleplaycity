-- Fixed trading colours follow a business across neighbourhoods and stall types.
local stores = {}
local function shop(name, tile, paint, accent, face)
    stores[name] = {tile=tile, paint=paint, accent=accent, face=face or "serif"}
end

for i, line in ipairs(require("games.linden.brands.optics")) do
    shop(line.name, i, line.colors[1], line.colors[2], "bold")
end
for _, line in ipairs(require("games.linden.brands.footwear")) do
    if line.pack == "salon" then shop(line.name, 5, line.colors[1], line.colors[3]) end
end
shop("Tiedje",           6, 0x183747, 0xbd5328)
shop("Friedas Eis",      7, 0x04706e, 0xd54c5e)
shop("Hafenbrot",        8, 0x592b22, 0xdb8429, "bold")
shop("Velten",           9, 0x103e46, 0xe65625, "bold")
shop("Wellenbrecher",   10, 0x183849, 0x008985)
shop("Fisch Kühl",      11, 0x16394a, 0xdb4726, "bold")
shop("Wollstube Tilly", 12, 0x852f3c, 0x204e45)
shop("Hof Reese",       13, 0x315339, 0xbd3f2a)
shop("Anker & Lot",     14, 0x1c3e55, 0xbf7f29)
shop("Blumen Voss",     15, 0x592a47, 0xd9555e)
shop("Flimmerkorn",     16, 0x832839, 0xdf972b, "bold")

return stores
