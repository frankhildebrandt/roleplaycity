local Prop = {}
Prop.__index = Prop
local cache = {}
local models = {
    water = {"shop_wasser", 0.85, 0.089}, apple = {"shop_apfel", 0.84, 0.045},
    beer = {"kneipe_pils", 0.94, 0.078}, spirit = {"kneipe_roter_priel", 0.84, 0.078},
    pastry = {"croissant", 0.78, 0.036}, coffee = {"cappuccino", 0.83, 0.042},
}
local support = {bread = 0.047, pastry = 0.047, stew = 0.062, coffee = 0.056, parcel = 0.041}

-- Keep the article upright. Cups and flat goods rest on the open palms, bottles between the fingers.
function Prop.new(action)
    local under = support[action]
    return setmetatable({action = action, under = under or 0, side = under and 0.041 or 0.057,
        front = under and 0.019 or 0.016}, Prop)
end

function Prop:hold(frame, yaw)
    local p = frame:offset(frame:joint("middle_01_r"), -self.side, self.under, -self.front)
    self.x, self.y, self.z, self.yaw = p.x, p.y, p.z, yaw
end

-- These three hand-sized props have no freestanding counterpart in the shop.
local function make(action)
    local g = Geometry.new()
    if action == "bread" then
        for sign = -1, 1, 2 do
            g:box(0, sign*0.014, 0, 0.127, 0.020, 0.093, 0xa65730)
            g:box(0, sign*0.021, 0, 0.117, 0.009, 0.083, 0xf3cb87)
        end
        g:box(0, 0, 0, 0.136, 0.009, 0.101, 0xf5a926, 0.06, 0, 0)
        g:box(0, 0, 0, 0.061, 0.055, 0.11, 0xf6edd8)
    elseif action == "stew" then
        g:tube(0, -0.046, 0, 0, 0.03, 0, 0.046, 0.061, 24, 0xb66936)
        g:tube(0, 0.03, 0, 0, 0.041, 0, 0.065, 0.064, 24, 0xf5eed5)
        g:tube(0, -0.019, 0, 0, 0.009, 0, 0.053, 0.058, 24, 0x346d6e)
    else
        g:box(0, 0, 0, 0.12, 0.046, 0.083, 0xbe9059)
        g:box(0, 0, 0, 0.034, 0.047, 0.084, 0xf3e7d5)
        g:box(0, 0, 0, 0.121, 0.048, 0.003, 0x824523)
    end
    g:upload()
    return g
end

function Prop:draw(renderer)
    local action = self.action
    local model = models[action]
    if model then
        cache[action] = cache[action] or StaticModel.new("assets/objects/" .. model[1] .. "/model.glb")
        renderer:objects(cache[action], 0, {self.x, self.y-model[3], self.z, self.yaw, model[2]})
    else
        cache[action] = cache[action] or make(action)
        renderer:draw(cache[action], self.x, self.y, self.z, self.yaw, 0, 0)
    end
end

return Prop
