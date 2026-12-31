local Frame = require("games.linden.scenery.city.frame")
local frontage = require("games.linden.klint.nightlife.frontage")
local passage = require("games.linden.klint.nightlife.passage")
local Nightlife = {}

local tenants = {
    [-244] = {name="Lowell Bar",       mark="glass", font="serif", color=0x32322a, ink=0xe6b77c, light=0xff8942},
    [-226] = require("games.linden.klint.clubs.sites")["7 East Cut Avenue"].brand,
    [-206] = {name="The Revue",        mark="fan",   font="bold",  color=0x27232a, ink=0xe9bf91, light=0xeb3642},
    [-195] = {name="Brass Pole Club",  mark="pole",  font="bold",  color=0x33262b, ink=0xdfad66, light=0xe24734},
}
local booths = {name="Harlan Peep Show", mark="eye", font="bold", paint=0x382629, ink=0xea8f79, light=0xe72e25}

-- Use the ground floor only. Leave the two-metre gaps and kerbside furniture clear.
function Nightlife.populate(cell)
    if cell.z ~= 11856 or (cell.x ~= -240 and cell.x ~= -192) then return end
    cell.nightlife = {}
    for _, b in ipairs(cell.houses) do
        local venue = tenants[b.x]
        if venue and not b.shop and (not b.rebuilt or b.club) then
            local site = {
                x=b.x, y=0, z=b.z+b.d/2, yaw=0, rear=b.z-b.d/2, venue=venue,
                booths=b.x == -226 and booths or nil, club=b.club,
            }
            cell.nightlife[#cell.nightlife+1] = site
            if not b.club then
                cell.solids[#cell.solids+1] = {
                    x=b.x, y=0, z=site.z+0.22, w=10.4, h=3.8, d=0.44, volume=true,
                }
            end
            if site.booths then
                cell.solids[#cell.solids+1] = {
                    x=b.x, y=0, z=site.rear-0.18, w=6.9, h=3.4, d=0.36, volume=true,
                }
            end
        end
    end
end

function Nightlife.draw(g,cell,detail)
    if not cell.nightlife or detail == 3 then return end
    for _, site in ipairs(cell.nightlife) do
        local k = Frame.new(g,cell,site,detail)
        frontage(k,site.venue,site.club)
        passage(k:at(0,0,site.rear-site.z,180),site)
    end
end

local function sign(fonts,v,x,y,z,yaw,w)
    local f = fonts[v.font]
    local size = math.min(0.52,w/f:width(v.name,1,0.07))
    f:sign(v.name,x,y,z,size,yaw,v.ink,0.07,3)
end

function Nightlife.label(fonts,cell)
    if not cell.nightlife then return end
    for _, site in ipairs(cell.nightlife) do
        sign(fonts,site.venue,site.x,3.22,site.z+1.58,0,5.1)
        if site.booths then sign(fonts,site.booths,site.x,2.95,site.rear-0.78,math.pi,5.6) end
    end
end

function Nightlife.lights(renderer,cell,power)
    if not cell.nightlife or power <= 0 then return end
    for _, site in ipairs(cell.nightlife) do
        local v = site.venue
        for s = -1,1,2 do
            renderer:light(site.x+s*2.35,2.1,site.z+1.28,5.8,v.light,power*1.86,true)
        end
        local c = site.booths and site.booths.light or v.light
        renderer:light(site.x,2.18,site.rear-1.11,5.4,c,power*(site.booths and 2.4 or 1.26),true)
    end
end

return Nightlife
