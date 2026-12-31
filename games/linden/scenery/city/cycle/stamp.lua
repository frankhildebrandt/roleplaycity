local Loft = require("games.linden.scenery.city.cycle.loft")
local Stamp = {}
Stamp.__index = Stamp
local roles = setmetatable({}, {__index = function(_, role) return role end})

function Stamp.new(model)
    return setmetatable({model = model}, Stamp)
end

-- Geometry probes and older clients can still replay the Lua triangles.
function Stamp:tri(x, y, z, u, v, w, a, b, d, role)
    local p, n, runs = self.points, self.count, self.runs
    p[n+1], p[n+2], p[n+3], p[n+4], p[n+5], p[n+6], p[n+7], p[n+8], p[n+9] = x, y, z, u, v, w, a, b, d
    if not runs[#runs] or runs[#runs].role ~= role then runs[#runs+1] = {role = role, first = n+1} end
    self.count, runs[#runs].last = n+9, n+9
end

local function replay(self, k, look)
    if not self.points then
        self.points, self.runs, self.count = {}, {}, 0
        self.model(self, roles)
    end
    local g, p, c, s = k.g, self.points, k.c, k.s
    local ox, oy, oz = k.x, k.y, k.z
    for _, run in ipairs(self.runs) do
        local color = look[run.role]
        for i = run.first, run.last, 9 do
            local x, z, u, w, a, d = p[i], p[i+2], p[i+3], p[i+5], p[i+6], p[i+8]
            g:triangle(ox+x*c+z*s, oy+p[i+1], oz+z*c-x*s, ox+u*c+w*s, oy+p[i+4], oz+w*c-u*s,
                       ox+a*c+d*s, oy+p[i+7], oz+d*c-a*s, color)
        end
    end
end

-- Each corner stores a palette slot until the copy is placed. Keep the optional parts at either end.
local function prepare(body, detail, basket, stand)
    local source, names, slots = Geometry.new(), {}, {}
    local k = {}
    function k:tri(x,y,z, u,v,w, a,b,d, role)
        local slot = slots[role]
        if not slot then
            slot = #names+1
            slots[role], names[slot] = slot, role
        end
        source:triangle(x,y,z, u,v,w, a,b,d, slot)
    end
    if basket then basket.model(k, roles) end
    local form = {source = source, names = names, bodyStart = source:triangles()}
    body.model(k, roles)
    form.bodyEnd = source:triangles()
    if stand then stand.model(k, roles) end
    form.total = source:triangles()

    if basket and detail == 0 then
        -- Only a black tyre shares a highlight between its sidewall and shoulder.
        local remap = {}
        for i = 1, #names do remap[i] = i end
        remap[slots.wall] = slots.rubber
        form.blackTyres = Geometry.new()
        form.blackTyres:stamp(source, 0, 0, 0, 0, remap)
        -- Match Loft.round, leaving the basket flat in both variants.
        source:smooth(62, form.bodyStart)
        form.blackTyres:smooth(62, form.bodyStart)
    end
    return form
end

function Stamp:draw(k, look, basket, stand, loaded, parked)
    if not k.g.stamp then
        if not basket then return replay(self, k, look) end
        if loaded then replay(basket, k, look) end
        return Loft.round(k, function()
            replay(self, k, look)
            if stand and parked then replay(stand, k, look) end
        end)
    end
    if not self.form then self.form = prepare(self, k.detail, basket, stand) end
    local form, palette = self.form, {}
    for i, name in ipairs(form.names) do palette[i] = look[name] end
    local source = look.wall == look.rubber and form.blackTyres or form.source
    local first, limit = loaded and 0 or form.bodyStart, parked and form.total or form.bodyEnd
    k.g:stamp(source, k.x, k.y, k.z, k.yaw, palette, first, limit)
end

return Stamp
