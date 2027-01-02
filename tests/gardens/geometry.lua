local Mesh = require("tests.nature_mesh")
local Trees = require("games.linden.scenery.nature.trees")
local Species = require("games.linden.scenery.nature.species")
local GardenArt = require("games.linden.scenery.gardens")
local Model = require("games.linden.scenery.nature.model")
local abs = math.abs

-- Include wind and all three silhouettes when checking the space in front of windows and roofs.
local function crown(world, site)
    local reach = 0
    for detail = 0, 2 do
        local mesh = Mesh.new()
        Trees.broadleaf(mesh, 0,0,0, site, detail)
        local root = assert(mesh.roots[1])
        assert(root.crown >= 2.1 and root.key == site.variant+1+detail*64)
        reach = math.max(reach, root.radius+root.h*root.flex*0.028)
    end
    local x, z = site.x, site.z
    world:solids(x-reach,z-reach,x+reach,z+reach, function(box)
        if box.kind or (box.garden and box.garden.row) then
            assert(abs(x-box.x) >= reach+box.w/2 or abs(z-box.z) >= reach+box.d/2,
                ("Crown against building at %g, %g"):format(x,z))
        end
    end)
    for _, v in ipairs(world.objects.venues) do
        assert(abs(x-v.x) >= reach+v.rx or abs(z-v.z) >= reach+v.rz, v.target.id)
    end
end

local function draw(cells, detail)
    local count, peak = 0, 0
    for _, cell in ipairs(cells) do
        local g = Geometry.new()
        GardenArt.draw(g, cell, detail)
        assert(g:triangles() > 0)
        count = count+g:triangles()
        peak = math.max(peak,g:triangles())
    end
    return count, peak
end

-- Alternate the exact same near-view rebuilds, turning off just the six shoot prototypes.
local function compare(cells, expected)
    local original = Model.draw
    local trials = {{}, {}}
    for i = 1, 18 do
        local mode = (i+math.floor((i-1)/2))%2+1
        Model.draw = function(g, x,y,z, h,flex,key, ...)
            if mode == 1 and key%64 >= 31 and key%64 <= 32 then key = 0 end
            return original(g,x,y,z,h,flex,key,...)
        end
        collectgarbage()
        local start = os.clock()
        local total = draw(cells, 0)
        local elapsed = (os.clock()-start)*1000
        Model.draw = original
        assert(total == expected)
        table.insert(trials[mode], elapsed)
    end
    table.sort(trials[1])
    table.sort(trials[2])
    print(("Near-view CPU, without / with cached shoots: %.2f / %.2f ms"):format(trials[1][5],trials[2][5]))
end

return function(world, sites)
    for variant in pairs(Species.forms.broadleaf) do assert(variant < 30 or variant + 131 > 160, "Plant keys of the shoots in use") end
    local cells, seen, owners = {}, {}, {}
    for _, site in ipairs(sites) do
        local cell = world.grid:at(site.x, site.z)
        assert(cell.gardens and not cell.quay)
        if not seen[cell] then
            seen[cell] = true
            cells[#cells+1] = cell
            for _, item in ipairs(cell.gardens) do
                assert(not owners[item], "Duplicate rendered feature")
                owners[item] = cell
            end
        end
        assert(owners[site] == cell, "Missing garden tile")
        if site.kind == "tree" then crown(world,site) end
    end
    local totals, peaks = {}, {}
    for i = 1, 3 do
        totals[i], peaks[i] = draw(cells, i-1)
        assert(totals[i] < ({525000,245000,75000})[i])
        assert(peaks[i] < ({21500,12000,3800})[i])
    end
    print(("%d garden tiles, triangles %s, peak per tile %s"):format(
        #cells,table.concat(totals," / "),table.concat(peaks," / ")))
    if arg[3] == "cost" then compare(cells,totals[1]) end
end
