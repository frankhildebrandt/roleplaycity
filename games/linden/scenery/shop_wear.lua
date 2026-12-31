local Frame = require("games.linden.scenery.city.frame")
local Paint = require("games.linden.scenery.traces.paint")
local Spills = require("games.linden.scenery.traces.models.spills")
local origin = {x = 0, z = 0}
local drop = {1, 0.81, 1.17, 0.9, 0.76, 1.06, 0.92}
local plinth, post, floor = 0.174, 0.299, 0.009
local wrappingEdge = {
    {-1.14, -0.91, 0.004, 0.402}, {-1.34, -0.75, 0.004, 0.49}, {-1.26, -0.68, 0.004, 0.558},
    {-1.23, -0.74, -0.0123, 0.579}, {-1.08, -0.92, -0.052, 0.579},
}

-- A brush was wiped against the sill. The same two pigments remain by the till.
local function atelier(k, top)
    local teal, ochre = 0x297474, 0xe9b74e
    Paint.face(k, -1.84, 0.495, plinth, 0.34, 0.042, teal, 6)
    k:tri(-1.96,0.47,plinth, -1.94,0.28,plinth, -1.91,0.47,plinth, teal)
    Paint.face(k, -1.77, 0.426, plinth, 0.081, 0.018, ochre, -13)
    Paint.face(k, -1.33, 0.347, post, 0.073, 0.034, ochre, 21)
    Paint.face(k, -1.29, 0.291, post, 0.018, 0.026, teal)
    Spills.farbpinselstrich(top:at(-0.67, 0, 0.11, -18))
    Paint.spot(top, -0.31, 0.004, -0.063, 0.082, 0.051, ochre, drop)
    Paint.spot(k, 0.21, floor, -6.94, 0.075, 0.049, teal, drop)
    Paint.spot(k, 0.12, floor, -6.83, 0.026, 0.022, ochre, drop)
end

-- Parallel edges of a fresh print transferred to the worktop and the delivery side of the door.
local function printer(k, top)
    local ink, faded = 0x2d2930, 0x584348
    Paint.face(k, 1.85, 0.247, plinth, 0.56, 0.049, ink, -7)
    Paint.face(k, 1.78, 0.195, plinth, 0.39, 0.017, faded, -7)
    Paint.face(k, 1.23, 0.352, post, 0.33, 0.055, 0x181e23, -7)
    local proof = top:at(-0.78, 0, 0.044, 8)
    Paint.sheet(proof, 0, 0.004, 0, 0.66, 0.078, ink)
    Paint.sheet(proof, -0.088, 0.004, 0.069, 0.47, 0.019, faded)
    Paint.sheet(proof, 0.321, 0.004, -0.17, 0.018, 0.262, ink)
    Paint.spot(proof, 0.405, 0.004, -0.27, 0.036, 0.057, ink, drop)
    Paint.spot(k, -2.04, floor, -7.83, 0.049, 0.084, ink, drop)
    Paint.spot(k, -2.1, floor, -7.59, 0.028, 0.039, faded, drop)
end

-- Exposed grain runs along the two reachable shelf lips and the wrapping edge.
local function bookshop(k, top)
    local wood = 0xe5b679
    Paint.face(k, 1.85, 0.624, 0.224, 0.55, 0.022, 0xbb8652, 1)
    Paint.face(k, 1.29, 0.164, post, 0.26, 0.023, 0xab784b, -6)
    Paint.face(k, -0.76, 1.139, -9.851, 0.52, 0.026, wood, 1)
    Paint.face(k, -0.69, 1.11, -9.851, 0.29, 0.011, 0x9d633c, -1)
    Paint.spot(k, -0.73, 1.164, -9.935, 0.215, 0.058, wood, drop)
    Paint.face(k, 1.84, 1.698, -9.851, 0.38, 0.032, wood, -1)
    Paint.spot(k, 1.83, 1.724, -9.926, 0.074, 0.052, wood, drop)
    for i = 2, #wrappingEdge do
        local a, b, y, z = unpack(wrappingEdge[i - 1])
        local c, d, v, w = unpack(wrappingEdge[i])
        top:tri(a,y,z, c,v,w, d,v,w, wood)
        top:tri(a,y,z, d,v,w, b,y,z, wood)
    end
    Paint.face(top, -0.78, -0.044, 0.579, 0.18, 0.008, 0xc98d52, 4)
end

-- The two back feet of the folding chair scrape the boards as a reader pulls it out.
local function readingRoom(k, top)
    for side = -1, 1, 2 do
        Paint.sheet(k, -4.99, floor, -2.6 + side*0.175, 0.32, 0.018, 0xa97751)
    end
    Paint.spot(top, -1.24, 0.004, 0.18, 0.31, 0.19, 0xe6c591, drop)
end

-- The spill stops short of the drip tray. Smaller drops follow the cups towards the tables.
local function roastery(k, top)
    local coffee = 0x895335
    Spills.kaffeelache(top:at(0.26, -0.001, 0.204, -9))
    Paint.spot(k, 3.14, floor, -6.95, 0.088, 0.064, coffee, drop)
    Paint.spot(k, 3.22, floor, -6.79, 0.042, 0.034, coffee, drop)
    Paint.spot(k, 3.46, floor, -6.49, 0.022, 0.028, coffee, drop)
    k:tri(1.77,0.54,plinth, 1.81,0.35,plinth, 1.84,0.54,plinth, coffee)
    Paint.face(k, 1.87, 0.484, plinth, 0.023, 0.086, coffee, 3)
end

local wear = {Atelier = atelier, Druckerei = printer, Buchladen = bookshop, Lesesaal = readingRoom, ["Rösterei"] = roastery}

return function(g, shop)
    local k = Frame.new(g, origin, {x = shop.x, y = 0, z = 0, yaw = 0}, 0)
    wear[shop.title](k, k:at(1.5, 1.13, -7.65))
end
