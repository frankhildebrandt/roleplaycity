local Catalog = require("games.linden.tattoos.catalog")
local Gizmo = require("games.linden.tattoos.gizmo")
local Layer = require("games.linden.tattoos.layer")

-- The pending designs of one visit, from the lowest layer to the top. studio.design is always one of them.
-- Only the selected stencil may still wait for its place on the skin.
local Stencils = {limit = Layer.batch}

local function copy(design)
    local result = {}
    for key, value in pairs(design) do result[key] = value end
    return result
end

local function activate(studio, index)
    studio.active, studio.design = index, studio.stencils[index]
    studio.page, studio.covered = Catalog.pages[studio.design.motif], nil
end

function Stencils:remember()
    local state = {active=self.active}
    for i, design in ipairs(self.stencils) do state[i] = copy(design) end
    self.history[#self.history+1] = state
    if #self.history > 64 then table.remove(self.history, 1) end
end

function Stencils:undo()
    local state = table.remove(self.history)
    if not state then return end
    self.stencils = state
    activate(self, state.active)
    self:preview()
end

function Stencils:placed()
    local count = 0
    for _, design in ipairs(self.stencils) do
        if design.face then count = count+1 end
    end
    return count
end

function Stencils:select(index)
    local target = self.stencils[index]
    if not target or target == self.design then return end
    if not self.design.face then
        table.remove(self.stencils, self.active)
        if self.active < index then index = index-1 end
    end
    activate(self, index)
    self:preview()
    Gizmo.show(self.editor.preview, target)
    return true
end

-- A further stencil starts with the current look above all others and waits for a click.
function Stencils:add(x, y)
    if self.clinic then return end
    if not self.design.face then return x and self:place(x, y) end
    if #self.stencils >= Stencils.limit then
        self.editor.error = "Höchstens " .. Stencils.limit .. " Schablonen auf einmal."
        return
    end
    self:remember()
    local design = copy(self.design)
    design.face, design.u, design.v = nil, nil, nil
    self.stencils[#self.stencils+1] = design
    activate(self, #self.stencils)
    self:preview()
    if x and not self:place(x, y, true) then return self:undo() end
    return true
end

-- The last stencil keeps its settings and only leaves the skin.
function Stencils:discard()
    if #self.stencils == 1 and not self.design.face then return end
    self:remember()
    if #self.stencils > 1 then
        table.remove(self.stencils, self.active)
        activate(self, math.max(1, self.active-1))
    else
        local d = self.design
        d.face, d.u, d.v, self.covered = nil, nil, nil, nil
    end
    self:preview()
    return true
end

function Stencils:reorder(index, dragging)
    index = math.max(1, math.min(#self.stencils, index))
    if index == self.active then return end
    if not dragging then self:remember() end
    table.insert(self.stencils, index, table.remove(self.stencils, self.active))
    self.active = index
    self:preview()
    return true
end

-- Shift all strengths by the same step and keep their differences until one reaches its end stop.
function Stencils:balance(base, change, dragging)
    local changed
    for i, design in ipairs(self.stencils) do
        local value = math.max(5, math.min(100, base[i]+change))
        if value ~= design.strength then
            if not changed and not dragging then self:remember() end
            design.strength, changed = value, true
        end
    end
    if changed then self:preview() end
    return changed
end

-- One stray key must not throw away a composed sleeve.
function Stencils:leave()
    local count, now = self:placed(), clock.now()
    if count < 2 or self.leaving and now < self.leaving then return self.editor:finish() end
    self.leaving = now+4
    self.editor.error = "Noch einmal, um " .. count .. " Schablonen zu verwerfen."
end

-- Every stencil keeps its own canvas. A change repaints one of them and restacks the rest.
function Stencils:preview()
    local player, painted, codes = self.editor.preview.player, {}, {}
    self.layer = Layer.encode(self.design)
    for _, design in ipairs(self.stencils) do codes[#codes+1] = Layer.encode(design) end
    local data = table.concat(codes)
    if data ~= self.data then
        self.data, player.ink = data, self.original
        for _, code in ipairs(codes) do
            local canvas = painted[code] or self.painted[code]
            if not canvas then
                canvas = InkCanvas.new()
                assert(canvas:append(code))
            end
            painted[code] = canvas
        end
        self.painted = painted
        if #codes > 0 then
            local draft = painted[codes[1]]
            if #codes > 1 then
                draft = InkCanvas.new()
                for _, code in ipairs(codes) do draft:stack(painted[code]) end
            end
            player.ink = {original=self.original, base=self.original.base, canvas=self.original.canvas, draft=draft}
        end
    end
    self.editor.error = nil
end

return Stencils
