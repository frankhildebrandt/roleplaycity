local Harbour = require("games.linden.klint.harbour")
local Profile = require("games.linden.klint.lanes.profile")
local Plan = {
    bounds = {left = -540, right = 1356, top = 11390, bottom = 13420},
    blocks = {}, bridges = {},
    stops = {}, districts = {}, buildings = {}, sights = {}, leisure = {},
    expressways = {
        {name="Crosscut Expressway", x=402,z=12168},
        {name="Foundry Expressway", x=103,z=11688},
        {name="Eastbank Expressway", x=984,z=12026},
    },
    coasts = Harbour.coasts, lanes = Harbour.lanes, links = Harbour.links,
    shore = require("games.linden.island.outline")(Harbour.coasts),
}

-- Only the later developments use the regular street grid.
local function strip(left, top, right, bottom)
    Plan.blocks[#Plan.blocks+1] = {left=left, top=top, right=right, bottom=bottom}
end

strip(216, 11592, 600, 11688)
strip(120, 11688, 696, 12264)
strip(216, 12264, 600, 12360)
strip(312, 12360, 504, 12456)
strip(-264, 11688, -72, 11880)
strip(-360, 11880, -72, 12168)
strip(888, 11784, 1080, 11976)
strip(888, 11976, 1080, 12264)

local function bridge(name, x, z, kind)
    Plan.bridges[#Plan.bridges + 1] = {name = name, x = x, z = z, kind = kind}
end
bridge("Chain Street Bridge", 24, 11784, "cable")
bridge("Blackwater Arch", 24, 12072, "arch")
bridge("East Cut Bridge", 792, 11880, "truss")
bridge("Pilot Bridge", 792, 12264, "cable")

-- The map lists each stop in one category. Street furniture keeps clear of all of them.
local function add(category, target)
    category[#category + 1] = target
    Plan.stops[#Plan.stops + 1] = target
end

local function stop(category, id, name, description, x, z, yaw)
    add(category, {id = id, name = name, description = description, x = x, z = z, yaw = yaw or 0})
end
stop(Plan.districts, "klint", "Mist Wharf", "Fähre zum Südhafen", 408, 11530, math.pi)
stop(Plan.districts, "klintschiefer", "Slate Row", "Mietskasernen am Westarm", -192, 11793, math.pi / 2)
stop(Plan.districts, "klintwalze", "Cinder Works", "Stahlwerk und Verladekräne", -168, 12072, -math.pi / 2)
stop(Plan.sights, "klintrabe", "Ravenmere Park", "Reservoir, Allee und Ballplatz", 408, 12004)
stop(Plan.buildings, "klintkcpd", "KCPD", "Klint City Police Department", 629, 11984.1, math.pi)
stop(Plan.districts, "klintseide", "Gilt Terrace", "Stadthäuser am Park", 512, 11948)
stop(Plan.districts, "klintdruck", "Press Lane", "Ateliers und alte Setzereien", 240, 11889, math.pi)
stop(Plan.districts, "klintzinne", "Crown Point", "Börse und Bankentürme", 408, 12360, 0)
stop(Plan.districts, "klintschlacke", "Ashbank", "Wohnblöcke am Ostbecken", 984, 11880, math.pi)
stop(Plan.districts, "klintband", "Spindle Yard", "Werkstätten und Künstlerhöfe", 984, 12168, math.pi / 2)

stop(Plan.districts, "klintironhook", "Ironhook", "Alte Werften und Hafengassen", -131, 12710)
stop(Plan.districts, "klintbreakers", "The Breakers", "Villen und Apartments am Sund", 833, 12763)

stop(Plan.sights, "klintcrownwalk", "Crown Walk", "Aussichtsweg über dem Sund", 735, 12584.3, 0.98)
stop(Plan.leisure, "klintruby", "Ruby Alley", "Rotlichtbezirk von Slate Row", -233, 11872)

local beach = require("games.linden.klint.beach.site")
add(Plan.leisure, beach)
add(Plan.leisure, require("games.linden.klint.tides.site"))

stop(Plan.buildings, "klintfoghorn", "Foghorn Sound", "Tonstudio und Ateliers über dem Park", 342.4, 12182.2, math.pi)
stop(Plan.buildings, "klintdredgeline", "Dredgeline", "Tonstudio und Ateliers am Ostbecken", 915.2, 11888, math.pi)

stop(Plan.districts, "klintfield", "Ironhook Field", "Vorplatz am Terminal · Pakete austragen", 84, 13045, math.pi)

stop(Plan.districts, "klintcentral", "Klint Central", "ZOB am Ravenmere Park", 264, 12049)
stop(Plan.districts, "klintdepot", "Eastbank Depot", "Busbetriebshof in Spindle Yard", 1032, 12088, math.pi)

for _, site in ipairs(require("games.linden.klint.stores")) do
    add(Plan.buildings, site)
end
for _, site in ipairs(require("games.linden.klint.community.stores")) do
    add(Plan.buildings, site)
end
for _, site in ipairs(require("games.linden.klint.gateway.stores")) do
    add(Plan.buildings, site)
end
for _, site in ipairs(require("games.linden.klint.clubs.venues")) do
    add(Plan.leisure, site)
end

stop(Plan.buildings, "klintoldhall", "Old Town Hall", "Support und Projektleitung", 667, 12081.6, math.pi)

function Plan.district(x, z)
    if x < 300 and z >= 13032 then return "Ironhook Field", "quay" end
    if z > 12500 then
        if x < 408 then return "Ironhook", "quay" end
        return "The Breakers", "residential"
    elseif x < 24 then
        if z < 11880 then return "Slate Row", "tenement" end
        return "Cinder Works", "mill"
    elseif x > 792 then
        if z < 11976 then return "Ashbank", "estate" end
        return "Spindle Yard", "loft"
    elseif z < 11688 then return "Mist Wharf", "quay"
    elseif z > 12168 then return "Crown Point", "finance"
    elseif x < 312 then return "Press Lane", "loft"
    elseif x > 504 or z < 11784 then return "Gilt Terrace", "luxury" end
    return "Ravenmere Park", "park"
end

function Plan.block(x, z)
    for _, b in ipairs(Plan.blocks) do
        if x > b.left and x < b.right and z > b.top and z < b.bottom then return b end
    end
end

function Plan.quadrant(x,z)
    return (x-408)%96==24 and -1 or 1, (z-11784)%96==24 and -1 or 1
end

function Plan.transitLot(x,z)
    if math.abs(x-264)==24 and math.abs(z-12024)==24 then return "station" end
    if math.abs(x-1032)==24 and math.abs(z-12120)==24 then return "depot" end
end

function Plan.freightLot(x,z)
    return x<=-288 and z>=11904 and z<=12048
end

function Plan.deck(x, z)
    for _, link in ipairs(Plan.links) do
        local a, b = link.a, link.b
        local dx, dz = b.x-a.x, b.z-a.z
        local t = math.max(0,math.min(1,((x-a.x)*dx+(z-a.z)*dz)/(dx*dx+dz*dz)))
        if (x-a.x-t*dx)^2+(z-a.z-t*dz)^2 <= 7.5^2 then return link end
    end
    for _, bridge in ipairs(Plan.bridges) do
        if math.abs(x-bridge.x) <= 82 and math.abs(z-bridge.z) <= Profile.road+2 then return bridge end
    end
end

return Plan
