-- Working vessels that lie at the quays for good. They belong to the scenery of all stages, so none of them pops up.
local Frame = require("games.linden.scenery.city.frame")
local Quays = require("games.linden.klint.quays")
local Barge = require("games.linden.klint.waterfront.barge")
local Tug = require("games.linden.klint.waterfront.tug")
local Vessels = {sites={
    {x=-384.2,z=11911,turn=90,kind=Barge,load="containers"},
    {x=-384.2,z=12036,turn=90,kind=Barge,load="scrap",seed=3},
    {x=458,z=11515.3,turn=0,kind=Tug},
}}
local horizon = {x=0,z=0}
local abs = math.abs

-- Lines run to the two nearest bollards beyond the middle of either half.
local function moor(site)
    site.lines = {}
    local want = site.kind.length/2-1.6
    for s = -1,1,2 do
        local best, near
        for _,p in ipairs(Quays.sections) do
            if p.moorage and p.moorage.bollard then
                local c,d = math.cos(p.yaw),math.sin(p.yaw)
                local dx,dz = p.x-0.6*d-site.x,p.z-0.6*c-site.z
                local u,v = dx*site.cos-dz*site.sin,dx*site.sin+dz*site.cos
                local gap = abs(u-s*want)
                if v > 0 and v < 14 and (not near or gap < near) then best,near = {x=s*want,u=u,v=v},gap end
            end
        end
        if near and near < 16 then site.lines[#site.lines+1] = best end
    end
end

for _,site in ipairs(Vessels.sites) do
    site.y,site.yaw = 0,math.rad(site.turn)
    site.cos,site.sin = math.cos(site.yaw),math.sin(site.yaw)
    moor(site)
    site.solids = {}
    for i,part in ipairs(site.kind.solids(site)) do
        local u,v,w,d,y,h = unpack(part)
        site.solids[i] = {x=site.x+u*site.cos+v*site.sin,y=y,z=site.z+v*site.cos-u*site.sin,w=w,d=d,h=h,
                          cos=site.cos,sin=site.sin,volume=true}
    end
end

function Vessels.populate(cell)
    for _,site in ipairs(Vessels.sites) do
        for _,box in ipairs(site.solids) do
            local rx,rz = (box.w*abs(box.cos)+box.d*abs(box.sin))/2,(box.w*abs(box.sin)+box.d*abs(box.cos))/2
            if abs(cell.x-box.x) < 24+rx and abs(cell.z-box.z) < 24+rz then cell.solids[#cell.solids+1] = box end
        end
        local x,z = site.x-cell.x,site.z-cell.z
        if x >= -24 and x < 24 and z >= -24 and z < 24 then cell.vessel = site end
    end
end

function Vessels.draw(g,cell,detail)
    local site = cell.vessel
    if site then site.kind.draw(Frame.new(g,detail == 3 and horizon or cell,site,detail),site) end
end

return Vessels
