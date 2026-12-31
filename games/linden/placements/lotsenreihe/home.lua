local Home = {}
Home.__index = Home

function Home.new(site, floor, lights)
    return setmetatable({site = site, floor = floor, lights = lights}, Home)
end

function Home:put(id, x, z, yaw, lift, scale)
    return self.site:place(id, {x = x, z = z, yaw = yaw, lift = self.floor+(lift or 0), scale = scale})
end

-- Offsets are relative to the terrain, even when the parent is itself a piece of furniture.
function Home:at(item)
    local site = self.site.world:group({x = item.x, z = item.z, yaw = math.deg(item.yaw)})
    return Home.new(site, item.y - site.world.height(item.x, item.z), self.lights)
end

function Home:light(item, down, forward, range, power, open)
    self.lights[#self.lights+1] = {
        x = item.x+item.s*forward, y = item.y-down, z = item.z+item.c*forward,
        radius = range, color = open and 0xffc882 or 0xffdfae, power = power, open = open,
    }
end

function Home:pendants(height, points)
    for _, p in ipairs(points) do
        local lamp = self:put(p[3] or "lotsen_pendel", p[1], p[2], 0, height-.012)
        self:light(lamp, .76, 0, 5.18, .58)
    end
end

function Home:bed(x, z, yaw, double)
    local frame = self:at(self:put(double and "motel_doppelbett" or "motel_einzelbett", x, z, yaw))
    for _, lane in ipairs(double and {-.43, .43} or {0}) do
        frame:put("motel_kissen", lane, -.625, 0, .585)
        frame:put("motel_zierkissen", lane, -.625, 0, .585)
    end
    for _, side in ipairs(double and {-1.29, 1.29} or { .94 }) do
        frame:put("motel_nachttisch", side, -.752)
        if side > 0 then
            local lamp = frame:put("motel_tischlampe", side, -.752, 0, .57)
            self:light(lamp, -.306, .215, 2.69, .50)
        else
            frame:put("krankenhaus_zeitschrift", side, -.752, 12, .57)
        end
    end
end

function Home:vanity(x, z, yaw)
    local sink = self:at(self:put("motel_waschtisch", x, z, yaw))
    sink:put("motel_spiegel", 0, -.233, 0, 1.591)
    local lamp = sink:put("motel_wandleuchte", 0, -.271, 0, 2.197)
    self:light(lamp, .153, .411, 3.8, .54)
end

function Home:kitchen(x, z, yaw, pot, fitted)
    local unit = self:at(self:put(fitted and "lotsen_einbaukueche" or "lotsen_kombuese", x, z, yaw))
    if not fitted then unit:put("polizei_kuehlschrank", yaw == 90 and -1.74 or 1.74, 0) end
    unit:put(pot and "restaurant_topf" or "restaurant_pfanne", -.859, 0, pot and 0 or -12, .937)
    unit:put("restaurant_brett", -.14, .02, -5, .92)
    unit:put(pot and "restaurant_zitrone" or "shop_apfel", -.161, .047, 12, .964)
    unit:put("shop_salz", .194, -.226, 11, .92)
end

function Home:island(x, z, yaw)
    local unit = self:at(self:put("lotsen_insel", x, z, yaw))
    for _, side in ipairs({-1, 1}) do unit:put("kneipe_barhocker", side*.51, .884, 180) end
    unit:put("shop_papiertuete", -.74, -.14, 21, .924)
    unit:put("shop_birne", -.493, .071, 16, .924)
    unit:put("shop_apfel", -.286, .184, 27, .924)
    unit:put("restaurant_krug", .648, .087, 9, .924)
end

function Home:dine(x, z, yaw, family)
    local dining = self:at(self:put(family and "restaurant_tisch" or "restaurant_rundtisch", x, z, yaw))
    for _, side in ipairs({-1, 1}) do
        for _, u in ipairs(family and {-.46, .46} or {0}) do
            dining:put("restaurant_stuhl", u, side*(family and .94 or .99), side > 0 and 180 or 0)
            dining:put("restaurant_teller", u, side*.315, 0, .771)
            dining:put("restaurant_glas", u+.231*side, side*.207, 0, .771)
        end
    end
    dining:put("restaurant_vase", 0, 0, 0, .771)
    dining:put("restaurant_strandflieder", 0, 0, 0, .913, .324)
end

function Home:television(x, z, yaw)
    local unit = self:at(self:put("lotsen_lowboard", x, z, yaw))
    unit:put("lotsen_fernseher", 0, -.063, 0, .616)
    unit:put("kneipe_windlicht", -.873, .023, 0, .616)
end

function Home:coffee(x, z, lift)
    local top = self:at(self:put("friseur_couchtisch", x, z, 0, lift))
    top:put("krankenhaus_zeitschrift", -.091, -.032, -21, .484)
    top:put("polizei_becher", .199, .107, 28, .484)
end

function Home:desk(x, z, yaw)
    local desk = self:at(self:put("polizei_schreibtisch", x, z, yaw))
    desk:put("polizei_drehstuhl", .02, .961, 180)
    desk:put("speicher_laptop", -.12, .024, 0, .761)
    desk:put("polizei_schreibtischlampe", .649, -.26, -18, .77)
    desk:put("restaurant_buch", -.612, .032, -7, .77)
end

return Home
