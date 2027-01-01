local Registration = require("games.linden.vehicles.registration")
local quad = require("games.linden.vehicles.surfaces").quad

-- Strokes through a grid of three columns and five rows, named from a at the top left to o at the bottom right.
local glyphs = {
    A = "mdbfo gi", B = "mabfhg hlnm", C = "cbdjno", D = "mabflnm", E = "camo gh", F = "cam gh", G = "cbdjnoih",
    H = "am co gi", I = "bn", J = "clnj", K = "am cgo", L = "amo", M = "mahco", N = "maoc", O = "bdjnlfb",
    P = "mabfhg", Q = "bdjnlfb ko", R = "mabfhg ho", S = "cbdhlnm", T = "ac bn", U = "ajnlc", V = "anc",
    W = "amhoc", X = "ao cm", Y = "ahc hn", Z = "acmo", ["-"] = "gi", [" "] = "",
    ["0"] = "acoma", ["1"] = "dbn", ["2"] = "dbfmo", ["3"] = "achlnj", ["4"] = "agi co", ["5"] = "caghlnm",
    ["6"] = "bdjnlhg", ["7"] = "acn", ["8"] = "acoma gi", ["9"] = "nlfbdhi",
}
local middle, tall, thick = 0.023, 0.034, 0.0055     -- the middle lies right of the blue strip

local function point(key, width)
    local i = key:byte() - 97
    return (i % 3 - 1) * width, (1 - math.floor(i / 3) / 2) * tall
end

-- One straight stroke, a little longer at both ends so that corners close.
local function stroke(g, side, x, y, z, x1, y1, x2, y2)
    local length = math.sqrt((x2-x1)^2 + (y2-y1)^2)
    local u, v = (x2-x1) / length * thick, (y2-y1) / length * thick
    local function corner(px, py) return {side * (x+px), y + py, z} end
    quad(g, corner(x1-u+v, y1-v-u), corner(x2+u+v, y2+v-u), corner(x2+u-v, y2+v+u), corner(x1-u-v, y1-v+u), 0x14252a)
end

local function glyph(g, side, x, y, z, width, paths)
    for path in paths:gmatch("%l+") do
        for i = 1, #path - 1 do
            local x1, y1 = point(path:sub(i, i), width)
            stroke(g, side, x, y, z, x1, y1, point(path:sub(i+1, i+1), width))
        end
    end
end

-- Both plates carry the registration, independently of paint or driver. Longer ones move closer together.
return function(g, id, spec)
    local text = Registration.of(id)
    local pitch = math.min(0.079, 0.35 / (#text - 1))
    for side = -1, 1, 2 do
        local y, z = 0.356, side*2.027
        if spec and spec.plateY then
            local panel = side < 0 and spec.frontZ or spec.rearZ
            y, z = spec.plateY, panel + side*0.005
            g:box(0,y,panel + side*0.002, 0.52,0.116,0.004,0xfff8de)
        end
        for i = 1, #text do
            glyph(g, side, middle + (i - (#text+1)/2) * pitch, y, z, 0.28 * pitch, glyphs[text:sub(i, i)])
        end
    end
end
