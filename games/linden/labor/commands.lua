local Recipe = require("engine.packages.recipe")
local Local = require("engine.packages.local_source")
local Site = require("games.linden.packages.site")
local Selection = require("games.linden.labor.selection")
local Commands = {}

local function location(a, world)
    assert(type(a) == "table" and type(a.x) == "number" and type(a.z) == "number"
        and math.abs(a.x) < world.grid.edge and math.abs(a.z) < world.grid.edge
        and math.abs(a.lift or 0) <= 5000 and math.abs(a.yaw or 0) <= 360000, "Ungültiger Standort")
    return {x=a.x, z=a.z, lift=a.lift or 0, yaw=(a.yaw or 0)%360}
end

function Commands.anchor(lab, where, root, id, world, me, camera)
    if where == "keep" then
        if lab.program and lab.program.id == id then return lab.program.anchor end
        where = "ahead"
    end
    if where == "file" then
        local value, err = Local.try(Local.read, root .. "/place.lua")
        return location(assert(value, err), world)
    end
    local text, reason = Site.anchor(world, me, camera, where)
    local x, z, yaw, lift = assert(text, reason):match("^(%S+) (%S+) (%S+) (%S+)$")
    return location({x=tonumber(x), z=tonumber(z), yaw=tonumber(yaw), lift=tonumber(lift)}, world)
end

-- The mailbox carries identifiers only. Files are immutable snapshots of the local checkout.
function Commands.run(lab, world, me, camera, command, root)
    local radius = tonumber(command:match("^near (%d+)$"))
    if radius and radius >= 1 and radius <= 128 then return Selection.list(world, me, radius) end
    local id = command:match("^model ([a-z][a-z0-9_]*)$")
    if id and #id <= 96 then
        local ok, err = lab:model(root, id, world, me)
        if not ok then return nil, err end
        if not lab.program or lab.program.solo then
            local anchor = lab.program and lab.program.anchor or Commands.anchor(lab, "ahead", root, id, world, me, camera)
            lab.program = {id=id, anchor=anchor, solo=true, state={}, elapsed=0,
                           tick=function(ctx) ctx.prop("probe", id) end}
            lab:step(world, me, 0)
        end
        return ok
    end
    local name, where, mode = command:match("^load (%w[%w_]*) (%a+) ([01])$")
    if Recipe.identifier(name) then
        local anchor = Commands.anchor(lab, where, root, name, world, me, camera)
        return lab:reload(root .. "/labor.lua", name, anchor, world, me, mode == "1")
    end
    local save = command:match("^save ([a-z][a-z0-9_]*)$")
    if save then
        local p = lab.program
        if not p or not p.seen or p.id ~= save or lab.failure or p.solo then
            return nil, "Erst eine funktionierende Probe vor Ort ansehen"
        end
        if Local.text(root .. "/labor.lua") ~= p.source then return nil, "Skript geändert. Erneut testen." end
        local a = p.anchor
        return ("%.3f %.3f %.2f %.3f"):format(a.x, a.z, a.yaw, a.lift)
    end
    local event, value = command:match("^event ([a-z][a-z0-9_]*) (.*)$")
    if event and #event <= 32 and #value <= 256 and not value:find("%c") then
        local ok, err = lab:step(world, me, 0, event, value)
        if not ok then return nil, err end
        return lab:status()
    end
    return nil, "Unbekannter Laborbefehl"
end

return Commands
