local Outline = require("games.linden.vehicles.makers.outline")
local arc, band, disc, flip, mirror, turn, wave =
    Outline.arc, Outline.band, Outline.disc, Outline.flip, Outline.mirror, Outline.turn, Outline.wave

-- The signs of the car makers, see docs/reklame.md. "house" and "ink" are the two colours of a maker. Every piece is an
-- outline in one of them. Its face spreads from its middle, which a "fan" names itself. A "band" is closed from edge to
-- edge, an "inlay" lies on top of the piece below it.
local signs = {}

local function leaf(points) return turn(-28, points) end
signs.lindenkai = {
    house = 0x2f6b45, ink = 0xe9e4cf,
    {leaf(mirror({{0,-0.5}, {0.2,-0.7}, {0.5,-0.68}, {0.74,-0.4}, {0.74,0}, {0.52,0.4}, {0.22,0.72}, {0,1.02}})), "house"},
    {leaf({{-0.02,-1.04}, {0.1,-1.04}, {0.035,-0.36}, {0.022,0.8}, {-0.022,0.8}, {-0.045,-0.36}}), "ink", "inlay"},
}
for _, rib in ipairs({{{0,-0.3}, {0.5,0.02}}, {{0,0.08}, {0.34,0.36}}}) do
    local vein = band(rib, 0.032)
    table.insert(signs.lindenkai, {leaf(vein), "ink", "inlay"})
    table.insert(signs.lindenkai, {leaf(flip(vein)), "ink", "inlay"})
end

signs.reetwerft = {
    house = 0xc79a35, ink = 0xf4ead0,
    {{{-0.11,-0.3}, {0.11,-0.3}, {0.2,0.42}, {0,1}, {-0.2,0.42}}, "house"},
    {{{-0.52,-0.6}, {0.52,-0.6}, {0.52,-0.38}, {-0.52,-0.38}}, "ink", "band"},
    {{{-0.64,-1}, {0.64,-1}, {0.44,-0.68}, {-0.44,-0.68}}, "house", "band"},
}
for _, blade in ipairs({
    {{0.16,-0.3}, {0.33,-0.3}, {0.66,0.2}, {0.72,0.78}, {0.34,0.46}},
    {{0.38,-0.3}, {0.5,-0.3}, {0.92,-0.12}, {1.08,0.24}, {0.68,0.14}},
}) do
    table.insert(signs.reetwerft, {blade, "house"})
    table.insert(signs.reetwerft, {flip(blade), "house"})
end

signs.sielwerk = {
    house = 0x1f5f9a, ink = 0xdfe7ea,
    {band(arc(0, 0.02, 0.69, 180, 0, 10), 0.19), "house", "band"},
    {wave(-0.26, 1, 0.11, 0.1, 6), "ink", "band"},
    {wave(-0.64, 1, 0.11, 0.1, 6), "ink", "band"},
}

signs.kliffwerk = {
    house = 0xc24a2c, ink = 0xf4e2c8,
    {{{-1,-0.56}, {0.24,-0.56}, {0.08,-0.06}, {0.2,0.34}, {0.08,0.72}, {-0.35,0.62}, {-0.8,0.16}}, "house"},
    {{{0.46,-0.56}, {0.94,-0.56}, {0.82,-0.1}, {0.86,0.4}, {0.74,0.92}, {0.54,0.84}, {0.5,0.3}, {0.57,-0.1}}, "house",
     "fan", {0.69,-0.12}},
    {{{-1.06,-0.88}, {1.06,-0.88}, {1,-0.65}, {-1,-0.65}}, "ink", "band"},
    {{{-0.88,-0.3}, {0.03,0}, {0.09,0.17}, {-0.82,-0.13}}, "ink", "inlay"},
    {{{0.57,0.16}, {0.79,0.23}, {0.8,0.39}, {0.56,0.32}}, "ink", "inlay"},
}

signs.riffwerft = {house = 0xe0601f, ink = 0xf4efe2, {{}, "ink"}, {disc(0, 0, 0.15, 8), "house", "inlay"}}
for arm = 0, 4 do
    for _, p in ipairs({{-10,0.9}, {0,1.02}, {10,0.96}, {17,0.68}, {37,0.38}, {55,0.62}}) do
        table.insert(signs.riffwerft[1][1], turn(78+72*arm+p[1], {{p[2],0}})[1])
    end
end

signs.boddengut = {
    house = 0x2b83a6, ink = 0xf3b24a,
    {{{-0.84,-0.66}, {0.7,-0.66}, {1.1,0.02}, {0.7,-0.1}, {-1.06,-0.1}}, "house", "fan", {0.5,-0.42}},
    {{{-0.92,0}, {-0.44,0}, {-0.5,0.72}, {-0.84,0.72}, {-0.92,0.52}}, "house"},
    {{{-0.34,0}, {0.1,0}, {0.1,0.4}, {-0.34,0.4}}, "ink"},
    {{{0.2,0}, {0.64,0}, {0.64,0.4}, {0.2,0.4}}, "ink"},
}

signs.duenensprung = {
    house = 0x07828a, ink = 0xf1a536,
    {{{-1.06,-0.7}, {1.06,-0.7}, {1.06,-0.58}, {0.5,-0.46}, {0.24,-0.22}, {0.14,0.04}, {0.2,0.26}, {-0.12,0.16}, {-0.4,-0.08},
      {-0.72,-0.4}, {-1.06,-0.58}}, "house", "fan", {-0.14,-0.54}},
    {disc(0.5, 0.44, 0.36, 16), "ink"},
}

local function bill(points) return turn(12, points) end
signs.tordalk = {
    house = 0x14181c, ink = 0xf4f2ec,
    {bill({{-1.05,-0.22}, {-0.55,-0.32}, {-0.15,-0.35}, {0.16,-0.32}, {0.08,-0.1}, {0.06,0.24}, {0.14,0.56}, {-0.12,0.64},
           {-0.44,0.64}, {-0.78,0.54}, {-1.08,0.34}, {-0.86,0.05}}), "house"},
    {bill({{0.32,-0.32}, {0.5,-0.36}, {0.7,-0.5}, {0.82,-0.72}, {0.98,-0.72}, {0.97,-0.4}, {0.82,-0.02}, {0.6,0.28},
           {0.31,0.49}, {0.23,0.22}, {0.25,-0.1}}), "house", "fan", {0.58,0.06}},
    {bill({{-0.38,0.1}, {-0.04,0.17}, {-0.38,0.24}, {-0.8,0.17}}), "ink", "inlay"},
}

return signs
