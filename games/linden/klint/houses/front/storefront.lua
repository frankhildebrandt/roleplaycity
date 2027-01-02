local M = require("games.linden.scenery.materials")
local Paints = require("games.linden.klint.houses.front.paints")
local Rooms = require("games.linden.klint.window_rooms")
local curtain = require("games.linden.klint.houses.front.curtain")
local awning = require("games.linden.klint.houses.front.awning")
local Storefront = {head=3.02, depth=0.85}
local iron,steel,dark = M.iron+0x2b2e2e,M.iron+0x6d6f6b,M.iron+0x1b1e1f
local floor,ceiling,kraft = M.concrete+0x8f897b,M.plaster+0x8d8674,M.wear+0xa08a63
local glass,low,high = M.glass+0x2f3d40,0.62,2.5
local stock = Rooms.plan({style="quay"})
local outer,splay = 1.72,0.33

-- The recess of an open entrance as left and right edge, which the wall has to leave free. Around the corner a shop has
-- only windows.
function Storefront.recess(u)
    if u.state=="down" or not u.entry then return end
    local x = u.x+u.entry*(u.w/2-outer/2-0.3)
    return x-outer/2,x+outer/2
end

-- Panes between this entrance and the two ends of the front.
local function panes(u,left,right)
    local a,b = u.x-u.w/2+0.26,u.x+u.w/2-0.26
    if not left then return {{a,b}} end
    local list = {}
    if left-a>0.5 then list[#list+1] = {a,left} end
    if b-right>0.5 then list[#list+1] = {right,b} end
    return list
end

local function frame(k,u,z)
    if k.detail>1 then return k:panel(u.x,3.32,z+0.2,u.w,0.6,u.band) end
    for s=-1,1,2 do
        k:box(u.x+s*(u.w/2-0.13),1.45,z+0.01,0.26,3.14,0.3,u.paint)
    end
    k:box(u.x,3.32,z+0.03,u.w,0.6,0.34,u.band)
    k:box(u.x,3.67,z+0.06,u.w+0.1,0.1,0.48,u.paint)
end

-- A tiled bulkhead, the pane, its bars and painted-over top lights.
local function display(k,u,z,p,n)
    local x,w = (p[1]+p[2])/2,p[2]-p[1]
    local tint = u.state=="papered" and kraft or Rooms.tint(stock,u.seed+n*5)
    k:panel(x,low/2-0.05,z+0.09,w,low+0.1,u.tile)
    k:panel(x,(low+high)/2,z+0.04,w,high-low,tint)
    k:panel(x,(high+Storefront.head)/2,z+0.05,w,Storefront.head-high,u.paint)
    if k.detail>1 then return end
    k:box(x,low,z+0.08,w,0.07,0.16,u.paint)
    k:panel(x,high,z+0.1,w,0.08,u.paint)
    local bars = math.max(1,math.floor(w/1.3+0.5))
    for i=1,bars-1 do k:panel(p[1]+i*w/bars,(low+Storefront.head)/2,z+0.1,0.07,Storefront.head-low,u.paint) end
    if k.detail>0 then return end
    for i=1,bars do
        k:panel(p[1]+(i-0.5)*w/bars,(high+Storefront.head)/2+0.02,z+0.07,w/bars-0.16,0.32,M.glass+0x59625a)
        k:panel(p[1]+(i-0.5)*w/bars,low/2+0.02,z+0.1,w/bars-0.18,low-0.24,u.paint)
    end
end

-- Canted panes lead to the door at the back. All faces look into the recess. The ceiling hangs just below the band.
local function recess(k,u,z,left,right)
    local depth,head = Storefront.depth,Storefront.head
    local a,b,back = left+splay,right-splay,z-depth
    local function cant(y,top,color)
        k:tri(left,y,z,a,y,back,a,top,back,color) k:tri(left,y,z,a,top,back,left,top,z,color)
        k:tri(b,y,back,right,y,z,right,top,z,color) k:tri(b,y,back,right,top,z,b,top,back,color)
    end
    local function level(y,color,up)
        if up then
            k:tri(left,y,z,right,y,z,b,y,back,color) k:tri(left,y,z,b,y,back,a,y,back,color)
        else
            k:tri(left,y,z,b,y,back,right,y,z,color) k:tri(left,y,z,a,y,back,b,y,back,color)
        end
    end
    cant(-0.1,low,u.tile)
    cant(low,high,glass)
    cant(high,head,u.paint)
    level(0.07,floor,true)
    level(head-0.005,ceiling)
    k:panel((left+right)/2,-0.02,z,right-left,0.18,floor)
    local x,w = (a+b)/2,b-a
    k:panel(x,(head+0.07)/2,back,w,head-0.07,u.paint)
    k:panel(x,1.35,back+0.02,w-0.3,1.5,glass)
    k:panel(x,2.68,back+0.02,w-0.16,0.42,glass)
    if k.detail>0 then return end
    k:panel(x,0.3,back+0.02,w-0.24,0.26,steel)
    k:box(x+u.seed%2*0.66-0.33,1.1,back+0.06,0.04,0.34,0.07,steel)
    for s=-1,1,2 do k:panel(s==1 and right-0.02 or left+0.02,(low+head)/2,z+0.1,0.08,head-low,u.paint) end
end

-- A folding gate closes the recess. The shop is shut for everybody, so nobody runs into an invisible wall unwarned.
local function gate(k,z,left,right)
    local w,n = right-left,6
    local step,h = w/n,2.42
    for i=0,n,k.detail==0 and 1 or 3 do k:panel(left+i*step,h/2+0.06,z-0.03,0.035,h,steel) end
    if k.detail>0 then return end
    for row=0,2 do
        for i=0,n-1,2 do
            local x,low,high,half = left+i*step,0.14+row*0.78,0.9+row*0.78,0.022
            local u = x+2*step
            k:tri(x-half,low,z-0.02,x+half,low,z-0.02,u+half,high,z-0.02,steel)
            k:tri(x-half,low,z-0.02,u+half,high,z-0.02,u-half,high,z-0.02,steel)
            k:tri(u-half,low,z-0.018,u+half,low,z-0.018,x+half,high,z-0.018,steel)
            k:tri(u-half,low,z-0.018,x+half,high,z-0.018,x-half,high,z-0.018,steel)
        end
    end
    k:box((left+right)/2,1.2,z+0.01,0.09,0.13,0.06,dark)
end

function Storefront.draw(k,u,z)
    frame(k,u,z)
    if u.awning then awning(k,u.x,3.6,z+0.25,u.w-0.1,u.awning,u.seed) end
    if u.state=="down" then
        curtain(k,u,u.x,z+0.02,0,Storefront.head-0.02,u.w-0.52,1)
    else
        local left,right = Storefront.recess(u)
        for n,p in ipairs(panes(u,left,right)) do
            display(k,u,z,p,n)
            if u.state=="half" then
                local drop = n==1 and 1.15+u.seed%5*0.14 or 0.95
                curtain(k,u,(p[1]+p[2])/2,z+0.12,drop,Storefront.head-0.02,p[2]-p[1],n+1)
            end
        end
        if not left then return end
        if k.detail>1 then k:panel((left+right)/2,Storefront.head/2,z+0.03,right-left,Storefront.head,dark)
        else
            recess(k,u,z,left,right)
            gate(k,z,left,right)
        end
    end
end

return Storefront
