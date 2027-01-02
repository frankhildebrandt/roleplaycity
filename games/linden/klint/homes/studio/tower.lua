local Ascent = require("games.linden.klint.homes.studio.ascent")
local Units = require("games.linden.klint.homes.units")
-- What both studio houses share: plots, storeys, lifts, window bays and the lines of the outer walls. The floor plans,
-- rooms and facades belong to the houses themselves.
local Tower = {}
local margin,shaft,doorway = 0.12,2.3,1.3

local houses = {
    foghorn=function() return require("games.linden.klint.homes.studio.foghorn") end,
    dredgeline=function() return require("games.linden.klint.homes.studio.dredgeline") end,
}

-- One outer wall of a block with its even bays. Out points away from the house.
local function face(name,at,from,to,upright,gap)
    local count = math.max(1,math.floor((to-from)/gap+0.5))
    return {name=name,at=at,from=from,to=to,span=to-from,upright=upright or nil,out=(name=="rear" or name=="left") and -1 or 1,
        key=({front="z2",rear="z1",left="x1",right="x2"})[name],low=upright and "z1" or "x1",high=upright and "z2" or "x2",
        count=count,gap=(to-from)/count}
end

function Tower.faces(m,gap)
    m.faces = m.faces or {
        face("front",m.z2,m.x1,m.x2,false,gap),face("rear",m.z1,m.x1,m.x2,false,gap),
        face("left",m.x1,m.z1,m.z2,true,gap),face("right",m.x2,m.z1,m.z2,true,gap),
    }
    return m.faces
end

-- The middle of a bay along its wall.
function Tower.bay(f,i) return f.from+(i-0.5)*f.gap end

-- Rooms take the bays that lie in front of them. Each storey names the width, sill and head of its windows.
local function glaze(b,plan)
    local window = b.site.windows[plan.level]
    plan.openings = {}
    for _,o in ipairs(plan.inner or {}) do plan.openings[#plan.openings+1] = o end
    if not window then return end
    local y = b.heights[plan.level]
    for _,f in ipairs(b.faces(plan.level)) do
        for _,s in ipairs(plan.spaces) do
            if s.lit and (s.lit==true or s.lit:find(f.name,1,true)) and math.abs(s[f.key]-f.at)<0.01 then
                for i=1,f.count do
                    local at,half = Tower.bay(f,i),math.min(window.width,f.gap-0.5)/2
                    local free = at-half>s[f.low]+0.05 and at+half<s[f.high]-0.05
                    for _,d in ipairs(plan.doors) do
                        local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
                        if math.abs(on-f.at)<0.01 and math.abs(along-at)<half+(d.wide or d.width)/2+0.1 then free = false end
                    end
                    if free then
                        plan.openings[#plan.openings+1] = {face=f.name,line=f.at,upright=f.upright,at=at,width=2*half,
                            low=y+window.low,high=y+window.high,space=s}
                    end
                end
            end
        end
    end
end

-- Measures of a house that the other homes derive from their street wall.
function Tower.describe(p)
    local house = houses[p.studio]()
    local b = {id=p.id,title=p.title,number=p.number,address=p.address,district=p.district,type=p.kind,category=p.class,seed=p.seed,style=p.style,
        layout="studio",site=p,residents=true,spec={},glazed=true,near=22,x=p.x,z=p.front-p.facing*p.d/2,y=0.02,
        w=p.w-2*margin,d=p.d-2*margin,cos=p.facing,sin=0,yaw=p.facing==1 and 0 or math.pi,facing=p.facing,
        heights=p.heights,clearance=p.clearance,names=p.names,stops=p.stops,shop=p.shop,ascent=p.ascent,masses=p.masses,h=p.height,
        pitch=p.pitch,house=house,storeys={}}
    for n=0,#p.heights do b.storeys[n] = {} end
    function b.faces(level) return Tower.faces(p.masses[p.within[level]],p.gap) end
    b.glazing,b.decor,b.fitout,b.sash = glaze,house.decor,house.fitout,house.sash
    return b
end

-- Lay out one storey: first what every storey has in the same place, then the rooms of the house.
function Tower.storey(b,plan)
    local n,a = plan.level,b.ascent
    local x1,x2,z1,z2 = Ascent.space(a)
    plan.ascent = plan:space("ascent",x1,x2,z1,z2)
    plan.ascent.look = b.house.well
    plan:door(Ascent.landingX(a,a.far[n]==b.heights[n]),a.door,false,a.door>a.z and -1 or 1,"service",0.94)
    plan.lifts = {}
    for i,car in ipairs(b.site.lifts) do
        local out = car.out
        local space = plan:space("lift",car.x-car.w/2,car.x+car.w/2,car.z,car.z-out*shaft)
        local d = plan:door(car.x,car.z,false,0,"lift",doorway)
        d.automatic = true
        plan.lifts[i] = {x=car.x,z=car.z-out*shaft/2,w=car.w-0.3,d=2,space=space,door=d}
    end
    plan.lift = plan.lifts[1]
    b.house.storey(b,plan,n)
end

-- A flat with its own door to the common landing. The rooms follow as kind and edges.
function Tower.flat(b,plan,class,seed,rooms)
    local unit = Units.open(b,plan.level,class)
    unit.seed,unit.furnished,unit.form = seed,true,rooms.form
    for _,r in ipairs(rooms) do
        local s = plan:space(r[1],r[2],r[3],r[4],r[5],unit,r.open and unit.id..r.open)
        s.lit,s.look,s.scene = r.lit,r.look,r.scene
    end
    return unit
end

-- A pane between two rooms of a studio.
function Tower.inner(plan,line,at,upright,width,low,high)
    plan.inner = plan.inner or {}
    plan.inner[#plan.inner+1] = {line=line,at=at,upright=upright or nil,width=width,low=low,high=high}
end

return Tower
