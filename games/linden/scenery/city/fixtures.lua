local Seats = require("games.linden.seats")
local Garden = require("games.linden.scenery.city.garden")
local Terrace = require("games.linden.scenery.city.terrace")
local Lighting = require("games.linden.scenery.city.lighting")
local Lanterns = require("games.linden.scenery.city.lanterns")
local Street = require("games.linden.scenery.city.street")
local Harbour = require("games.linden.scenery.city.harbour")
local Cycles = require("games.linden.scenery.city.cycles")
local Neighbours = require("games.linden.scenery.city.neighbours")
local Fountain = require("games.linden.scenery.city.fountain")
local farmshop = {2.06, 0.9, 2.19, draw = require("games.linden.scenery.city.farmshop")}
local kiosk = {3.71, 2.48, 3.48, draw = require("games.linden.scenery.city.kiosk"),
    sign = {2.837, 1.344, 0.391}, light = {2.125, 0.32, 3.35, 0xffdda4, 0.88}}

-- Each footprint is given in its local frame. Festoon cables remain walkable underneath. What a car can knock over
-- carries its mass in kilograms.
local fixtures = {
    loaves = farmshop, honey = farmshop, pottery = farmshop, orchard = farmshop,
    bench = {2.65, 0.84, 0.95, draw = Terrace.bench, seat = 0.56, form = "bench"},
    cafe = {2.38, 1.19, 1.08, draw = Terrace.cafe, seat = Seats.chairOffset, table = true, form = "folding"},
    shade = {2.38, 1.19, 1.08, draw = Terrace.cafe, seat = Seats.chairOffset, table = true, form = "folding"},
    chess = {2.25, 0.84, 0.84, draw = Neighbours.chess, seat = 0.882, table = true},
    books = {1.38, 0.61, 2.28, brittle = 60, draw = Neighbours.books},
    pump = {2.06, 0.95, 1.88, draw = Neighbours.pump},
    screen = {6.32, 0.87, 4.82, draw = require("games.linden.scenery.city.cinema"),
        sign = {4.588, 0.252, 0.466}, light = {2.6, 0.58, 5.3, 0xffdc93, 0.68}},
    box = {2.21, 0.82, 0.97, brittle = 120, draw = Garden.box},
    hedge = {4.3, 1.06, 1.03, draw = Garden.hedge},
    lime = {2.26, 2.26, 2.4, draw = Garden.lime},
    lantern = {0.408, 0.408, 4.5, draw = Lanterns.draw, light = Lanterns.garden},
    festoon = {draw = Lighting.line, light = Lighting.festoon,
        parts = {{0.388, 0.388, 5.2, x = -6}, {0.388, 0.388, 5.2, x = 6}}},
    pillar = {1.8, 1.8, 3.78, draw = Street.pillar},
    bin = {0.59, 0.59, 1.04, brittle = 35, draw = Street.bin},
    guide = {0.284, 0.284, 3.4, brittle = 40, board = true, draw = Street.guide, sign = {2.78, 0.09, 0.19}},
    chalk = {0.83, 0.69, 1.32, brittle = 8, draw = Street.chalk, sign = {1.073, 0.217, 0.109}},
    cycles = {2.42, 1.8, 1.11, brittle = 70, draw = Cycles.rack},
    bike = {1.78, 0.56, 1.11, brittle = 18, draw = Cycles.single},
    ice = {1.95, 0.72, 1.02, brittle = 60, draw = Harbour.cargo},
    freight = {1.95, 0.72, 1.14, brittle = 60, draw = Harbour.cargo},
    piles = {6, 0.42, 1.38, draw = Harbour.piles},
    fountain = {4.89, 4.89, 2.71, draw = Fountain.draw, water = Fountain.water,
        light = {1.36, 1.08, 4}},
    anchor = {3.68, 1.92, 3.78, draw = Harbour.anchor},
    shelter = {draw = Harbour.shelter, seat = 0.56, form = "bench",
        parts = {{3.47, 0.814, 1.05, z = -0.05}, {3.47, 0.148, 2.84, z = 0.431}},
        sign = {2.454, -0.212, 0.263}, light = {2.563, -0.746, 4.7, 0xffdda4, 0.72}},
    fish = {3.78, 1.04, 1.23, draw = require("games.linden.scenery.city.fish")},
    kiosk = kiosk, fishbar = kiosk, popcorn = kiosk,
}
require("games.linden.places.summer.plan").define(fixtures)
return fixtures
