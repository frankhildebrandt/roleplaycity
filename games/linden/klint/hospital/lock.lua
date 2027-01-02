local Site = require("games.linden.klint.hospital.site")
local Safety = require("games.linden.klint.fitout.safety")
local doorway = require("games.linden.klint.hospital.doorway")
local wall = require("games.linden.klint.hospital.partition")
local Lock = {}
local dark,white = 0x1b2326,0xe6e6de

-- Card reader with a red light. Local +Z faces whoever wants to pass.
local function reader(k)
    k:box(0,1.16,0.015,0.1,0.17,0.03,dark)
    k:box(0,1.22,0.032,0.06,0.014,0.006,0x01ff4b3a)
    if k.detail>0 then return end
    k:box(0,1.14,0.032,0.066,0.05,0.004,0x3d484c)
    k:box(0,1.085,0.032,0.07,0.006,0.008,white)
end

Lock.reader = reader

-- A lobby around the exit of a stairwell or the lift. Its only way on is a staff door with a reader on both sides.
local function lobby(b,x,near,far,half,yaw)
    local middle,dir = (near+far)/2,far>near and 1 or -1
    for s=-1,1,2 do wall(b,x+s*half,middle,0.14,math.abs(far-near)+0.14) end
    doorway(b,x,far,2*half,yaw,"Staff only","staff")
    for s=-1,1,2 do b:part(reader,x+s*0.96,0,far+s*dir*0.1,s*dir>0 and 0 or 180) end
    Safety.exit(b,x,2.76,far+dir*0.12,dir>0 and 0 or 180)
    b:box(x,3.9,middle,1.17,0.012,0.56,0x01fff7e6)
    b:light(x,3.4,middle,3.6,0xfff5df,0.8)
end

function Lock.build(b)
    for _,x in ipairs(Site.cores) do lobby(b,x,Site.start-0.1,Site.lock.stairs,Site.width,0) end
    local x = Site.lift.x
    lobby(b,x,Site.lift.z+1.95,Site.lock.lift,Site.lock.half,180)
    for i=0,1 do b:prop("krankenhaus_wartestuhl",x-1.18,28.3+i*0.82,90) end
end

return Lock
