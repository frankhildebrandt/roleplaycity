local Game = require("games.linden")
local Houses = require("games.linden.klint.houses")
local Projects = require("games.linden.klint.projects")
local Mesh = require("tests.klint_downpipes.mesh")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(Game.layout)
local abs,min = math.abs,math.min
local gaps = {}
local streets,homes,rebuilt,high,collars,exposed,mid,clubs = 0,0,0,0,0,0,0,0
local pressLane

-- A venue may face the courtyard or lie obliquely to its tile. Use its actual entrance axis.
local function onFront(b,cell,x,z)
    local p = b.hospitality
    local c,s = p and p.c or b.facing,p and p.s or 0
    local u,v = x+cell.x-b.x,z+cell.z-b.z
    return abs(u*c-v*s)<=b.w/2 and abs(v*c+u*s-b.d/2)<0.51
end

-- The hidden junctions enter the belt and the roof trim. Mounting pins must reach solid backing.
local function clear(b,cell,g,p,level)
    local name = b.address or b.hospitality and b.hospitality.name or b.style
    local pin,backed = p.anchor,false
    local margin = p.bend and p.r or 0
    for _,f in ipairs(g.fixtures) do
        if f.kind=="square pipe" then assert(not onFront(b,cell,f.x,f.z),name) end
        if pin and pin.y>=f.low and pin.y<=f.high and f.kind~="pane" and Mesh.distance(pin,f)<0.0061 then backed=true end
        local joint = f.kind=="belt" and (p.bend or abs(p.high-f.low)<0.01)
            or f.kind=="cornice" and abs(p.high-f.low)<0.07
        if not joint and p.low-margin<f.high and p.high+margin>f.low then
            local gap = Mesh.distance(p,f)
            if gap<=0.005 then
                error(("%s LOD %d: %.3f m at %s, y=%.2f"):format(name,level,gap,f.kind,f.low))
            end
            gaps[f.kind] = min(gaps[f.kind] or math.huge,gap)
            if level==0 and name=="29 East Cut Avenue" and f.kind=="sill" and f.high<1
                and abs(b.x+8.15-f.x-cell.x)<f.w/2 then pressLane=gap end
        end
    end
    assert(not p.socket or backed,("%s: unsupported socket at %.3f"):format(name,p.low))
end

-- Hold the end points fixed as the collars and two radial segments disappear.
local function check(b,cell,near,medium,home)
    local name = b.address or b.hospitality and b.hospitality.name or b.style
    local outlet,upper,bends,clamps = nil,0,0,0
    for _,p in ipairs(near.pipes) do
        if onFront(b,cell,p.x,p.z) then
            assert(not p.claimed and p.sides==8,name)
            p.claimed=true
            if p.bend then bends=bends+1
            elseif p.socket then
                collars=collars+1
                if outlet and p.high<outlet.high then
                    assert(p.x==outlet.x and p.z==outlet.z,name)
                    clamps=clamps+1
                end
            elseif p.low<b.y+0.5 and p.high>b.y+3 then
                assert(not outlet,name)
                outlet=p
            else upper=upper+1 end
            clear(b,cell,near,p,0)
        end
    end
    if b.style=="finance" or b.site and b.site.facade=="layover" then assert(not outlet and clamps==0,name) return end
    local tall = b.community and b.community.height>5
    assert(outlet and clamps==(tall and 3 or 2) and upper==bends and upper<=1,name)
    assert(outlet.low-b.y>=0.1 and outlet.low-b.y<0.18,name)
    if name=="29 East Cut Avenue" then assert(b.seed==18654 and b.frontage.kind=="sculpture studio" and pressLane>0.20) end
    exposed=exposed+upper
    if home then homes=homes+1
    elseif b.rebuilt then
        rebuilt=rebuilt+1
        if tall then high=high+1 end
        if b.club then clubs=clubs+1 end
    else streets=streets+1 end
    for _,p in ipairs(medium.pipes) do
        if onFront(b,cell,p.x,p.z) then
            assert(not p.claimed and p.sides==6 and not p.bend and not outlet.mid,name)
            p.claimed,outlet.mid=true,true
            assert(abs(p.x-outlet.x)+abs(p.z-outlet.z)<1e-6,name.." shifted at LOD 1")
            assert(abs(p.low-outlet.low)+abs(p.high-outlet.high)<1e-6 and p.r==outlet.r,name)
            clear(b,cell,medium,p,1)
            mid=mid+1
        end
    end
end

-- Render the registered replacements, including those without drains, in their owning cell.
local function draw(cell,level)
    local g = Mesh.new(level)
    Projects.draw(g,cell,level)
    for _,b in ipairs(cell.houses or {}) do
        if not b.rebuilt and not b.levels then
            local h = setmetatable({x=b.x-cell.x,z=b.z-cell.z},{__index=b})
            Houses.draw(g,level==3 and b or h,level)
        end
    end
    return g
end

world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    if not (cell.houses and #cell.houses>0 or cell.homes or cell.hospitality) then return end
    local near,medium = draw(cell,0),draw(cell,1)
    for _,b in ipairs(cell.houses or {}) do
        if not b.rebuilt and not b.levels or b.community or b.club or b==cell.salonHouse then
            check(b,cell,near,medium)
        end
    end
    if cell.hospitality then check(cell.hospitality.house,cell,near,medium) end
    for _,b in ipairs(cell.homes or {}) do
        if b.layout=="block" and not b.host and not b.above then check(b,cell,near,medium,true) end
    end
    for _,g in ipairs({near,medium}) do
        for _,p in ipairs(g.pipes) do assert(p.claimed,"Unassigned downpipe") end
    end
    for level=2,3 do assert(#draw(cell,level).pipes==0) end
end)
assert(pressLane and gaps.pane and gaps.post and gaps.shutter and gaps.planter)
assert(gaps.canopy and gaps["window frame"] and gaps["wing window"])
assert(streets+clubs==197 and homes==26 and rebuilt-clubs==25 and high==3 and mid+clubs==162)
assert(exposed>0 and exposed<streets+homes)
print(("Klint · %d downpipes (%d street, %d residential, %d rebuilt, including %d high halls)")
    :format(streets+homes+rebuilt,streets,homes,rebuilt,high))
print(("  %d bends, %d collars, %d at LOD 1, none at LOD 2 or 3"):format(exposed,collars,mid))
print(("  29 East Cut Avenue sill clearance %.1f mm"):format(pressLane*1000))
for _,kind in ipairs({"sill","pane","post","pier","shutter","meter","planter","canopy","wing window","window frame","fitting"}) do
    if gaps[kind] then print(("  %s clearance %.1f mm"):format(kind,gaps[kind]*1000)) end
end
