local strap = require("games.linden.character.accessories.kaizeug.strap")
local rubber, slate, metal, mint = 0x141b29, 0x30465a, 0xc3cfdd, 0x54ddcd

-- The umpire's steel arches bow away from the nose, leaving the full sight line open.
return function(mesh, look, far)
    local female = look.body == 2
    local depth = female and (look.profile == 2 and 185 or 197) or 211
    local width = (female and 95 or 101)+1.4*math.max(0, 5-look.shape)
    local length = (female and 0.91 or 1)+0.018*(look.chinHeight-4)
    local function at(u, y, lift)
        local lower = math.max(0, -y-42)/97
        local x = width*u*(1-0.18*lower^2)
        return {x, y*length, -depth+90*u*u+29*lower^2-(lift or 0)}
    end
    local function rail(line, radius, color)
        for i = 2, #line do mesh:tube(line[i-1], line[i], radius, color, nil, far and 4 or 6) end
    end
    local function bow(half, y, rise, lift, radius, color)
        local line, n = {}, far and 10 or 20
        for i = 0, n do
            local u = 2*i/n-1
            line[i+1] = at(u*half, y+rise*u*u, lift)
        end
        rail(line, radius, color)
    end
    strap(mesh, look, far, at(0.94, 20, -8), at(-0.94, 20, -8), 23, 12, rubber, mint)
    bow(0.85, 45, -16, -24, 19, rubber)
    bow(0.85, 45, -16, -12, 12, slate)
    bow(0.64, -121, 26, -19, 19, rubber)
    bow(0.64, -122, 26, -7, 11, slate)
    bow(0.94, 31, -8, 0, 4.3, metal)
    bow(0.94, -25, -5, 0, 4.3, metal)
    bow(0.86, -85, 13, 0, 4, metal)
    bow(0.59, -134, 19, 0, 4, metal)
    if not far then
        bow(0.86, 54, -13, -2, 3.8, metal)
        bow(0.91, -55, 1, 0, 3.9, metal)
    end
    for sign = -1, 1, 2 do
        local function p(u, y) return at(sign*u, y, 1) end
        rail({p(0.85, 42), p(0.94, 24), p(0.94, -30), p(0.91, -54), p(0.86, -72),
              p(0.59, -115), p(0.56, -121)}, 4.5, metal)
        rail({p(0.65, 48), p(0.72, 26), p(0.72, -28), p(0.64, -78), p(0.46, -122)}, 3.7, slate)
        rail({p(0.19, -25), p(0.23, -55), p(0.24, -84), p(0.15, -133)}, 4, metal)
        if not far then
            rail({p(0.49, -26), p(0.53, -55), p(0.46, -81), p(0.37, -127)}, 3.5, metal)
            rail({p(0.29, 31), p(0.31, 54)}, 4, metal)
        end
        mesh:tube(at(sign*0.94, 15, -16), at(sign*0.94, 15, 5), 10, rubber, 9.5, far and 6 or 14)
        mesh:tube(at(sign*0.94, 15, 5), at(sign*0.94, 15, 8), 6, mint, 5, 10)
    end
end
