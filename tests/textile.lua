if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end

local M = require("games.linden.scenery.materials")
local Fabric = require("games.linden.klint.furniture.fabric")
local coat = require("games.linden.klint.furniture.coat")
local folded = require("games.linden.klint.furniture.folded")
local drape = require("games.linden.klint.clubs.velvet")
local frontage = require("games.linden.klint.nightlife.frontage")

-- Lua tags the cloth and the shader looks for the same numbers. No other material may share them.
local file = assert(io.open("shaders/textile.glsl"))
local source = file:read("*a")
file:close()
for _,name in ipairs({"wool","velvet"}) do
    local tag = assert(tonumber(source:match(name:upper().." = (0x%x+)")),name)
    assert(M[name]==tag*0x1000000,"Wrong tag for "..name)
    assert(not M.isPane(M[name]) and not M.isFramed(M[name]))
    for other,value in pairs(M) do assert(other==name or value~=M[name],other) end
end

-- Count the triangles of each material that a model draws. Other parts such as hangers only need to exist.
local function materials(draw,detail)
    local seen = {}
    local function count(color)
        local tag = color-color%0x1000000
        seen[tag] = (seen[tag] or 0)+1
    end
    local function ignore() end
    local g = {}
    function g:vertexColors(a,b,c)
        assert(a-a%0x1000000==b-b%0x1000000 and a-a%0x1000000==c-c%0x1000000,"Mixed materials in one triangle")
        return a
    end
    local k = {g=g,detail=detail or 0,rod=ignore,cord=ignore,tube=ignore}
    function k:tri(_,_,_,_,_,_,_,_,_,color) count(color) end
    draw(k)
    return seen
end

local function only(seen,material)
    assert(seen[material],"Missing cloth")
    for tag in pairs(seen) do assert(tag==material,("Unexpected material %x"):format(tag)) end
end

-- The coat is wool, its lining and buttons are not.
for seed = 0,20 do
    local seen = materials(function(k) coat(k,0x673230,seed,{y=1.865,radius=0.032}) end)
    assert(seen[M.wool]>200 and seen[M.wear]>=4+3*6 and seen[M.wool]>4*seen[M.wear])
end
only(materials(function(k) folded(k,0x354651,0.47,0.06,0.4) end),M.wool)

-- Everybody else who sews with these helpers keeps plain cloth until they ask for more.
only(materials(function(k) Fabric.new(k,0x354651):tri({0,0,0},{1,0,0},{0,1,0,0.5}) end),M.wear)
local wing = {x=3.13,z=1.69,outer=3.46,leading=2.36,grip=0.165,hem=0.31,top=3.33,tie=1.4,floor=0.17,cloth=2}
for detail = 0,1 do
    only(materials(function(k) drape(k,0,0,0,2.8,1.8,0.04,11,0x711526) end,detail),M.wear)
    only(materials(function(k) drape(k,0,0,0,2.8,1.8,0.04,11,0x711526,M.velvet) end,detail),M.velvet)
    only(materials(function(k) drape.tied(k,-1,wing,0x831528) end,detail),M.velvet)
end

-- Only the windows of Ruby Rooms are draped, with eleven folds each. From far away the frontage has no windows.
local function windows(mark,detail)
    local velvet = 0
    local k = setmetatable({g={},detail=detail,yaw=0},{__index=function() return function() end end})
    function k:at() return self end
    function k:tri(_,_,_,_,_,_,_,_,_,color)
        if color-color%0x1000000==M.velvet then velvet = velvet+1 end
    end
    frontage(k,{mark=mark,color=0x471920,ink=0xff9a86,light=0xe52029},true)
    return velvet
end
for detail,count in pairs({[0]=2*11*8*2,2*11*4*2,0}) do
    assert(windows("stone",detail)==count)
    for _,mark in ipairs({"glass","fan","pole"}) do assert(windows(mark,detail)==0,mark) end
end
print("Textiles · wool coats and velvet curtains, plain cloth everywhere else")
