local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.kcpd.site")
local Glass = {}

-- The observer sees a tinted pane. The interview side always has opaque silver backing,
-- even when the client has disabled reflections or the mirror pass is busy elsewhere.
function Glass.add(b,x,y,z,w,h,yaw)
    local direction = math.cos(math.rad(yaw))
    local plane = Site.z+z+direction*0.055
    b:box(x,y,z,w,h,0.014,M.pane+0xdde8eb)
    b.mirrors = b.mirrors or {}
    table.insert(b.mirrors,{
        key="kcpd:"..z, nx=0, nz=direction, ux=-direction, uz=0, plane=plane*direction,
        left=-(Site.x+x)*direction-w/2, right=-(Site.x+x)*direction+w/2,
        bottom=b.y+y-h/2, top=b.y+y+h/2,
    })
end

function Glass.draw(meshes,renderer,camera,objects)
    local eye = camera.eye
    if not objects or not objects.worldMirrors or math.abs(eye.z-Site.z-30)>50 then return end
    for _,p in ipairs(objects.worldMirrors) do
        if eye.z*p.nz>p.plane and math.abs(eye.x-Site.x)<60 then
            meshes.model = meshes.model or StaticModel.new("assets/objects/kcpd_mirror/model.glb")
            renderer:objects(meshes.model,0,{(p.left+p.right)*p.ux/2,p.bottom,p.plane*p.nz,0,1})
        end
    end
end

return Glass
