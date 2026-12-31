local Frame = require("games.linden.scenery.city.frame")
local Linen = {thickness=0.013}

-- Three folds of cloth with soft edges. A woven stripe runs along the hem of the top layer.
local function folded(color,stripe)
    local g = Geometry.new()
    local k = Frame.new(g,{x=0,z=0},{x=0,y=0,z=0,yaw=0},0)
    k:bevel(0,0.0025,0,0.216,0.005,0.158,color,0.016,0.002,true)
    k:bevel(0.004,0.0065,0.003,0.206,0.004,0.15,color,0.018,0.002,true)
    k:bevel(-0.003,0.0105,-0.002,0.198,0.005,0.144,color,0.02,0.0025,true)
    for i=0,1 do k:box(-0.003,0.01305,0.049+i*0.009,0.196,0.0003,0.003,stripe) end
    g:upload()
    return g
end

-- Show the cloth only as close as the glasses beside it are visible.
function Linen.draw(renderer,set,distance)
    if distance>14^2 then return end
    local post,a,fold = set.post,set.actor,set.work.fold
    set.linen = set.linen or folded(post.cloth,post.stripe)
    local c,s = math.cos(a.yaw),math.sin(a.yaw)
    renderer:draw(set.linen,a.x+fold.x*c-fold.z*s,post.top,a.z-fold.x*s-fold.z*c,a.yaw+fold.turn,0,0)
end

return Linen
