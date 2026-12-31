local M = require("games.linden.scenery.materials")
local tau = 2*math.pi
-- Relative widths of the folds. They are nearly even at the rail and drift apart where the cloth hangs free.
local loose = {1.45,0.55,1.2,0.7,1.35,0.6,1.15}
-- Rows run from the rail at 0 through the tie at 1 to the hem at 2. The close pair marks the hem seam.
local rows = {
    [0]={0,0.15,0.32,0.5,0.67,0.82,0.93,1,1.05,1.14,1.3,1.55,1.914,1.921,2},
    {0,0.4,0.75,1,1.13,1.4,2},
}
-- Steps across one fold from valley to valley. The second number is the distance from a turn and shrinks in tight folds.
local turns = {
    [0]={{0,0.07},{0,0.15},{0.5,-0.15},{0.5,-0.07},{0.5,0},{0.5,0.07},{0.5,0.15},{1,-0.15},{1,-0.07},{1,0}},
    {{0.25,0},{0.5,0},{0.75,0},{1,0}},
}

-- A heavier fold near the hem follows a narrower pleat at the rail. The hems never dip below the support.
-- Without a material of its own the cloth stays plain.
local function drape(_,k,x,y,z,w,h,depth,folds,tint,material)
    local color = (material or M.wear)+tint
    local steps = k.detail==0 and 8 or 4
    local count = folds*steps
    local first = k.detail==0 and k.g.smooth and k.g:triangles()
    local function edge(i)
        local t = i*tau/steps
        local phase = 0.13*math.sin(0.35*t)
        local sag = 0.011*(1-math.cos(t))
        return x+w*(i/count-0.5), y+sag, z+depth*math.cos(t+phase), z+0.78*depth*math.cos(t)
    end
    local a,b,c,d = edge(0)
    for i=1,count do
        local u,v,s,t = edge(i)
        k:tri(a,b,c,u,v,s,u,y+h,t,color)
        k:tri(a,b,c,u,y+h,t,a,y+h,d,color)
        a,b,c,d = u,v,s,t
    end
    if first then k.g:smooth(65,first) end
end

local function mix(a,b,t) return a+(b-a)*t end

-- Return the outer edge, the leading edge and the height of a row. Slack cloth hangs before it sweeps into the tie,
-- then flares briefly and falls straight.
local function outline(p,row)
    if row<=1 then
        local sweep = 1-row^1.4
        return mix(p.x+p.grip,p.outer,sweep),mix(p.x-p.grip,p.leading,sweep),mix(p.top,p.tie,row)
    end
    local half = mix(p.hem,p.grip,(2-row)^3)
    return p.x+half,p.x-half,mix(p.tie,p.floor,row-1)
end

-- Return where the valley after this fold runs, counted in folds. Valleys wander down the cloth, its edges stay straight.
local function valley(widths,fold,row)
    local n,sum = #widths,0
    if fold==0 or fold==n then return fold end
    for i=1,fold do sum = sum+widths[i] end
    return mix(fold,sum,mix(0.4,1,row/2))+0.12*math.sin(2.6*row+2.4*fold)
end

-- Round one fold at its crest and in both valleys, with steep sides between them. The width of the cloth is fixed, so
-- the folds deepen wherever the outline narrows.
local function pleat(p,row,from,to,n,step)
    local outer,leading,y = outline(p,row)
    local width,share = outer-leading,to-from
    -- The cord evens out the folds and presses them into an oval bundle.
    local grip = math.max(0,1-math.abs(row-1)/0.3)
    local oval = math.sqrt(1-0.8*(2*(from+share*step[1])/n-1)^2)
    local depth = math.sqrt(p.cloth^2-width^2)/(2*n)*mix(1,oval,grip)
    local crest = mix(math.sqrt(share),1,grip)
    local q = step[1]+step[2]*math.min(1,1.5*share*width/(n*depth*crest))
    local u = (from+share*(q+0.06*math.sin(2*tau*q)))/n
    -- The leading edge takes the longer way to the tie and ends higher above the floor.
    local detour,fall = mix(p.outer-p.x-p.grip,p.leading-p.x+p.grip,u),p.top-p.tie
    y = y+math.max(0,row-1)*(math.sqrt(detour^2+fall^2)-fall)
    local seam = row>1.92 and 0.004 or 0
    return {mix(outer,leading,u),y,p.z+depth*(crest*(0.5-0.5*math.cos(tau*q))-0.5)+seam,0.008+2*seam}
end

-- Reverse the folds on the other side, so a pair of curtains never mirrors exactly.
local function sheet(k,side,p)
    local n,widths = #loose,{}
    for i,width in ipairs(loose) do widths[side>0 and i or n+1-i] = width end
    local grid = {}
    for i,row in ipairs(rows[k.detail]) do
        local line,from = {pleat(p,row,0,valley(widths,1,row),n,{0,0})},0
        for fold=1,n do
            local to = valley(widths,fold,row)
            for _,step in ipairs(turns[k.detail]) do line[#line+1] = pleat(p,row,from,to,n,step) end
            from = to
        end
        grid[i] = line
    end
    return grid
end

-- Draw a heavy velvet curtain swept to one side and gathered by a tie. Both faces, the side edges and the hem are closed.
-- Side is 1 when the outer edge lies towards +X, otherwise -1 mirrors the sheet.
local function tied(k,side,p,tint)
    local first = k.detail==0 and k.g.smooth and k.g:triangles()
    local color,grid = M.velvet+tint,sheet(k,side,p)
    local function tri(ax,ay,az,bx,by,bz,cx,cy,cz)
        if side>0 then return k:tri(ax,ay,az,bx,by,bz,cx,cy,cz,color) end
        k:tri(-ax,ay,az,-cx,cy,cz,-bx,by,bz,color)
    end
    local function rim(a,b)
        tri(a[1],a[2],a[3],a[1],a[2],a[3]-a[4],b[1],b[2],b[3]-b[4])
        tri(a[1],a[2],a[3],b[1],b[2],b[3]-b[4],b[1],b[2],b[3])
    end
    for i=2,#grid do
        local above,below = grid[i-1],grid[i]
        for j=2,#above do
            local a,b,c,d = above[j-1],above[j],below[j],below[j-1]
            tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3])
            tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3])
            tri(a[1],a[2],a[3]-a[4],c[1],c[2],c[3]-c[4],b[1],b[2],b[3]-b[4])
            tri(a[1],a[2],a[3]-a[4],d[1],d[2],d[3]-d[4],c[1],c[2],c[3]-c[4])
        end
        rim(below[1],above[1])
        rim(above[#above],below[#below])
    end
    local hem = grid[#grid]
    for j=2,#hem do rim(hem[j],hem[j-1]) end
    if first then k.g:smooth(80,first) end
end

return setmetatable({tied=tied},{__call=drape})
