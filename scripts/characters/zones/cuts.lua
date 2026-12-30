local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Library = require("scripts.characters.zones.library")

-- Dress a figure without a renderer and note the cloth meshes that every cut brings along.
local function stage(run)
    local rig, surface = rawget(_G, "Rig"), rawget(_G, "Surface")
    local maps = rawget(_G, "SheerMap")
    local sheet = {patterns = function() end}
    SheerMap = {new = function() return {add = function() end} end}
    Rig = {new = function(path)
        local names
        local function has(_, name)
            if not names then
                local library = Library.open(path)
                names = library.names
                library.file:close()
            end
            return names[name] ~= nil
        end
        local function part(_, name)
            return {path = path, name = name, hangs = function() return false end}
        end
        return {has = has, part = part, pose = function() end}
    end}
    Surface = {new = function() return sheet end}
    local loaded = {}
    for name in pairs(package.loaded) do
        if name:find("^games%.linden%.character%.") then loaded[name], package.loaded[name] = package.loaded[name], nil end
    end
    local result = run(require("games.linden.character.wardrobe"))
    for name in pairs(package.loaded) do
        if name:find("^games%.linden%.character%.") then package.loaded[name] = nil end
    end
    for name, module in pairs(loaded) do package.loaded[name] = module end
    Rig, Surface, SheerMap = rig, surface, maps
    return result
end

local function bare(body)
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.lower, look.socks, look.shoes = body, 8, 8, 5, 4, 4
    return look
end

local function cloths(Wardrobe, look)
    local _, parts = Wardrobe.fit(look)
    local found = {}
    for _, part in ipairs(parts) do
        if part.kind == 15 then found[part.mesh.path .. " " .. part.mesh.name] = part.mesh end
    end
    return found
end

-- Return {slot = {cut = {mesh, ...}}} over both bodies. Underwear shown below a cut is not part of it.
return function()
    return stage(function(Wardrobe)
        local cuts = {}
        for _, slot in ipairs(Finish.slots) do
            local key = slot[1]
            cuts[key] = {}
            for body = 1, 2 do
                local plain = cloths(Wardrobe, bare(body))
                for cut = 1, Look.limits[key] do
                    if not Kinds.free(Kinds.byField[key], cut) then
                        local look, meshes = bare(body), cuts[key][cut] or {}
                        -- The fallback vest hides loose trim on briefs.
                        if key == "briefs" then look.bra = 17 end
                        look[key], cuts[key][cut] = cut, meshes
                        for name, mesh in pairs(cloths(Wardrobe, look)) do
                            if not plain[name] then meshes[#meshes + 1] = mesh end
                        end
                    end
                end
            end
        end
        return cuts
    end)
end
