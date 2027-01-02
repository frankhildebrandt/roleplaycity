local Glass = require("games.linden.vehicles.glass")
-- Keeps the finished shape of a body. Working out its surfaces takes much longer than drawing them, and a new coat of
-- paint changes only colours.
local Cast = {paint = -1, roof = -2}
Cast.__index = Cast

function Cast.new()
    return setmetatable({faces = {}, parts = {}}, Cast)
end

function Cast:triangle(ax,ay,az, bx,by,bz, cx,cy,cz, color)
    local list, n = self.faces, #self.faces
    list[n+1], list[n+2], list[n+3], list[n+4], list[n+5] = ax, ay, az, bx, by
    list[n+6], list[n+7], list[n+8], list[n+9], list[n+10] = bz, cx, cy, cz, color
end

-- Let "shape" build each level of a model once. Returns a function that draws a level in two colours.
function Cast.keep(shape)
    local casts = {}
    return function(g, level, paint, roof)
        if not casts[level] then
            casts[level] = Cast.new()
            shape(casts[level], level)
        end
        casts[level]:pour(g, paint, roof)
    end
end

-- The colour stands at another place in each call of these.
for name, place in pairs({box = 7, tube = 10, oval = 8}) do
    Cast[name] = function(self, ...)
        self.parts[#self.parts+1] = {name = name, place = place, ...}
    end
end

-- A mesh that only measures accepts no blended triangles and gets their first colour.
local function mixed(g, coats, colors)
    local a, b, c = unpack(colors)
    a, b, c = coats[a] or a, coats[b] or b, coats[c] or c
    return g.vertexColors and g:vertexColors(a, b, c) or a
end

function Cast:pour(g, paint, roof)
    local coats, list = {[Cast.paint] = paint, [Cast.roof] = roof}, self.faces
    for i = 1, #list, 10 do
        local color = list[i+9]
        g:triangle(list[i],list[i+1],list[i+2], list[i+3],list[i+4],list[i+5], list[i+6],list[i+7],list[i+8],
                   type(color) == "table" and mixed(g, coats, color) or coats[color] or color)
    end
    for _, part in ipairs(self.parts) do
        local color = part[part.place]
        part[part.place] = coats[color] or color
        g[part.name](g, unpack(part))
        part[part.place] = color
    end
    local front = Glass.front(self)
    if front then Glass.screen(g, front[1], front[2]) end
end

return Cast
