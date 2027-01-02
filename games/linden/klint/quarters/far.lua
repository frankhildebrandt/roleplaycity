local Far = {}
Far.__index = Far
-- Smallest area in square metres that still covers a few pixels from the next streets.
local face,slab,bar = 0.17,0.32,0.25

-- A mesh that lets only large surfaces through: awnings, boards, banners and posts stay, ornaments and plants drop out
-- and cloth hangs still.
-- Fronts keep a single description for all distances.
function Far.new(mesh) return setmetatable({mesh=mesh},Far) end

function Far:triangle(x,y,z,u,v,w,a,b,c,...)
    local nx,ny,nz = (v-y)*(c-z)-(w-z)*(b-y),(w-z)*(a-x)-(u-x)*(c-z),(u-x)*(b-y)-(v-y)*(a-x)
    if nx*nx+ny*ny+nz*nz>=4*face*face then self.mesh:triangle(x,y,z,u,v,w,a,b,c,...) end
end

function Far:box(x,y,z,w,h,d,...)
    if w*h*d/math.min(w,h,d)>=slab then self.mesh:box(x,y,z,w,h,d,...) end
end

function Far:tube(x,y,z,u,v,w,r,tip,...)
    local length = math.sqrt((x-u)^2+(y-v)^2+(z-w)^2)
    if length*(r+tip)>=bar then self.mesh:tube(x,y,z,u,v,w,r,tip,...) end
end

function Far:oval() end
function Far:plant() end
function Far:still() end
function Far:hem() end
function Far:flag() end
function Far:vertexCount() return self.mesh:vertexCount() end

return Far
