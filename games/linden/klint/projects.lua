-- Load buildings after the terrain modules they depend on.
local Projects = {}
local buildings = {}
local Flint = require("games.linden.klint.breakers.flint.site")

local function first(method,...)
    for _,building in ipairs(buildings) do
        local fn = building[method]
        if fn then
            local value = fn(...)
            if value~=nil then return value end
        end
    end
end

function Projects.height(n,x,z)
    return Flint.height(n,x,z) or first("height",n,x,z)
end

function Projects.ground(x,z)
    return Flint.ground(x,z) or first("ground",x,z)
end

function Projects.advance(p,z,x)
    return Flint.advance(p,z,x) or first("advance",p,z,x)
end

function Projects.load()
    if Projects.loaded then return end
    Projects.loaded = true
    for _,name in ipairs({
        "homes","hospital","civic","community","salons","hospitality","hotels","motors","parking","clubs","gateway","beach","tides","breakers.estate.garden","breakers.plots","hospital.oncall","saltlight",
    }) do
        buildings[#buildings+1] = require("games.linden.klint."..name)
    end
end

for _,method in ipairs({"install","populate","storey","draw","label","lights","slabs"}) do
    Projects[method] = function(...)
        for _,building in ipairs(buildings) do
            local fn = building[method]
            if fn then fn(...) end
        end
    end
end

function Projects.claim(b)
    if b.rebuilt then return true end
    for _,building in ipairs(buildings) do
        if building.fit then building.fit(b) end
    end
    for _,building in ipairs(buildings) do
        if building.replace and building.replace(b) then
            assert(not b.rebuilt and not b.store and not b.interior,b.address or b.x)
            b.rebuilt = true
        end
    end
    return b.rebuilt
end

return Projects
