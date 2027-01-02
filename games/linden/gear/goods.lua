-- How a single hand holds each good. "upright" closes the fingers around it, "palm" carries it on the open hand, "tray"
-- further in front of the body, and "club" lets a weapon hang from the lowered fist, like "finger" a cigarette. "at" is the held point of the model,
-- "round" the radius at that height. A "long" one finds no room on a seat and a "loose" one leaves the arm to its swing.
local Cigarettes = require("games.linden.economy.cigarettes")

local function object(name, rest)
    rest.model = "assets/objects/" .. name .. "/model.glb"
    return rest
end

local function pizza()
    return object("pizzeria_karton", {grip = "tray", at = {0, 0, -0.10}})
end

local function bottle(color)
    return {grip = "upright", form = "bottle", color = color, at = {0, 0.085, 0}, round = 0.033}
end

local function pouch(color)
    return {grip = "upright", form = "packet", color = color, at = {0, 0.036, 0}, round = 0.030}
end

local function medicine(form, color)
    return {grip = "upright", form = form, color = color, at = {0, 0.034, 0}, round = form == "jar" and 0.024 or 0.030}
end

local function weapon(id, long)
    return {grip = "club", weapon = id, long = long}
end

local Goods = {
    water = object("shop_wasser", {grip = "upright", scale = 0.72, at = {0, 0.110, 0}, round = 0.035}),
    apple = object("shop_apfel", {grip = "upright", scale = 0.66, at = {0, 0.050, 0}, round = 0.034}),
    pastry = object("croissant", {grip = "upright", scale = 0.78, at = {0, 0.040, 0}, round = 0.028, across = true}),
    bread = {grip = "palm", form = "bread", at = {0, 0, -0.02}},
    coffee = {grip = "upright", form = "cup", color = 0x8a5a34, at = {0, 0.056, 0}, round = 0.036},
    stew = {grip = "upright", form = "cup", color = 0xb4532f, at = {0, 0.056, 0}, round = 0.036},
    cola = {grip = "upright", form = "cola", at = {0, 0.056, 0}, round = 0.036},
    burger = {grip = "palm", form = "burger", at = {0, 0, -0.01}},
    fries = {grip = "upright", form = "fries", at = {0, 0.040, 0}, round = 0.028},
    bandage = {grip = "upright", form = "roll", at = {0, 0.035, 0}, round = 0.030},
    salve = {grip = "palm", form = "tin", at = {0, 0, -0.01}},
    defi = {grip = "tray", form = "defi", at = {0, 0, -0.05}},
    tablets = medicine("carton", 0x62a8c9), painscript = medicine("sheet", 0x62a8c9),
    antibiotic = medicine("jar", 0xc9732c), germscript = medicine("sheet", 0xc9732c),
    seeruh = medicine("jar", 0xe0a33c), seeruhscript = medicine("sheet", 0x2f7f86),
    windstille = medicine("carton", 0x6a5aa0), windstillescript = medicine("sheet", 0x6a5aa0),
    tiefblau = medicine("carton", 0x1f4a9a), tiefblauscript = medicine("sheet", 0x1f4a9a),
    beer = bottle(0xe3a63a), spirit = bottle(0xa4322c),
    haze = pouch(0x6f8f5a), spark = pouch(0xd6b24a), tide = pouch(0x5a7f9c),
    moewenrot = pizza(), sturmflut = pizza(), deichgruen = pizza(), leuchtfeuer = pizza(),
    bundle = {grip = "upright", form = "packet", color = 0x9a8f7d, at = {0, 0.036, 0}, round = 0.030, loose = true},
    ziptie = {grip = "upright", form = "ziptie", at = {0, 0.120, 0}, round = 0.012},
    rope = {grip = "upright", form = "rope", at = {0, 0.150, 0}, round = 0.026},
    knife = weapon("knife"), bat = weapon("bat", true), crowbar = weapon("crowbar", true), pistol = weapon("pistol"),
}
for _, pack in ipairs(Cigarettes) do Goods[pack.id] = pouch(pack.color) end

for name, good in pairs(require("games.linden.consume.servings").goods) do Goods[name] = good end

local plain = pouch(0x9a8f7d)

-- A good that arrives later without an entry here is carried as a small packet.
return function(id)
    return Goods[id] or plain
end
