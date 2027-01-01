local Fine = require("games.linden.klint.fine")
local Sites = require("games.linden.klint.clubs.sites")
local Shell = require("games.linden.klint.clubs.shell")
local Front = require("games.linden.klint.clubs.front")
local Threshold = require("games.linden.klint.clubs.threshold")
local Backrooms = require("games.linden.klint.clubs.backrooms")
local Frame = require("games.linden.scenery.city.frame")
local Venue = require("games.linden.klint.hospitality.front")
local Structure = require("games.linden.klint.hospitality.structure")
local Interior = require("games.linden.klint.hospitality.interior")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local rooms = require("games.linden.placements.shop_rooms")
local designs = {
    rubyrooms=require("games.linden.klint.clubs.ruby"),
    aftercut=require("games.linden.klint.clubs.aftercut"),
    velvetfinch=require("games.linden.klint.clubs.finch"),
}
local Clubs = {sites=Sites}

-- Only claim the three unoccupied ground floors at their surveyed thresholds.
function Clubs.replace(b)
    local site = Sites[b.address]
    if not site then return end
    assert(not (b.rebuilt or b.store or b.shop or b.homes or b.levels or b.frontage.brand),b.address)
    assert(b.facing==1 and b.z+b.d/2==site.origin.z,b.address)
    assert(math.abs(b.x-site.origin.x)+7<b.w/2 and b.d>Shell.back(site),b.address)
    b.club = site
    return true
end

function Clubs.install(objects)
    for _,p in ipairs(Sites) do
        Structure.entrance(objects,p.origin,Threshold.track,Threshold.base,p.glass)
        local site = objects:group(p.origin)
        designs[p.id].furnish(site)
        require("games.linden.klint.clubs.crew").stand(objects,p)
        rooms(site,nil,Shell.seam(p),true,true)
    end
end

-- All three buildings fit inside their own tile. Ruby shares its tile with Lowell.
function Clubs.populate(cell)
    for _,b in ipairs(cell.houses) do
        if b.club then
            cell.clubHouse = b
            Shell.fit(cell,b,designs[b.club.id])
        end
    end
end

local ruby = Sites["7 East Cut Avenue"].origin
function Clubs.ground(x,z) return designs.rubyrooms.ground(x-ruby.x,z-ruby.z) end

function Clubs.draw(g,cell,detail)
    local b = cell.clubHouse
    if not b then return end
    local first = Shell.block(g,cell,Fine(cell,b),detail)
    if detail>2 then return end
    local p = b.club
    local k = Frame.new(g,cell,p.origin,detail)
    Front.draw(k,p)
    if detail==2 then
        Venue.backdrop(k)
    else
        Shell.room(k,p)
        designs[p.id].draw(k,p)
        Backrooms.draw(k,p,Shell.seam(p))
    end
    g:wallUV(first,b.x-cell.x,b.y,b.z-cell.z,b.w,b.d)
end

function Clubs.label(fonts,cell)
    if cell.clubHouse then Front.label(fonts,cell.clubHouse.club) end
end

-- The shaded halls stay lit at noon. Ruby Alley's own circuit lights both ends of its passage.
function Clubs.lights(renderer,cell,power)
    if not cell.clubHouse then return end
    local p = cell.clubHouse.club
    local lamp = Interior.lamp(renderer,p.origin,Shell.seam(p))
    designs[p.id].lights(lamp)
    Rooms.fixtures(lamp,Shell.seam(p),Backrooms.tint(p))
    if power>0 and p.id~="rubyrooms" then
        lamp(0,2.52,1.58,5.6,p.light,1.68*power)
    end
end

return Clubs
