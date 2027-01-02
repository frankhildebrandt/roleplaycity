local Form = require("games.linden.klint.homes.studio.things.form")
local M = require("games.linden.scenery.materials")
-- What makes a room sound right: panels of cloth, diffusers, clouds, traps in the corners and slanted double panes.
local Sound = {}
local wood,dark,glass = 0x8a5f3b,0x23282a,M.pane+0xe2eeee

-- A row of cloth panels in wooden frames. The colours take turns.
function Sound.panels(pen,side,from,to,low,high,colors,frame)
    local count = math.max(1,math.floor((to-from)/1.15+0.5))
    local w = (to-from)/count
    for i=1,count do
        local k = pen:wall(side,from+(i-0.5)*w,low,w/2,0.005)
        k:bevel(0,(high-low)/2,0.045,w-0.1,high-low,0.09,colors[(i-1)%#colors+1],0.025)
        if frame then
            for s=-1,1,2 do
                k:box(s*(w/2-0.045),(high-low)/2,0.05,0.03,high-low+0.03,0.1,frame)
                k:box(0,(high-low)/2+s*(high-low)/2,0.05,w-0.06,0.03,0.1,frame)
            end
        end
    end
end

-- Vertical slats in front of dark cloth. Wide and narrow gaps take turns, as the sound needs it.
function Sound.slats(pen,side,from,to,low,high,color)
    local k = pen:wall(side,(from+to)/2,low,(to-from)/2,0.005)
    local w,h = to-from,high-low
    k:box(0,h/2,0.02,w,h,0.04,dark)
    local at,i = 0.03,0
    while at<w-0.06 do
        local wide = ({0.07,0.04,0.09,0.05})[i%4+1]
        k:box(-w/2+at+wide/2,h/2,0.065+(i%3)*0.01,wide,h,0.05,color or wood)
        at,i = at+wide+({0.035,0.055,0.025})[i%3+1],i+1
    end
    for s=0,1 do k:box(0,s*h,0.05,w,0.04,0.1,color or wood) end
end

-- Wells of different depth after a row of quadratic residues.
function Sound.diffuser(pen,side,along,low,w,h,color)
    local k = pen:wall(side,along,low,w/2,0.005)
    local depth,count = {0,1,4,2,2,4,1},math.max(7,math.floor(w/0.11+0.5))
    local cell = w/count
    for i=0,count-1 do
        local d = 0.05+depth[i%7+1]*0.045
        k:box(-w/2+(i+0.5)*cell,h/2,d/2,cell-0.018,h,d,color or wood)
        k:box(-w/2+i*cell,h/2,0.125,0.018,h,0.25,color or wood)
    end
    k:box(w/2,h/2,0.125,0.018,h,0.25,color or wood)
    for s=0,1 do k:box(0,s*h,0.125,w+0.02,0.03,0.26,color or wood) end
end

-- Blocks of many heights on one board scatter the sound of the rear wall.
function Sound.skyline(pen,side,along,low,w,h,color)
    local k = pen:wall(side,along,low,w/2,0.005)
    k:box(0,h/2,0.02,w,h,0.04,color or wood)
    local columns,rows = math.floor(w/0.16),math.floor(h/0.16)
    for i=0,columns-1 do
        for j=0,rows-1 do
            local d = 0.03+((i*7+j*13+i*j*3)%6)*0.034
            k:box(-w/2+(i+0.5)*w/columns,(j+0.5)*h/rows,0.04+d/2,w/columns-0.008,h/rows-0.008,d,color or wood)
        end
    end
end

-- A cloud hangs from four wires below the ceiling, tilted, with lamps in its belly.
function Sound.cloud(pen,x,z,w,d,y,color,lamps,tilt)
    local k = pen:at(x,y,z)
    local lean = tilt or 0.1
    Form.slope(k,w/2,d/2,lean,-d/2,-lean,0.09,color)
    for a=-1,1,2 do for b=-1,1,2 do
        k:rod(a*(w/2-0.15),b*lean*0.8,b*(d/2-0.15),a*(w/2-0.15),pen.clear-y,b*(d/2-0.15),0.006,0x9da3a2,3)
    end end
    for i=1,lamps or 0 do
        local u = (i-(lamps+1)/2)*w/lamps
        k:tube(u,-0.14,0,u,-0.09,0,0.085,0.085,12,dark)
        k:tube(u,-0.146,0,u,-0.14,0,0.062,0.062,10,0x01ffe3b0)
    end
    if lamps and lamps>0 then pen:light(x,y-0.3,z,math.max(5,w+3)) end
end

-- Cloth across a corner from floor to ceiling. Signs name the corner.
function Sound.trap(pen,sx,sz,size,color,high)
    local h = high or pen.clear
    local ax = pen:spot(sx<0 and "x1" or "x2",sz*(pen.hd-0.4),0.2)
    local _,az = pen:spot(sz<0 and "z1" or "z2",sx*(pen.hw-0.4),0.2)
    local k = pen:at(ax,0,az,0)
    local a,b = {-sx*size,0,0},{0,0,-sz*size}
    if sx*sz>0 then a,b = b,a end
    Form.quad(k,{a[1],0,a[3]},{b[1],0,b[3]},{b[1],h,b[3]},{a[1],h,a[3]},color)
    for i=0,4 do
        local y = (i+0.5)*h/5
        Form.quad(k,{a[1]*1.01,y-0.02,a[3]*1.01},{b[1]*1.01,y-0.02,b[3]*1.01},{b[1]*1.01,y+0.02,b[3]*1.01},{a[1]*1.01,y+0.02,a[3]*1.01},wood)
    end
    pen:block(ax-sx*size*0.3,az-sz*size*0.3,size*0.6,size*0.6,h)
end

-- The second pane of a studio window leans, so that no echo finds its way back. The reveal around it is deep.
function Sound.pane(pen,side,along,low,w,h,frame)
    local k = pen:wall(side,along,low,w/2)
    local deep,lean = 0.24,0.1
    local a,b = deep-0.03,deep-0.03-lean
    Form.quad(k,{-w/2,0,b},{w/2,0,b},{w/2,h,a},{-w/2,h,a},glass)
    Form.quad(k,{w/2,0,b-0.012},{-w/2,0,b-0.012},{-w/2,h,a-0.012},{w/2,h,a-0.012},glass)
    for s=-1,1,2 do
        k:box(s*(w/2+0.05),h/2,deep/2,0.1,h+0.2,deep,frame)
        k:box(0,h/2+s*(h/2+0.05),deep/2,w,0.1,deep,frame)
    end
end

-- A movable screen on feet, cloth on one side and slats on the other.
function Sound.gobo(pen,x,z,yaw,w,h,color)
    pen:block(x,z,w,0.16,h,yaw)
    local k = pen:at(x,0,z,yaw)
    k:box(0,h/2+0.06,0,w,h-0.06,0.1,wood)
    k:bevel(0,h/2+0.06,0.06,w-0.1,h-0.16,0.06,color,0.03)
    for i=-3,3 do k:box(i*w/7.4,h/2+0.06,-0.06,w/11,h-0.14,0.03,0xa67a4c) end
    for s=-1,1,2 do
        k:box(s*(w/2-0.1),0.06,0,0.05,0.05,0.5,dark)
        for t=-1,1,2 do k:ball(s*(w/2-0.1),0.03,t*0.22,0.03,dark) end
    end
end

function Sound.stand(pen,x,z,yaw,sheets)
    local k = pen:at(x,0,z,yaw)
    for i=0,2 do
        local a = i*2*math.pi/3+0.3
        k:rod(0,0.16,0,0.24*math.sin(a),0.01,0.24*math.cos(a),0.011,dark,5)
    end
    k:post(0,0.1,0,0.013,0.98,dark)
    Form.slope(k,0.25,0.06,1.02,-0.08,1.34,0.012,dark)
    if sheets then for s=-1,1,2 do Form.quad(k,{s*0.115-0.105,1.045,0.06},{s*0.115+0.105,1.045,0.06},{s*0.115+0.105,1.32,-0.06},{s*0.115-0.105,1.32,-0.06},0xeee7d4) end end
end

-- A microphone on a long boom, its counterweight at the back.
function Sound.boom(pen,x,z,yaw,reach,y)
    local k = pen:at(x,0,z,yaw)
    for i=0,2 do
        local a = i*2*math.pi/3
        k:rod(0,0.3,0,0.38*math.sin(a),0.02,0.38*math.cos(a),0.014,dark,5)
    end
    k:post(0,0.02,0,0.016,y,dark)
    k:rod(0,y-0.16,-reach*0.35,0,y+0.3,reach,0.012,0xa8adab,6)
    k:tube(0,y-0.18,-reach*0.4,0,y-0.13,-reach*0.3,0.05,0.05,8,dark)
    k:tube(0,y+0.04,reach,0,y+0.26,reach,0.032,0.032,10,0xb9b6aa)
    k:tube(0,y-0.02,reach,0,y+0.04,reach,0.026,0.032,10,dark)
end

-- Cables leave a box in the wall and run loosely to where they are needed. Points are x and z.
function Sound.cable(pen,color,points)
    local list = {}
    for i=1,#points,2 do
        list[#list+1],list[#list+2],list[#list+3] = points[i],0.012,points[i+1]
    end
    pen:at(0,0,0):cord(0.011,color,list)
end

function Sound.coil(pen,x,z,color)
    local k = pen:at(x,0,z)
    for i=0,2 do k:loop(0.01*i,0.015+i*0.018,0.012*i,0.17-i*0.012,0.17-i*0.012,0.01,color,false,12) end
end

-- The stage box with its rows of sockets.
function Sound.sockets(pen,side,along,low)
    local k = pen:wall(side,along,low,0.25,0.01)
    k:bevel(0,0.14,0.04,0.5,0.28,0.08,0x3a4144,0.015)
    for i=0,15 do k:tube(-0.19+(i%8)*0.054,0.09+math.floor(i/8)*0.1,0.08,-0.19+(i%8)*0.054,0.09+math.floor(i/8)*0.1,0.09,0.018,0.018,8,i%5==0 and 0xc2503c or 0xaeb3b0) end
end

-- Red lamp beside the door: a take is running.
function Sound.signal(pen,side,along)
    local k = pen:wall(side,along,2.3,0.2,0.005)
    k:bevel(0,0.08,0.05,0.34,0.16,0.1,0x2a2f31,0.02)
    k:box(0,0.08,0.104,0.28,0.1,0.008,0x01ff4a35)
end

-- Hooks with headphones and coiled leads.
function Sound.hooks(pen,side,along,w,seed)
    local k = pen:wall(side,along,1.5,w/2,0.005)
    k:box(0,0.1,0.02,w,0.1,0.04,wood)
    for i=0,math.floor(w/0.24)-1 do
        local u = -w/2+0.14+i*0.24
        k:rod(u,0.1,0.03,u,0.12,0.1,0.01,0xb08d4c,5)
        if (i+seed)%3==0 then
            k:loop(u,-0.06,0.08,0.085,0.14,0.012,dark,true,10)
            for s=-1,1,2 do k:ball(u+s*0.08,-0.17,0.08,0.05,dark) end
        else k:loop(u,-0.1,0.07,0.09,0.2,0.014,({0x2b3033,0x8c3e32,0x35586a})[(i+seed)%3+1],true,10) end
    end
end

return Sound
