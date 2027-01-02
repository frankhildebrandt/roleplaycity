-- What eighty years leave on a wall: bricks of another batch, star-shaped anchors, trails of rust and old downpipes.
local M = require("games.linden.scenery.materials")
local Dice = require("games.linden.klint.houses.industrial.dice")
local Masonry = require("games.linden.klint.houses.masonry")
local Surface = require("games.linden.klint.houses.industrial.surface")
local Ageing = {}
local iron,zinc,rust = M.iron+0x33302e,M.iron+0x6d6f69,0x5b3a2c
local masonry = {[M.exterior(M.brick)]=true,[M.salt]=true}

-- Some fields were laid anew, lighter or redder than the rest. Concrete and sheet metal only fade.
function Ageing.batch(color,seed,floor,i)
    local pick = Dice(seed+613,floor,i)
    if masonry[color-color%0x1000000] then
        if pick<0.045 then return M.exterior(M.brick)+0x978673 end
        if pick<0.1 then return M.exterior(M.brick)+0x835f52 end
    end
    return Masonry.shade(color,0.92+0.16*Dice(seed+29,i,floor))
end

local function star(k,s,x,y,z,r)
    for i=0,4 do
        local a = math.pi*(0.5+0.4*i)
        local c,d = math.cos(a),math.sin(a)
        Surface.tip(k,x-d*r*0.36,y+c*r*0.36,z+s*0.05,x+d*r*0.36,y-c*r*0.36,x+c*r,y+d*r,iron,iron)
    end
end

-- The plates of the tie rods sit on the piers at every floor. Some of them bleed.
local function anchors(wall)
    local k,bays = wall.k,wall.bays
    for floor=1,math.min(wall.blank-1,7) do
        for i=1,bays.count-1 do
            local x,y = (i-bays.count/2)*bays.gap,wall:line(floor)
            if (i+floor)%2==0 then
                star(k,wall.s,x,y,wall.out,0.38)
                if Dice(wall.seed+7,floor,i)<0.5 then
                    Surface.tip(k,x-0.09,y-0.1,wall.out+wall.s*0.012,x+0.09,y-0.1,x+0.02,y-1.1-Dice(wall.seed,i,floor),
                        Surface.dye(wall.look.pier,rust),wall.look.pier)
                end
            end
        end
    end
end

-- Water from the ends of the sills draws long dark tongues on the fields below.
local function tongues(wall)
    local bays,z = wall.bays,wall:field()+wall.s*0.01
    for floor=1,math.min(wall.blank-1,6) do
        for i=1,bays.count do
            local pick = Dice(wall.seed+211,floor,i)
            if pick<0.3 and not wall:arched(floor) then
                local x = wall:bay(i)+(pick<0.15 and -1 or 1)*bays.width*0.36
                local top = wall:line(floor+0.5)-bays.height/2-0.14
                local base = wall.look.shutter and Surface.dye(wall.look.field,rust) or Masonry.shade(wall.look.field,0.55)
                Surface.tip(wall.k,x-0.13,top,z,x+0.13,top,x,wall:line(floor-0.5)+bays.height/2+0.1,base,wall.look.field)
            end
        end
    end
end

-- A leader from a hopper below the cornice down to the pavement.
local function leader(wall,scheme)
    local k,s = wall.k,wall.s
    local x,z = wall.half-0.62,wall.out+s*0.07
    k:box(x,(wall.top-0.8)/2,z,0.13,wall.top-0.8,0.13,iron)
    k:box(x,wall.top-0.62,z+s*0.04,0.34,0.4,wall.narrow and 0.13 or 0.26,iron)
    for floor=1,math.min(4,wall.bays.floors),2 do k:box(x,wall:line(floor),z,0.2,0.08,0.18,scheme.frame) end
end

-- A sheet metal flue climbs from a workshop on the ground floor past the eaves.
local function flue(wall)
    local k,s = wall.k,wall.s
    local i = 1+math.floor(Dice(wall.seed+5,1)*(wall.bays.count-1))
    local x,z = (i-wall.bays.count/2)*wall.bays.gap,wall.out+s*0.3
    k:tube(x,4.6,z,x,wall.top+1.5,z,0.21,0.21,6,zinc)
    k:tube(x,4.6,wall.z,x,4.6,z+s*0.19,0.21,0.21,6,zinc)
    k:tube(x,wall.top+1.65,z,x,wall.top+1.9,z,0.34,0.05,6,zinc)
    for floor=1,wall.bays.floors-1,2 do k:panel(x,wall:line(floor),z+s*0.2,0.46,0.09,iron) end
end

function Ageing.draw(wall,scheme)
    if wall.k.detail>1 then return end
    if wall.look.anchors and not wall.narrow and wall.low<5 then anchors(wall) end
    if wall.k.detail>0 then return end
    if not wall.narrow then tongues(wall) end
    if wall.front then return end
    leader(wall,scheme)
    if not (wall.narrow or wall.b.residents or wall.look.mural) and Dice(wall.seed,3)<0.45 then flue(wall) end
end

return Ageing
