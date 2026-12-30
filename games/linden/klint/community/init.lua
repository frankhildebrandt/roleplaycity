local Frame = require("games.linden.scenery.city.frame")
local Build = require("games.linden.klint.community.build")
local Shell = require("games.linden.klint.community.shell")
local rooms = require("games.linden.klint.community.rooms")
local Community = {}
local horizon = {x=0,z=0}
local sites = {
    Build.new(1,"35 East Cut Avenue",533,11869,12,25,require("games.linden.klint.community.church")),
    Build.new(2,"31 Civic Avenue",917,11965,13,25,require("games.linden.klint.community.mosque")),
    Build.new(3,"15 Blackwater Boulevard",571,12061,12,24,require("games.linden.klint.community.synagogue")),
    Build.new(4,"19 Chain Street",475,11773,8,18,require("games.linden.klint.community.bridal")),
    Build.new(5,"21 Chain Street",533,11773,7,16,require("games.linden.klint.community.jeweller")),
    Build.new(6,"25 Chain Street",629,11773,11,26,require("games.linden.klint.community.lingerie")),
    Build.new(7,"15 Chain Street",245,11773,7,18,require("games.linden.klint.community.leather")),
}
local byAddress = {}
local stores = {}
for _,store in ipairs(require("games.linden.klint.community.stores")) do stores[store.origin.x] = store end
for _,site in ipairs(sites) do
    byAddress[site.address] = site
    site.store = site.design.shop and stores[site.x]
    Shell.fit(site)
    rooms(site)
    site.design.fit(site)
end

function Community.replace(b)
    local site = byAddress[b.address]
    if site and b.x==site.x and b.facing==1 and b.z+b.d/2==site.z then
        b.community = site
        return true
    end
end

function Community.install(objects)
    for _,site in ipairs(sites) do site:install(objects) end
end

-- Each plot lies wholly within its owning 48 m tile.
function Community.populate(cell)
    for _,b in ipairs(cell.houses) do
        local site = b.community
        if site then
            cell.community = site
            cell.communityBlock = b
            Shell.envelope(cell,b,site)
            for _,box in ipairs(site.solids) do table.insert(cell.solids,box) end
            for _,seat in ipairs(site.seats) do table.insert(cell.seats,seat) end
            if site.store then
                cell.venues = cell.venues or {}
                table.insert(cell.venues,{target=site.store,x=site.x,z=site.z-site.depth/2,rx=site.half,rz=site.depth/2})
            end
        end
    end
end

function Community.draw(g,cell,detail)
    local site = cell.community
    if not site then return end
    local origin = detail==3 and horizon or cell
    local k = Frame.new(g,origin,site,detail)
    Shell.draw(k,cell.communityBlock,site)
    if detail>1 then return end
    for _,box in ipairs(site.boxes) do k:box(unpack(box)) end
    site.design.draw(k,site)
end

function Community.label(fonts,cell)
    if not cell.community then return end
    for _,s in ipairs(cell.community.labels) do
        local font = s.serif and fonts.serif or fonts.bold
        font:sign(unpack(s))
    end
end

-- Rooms without daylight keep their lamps on around the clock.
function Community.lights(renderer,cell,power)
    if not cell.community or power<=0 and not cell.community.design.curtained then return end
    for _,l in ipairs(cell.community.lights) do renderer:light(unpack(l)) end
end

function Community.ground(x,z)
    for _,site in ipairs(sites) do
        if z<=site.z and z>=site.z-site.depth and math.abs(x-site.x)<=site.half then return site.y end
    end
end

return Community
