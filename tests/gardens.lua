local Game = require("games.linden")
local world = require("engine.world").new(Game.layout)
-- Nobody rents a garage here, so all of them stand open.
require("games.linden.tenancy.boxes").each(function(unit) world.open[unit.door] = true end)
local Gardens = require("games.linden.island.gardens")
local clear = require("tests.gardens.clearance")
local drive = require("tests.gardens.driving")
local counts = {open = 0, space = 0, shut = 0}
local cars = arg[3] == "fleet" and {1, 2, 3, 4, 5, 6, 7, 10, 11} or {1, 6}
local runs, kerbs, rows, driveGates, town = 0, 0, 0, 0, 0
local styles = {}

for _, site in ipairs(Gardens.sites) do
    local ok, err = pcall(clear, world, site)
    if not ok then error(("%s at %g, %g: %s"):format(site.kind,site.x,site.z,err)) end
    counts[site.kind] = (counts[site.kind] or 0)+1
    if site.kind == "tree" and math.abs(site.x) < 260 and math.abs(site.z) < 260 then town = town+1 end
    if site.kind == "gate" and site.wing > 2 then driveGates = driveGates+1 end
    if site.row then
        local row = site.row
        styles[row.style] = true
        for _, bay in ipairs(row.bays) do counts[bay] = counts[bay]+1 end
        if row.kerb then kerbs = kerbs+1 end
        if row.roofed > 1 then rows = rows+1 end
        runs = runs+drive(world,site,cars)
    end
end

local doors, junctions = require("tests.gardens.access")(world,Gardens.sites)
assert(doors >= 1600 and junctions >= 80 and counts.tree >= 180 and town >= 100)
assert(counts.gate >= 120 and driveGates >= 5 and counts.hedge >= 110 and counts.roses >= 80)
assert(counts.rail >= 40 and counts.fence >= 60 and counts.wall >= 85 and counts.bed >= 30)
assert(styles.timber and styles.brick and styles.render and rows >= 5 and kerbs >= 10)
assert(counts.open >= 30 and counts.space >= 8 and counts.shut >= 5)
assert(runs == (counts.open+counts.space)*#cars*2)
print(("%d sites, %d trees (%d in town), %d gates (%d for cars), %d doors, %d junctions"):format(
    #Gardens.sites,counts.tree,town,counts.gate,driveGates,doors,junctions))
print(("%d locations (%d rows), %d open / %d shut / %d spaces, %d lowered kerbs, %d driving runs"):format(
    counts.garage,rows,counts.open,counts.shut,counts.space,kerbs,runs))
require("tests.gardens.geometry")(world,Gardens.sites)
