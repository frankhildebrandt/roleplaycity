local Props = require("games.linden.scenery.props")
local Beach = require("games.linden.scenery.coast.beach")
local Furniture = require("games.linden.scenery.city.furniture")
local C = require("games.linden.scenery.traces.palette")
local Terrace = {}
local chairs = {0x26645d, 0x9e3b2e, 0x37657e, 0xca883e}

function Terrace.bench(k)
    Furniture.bench(k, 0, 0, k.detail)
    if k.y > 0 then
        for s = -1, 1, 2 do k:box(s,-0.018,0, 0.153,0.109,0.746,C.iron) end
    end
end

-- The tabletop and chairs share their animation anchors with the cafés on the quay.
function Terrace.cafe(k, item)
    local paint = chairs[item.seed%#chairs + 1]
    if item.kind == "shade" then
        local shade = k:at(0,0,-0.35)
        shade.timber = C.oak
        Beach.parasol(shade, {color = paint})
    end
    if k.detail == 0 then
        return Props.table(k, 0, 0, paint)
    end
    k:post(0,0,0, 0.098,0.8,C.coal)
    k:post(0,0.78,0, 0.54,0.074,C.wood,0.54,7)
    for s = -1, 1, 2 do
        k:bevel(s*0.86,0.44,0, 0.54,0.14,0.54,paint,0.021)
        k:bevel(s*1.06,0.47,0, 0.072,0.94,0.51,paint,0.019)
    end
end

return Terrace
