local Kerbside = require("games.linden.klint.furniture.kerbside")
local kerb = require("games.linden.klint.lanes.profile").furniture

local pieces = {
    tenement = {"phone","news","locks","clothing"},
    estate = {"news","clothing","locks","phone"},
    mill = {"phone","locks","news"},
    loft = {"clothing","locks","cafe","news"},
    quay = {"news","phone","cafe","locks"},
    finance = {"planter","news","locks","planter"},
    luxury = {"planter","cafe","locks","news"},
}
local trade = {
    rook="news", fork="cafe", lapel="clothing", stoop="clothing", grain="clothing", bloom="planter", heel="clothing",
    bowl="cafe", cup="cafe", loaf="cafe", wheel="locks", press="news", sheet="news",
}

local function place(cell,b,kind,u,acrossShutter)
    if acrossShutter(b,u,Kerbside.model(kind)[1]) then return end
    local shop = b.store or b.shop
    return Kerbside.place(cell,kind,b.x+u,cell.z+cell.sz*(24-kerb),cell.sz>0 and math.pi or 0,b.seed,shop and shop.color)
end

-- Keep the central doors and loading bays clear, and face the displays towards the pedestrian.
return function(cell,b,acrossShutter)
    if b.levels or b.w < 16 then return end
    local row = pieces[b.style]
    local shop = b.store or b.shop
    local n = math.floor(b.seed/37)
    local kind = shop and trade[shop.mark] or row[n%#row+1]
    local side = b.seed%2==0 and 1 or -1
    local offset = b.w < 20 and 5.84 or math.min(b.w/2-2.65,8.35+n%4)
    if not place(cell,b,kind,side*offset,acrossShutter) then
        place(cell,b,kind,-side*offset,acrossShutter)
    elseif b.w >= 30 and (shop or n%3==0) then
        local other = row[(n+1)%#row+1]
        if other~=kind then place(cell,b,other,-side*offset,acrossShutter) end
    end
end
