local body = require("games.linden.vehicles.convertibles.body")
local cabin = require("games.linden.vehicles.convertibles.cabin")
local distant = require("games.linden.vehicles.convertibles.distant")
local roof = require("games.linden.vehicles.convertibles.roof")

local function convertible(model)
    local spec = model.spec

    function spec.build(g, level, paint, accent)
        paint, accent = paint or spec.paint, accent or spec.accent
        if level == 2 then return distant(g, model, paint) end
        body(g, model, level, paint, accent)
        cabin(g, model, level, paint, accent)
        model.trim(g, level, accent)
    end

    spec.roof = roof(model)
    spec.decal = model.decal
    return spec
end

return {
    roadster = convertible(require("games.linden.vehicles.convertibles.roadster")),
    cabrio = convertible(require("games.linden.vehicles.convertibles.cabrio")),
}
