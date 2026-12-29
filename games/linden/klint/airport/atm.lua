local cabinet = require("games.linden.scenery.terminal").cabinet
local ATM = {id="atmironhook",name="Inselbank · Ironhook Field",label="Neben Rook Market",
             bank=true,stock={},x=92.4,z=13097.04}

local function draw(k)
    cabinet(function(...) k:box(...) end,k.detail)
end

function ATM.install(site)
    local z = ATM.z - 13056 + 0.46
    site.part(draw,ATM.x,z,180)
    site.solid(ATM.x,z,0.96,0.76,2.12)
    site.sign("INSELBANK",ATM.x,1.82,z-0.31,180,0.128,0xffebc7)
    site.light(ATM.x,2.16,z-0.55,2.7,0xbfeae1,0.79)
end

return ATM
