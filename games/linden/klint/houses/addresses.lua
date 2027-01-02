local avenue = require("games.linden.klint.houses.avenue")
local residential = require("games.linden.klint.houses.residential")
local industrial = require("games.linden.klint.houses.industrial")
local studios = require("games.linden.klint.houses.studios")
local styles = {finance=avenue,luxury=avenue,tenement=residential,estate=residential,
    quay=industrial,mill=industrial,loft=studios}
local Site = require("games.linden.klint.houses.front.site")
local Addresses, plots = {}, {}

-- Grid parcels have integer eastings and half-metre northings.
for _,band in ipairs({11496,11784,12120,12408,12792}) do
    for street,lots in pairs(require("games.linden.klint.houses.plots."..band)) do
        for _,lot in ipairs(lots) do
            local number,x,z,seed = unpack(lot)
            local key = x+z*4096
            assert(not plots[key],street)
            plots[key] = {address=number.." "..street,seed=seed}
        end
    end
end

function Addresses.assign(b)
    Site.mark(b)
    if b.levels or b.shop or b.store then return end
    local lot = plots[b.x+b.z*4096]
    if not lot then return end
    local profile = styles[b.style].profile(b,lot.seed)
    profile.seed = lot.seed
    b.address,b.frontage = lot.address,profile
end

function Addresses.draw(k,b)
    styles[b.style].draw(k,b,b.frontage)
end

function Addresses.label(fonts,b)
    local p,s = b.frontage,b.facing
    local q = p.sign
    if not q then return end
    local font = q.serif and fonts.serif or fonts.bold
    font:sign(p.brand,b.x+s*q.x,b.y+q.y,b.z+s*q.z,q.height,s==1 and 0 or math.pi,q.color,0.036)
end

return Addresses
