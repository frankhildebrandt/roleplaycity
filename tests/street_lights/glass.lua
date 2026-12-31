local City = require("games.linden.scenery.city")
local Buildings = require("games.linden.scenery.buildings")
local Lamps = require("games.linden.scenery.buildings.terrace.lamps")
local interior = require("games.linden.scenery.interior")
local street = require("games.linden.scenery.street")
local Lanes = require("games.linden.klint.lanes")
local posts = {lamp=true, banner=true, lantern=true}
local counters = {festoon=true, shelter=true, kiosk=true, fishbar=true, popcorn=true}

-- Read the glass from the submitted geometry, independently of profile selection and rotation.
local function probe(lights, key)
    local g = {matches = 0, seen = {}}
    function g:glass(x, y, z, color)
        if math.floor(color/0x1000000) ~= 0x18 and color ~= 0x01ffdf8a then return end
        local at = key(self.cell.x+x, self.cell.z+z)
        local lamp = lights[at]
        if not lamp then return end
        assert(not self.seen[at], "More than one fitting at " .. at)
        self.seen[at] = true
        assert(lamp.rgb == color%0x1000000, "Glass colour differs at " .. at)
        assert(y > lamp.y and y-lamp.y < 0.38, "Light outside its fitting at " .. at)
        self.matches = self.matches + 1
    end
    function g:box(x, y, z, w, h, d, color) self:glass(x, y, z, color) end
    function g:oval(x, y, z, w, h, d, sides, color) self:glass(x, y, z, color) end
    function g:tube(x, y, z, u, v, w, r, tip, sides, color)
        self:glass((x+u)/2, (y+v)/2, (z+w)/2, color)
    end
    function g:triangle() end
    function g:joint() end
    function g:sheet() end
    function g:hem() end
    function g:vertexCount() return 0 end
    function g:plant() return true end
    function g:still() end
    return g
end

local function lindenholm(g, cell, detail)
    local expected = 0
    for _, item in ipairs(cell.city or {}) do
        if posts[item.kind] or detail < 2 and counters[item.kind] then
            City.draw(g, {x=cell.x, z=cell.z, city={item}}, detail)
            expected = expected + 1
        end
    end
    if detail < 2 then
        for _, b in ipairs(cell.buildings or {}) do
            if b.kind == "terrace" and b.name then
                Buildings.draw(g, b, detail)
                expected = expected + 1
            end
        end
        if cell.quay then
            street(g, cell, detail)
            for _, shop in ipairs(cell.shops) do Lamps.drawQuay(g, shop, detail) end
            expected = expected + 2 + #cell.shops
        end
    end
    return expected
end

local function klint(g, cell, detail)
    local expected = 0
    Lanes.draw(g, cell, detail)
    for _, p in ipairs(cell.lanes) do
        if p.lamp or p.stop then expected = expected + 1 end
    end
    return expected
end

-- The café has placed models. Its neighbours build the same two rows of pendants in Lua.
local function pendants(world, town, lights, key)
    local g = probe(lights, key)
    for cell in pairs(town) do
        g.cell = cell
        for _, shop in ipairs(cell.shops) do
            if not shop.fitted then interior(g, shop, 0) end
        end
    end
    local fitted = 0
    for _, item in ipairs(world.objects.all) do
        if item.shape.id == "pendelleuchte" then
            local lamp = lights[key(item.x, item.z)]
            assert(lamp and not lamp.open and lamp.rgb == 0xfff6dc)
            assert(item.y > lamp.y and item.y-lamp.y < 0.1)
            fitted = fitted+1
        end
    end
    assert(g.matches == 30 and fitted == 6)
    print("Quay: 30 shop pendants and 6 fitted café lights aligned")
end

return function(world, town, streets, lights, key, glimmers)
    pendants(world, town, lights, key)
    for detail = 0, 2 do
        local g = probe(lights, key)
        local function check(draw, cell)
            g.cell = cell
            local before = g.matches
            local expected = draw(g, cell, detail)
            assert(g.matches-before == expected, ("Missing glass in tile %d/%d, LOD %d"):format(cell.x, cell.z, detail))
        end
        for cell in pairs(town) do check(lindenholm, cell) end
        local localCount = g.matches
        for _, cell in ipairs(streets) do check(klint, cell) end
        assert(localCount > 110 and g.matches-localCount == glimmers and glimmers > 250)
        print(("LOD %d: %d Lindenholm and %d Klint lights aligned with glass"):format(
            detail, localCount, g.matches-localCount))
    end
end
