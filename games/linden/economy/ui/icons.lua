local Goods = require("games.linden.economy.goods")
local sign = require("games.linden.creations.signs").draw
-- Draw the same pocket-sized illustrations at any UI scale, including the floating drag copy. An article of the project
-- leadership shows its sign until it gets a picture of its own here.
local art = {}
local milk, lemon, amber, leaf = 0xfff0ce, 0xffdf87, 0xe9933b, 0x90d68d

local function quad(x, y, a, b, c, d, u, v, color)
    overlay.triangle(x, y, a, b, c, d, color)
    overlay.triangle(x, y, c, d, u, v, color)
end

function art.water()
    overlay.rect(-5, -17, 10, 10, 2, 0xb9edf5)
    overlay.rect(-10, -11, 20, 32, 6, 0xaeebff)
    overlay.rect(-8, -8, 16, 27, 4, 0x468fcd)
    overlay.rect(-8, -7, 12, 24, 4, 0x6cc9ed)
    overlay.rect(-6, -21, 12, 6, 2, 0x4ea2e5)
    overlay.rect(-4, -20, 6, 2, 1, 0xa2e2f5)
    overlay.rect(-10, -4, 20, 14, 2, 0xf2f9e8)
    overlay.triangle(-7, 6, -1, -2, 4, 6, 0x4081bc)
    overlay.triangle(-2, 6, 3, 0, 8, 6, 0x53b9b9)
    overlay.rect(-6, 12, 3, 5, 1, 0xbff5ff)
end

function art.apple()
    overlay.line(0, -6, -4, -18, 3, 0xdfa669)
    overlay.line(1, -11, 11, -18, 7, leaf)
    overlay.triangle(3, -15, 16, -21, 10, -14, 0xc3eb88)
    overlay.circle(-5, 3, 13, 0xff714c)
    overlay.circle(5, 3, 13, 0xe0403c)
    overlay.circle(-4, 9, 10, 0xf75738)
    overlay.circle(5, 9, 10, 0xd3383a)
    overlay.circle(-4, 3, 11, 0xf75738)
    overlay.arc(-5, 3, 10, 3, 193, 258, 0xffc28c)
    overlay.circle(-13, 5, 1.4, 0xffad81)
end

function art.bread()
    quad(-20, -1, 10, -9, 21, 4, 21, 10, 0xa8542f)
    overlay.triangle(-20, 0, -11, 18, 21, 10, 0xd47d3e)
    overlay.triangle(-20, -2, -10, 14, 21, 6, 0x6ab468)
    overlay.triangle(-17, -3, 9, 15, 19, 0, 0xffbe3c)
    overlay.triangle(-19, -6, -10, 10, 21, 3, amber)
    overlay.triangle(-19, -6, 10, -17, 21, 3, 0xe69d55)
    overlay.triangle(-19, -6, -10, 7, 21, 3, 0xf5c181)
    overlay.triangle(-17, -6, 10, -14, 19, 1, milk)
    overlay.triangle(-17, -6, -10, 5, 19, 1, milk)
    overlay.line(1, -9, 6, -3, 2.5, 0xf5bc6b)
    overlay.line(-7, -7, -2, -1, 2.5, 0xf5bc6b)
end

function art.pastry()
    overlay.arc(0, 6, 20, 11, 160, 380, 0xb56234)
    overlay.arc(0, 4, 20, 11, 160, 380, amber)
    for _, side in ipairs({-1, 1}) do
        overlay.triangle(side*19, 8, side*10, 3, side*14, 16, 0xffc461)
        overlay.line(side*14, -8, side*7, 0, 9, 0xc77434)
        overlay.line(side*13, -9, side*8, -1, 8, 0xffbf55)
        overlay.line(side*15, -7, side*12, -3, 2, lemon)
    end
    quad(-9, -15, 9, -15, 5, -1, -5, -1, 0xc36e2f)
    quad(-8, -16, 8, -16, 4, -3, -4, -3, 0xffb74e)
    overlay.rect(-6, -15, 11, 4, 2, lemon)
end

function art.coffee()
    overlay.arc(11, 4, 9, 4, 250, 470, 0x83bdbb)
    overlay.rect(-18, 15, 35, 4, 2, 0x74b9bd)
    overlay.rect(-15, -5, 28, 21, 9, 0x82c9bf)
    overlay.rect(-15, -5, 22, 18, 8, 0xb6ebe0)
    overlay.rect(-16, -7, 30, 7, 3, milk)
    overlay.rect(-13, -5, 24, 4, 2, 0xaf673f)
    overlay.rect(-11, 2, 3, 7, 1.5, 0xfaefda)
    for x = -6, 3, 9 do
        overlay.arc(x, -14, 4, 2, -95, 55, milk)
        overlay.arc(x+5, -18, 4, 2, 83, 190, milk)
    end
end

local function pizza(sauce, topping, herb)
    return function()
        overlay.circle(0, 1, 21, 0x9a4826)
        overlay.circle(0, -1, 21, 0xe59a50)
        overlay.circle(0, -1, 17.5, sauce)
        overlay.circle(0, -1, 15, lemon)
        for i = 0, 4 do
            local angle = i * 2 * math.pi / 5
            local x, y = math.sin(angle), math.cos(angle)
            overlay.circle(x*10, y*10-1, 4, topping)
            overlay.line(y*10, x*8-1, y*14, x*12-1, 2.8, herb)
        end
        overlay.circle(0, -1, 3.5, topping)
        overlay.line(-1, -1, 13, -16, 1.1, 0x964823)
        overlay.line(-1, -1, 19, 3, 1.1, 0x964823)
    end
end

art.moewenrot = pizza(0xeb4535, 0xed4132, 0x35904d)
art.sturmflut = pizza(0xbe3828, 0xa82d26, 0x473b30)
art.deichgruen = pizza(0x57883b, 0x76ad41, 0x287547)
art.leuchtfeuer = pizza(0xf55c33, 0xc36a2d, 0xeb3126)

function art.burger()
    overlay.rect(-18, 8, 36, 9, 4, 0xc07a2e)
    overlay.rect(-20, 3, 40, 7, 3, 0x6b2f1d)
    quad(-19, 1, 19, 1, 12, 7, -10, 7, lemon)
    overlay.rect(-20, -3, 40, 5, 2, 0x7bb547)
    overlay.rect(-18, -15, 36, 13, 6, 0xd98f3a)
    overlay.rect(-15, -15, 27, 6, 3, 0xf2b45c)
    for i = -2, 2 do overlay.rect(i*6-1, -12+math.abs(i), 3, 2, 1, milk) end
end

function art.fries()
    for i = 0, 6 do overlay.rect(-13 + i*4, -19 + (i*5 % 4)*2, 3, 22, 1, i % 2 == 0 and lemon or 0xf0b93f) end
    quad(-15, -3, 15, -3, 11, 20, -11, 20, 0xa92520)
    quad(-15, -3, 9, -3, 7, 18, -11, 18, 0xd4382f)
    overlay.circle(-1, 8, 5, lemon)
end

function art.cola()
    overlay.line(2, -12, 7, -22, 3, 0xd4382f)
    overlay.rect(-12, -14, 24, 5, 2, 0xe4e9ea)
    quad(-10, -9, 10, -9, 7, 20, -7, 20, 0xd9c9ab)
    quad(-10, -9, 6, -9, 4, 20, -7, 20, milk)
    quad(-9, -2, 9, -2, 8, 9, -8, 9, 0xc62f2a)
    overlay.circle(0, 3, 3, lemon)
end

function art.bandage()
    overlay.rect(-19, -2, 38, 13, 3, 0xd8ccb4)
    overlay.rect(-19, -4, 38, 12, 3, milk)
    overlay.circle(-8, -2, 14, 0xd8ccb4)
    overlay.circle(-8, -4, 14, 0xfffaf0)
    for _, r in ipairs({11, 8, 5}) do overlay.arc(-8, -4, r, 1.2, 0, 360, 0xcdbfa4) end
    overlay.circle(-8, -4, 2.4, 0xcdbfa4)
    overlay.rect(10, -4, 4, 12, 1, 0x62b3a7)
end

function art.salve()
    -- An open tin in front of its leaning lid.
    overlay.circle(8, -6, 14, 0x9b7130)
    overlay.circle(8, -7, 13, 0xa8cfc0)
    overlay.circle(8, -7, 9, 0xfffaf0)
    overlay.rect(-21, 0, 34, 17, 6, 0x9b7130)
    overlay.rect(-21, -3, 34, 17, 6, 0xd3a24a)
    overlay.rect(-21, 4, 34, 5, 1, 0xa8cfc0)
    overlay.rect(-19, -6, 30, 9, 4, 0xf3d08a)
    overlay.rect(-17, -5, 26, 6, 3, milk)
end

function art.defi()
    overlay.rect(-11, -19, 22, 9, 4, 0x8c3a28)
    overlay.rect(-7, -15, 14, 7, 2, 0x17303a)
    overlay.rect(-21, -12, 42, 31, 6, 0x9c3f2a)
    overlay.rect(-21, -13, 42, 29, 6, 0xe8714f)
    overlay.rect(-16, -8, 32, 19, 3, 0x17303a)
    local x, y = -13, 2
    for _, step in ipairs({{-6, 2}, {-3, -5}, {1, 8}, {4, 2}, {13, 2}}) do
        overlay.line(x, y, step[1], step[2], 2.2, 0x91e2c6)
        x, y = step[1], step[2]
    end
end

function art.tablets()
    -- A blister pack leans on its box.
    overlay.rect(-20, -12, 27, 29, 3, 0xb9c8cc)
    overlay.rect(-20, -14, 27, 29, 3, 0xfffaf0)
    overlay.rect(-20, -6, 27, 6, 0, 0x62a8c9)
    overlay.circle(-13, 7, 3.4, 0x62a8c9)
    overlay.rect(-1, -5, 22, 25, 4, 0x8fa3aa)
    overlay.rect(-1, -7, 22, 25, 4, 0xd3dfe2)
    for x = 5, 15, 10 do
        for y = -1, 13, 7 do
            overlay.circle(x, y+.7, 3.1, 0x9fb1b7)
            overlay.circle(x, y, 2.9, 0xffffff)
        end
    end
end

function art.antibiotic()
    overlay.rect(-12, -19, 20, 8, 2, 0xb9c8cc)
    overlay.rect(-12, -20, 20, 7, 2, 0xfffaf0)
    overlay.rect(-15, -12, 26, 32, 6, 0x8a4717)
    overlay.rect(-15, -13, 26, 31, 6, 0xc9732c)
    overlay.rect(-12, -10, 4, 25, 2, 0xe9a158)
    overlay.rect(-15, -5, 26, 15, 1, 0xfffaf0)
    overlay.rect(-11, -1, 15, 2, 1, 0x526765)
    overlay.rect(-11, 4, 10, 2, 1, 0x9fb1b7)
    -- One capsule in two colours lies in front.
    overlay.line(5, 17, 12, 13, 8, 0xf5cb45)
    overlay.line(12, 13, 19, 9, 8, 0xd8503c)
    overlay.circle(5, 17, 4, 0xf5cb45)
    overlay.circle(19, 9, 4, 0xd8503c)
end

-- A sheet from the pad of the clinic. The band and the small drawing tell the kinds apart.
local function script(band)
    overlay.rect(-15, -18, 31, 39, 2, 0xa9b9b4)
    overlay.rect(-16, -20, 31, 39, 2, 0xfffaf0)
    overlay.rect(-16, -20, 31, 7, 2, band)
    for y = -8, 0, 4 do overlay.rect(-11, y, y == 0 and 13 or 21, 1.6, 0, 0x9fb1b7) end
    overlay.line(-11, 15, -6, 11, 1.4, 0x274b7a)
    overlay.line(-6, 11, -3, 15, 1.4, 0x274b7a)
    overlay.line(-3, 15, 2, 11, 1.4, 0x274b7a)
end

function art.painscript()
    script(0x62a8c9)
    overlay.circle(8, 9, 5, 0xb9c8cc)
    overlay.circle(8, 8.4, 4.6, 0xffffff)
    overlay.line(5, 8.4, 11, 8.4, 1, 0xb9c8cc)
end

-- The strong painkillers share the look of one fictional maker: a dark band with a horizon.
local function maker(x, y, w, color)
    overlay.rect(x, y, w, 9, 1, color)
    overlay.rect(x+3, y+4, w-6, 1.6, 0, 0xfffaf0)
end

function art.seeruh()
    overlay.rect(-5, -21, 10, 8, 3, 0x274b5a)
    overlay.rect(-7, -14, 14, 5, 1, 0xfffaf0)
    overlay.rect(-12, -9, 24, 29, 5, 0x8a5a17)
    overlay.rect(-12, -10, 24, 28, 5, 0xe0a33c)
    overlay.rect(-9, -7, 4, 23, 2, 0xf4cf86)
    maker(-12, 0, 24, 0x2f7f86)
    overlay.triangle(17, 3, 13.6, 9, 20.4, 9, 0xe0a33c)
    overlay.circle(17, 10.5, 3.9, 0xe0a33c)
end

function art.windstille()
    overlay.rect(-21, -9, 42, 25, 3, 0xa9b0bd)
    overlay.rect(-21, -11, 42, 25, 3, 0xfffaf0)
    maker(-21, -5, 42, 0x6a5aa0)
    overlay.circle(-9, 11, 6.6, 0x8d83ad)
    overlay.circle(-9, 10, 6.4, 0xd9d2ee)
    overlay.line(-13, 10, -5, 10, 1.3, 0x8d83ad)
    overlay.circle(7, 14, 6.6, 0x8d83ad)
    overlay.circle(7, 13, 6.4, 0xd9d2ee)
    overlay.line(3, 13, 11, 13, 1.3, 0x8d83ad)
end

function art.tiefblau()
    overlay.rect(-17, -18, 32, 36, 2, 0x9fb1c4)
    overlay.rect(-17, -20, 32, 36, 2, 0xe6edf4)
    maker(-17, -15, 32, 0x1f4a9a)
    overlay.rect(-8, -3, 27, 22, 7, 0x16336b)
    overlay.rect(-8, -5, 27, 22, 7, 0x3a78d8)
    overlay.rect(-2, 0, 15, 12, 4, 0x8fc0ff)
end

function art.seeruhscript()
    script(0x2f7f86)
    overlay.triangle(8, 1.5, 4.9, 7.5, 11.1, 7.5, 0xe0a33c)
    overlay.circle(8, 9, 3.6, 0xe0a33c)
end

function art.windstillescript()
    script(0x6a5aa0)
    overlay.circle(8, 9, 5, 0x8d83ad)
    overlay.circle(8, 8.4, 4.6, 0xd9d2ee)
    overlay.line(5, 8.4, 11, 8.4, 1, 0x8d83ad)
end

function art.tiefblauscript()
    script(0x1f4a9a)
    overlay.rect(2.5, 4, 11, 9, 3, 0x3a78d8)
    overlay.rect(5, 6, 6, 5, 2, 0x8fc0ff)
end

function art.germscript()
    script(0xd8503c)
    overlay.line(5, 11, 8, 8, 6, 0xf5cb45)
    overlay.line(8, 8, 11, 5, 6, 0xd8503c)
    overlay.circle(5, 11, 3, 0xf5cb45)
    overlay.circle(11, 5, 3, 0xd8503c)
end

function art.stew()
    overlay.line(4, -2, 16, -17, 3, 0xc1dae0)
    overlay.rect(-22, -4, 44, 6, 3, amber)
    overlay.rect(-16, -6, 32, 22, 8, 0xbf5337)
    overlay.rect(-16, -6, 25, 19, 7, 0xff8251)
    overlay.rect(-18, -9, 36, 11, 5, lemon)
    overlay.rect(-15, -7, 30, 7, 3, 0xc96a32)
    overlay.circle(-7, -6, 3, leaf)
    overlay.rect(-1, -7, 5, 5, 1, milk)
    overlay.circle(8, -5, 2, 0xffae56)
    overlay.rect(-11, 4, 3, 6, 1, 0xffc588)
end

function art.beer()
    overlay.rect(-4, -20, 8, 15, 2, 0xb76131)
    overlay.rect(-5, -21, 10, 4, 1, lemon)
    quad(-4, -10, 4, -10, 10, -3, -10, -3, 0xb76131)
    overlay.rect(-10, -4, 20, 25, 4, 0x984625)
    overlay.rect(-10, -4, 16, 23, 3, 0xd4782a)
    overlay.rect(-10, 0, 20, 14, 1, 0xffc446)
    overlay.circle(0, 7, 6, milk)
    overlay.line(0, 4, 0, 10, 2, 0x1a665f)
    overlay.arc(0, 6, 4, 2, 20, 160, 0x1a665f)
    overlay.rect(-7, 15, 2, 3, 1, 0xffc446)
end

function art.spirit()
    overlay.rect(-5, -20, 10, 14, 2, 0xeab6bd)
    overlay.rect(-6, -21, 12, 6, 1, amber)
    overlay.rect(-13, -9, 26, 29, 6, 0xe8a9b5)
    overlay.rect(-11, -6, 22, 23, 4, 0xa12f56)
    overlay.rect(-10, -6, 16, 20, 4, 0xd44967)
    quad(0, -5, 8, 4, 0, 13, -8, 4, lemon)
    overlay.circle(0, 4, 3, 0xba3b5f)
end

function art.haze()
    overlay.rect(-15, -16, 30, 35, 4, 0x639f88)
    overlay.rect(-15, -16, 26, 33, 4, 0x9bd5ae)
    overlay.rect(-16, -18, 32, 6, 2, 0xd2efb9)
    for i = 0, 2 do
        local y = -5 + i*7
        overlay.line(-10, y, 10, y, 2, 0x297967)
        overlay.arc(-5, y, 4, 2, 180, 360, 0x297967)
        overlay.arc(5, y, 4, 2, 0, 180, 0x297967)
    end
end

function art.spark()
    overlay.rect(-8, -19, 16, 11, 2, 0xab9add)
    overlay.rect(-10, -21, 20, 5, 2, lemon)
    overlay.circle(0, 4, 16, 0xcbbcf8)
    overlay.circle(0, 4, 13, 0x835dbc)
    overlay.arc(0, 4, 13, 13, 0, 180, 0xae7ce3)
    quad(0, -9, 3, 3, 0, 14, -3, 3, milk)
    quad(-10, 3, 0, 0, 10, 3, 0, 6, milk)
    overlay.circle(8, -3, 1.5, lemon)
    overlay.circle(-6, 10, 1.5, lemon)
end

function art.tide()
    overlay.circle(0, 2, 18, 0x5076ba)
    overlay.circle(0, -1, 17, 0xa5ccff)
    overlay.circle(0, -1, 14, 0x5777d3)
    overlay.circle(-2, -1, 9, milk)
    overlay.circle(2, -5, 9, 0x5777d3)
    overlay.circle(6, -6, 2, lemon)
end

for _, pack in ipairs(require("games.linden.economy.cigarettes")) do
    local color = pack.color
    art[pack.id] = function()
        overlay.rect(-13, -20, 26, 40, 2, 0xe5d6b2)
        overlay.rect(-13, -20, 26, 6, 1, color)
        quad(-13, -13, 0, -6, 0, 3, -13, -4, color)
        quad(13, -13, 0, -6, 0, 3, 13, -4, color)
        overlay.circle(0, -2, 3, 0xd9a650)
        overlay.rect(-11, 12, 22, 5, 1, color)
    end
end

function art.knife()
    quad(-19, 17, -14, 21, 0, 4, -5, 0, 0x1c2a30)
    quad(-18, 16, -16, 18, -2, 2, -4, 0, 0x4a5d66)
    overlay.line(-7, -3, 3, 7, 4, 0x9fb1b8)
    quad(-4, 0, 1, 5, 9, -16, 17, -9, 0xb9cbd2)
    overlay.triangle(9, -16, 17, -9, 20, -21, 0xb9cbd2)
    quad(-4, 0, -2, 2, 9, -16, 13, -13, 0xeff7f8)
    overlay.triangle(9, -16, 13, -13, 20, -21, 0xeff7f8)
end

function art.bat()
    overlay.circle(-16, 18, 4, 0x9a6233)
    overlay.line(-15, 17, -5, 5, 5, 0x2a3338)
    overlay.line(-6, 6, 3, -5, 7, 0xb67a42)
    overlay.line(2, -4, 14, -17, 12, 0xc98d50)
    overlay.circle(14, -17, 6, 0xc98d50)
    overlay.line(0, -4, 12, -18, 3, lemon)
end

function art.crowbar()
    overlay.line(-15, 19, 8, -10, 6, 0x8d2622)
    overlay.line(-16, 18, 7, -11, 3, 0xe2574a)
    overlay.arc(12, -8, 8, 5, 165, 330, 0xc43a32)
    overlay.line(18, -12, 20, -4, 4, 0xc7d3d6)
    overlay.line(-19, 21, -13, 17, 6, 0xc7d3d6)
end

-- A closed loop that runs through its lock. The rest of the band shows its teeth.
function art.ziptie()
    for i, color in ipairs({0x4b5a62, 0x93a5ad}) do
        local x, y = -5, -9 - i
        for _, step in ipairs({{-15, -5}, {-20, 4}, {-17, 14}, {-7, 20}, {4, 18}, {10, 9}, {9, -2}, {5, -8}}) do
            overlay.line(x, y, step[1], step[2] - i, i == 1 and 4.6 or 1.2, color)
            x, y = step[1], step[2] - i
        end
    end
    overlay.line(4, -12, 21, -19, 4.6, 0x4b5a62)
    for i = 0, 4 do overlay.line(8 + 2.8 * i, -15.6 - 1.1 * i, 9 + 2.8 * i, -12.6 - 1.1 * i, 1.2, 0x93a5ad) end
    overlay.rect(-7, -17, 13, 11, 2, 0x2b363c)
    overlay.rect(-4.5, -14.5, 8, 6, 1, 0x7f929b)
end

-- A hank with turns around its middle.
function art.rope()
    for i, color in ipairs({0xb8935c, 0x85633a, 0xc9a56b, 0x85633a, 0xb8935c, 0x5f4628}) do
        local inset = 2.2 * (i - 1)
        overlay.rect(-22 + inset, -14 + inset, 44 - 2 * inset, 28 - 2 * inset, 14 - inset, color)
    end
    overlay.line(4, 10, 10, 19, 4, 0xb8935c)
    overlay.line(9.5, 18, 11, 21, 5, 0xe6cfa0)
    for i = 0, 3 do overlay.rect(-7.5 + 3.8 * i, -16, 3.8, 32, 1.6, i % 2 == 0 and 0xdcba80 or 0xa98450) end
end

function art.pistol()
    quad(-15, -3, -3, -3, -8, 19, -19, 17, 0x4b5d66)
    quad(-13, -1, -8, -1, -12, 16, -17, 15, 0x647a85)
    overlay.arc(0, 1, 6, 3, 0, 180, 0x4b5d66)
    overlay.rect(-18, -14, 38, 11, 2, 0x5b6e78)
    overlay.rect(-17, -13, 36, 4, 1, 0x9fb2bb)
    overlay.rect(17, -17, 3, 3, 1, 0x39474f)
    for x = -15, -7, 4 do overlay.rect(x, -12, 2, 8, 1, 0x202b31) end
end

function art.pack()
    overlay.arc(0, -12, 8, 3, 180, 360, 0xe3b272)
    overlay.rect(-19, 1, 38, 15, 4, 0x997345)
    overlay.rect(-16, -15, 32, 35, 8, 0x507f79)
    overlay.rect(-15, -15, 27, 33, 7, 0x669e8a)
    overlay.rect(-16, -15, 32, 14, 6, 0x97c6a9)
    for x = -10, 6, 16 do
        overlay.rect(x, -15, 4, 17, 1, 0xb67544)
        overlay.rect(x-1, -5, 6, 4, 1, lemon)
    end
    overlay.rect(-12, 5, 24, 12, 3, 0x345e5e)
    overlay.rect(-11, 5, 22, 9, 3, 0x86bba1)
    overlay.rect(-8, 7, 16, 2, 1, 0x497e74)
    overlay.rect(3, 7, 3, 5, 1, lemon)
end

function art.suitcase()
    overlay.rect(-7, -20, 14, 8, 3, 0x6b4a2e)
    overlay.rect(-4, -17, 8, 5, 1, 0x1e3942)
    overlay.rect(-21, -14, 42, 32, 5, 0x6e3b2c)
    overlay.rect(-21, -14, 38, 29, 5, 0xa75a3e)
    for _, x in ipairs({-14, 9}) do
        overlay.rect(x, -14, 5, 32, 1, 0xd8a365)
        overlay.rect(x-1, -2, 7, 5, 1, lemon)
    end
    overlay.rect(-4, -9, 8, 4, 1, lemon)
    for _, x in ipairs({-16, 11}) do overlay.rect(x, 17, 5, 4, 2, 0x26343a) end
end

function art.briefcase()
    overlay.arc(0, -12, 7, 3, 180, 360, 0x54372a)
    overlay.rect(-20, -12, 40, 29, 3, 0x3c2a25)
    overlay.rect(-20, -12, 37, 26, 3, 0x6a4535)
    quad(-20, -11, 17, -11, 12, 4, -15, 4, 0x84583f)
    overlay.rect(-3, 0, 6, 8, 1, lemon)
    overlay.rect(-1, 3, 2, 3, 1, 0x54372a)
end

function art.sports()
    overlay.arc(0, -4, 12, 3, 180, 360, 0x24364e)
    overlay.rect(-22, -8, 44, 25, 10, 0x274a79)
    overlay.rect(-21, -8, 39, 22, 9, 0x3f74b0)
    overlay.rect(-22, 1, 44, 5, 1, milk)
    for _, x in ipairs({-11, 8}) do overlay.rect(x, -9, 4, 26, 1, 0x24364e) end
    overlay.line(-15, -5, 15, -5, 1.5, 0xc7d9ea)
end

function art.shopping()
    for _, x in ipairs({-7, 5}) do overlay.rect(x, -20, 2, 9, 1, 0xa97c45) end
    overlay.rect(-7, -21, 14, 2, 1, 0xa97c45)
    quad(-14, -12, 14, -12, 12, 21, -12, 21, 0xb98a50)
    quad(-14, -12, 8, -12, 7, 21, -12, 21, 0xdab077)
    overlay.rect(-9, -3, 14, 14, 3, 0x2f6f5e)
    overlay.line(-5, 4, -2, 7, 2, lemon)
    overlay.line(-2, 7, 2, 0, 2, lemon)
end

function art.holster()
    overlay.rect(-19, -18, 38, 8, 2, 0x3a2b25)
    overlay.rect(-3, -19, 9, 10, 1, lemon)
    overlay.rect(0, -16, 3, 4, 1, 0x3a2b25)
    quad(-11, -11, 11, -11, 6, 20, -4, 20, 0x54372a)
    quad(-11, -11, 6, -11, 3, 17, -4, 17, 0x80553c)
    overlay.rect(-10, -4, 19, 4, 1, 0xa67350)
    overlay.circle(4, -2, 1.6, lemon)
end

function art.food()
    quad(-13, -13, 13, -13, 11, 21, -11, 21, 0xbf9257)
    quad(-13, -13, 7, -13, 6, 21, -11, 21, 0xe4bd82)
    for i = 0, 3 do overlay.triangle(-13+i*6.5, -13, -6.5+i*6.5, -13, -9.75+i*6.5, -18, 0xe4bd82) end
    overlay.rect(-8, 0, 12, 4, 2, 0xd98f3a)
    overlay.rect(-9, 4, 14, 2, 1, leaf)
    overlay.rect(-8, 6, 12, 3, 1, 0x6b2f1d)
    overlay.rect(-8, 9, 12, 3, 1, 0xd98f3a)
end

function art.parcel()
    overlay.rect(-7, -19, 14, 4, 2, 0x8a5a34)
    for _, x in ipairs({-8, 6}) do overlay.rect(x, -17, 2, 8, 0, milk) end
    overlay.rect(-20, -10, 40, 29, 2, 0x9c7440)
    overlay.rect(-20, -10, 36, 26, 2, 0xc39a60)
    overlay.rect(-20, 0, 40, 5, 0, 0x5b1f2a)
    for _, x in ipairs({-9, 6}) do overlay.rect(x, -10, 2, 29, 0, milk) end
    overlay.rect(-4, 7, 9, 7, 1, milk)
end

function art.locker()
    overlay.arc(8, -8, 11, 5, 0, 360, amber)
    overlay.arc(8, -9, 11, 4, 0, 360, lemon)
    overlay.line(3, -3, -16, 16, 6, amber)
    overlay.line(1, -4, -18, 15, 3, milk)
    overlay.line(-14, 12, -7, 19, 5, lemon)
    overlay.line(-8, 6, -3, 11, 4, lemon)
end

function art.basket()
    quad(-18, -3, 18, -3, 13, 15, -13, 15, 0x70b5a3)
    for x = -8, 8, 8 do overlay.rect(x-1.5, 1, 3, 10, 1.5, 0x204049) end
    overlay.rect(-21, -6, 42, 5, 2, 0xa5dfc2)
    for _, side in ipairs({-1, 1}) do overlay.line(4*side, -17, 12*side, -4, 4, lemon) end
end

return function(id, x, y, size)
    overlay.push(x, y, size / 48)
    if art[id] then art[id]() else sign(Goods[id]) end
    overlay.pop()
end
