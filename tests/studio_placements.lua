-- Send installed offsets and procedural worktops to studio_contacts.py without a renderer.
package.path = "./?/init.lua;" .. package.path
local Game = require("games.linden")
local Community = require("games.linden.klint.community")
local Vesper = require("games.linden.klint.hotels.sites")[3]
local world = require("engine.world").new(Game.layout)
local objects, deck = world.objects, "moewenhof_plattenspieler"

-- Both interior detail levels include the Herons shelf and the glass showcase.
local function worktop(p, cell, detail)
    local function skip() return 0 end
    local sample = setmetatable({}, {__index = function() return skip end})
    local top, plate
    function sample:box(x, y, z, w, h, d, colour, yaw)
        local u, v = p.x-cell.x-x, p.z-cell.z-z
        if math.abs(u) > w/2 or math.abs(v) > d/2 or y > p.y then return end
        if not top or y+h/2 > top then
            assert(yaw == 0)
            top, plate = y+h/2, {u, v, p.yaw, w, d}
        end
    end
    Community.draw(sample, cell, detail)
    assert(top, cell.community.address)
    print(deck, cell.community.address, p.y-top, unpack(plate))
end

-- Transform each device into the frame of the furniture beneath it.
local function furniture(p, items, model)
    for _,q in ipairs(items) do
        local x, z = p.x-q.x, p.z-q.z
        if q.shape.id == model and x*x+z*z < 0.25 then
            assert(p.fixed and p.scale == 1 and q.scale == 1)
            print(p.shape.id, model, p.y-q.y, x*q.c-z*q.s, x*q.s+z*q.c, p.yaw-q.yaw)
        end
    end
end

for _, p in ipairs(objects.all) do
    if p.shape.id == deck then
        local cell = world.grid:at(p.x, p.z)
        if cell.community then
            assert(p.fixed and p.scale == 1)
            for detail = 0, 1 do worktop(p, cell, detail) end
        end
    elseif p.fixed and p.shape.id == "speicher_laptop" then
        furniture(p, objects.all, "polizei_schreibtisch")
    end
end
local rooms = objects.hotels[Vesper].items
for _, p in ipairs(rooms) do
    if p.shape.id == deck then furniture(p, rooms, "moewenhof_kommode") end
end
