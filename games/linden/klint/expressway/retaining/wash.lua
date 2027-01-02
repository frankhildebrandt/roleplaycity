local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local Foot = require("games.linden.klint.expressway.retaining.foot")
local tint,wall,grit,lime,wet = Paint.tint,Paint.wall,Paint.grit,Paint.lime,Paint.wet
local Wash = {}

-- Only these street-facing joints leak. Signed run length picks the stained side.
-- The second measure is the height of a shoot in the open ground joint.
local leaks = {
    [1001] = {[11826]={1.17},[11850]={-2.85},[11856]={0.86},[11862]={-4.68,0.19},
              [12008]={2.53},[12032]={-1.42}},
    [967] = {[11838]={-1.56,0.11},[11862]={3.07},[11994]={-3.85},[12000]={1.12}},
    [-151] = {[11838]={1.91},[11856]={-3.07},[11994]={2.23,0.16}},
    [-185] = {[11850]={2.36},[12018]={-1.95}},
    [391] = {[11640]={-2.09,0.12}},
    [425] = {[11628]={1.45},[11646]={-2.7}},
    [12151] = {[-438]={2.84}},
    [12185] = {[-426]={-3.26},[-456]={1.23,0.09}},
}

function Wash.leaks(axis,station,street)
    return street and leaks[axis] and leaks[axis][station] and true
end

-- Feather both shoulders into the same concrete as the slab under the steel web.
local function runoff(k,top,run,seed)
    local side = run<0 and -1 or 1
    local length = math.abs(run)
    local radius = 0.095+seed%8*0.022
    local x,y,w = side*0.021,top-0.042,radius
    local dark = tint(k,wet,wall,wet,wet)
    local edge = tint(k,grit,wall,wall,wet)
    local inner = tint(k,wet,wet,wet,wall)
    local outer = tint(k,grit,wet,wall,wall)
    for i=1,3 do
        local u = x+side*(i==2 and -0.019 or 0.026)
        local v = top-length*(i==1 and 0.16 or i==2 and 0.57 or 1)
        local r = radius*(i==1 and 0.66 or i==2 and 0.45 or 0)
        local d = 0.005
        k:tri(x-w,y,d, u,v,d, x,y,d,r>0 and dark or edge)
        k:tri(x,y,d, u,v,d, x+w,y,d,r>0 and inner or outer)
        if r>0 then
            k:tri(x-w,y,d, u-r,v,d, u,v,d,edge)
            k:tri(x+w,y,d, u,v,d, u+r,v,d,outer)
        end
        x,y,w = u,v,r
    end
    if k.detail>0 then return end
    local a = side*(radius+0.08)
    local fall = length*(0.29+seed%6*0.075)
    k:tri(a-0.026,top-0.056,0.005, a,top-fall,0.005, a+0.047,top-0.056,0.005,
        tint(k,grit,grit,wall,wet))
    local lip = side*0.072
    k:tri(lip-0.014,top-0.17,0.01, lip,top-fall-0.21,0.01, lip+0.026,top-0.09,0.01,
        tint(k,lime,lime,wall,wall))
end

-- Keep the joint in front of its stain. The worn lip wanders by a few millimetres.
-- Silt and shoots lie on the ground or paving at the foot of the wall.
function Wash.joint(k,top,axis,station,street,ground)
    local seed = math.abs(axis*31+station*17)
    local joint = street and leaks[axis] and leaks[axis][station]
    local a,b = -0.018,0.019
    local y = 0
    local ink = tint(k,grit,grit,wall,wall)
    local shade = tint(k,grit,grit,wall,grit)
    local n = street and k.detail==0 and 2 or 1
    for i=1,n do
        local u,v = -0.012-(seed+i*5)%11*0.001,0.012+(seed+i*3)%9*0.001
        local h = top*i/n
        k:tri(a,y,0.01, b,y,0.01, v,h,0.01,ink)
        k:tri(a,y,0.01, v,h,0.01, u,h,0.01,shade)
        a,b,y = u,v,h
    end
    if not joint then return end
    runoff(k,top,joint[1],seed)
    if k.detail>0 or not joint[2] and math.abs(joint[1])<2.8 then return end
    local foot = k:at(0,ground,0)
    Foot.silt(foot,seed,0.103+seed%9*0.022)
    if joint[2] then Foot.sprout(foot,joint[2],seed) end
end

-- A ragged casting line catches lime along its upper edge.
local function ridge(k,x,y,span)
    local u,v = x+span*0.41,x+span
    k:tri(x,y,0.005, u,y-0.026,0.005, v,y+0.009,0.005,tint(k,grit,wall,grit,wall))
    k:tri(x,y,0.005, v,y+0.009,0.005, u,y+0.018,0.005,tint(k,lime,wall,wall,lime))
end

-- A recessed form tie and the fine rust trail below its lower lip.
local function tie(k,x,y,fall)
    local rust = M.concrete+0x77533b
    k:tri(x-0.021,y,0.009, x+0.008,y-fall,0.009, x+0.017,y,0.009,tint(k,rust,grit,wall,rust))
    k:tri(x-0.039,y,0.013, x,y-0.032,0.013, x+0.039,y,0.013,tint(k,grit,grit,lime,grit))
    k:tri(x-0.039,y,0.013, x+0.039,y,0.013, x,y+0.038,0.013,tint(k,wet,grit,grit,wet))
end

function Wash.pour(k,ground)
    ridge(k,-5.43,3.21,3.53)
    ridge(k,-1.68,3.215,1.31)
    ridge(k,0.29,3.228,1.58)
    ridge(k,2.24,3.224,3.46)
    tie(k,-4.97,3.45,0.19)
    tie(k,-0.72,3.44,0.47)
    tie(k,0.78,3.46,0.14)
    tie(k,5.23,3.45,0.37)
    local d = ground+0.0085
    for _,chip in ipairs({
        {-0.21,0.052,0.021},{-0.15,0.094,0.008},{-0.14,0.061,0.012},
        {0.19,0.073,0.015},{0.23,0.055,0.009},{0.27,0.11,0.022},{0.31,0.14,0.006},
    }) do
        local x,z,r = unpack(chip)
        k:tri(x-r,d,z, x,d,z+r*0.65, x+r,d,z-r*0.4,tint(k,grit,grit,wall,grit))
        k:tri(x-r,d,z, x+r,d,z-r*0.4, x-r*0.31,d,z-r*0.7,tint(k,lime,wall,lime,grit))
    end
end

-- The pour turns the corner under the open end of the ramp.
function Wash.cap(k,top,ground)
    runoff(k:at(0.39,0,0),top,-3.86,13)
    Paint.quad(k,1.74,0.62,4.27,2.31,0.009,Paint.buffs[1])
    Paint.quad(k,3.63,0.94,5.58,2.66,0.0125,Paint.buffs[5])
    if k.detail>0 then return end
    ridge(k,0.09,3.234,2.69)
    ridge(k,3.61,3.231,3.88)
    tie(k,0.81,3.45,0.29)
    tie(k,5.12,3.47,0.1)
    Foot.silt(k:at(0.72,ground,0),34,0.163)
end

return Wash
