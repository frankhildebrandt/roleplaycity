local Game = require("games.linden")
local Houses = require("games.linden.klint.houses")
local Projects = require("games.linden.klint.projects")
local Quarters = require("games.linden.klint.quarters")
local bounds = require("games.linden.klint.plan").bounds
local M = require("games.linden.scenery.materials")
local world = require("engine.world").new(Game.layout)
local abs,min,max = math.abs,math.min,math.max
local iron,zinc = M.iron+0x2d3132,M.iron+0x666456
local function ignore() end
local g = {oval=ignore,wallUV=ignore,hem=ignore,sheet=ignore,flag=ignore,joint=ignore,triangle=ignore,
    plant=ignore,still=ignore,grass=ignore,smooth=ignore,triangles=ignore,card=ignore,vertexCount=function() return 0 end}
local decks,units,fixtures,braces
local lowell,rook,clear,pieces,landings,devices

-- Capture the assembled street, including signs fitted after the house shell.
function g:box(x,y,z,w,h,d,color)
    if color==iron and w==4.4 and h==0.12 and d==1.52 then
        decks[#decks+1] = {x=x,y=y,z=z,w=w,d=d}
    elseif color==zinc and (h==0.05 and d==0.83 or h==0.11 and d==0.81) then
        pieces = pieces+1
    elseif w==0.96 and h==0.52 and d==0.54 or w==0.91 and h==0.48 and d==0.56 then
        units[#units+1] = {x=x,y=y,z=z,w=w,d=d}
    elseif h==0.132 and d==0.34 or w==0.64 and d==0.59
        or y+h/2>3.18 and y+h/2<4.1 and d<3 and w>0.1 then
        fixtures[#fixtures+1] = {x=x,y=y,z=z,w=w,h=h,d=d}
    end
end

function g:tube(x,y,z,u,v,t,r,tip,sides,color)
    if color==iron and r==0.055 and v<4.5 and abs(t-z)>1 then
        braces[#braces+1] = {x=x,y=y,z=z,dy=v-y,dz=t-z,r=r}
    end
end

-- Clip the brace to both faces of the sign, allowing for the full tube radius.
local function checkBraces(cell,level)
    for _,p in ipairs(braces) do
        for _,f in ipairs(fixtures) do
            local mid,span = (f.z-p.z)/p.dz,(f.d/2+p.r)/abs(p.dz)
            local a,b = max(0,mid-span),min(1,mid+span)
            if a<b and abs(p.x-f.x)<f.w/2+p.r then
                local u,v = p.y+a*p.dy,p.y+b*p.dy
                assert(min(u,v)-p.r>f.y+f.h/2 or max(u,v)+p.r<f.y-f.h/2,
                    ("LOD %d brace at %.3f, %.3f crosses fixture at %.3f m"):format(level,cell.x+p.x,cell.z+p.z,f.y))
                if f.h==0.95 and abs(cell.x+f.x+244)<0.01 and abs(cell.z+f.z-11869.027)<0.01 then lowell=lowell+1 end
                if f.h==1.05 and abs(cell.x+f.x+101)<0.01 and abs(cell.z+f.z-11773)<0.01 then rook=rook+1 end
            end
        end
    end
end

-- Both alternating runs, their stringers and the rail ends fit inside the landing footprint.
local function checkUnits(cell,level)
    for _,a in ipairs(units) do
        for _,p in ipairs(decks) do
            if a.y>p.y and a.y-p.y<1.6 and abs(a.z-p.z)<(a.d+p.d)/2 then
                assert(abs(a.x-p.x)>(a.w+p.w)/2,
                    ("LOD %d unit in stair strip at %.3f, %.3f, %.3f"):format(level,cell.x+a.x,a.y,cell.z+a.z))
            end
        end
        if abs(cell.x+a.x+101-2.887)<0.01 and abs(cell.z+a.z-11773)<0.2 and a.y<6 then clear=clear+1 end
    end
    landings,devices = landings+#decks,devices+#units
end

-- Every twelve near treads become one inclined slab, and no distance loses a landing.
local nearDecks,treads
for level=0,2 do
    lowell,rook,clear,pieces,landings,devices = 0,0,0,0,0,0
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        if not (cell.houses and #cell.houses>0 or cell.homes or cell.hospitality) then return end
        decks,units,fixtures,braces = {},{},{},{}
        Projects.draw(g,cell,level)
        Quarters(g,cell,level)
        for _,b in ipairs(cell.houses or {}) do
            if not b.rebuilt and not b.levels then
                Houses.draw(g,setmetatable({x=b.x-cell.x,z=b.z-cell.z},{__index=b}),level)
            end
        end
        checkBraces(cell,level)
        checkUnits(cell,level)
    end)
    assert(level==2 or lowell==2 and rook==2 and clear==1,"Lowell and Rook braces and the clear Rook unit")
    if level==0 then
        nearDecks,treads = landings,pieces
        assert(nearDecks>0 and treads>0)
    else
        assert(landings==nearDecks and pieces*12==treads)
    end
    print(("Klint LOD %d · %d clear landings, %d window units, %d stair pieces"):format(level,landings,devices,pieces))
end
