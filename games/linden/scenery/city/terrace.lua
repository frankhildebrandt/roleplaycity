local Props = require("games.linden.scenery.props")
local Beach = require("games.linden.scenery.coast.beach")
local Seating = require("games.linden.scenery.city.seating")
local Seats = require("games.linden.seats")
local C = require("games.linden.scenery.traces.palette")
local Terrace = {}
local chairs = {0x26645d, 0x9e3b2e, 0x37657e, 0xca883e}

function Terrace.bench(k)
    Seating.bench(k)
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
        return Props.cafe(k,paint)
    end
    k:post(0,0,0, 0.098,0.8,C.coal)
    k:post(0,0.78,0, 0.54,0.074,C.wood,0.54,7)
    for s = -1, 1, 2 do
        Seating.folding(k:at(s*Seats.chairOffset,0,0,s*90),paint)
    end
end

return Terrace
