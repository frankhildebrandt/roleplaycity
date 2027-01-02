-- The simple pictures for articles of the project leadership: one shape in one color. Saved articles refer to both by
-- their name, so a name must never disappear. Like all pictures they fill a field of 48 units around the origin.
local Signs = {list = {}, colors = {
    {id = "red", name = "Rot", value = 0xd9534a}, {id = "orange", name = "Orange", value = 0xe9933b},
    {id = "yellow", name = "Gelb", value = 0xf0cf57}, {id = "green", name = "Grün", value = 0x67b26f},
    {id = "teal", name = "Türkis", value = 0x45b3ad}, {id = "blue", name = "Blau", value = 0x4f8fd6},
    {id = "violet", name = "Violett", value = 0x9673c9}, {id = "pink", name = "Rosa", value = 0xe08bb0},
    {id = "brown", name = "Braun", value = 0xa5744a}, {id = "grey", name = "Grau", value = 0x93a1a8},
    {id = "white", name = "Weiß", value = 0xece7da}, {id = "black", name = "Schwarz", value = 0x62717b},
}}
local shapes = {}

local function quad(x, y, a, b, c, d, u, v, color)
    overlay.triangle(x, y, a, b, c, d, color)
    overlay.triangle(x, y, c, d, u, v, color)
end

-- Every shape gets its color, a darker and a brighter tone of it.
function shapes.box(c, dark, bright)
    overlay.rect(-18, -12, 36, 31, 3, dark)
    overlay.rect(-18, -12, 33, 28, 3, c)
    overlay.rect(-20, -17, 40, 9, 2, bright)
    overlay.rect(-3, -17, 6, 17, 1, dark)
end

function shapes.bag(c, dark, bright)
    overlay.arc(0, -9, 8, 3, 180, 360, dark)
    quad(-14, -9, 14, -9, 18, 20, -18, 20, dark)
    quad(-14, -9, 11, -9, 14, 18, -18, 18, c)
    overlay.rect(-9, -2, 14, 4, 2, bright)
end

function shapes.letter(c, dark, bright)
    overlay.rect(-20, -13, 40, 28, 2, dark)
    overlay.rect(-20, -13, 38, 26, 2, c)
    overlay.triangle(-20, -13, 0, 6, 18, -13, bright)
    overlay.line(-20, -12, 0, 6, 2, dark)
    overlay.line(0, 6, 18, -12, 2, dark)
end

function shapes.paper(c, dark, bright)
    overlay.rect(-14, -20, 29, 41, 2, dark)
    overlay.rect(-14, -20, 27, 39, 2, c)
    overlay.rect(-9, -14, 12, 3, 1, bright)
    for i = 0, 3 do overlay.rect(-9, -6 + i * 6, i == 3 and 10 or 17, 2, 1, dark) end
end

function shapes.card(c, dark, bright)
    overlay.rect(-20, -13, 40, 28, 4, dark)
    overlay.rect(-20, -13, 39, 26, 4, c)
    overlay.rect(-15, -7, 11, 13, 2, bright)
    for i = 0, 2 do overlay.rect(0, -6 + i * 5, i == 2 and 9 or 14, 2, 1, dark) end
end

function shapes.book(c, dark, bright)
    overlay.rect(-15, -19, 31, 40, 3, dark)
    overlay.rect(-11, 12, 26, 6, 1, bright)
    overlay.rect(-15, -19, 29, 32, 3, c)
    overlay.rect(-15, -19, 5, 36, 2, dark)
    overlay.rect(-5, -11, 14, 4, 1, bright)
end

function shapes.key(c, dark, bright)
    overlay.arc(8, -8, 11, 6, 0, 360, dark)
    overlay.arc(8, -9, 11, 5, 0, 360, c)
    overlay.line(1, -2, -16, 15, 6, c)
    overlay.line(0, -3, -17, 14, 2, bright)
    overlay.line(-14, 12, -7, 19, 5, c)
    overlay.line(-8, 6, -3, 11, 4, dark)
end

function shapes.bottle(c, dark, bright)
    overlay.rect(-5, -21, 10, 14, 2, dark)
    overlay.rect(-11, -9, 22, 30, 6, dark)
    overlay.rect(-11, -9, 20, 28, 6, c)
    overlay.rect(-7, -4, 3, 17, 1.5, bright)
end

function shapes.can(c, dark, bright)
    overlay.rect(-13, -17, 26, 37, 5, dark)
    overlay.rect(-13, -17, 23, 35, 5, c)
    overlay.rect(-13, -17, 26, 5, 2, bright)
    overlay.rect(-13, -3, 26, 11, 0, bright)
end

function shapes.tool(c, dark, bright)
    overlay.line(-13, 16, 5, -4, 7, dark)
    overlay.line(-14, 15, 4, -5, 4, c)
    overlay.arc(9, -9, 11, 6, 330, 600, c)
    overlay.arc(9, -9, 11, 2, 340, 590, bright)
end

function shapes.device(c, dark, bright)
    overlay.rect(-12, -20, 25, 41, 4, dark)
    overlay.rect(-12, -20, 23, 39, 4, c)
    overlay.rect(-8, -15, 15, 14, 2, bright)
    for i = 0, 5 do overlay.circle(-5.5 + i % 3 * 5, 5 + math.floor(i / 3) * 6, 1.8, dark) end
end

function shapes.gem(c, dark, bright)
    quad(-11, -14, 11, -14, 20, -4, -20, -4, bright)
    overlay.triangle(-20, -4, 20, -4, 0, 20, c)
    overlay.triangle(7, -4, 20, -4, 0, 20, dark)
    overlay.triangle(-7, -4, 0, -14, 7, -4, c)
end

function shapes.plant(c, dark, bright)
    overlay.line(0, 20, 0, -8, 3, dark)
    overlay.triangle(0, 10, -19, 2, -6, -4, c)
    overlay.triangle(0, 4, 19, -4, 6, -10, bright)
    overlay.triangle(-6, -8, 6, -8, 0, -22, c)
end

function shapes.cloth(c, dark, bright)
    quad(-9, -16, 9, -16, 21, -5, -21, -5, c)
    overlay.rect(-12, -12, 24, 32, 1, c)
    overlay.rect(-12, 15, 24, 5, 1, dark)
    overlay.triangle(-6, -17, 6, -17, 0, -9, dark)
    overlay.rect(-8, 0, 16, 3, 1, bright)
end

function shapes.medal(c, dark, bright)
    quad(-13, -21, -4, -21, 4, 0, -4, 2, dark)
    quad(13, -21, 4, -21, -4, 0, 4, 2, bright)
    overlay.circle(0, 8, 12.5, dark)
    overlay.circle(0, 7, 12, c)
    overlay.circle(0, 7, 7, bright)
end

-- Stands for a missing or unknown sign.
function shapes.unknown(c, dark, bright)
    overlay.rect(-17, -17, 34, 35, 5, dark)
    overlay.rect(-15, -15, 30, 31, 4, 0x263c44)
    overlay.arc(0, -4, 7, 3.5, 200, 420, bright)
    overlay.line(1, 2, 0, 6, 3.5, bright)
    overlay.circle(0, 11, 2.2, bright)
end

for _, sign in ipairs({{"box", "Kiste"}, {"bag", "Beutel"}, {"letter", "Brief"}, {"paper", "Blatt"}, {"card", "Karte"},
    {"book", "Buch"}, {"key", "Schlüssel"}, {"bottle", "Flasche"}, {"can", "Dose"}, {"tool", "Werkzeug"},
    {"device", "Gerät"}, {"gem", "Stein"}, {"plant", "Pflanze"}, {"cloth", "Stoff"}, {"medal", "Medaille"}}) do
    Signs.list[#Signs.list + 1] = {id = sign[1], name = sign[2]}
end

for _, list in ipairs({Signs.list, Signs.colors}) do
    for i, entry in ipairs(list) do entry.index, list[entry.id] = i, entry end
end

-- Move a color towards black or white.
local function tone(color, target, part)
    local result = 0
    for shift = 16, 0, -8 do
        local channel = math.floor(color / 2 ^ shift) % 256
        result = result * 256 + math.floor(channel + (target - channel) * part + 0.5)
    end
    return result
end

function Signs.draw(good)
    local entry = Signs.colors[good.color] or Signs.colors.grey
    local draw = Signs.list[good.sign] and shapes[good.sign] or shapes.unknown
    draw(entry.value, tone(entry.value, 0, 0.35), tone(entry.value, 255, 0.5))
end

return Signs
