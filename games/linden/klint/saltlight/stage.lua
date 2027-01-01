local Site = require("games.linden.klint.saltlight.site")
local Brand = require("games.linden.klint.saltlight.brand")
local F = require("games.linden.klint.saltlight.finish")
local M = require("games.linden.scenery.materials")
local Sedum = require("games.linden.klint.saltlight.meadow")
local mixer = require("games.linden.klint.clubs.mixer")
local Rig = require("games.linden.klint.clubs.aftercut.rig")
-- The stage looks north over the dance floor to the pool. Its rear wall keeps the sound away from the neighbours.
local Stage = {booth={u=25,v=30.9},stacks={19.6,30.4}}
local s,deck,y = Site.stage,Site.levels.deck,Site.levels.stage
local pi,sin,cos = math.pi,math.sin,math.cos
local amber,blue = 0x01ffb56b,0x013d8fd6

local function platform(b)
    b:box(s.u1,s.u2,s.v1,s.v2,-0.5,y-0.05,F.night)
    b:box(s.u1-0.04,s.u2+0.04,s.v1-0.04,s.v2,y-0.05,y,F.wood)
    b:solid(s.u1,s.u2,s.v1,s.v2,-1,y,0.35)
    b:box(s.u1,s.u2,s.v1-0.02,s.v1,y-0.14,y-0.1,F.glow,2)
    local t = s.steps
    b:box(t.u1,t.u2,t.v1,t.v2,deck,t.y,F.coping)
end

-- Four piers and the wall carry a planted roof. Its soffit is of the same boards as in the clubhouse.
local function shelter(b)
    for _,u in ipairs({s.u1,s.u2-0.6}) do
        b:wall(u,u+0.6,s.v1+0.1,s.v1+0.7,y,s.roof,F.lime)
        b:wall(u,u+0.6,s.v2-1,s.v2,y,s.roof,F.lime)
    end
    b:wall(s.u1,s.u2,s.v2-0.3,s.v2,y,s.roof,F.lime)
    b:box(s.u1+0.6,s.u2-0.6,s.v2-0.36,s.v2-0.3,y,s.roof,F.night)
    b:wall(s.u1-0.7,s.u2+0.7,s.v1-1,s.v2+0.4,s.roof,s.roof+0.34,F.lime)
    b:box(s.u1-0.6,s.u2+0.6,s.v1-0.9,s.v2+0.3,s.roof-0.04,s.roof,F.wood)
    b:box(s.u1-0.4,s.u2+0.4,s.v1-0.7,s.v2+0.1,s.roof+0.34,s.roof+0.37,F.gravel)
    b:draw(25,32.4,3,function(k) Sedum(k,s.u1+0.1,s.u2-0.1,s.v1-0.2,s.v2-0.4,s.roof+0.36) end)
end

-- The booth follows the working heights of Aftercut: decks and mixer stand 1.02 m above the floor.
local function booth(k)
    local p = Stage.booth
    k:bevel(p.u,y+0.47,p.v,3.4,0.94,0.86,F.timber,0.04,0.024)
    k:bevel(p.u,y+0.98,p.v,3.54,0.08,0.98,F.stone,0.04,0.013)
    k:box(p.u,y+0.9,p.v-0.44,3.3,0.02,0.02,F.glow)
    mixer(k:at(p.u,y+1.02,p.v+0.05,180),0.55,M.iron+0x191922,M.lacquer+0xc0c6d3,amber)
    if k.detail<2 then Brand.signet(k:at(p.u,y+0.44,p.v-0.445,180),0,0,0,0.6,F.brass) end
end

-- Half a sun of stone and brass lies in front of the stage and opens towards the pool.
local function dancefloor(k)
    local p,top,n = Site.dance,deck+0.006,k.detail==0 and 36 or 18
    for i=1,n do
        local a,b = -pi*(i-1)/n,-pi*i/n
        local tint = math.floor((i-1)*9/n)%2==0 and F.night or M.concrete+0x2c3f52
        k:tri(p.u,top,p.v,p.u+p.r*cos(a),top,p.v+p.r*sin(a),p.u+p.r*cos(b),top,p.v+p.r*sin(b),tint)
        for _,r in ipairs({2.2,4.4,p.r}) do
            local q = r-(r==p.r and 0.09 or 0.05)
            local c1,s1,c2,s2 = cos(a),sin(a),cos(b),sin(b)
            local color = r==p.r and amber or F.brass
            k:tri(p.u+q*c1,top+0.004,p.v+q*s1,p.u+r*c1,top+0.004,p.v+r*s1,p.u+r*c2,top+0.004,p.v+r*s2,color)
            k:tri(p.u+q*c1,top+0.004,p.v+q*s1,p.u+r*c2,top+0.004,p.v+r*s2,p.u+q*c2,top+0.004,p.v+q*s2,color)
        end
    end
end

-- Three sagging strings of bulbs lead from two masts at the lounge to the edge of the roof.
local function strings(k)
    for i=0,2 do
        local a,b = 18.2+i*6.8,18.2+i*6.8
        local x,h,z = a,4.5,13.2
        for j=1,12 do
            local t = j/12
            local u,w,v = a+(b-a)*t,4.5+1.35*t-1.9*t*(1-t),13.2+13.9*t
            k:rod(x,h,z,u,w,v,0.008,F.dark,3)
            if j<12 and (k.detail==0 or j%2==0) then k:post(u,w-0.12,v,0.03,0.09,F.glow,0.036,6) end
            x,h,z = u,w,v
        end
    end
end

local function lights(b)
    for _,u in ipairs({18.2,25,31.8}) do b:wall(u-0.06,u+0.06,13.14,13.26,deck,4.6,F.dark) end
    b:draw(25,20,1,strings)
    for _,u in ipairs({20,25,30}) do b:light(u,3.7,17.5,6.4,F.warm,0.6) end
    b:light(21,4.3,26.5,8.5,0x7fb8ff,0.9)
    b:light(29,4.3,26.5,8.5,0xff8a5c,0.95)
    b:light(25,4.9,31.6,6.5,0xffd9a0,1.1)
    b:light(25,2.4,35.2,6,0x4f8fe0,0.9)
end

-- Guests put down their glasses at tall tables of stone and brass beside the floor.
local function tables(b)
    for _,p in ipairs({{21.6,15.4},{28.4,15.4},{32.2,18.6},{15.2,24.6}}) do
        b:draw(p[1],p[2],2,function(k)
            k:post(p[1],deck,p[2],0.27,0.03,F.brass,0.27,16)
            k:post(p[1],deck+0.03,p[2],0.035,1.03,F.brass,nil,8)
            k:post(p[1],deck+1.06,p[2],0.34,0.04,F.stone,0.34,k.detail==0 and 24 or 10)
            if k.detail==0 then k:post(p[1],deck+1.1,p[2],0.04,0.09,F.glow,0.04,8) end
        end)
        b:solid(p[1]-0.24,p[1]+0.24,p[2]-0.24,p[2]+0.24,deck,deck+1.1)
        b:light(p[1],deck+1.5,p[2],3.2,F.warm,0.45)
    end
end

function Stage.build(b)
    tables(b)
    platform(b)
    shelter(b)
    b:draw(Stage.booth.u,Stage.booth.v,2,booth)
    b:solid(Stage.booth.u-1.77,Stage.booth.u+1.77,Stage.booth.v-0.49,Stage.booth.v+0.49,y,y+1.02)
    b:draw(25,24,3,dancefloor)
    for _,u in ipairs(Stage.stacks) do
        b:draw(u,29.4,2,function(k) Rig.stack(k:at(u,y,29.4,180),amber) end)
        b:solid(u-0.46,u+0.46,29,29.82,y,y+2.36)
    end
    b:draw(25,36,2,function(k) Brand.signet(k:at(25,y+2.75,s.v2-0.37,180),0,0,0,2.9,amber) end)
    for i=-1,1,2 do b:box(25+i*6.2-0.03,25+i*6.2+0.03,s.v2-0.4,s.v2-0.36,y+0.3,s.roof-0.4,blue,2) end
    lights(b)
end

return Stage
