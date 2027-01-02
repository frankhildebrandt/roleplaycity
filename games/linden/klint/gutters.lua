local Channels = require("games.linden.scenery.runoff.channels")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Plan = require("games.linden.klint.plan")
local Profile = require("games.linden.klint.lanes.profile")
local Walk = require("games.linden.klint.sidewalk")
-- The gutters of Klint, along the avenues of the grid and the kerbs of the old streets. Water and ironwork both take the
-- drains from here. Decks above keep the rain off. On old streets the water leaves the white line beside it in sight.
local Gutters = {}
local road,corner,past,drain = Profile.road,Profile.corner,Profile.past,Profile.drain
local avenue,street = {y=0.035,width=0.36},{y=0.056,width=0.24}
local half,depth,iron = 0.52,0.38,M.iron+0x343936
local channels

local function covered(x,z)
    return (require("games.linden.klint.expressway.route").deck(x,z) or 0)>1
end

-- One tile of the grid holds a corner and half the kerb of both streets, measured from the middle of the junction. The
-- corner leads from the column to the row.
local function quadrant(cell,emit)
    local s,t = cell.sx,cell.sz
    local function add(points,towards)
        if (s~=t)~=towards then
            for i=1,math.floor(#points/2) do points[i],points[#points+1-i] = points[#points+1-i],points[i] end
        end
        emit(points)
    end
    local function point(u,v)
        return {x=cell.x+(24-u)*s,y=avenue.y,z=cell.z+(24-v)*t,width=avenue.width}
    end
    local function side(spans,column)
        for _,span in ipairs(spans) do
            local points = {}
            local function at(u)
                local p = column and point(road,u) or point(u,road)
                points[#points+1] = p
                return p
            end
            if span[1]==corner then
                at(cell.gate and 0 or corner).low = true
                if span[2]>past then at(past) end
                if span[2]>drain+half then at(drain).drain = true end
            else
                at(span[1])
            end
            at(span[2])
            add(points,column)
        end
    end
    if cell.row then side(cell.row,false) end
    if cell.column then side(cell.column,true) end
    if not cell.row or not cell.column then return end
    local points,radius = {},corner-road
    for i=0,6 do
        local angle = math.pi*i/12
        points[i+1] = point(corner-radius*math.cos(angle),corner-radius*math.sin(angle))
    end
    add(points,false)
end

local function grid(emit)
    for _,block in ipairs(Plan.blocks) do
        for x=block.left+24,block.right,48 do
            for z=block.top+24,block.bottom,48 do quadrant(Walk.at(x,z),emit) end
        end
    end
end

local function old(emit)
    for _,p in ipairs(require("games.linden.klint.lanes").kerbs) do
        local function point(q) return {x=q.x,y=street.y,z=q.z,width=street.width,low=q.h<1 or nil} end
        emit({point(p.a),point(p.b)})
    end
end

function Gutters.channels()
    if not channels then
        local pieces = {}
        local function emit(points) pieces[#pieces+1]=points end
        grid(emit)
        old(emit)
        channels = Channels.new({lift=0.0085,grate=half,step=4,spacing=48,cover=covered}):build(pieces)
    end
    return channels
end

-- The iron lies against the kerb, so the water runs onto it.
function Gutters.draw(g,cell,detail)
    if detail>0 then return end
    for _,p in ipairs(Gutters.channels().drains:at(cell.x+24,cell.z+24) or {}) do
        local k = Frame.new(g,cell,{x=p.x,y=p.y,z=p.z,yaw=math.atan2(p.u,p.v)},detail)
        k:box(0,0.0035,0.23,2*half,0.015,depth,iron)
        for i=-4,4 do Paint.sheet(k,i*0.11,0.013,0.23,0.05,0.34,0x181b1c) end
    end
end

return Gutters
