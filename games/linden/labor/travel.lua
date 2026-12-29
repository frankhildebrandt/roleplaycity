local Map = require("games.linden.map")
local Travel = {}
Travel.__index = Travel

-- Keep the regular map and destinations, with all actions confined to this simulation.
function Travel.new(ui)
    assert(ui.sim.soloLab and not ui.sim.profiles)
    local map = Map.new(ui.fonts)
    map:open(ui.me)
    local function dispatch(action)
        if ui.me.flight then ui.admin:send("admin flight off") end
        if ui.sim:action(ui.me,action) then
            ui.camera.yaw = -ui.me.yaw
        else
            map.active = true
        end
    end
    return setmetatable({map=map,ui=ui,dispatch=dispatch},Travel)
end

function Travel:control()
    self.map:control(0,self.ui.me,self.dispatch)
    return not self.map.active
end

function Travel:draw()
    self.map:render(self.ui.me,self.ui.time)
end

return Travel
