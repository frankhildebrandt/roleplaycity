-- Keep camera, pose and materials fixed across geometry variants. Only the test waits for CPU work.
return function(distance)
    local Avatar = require("games.linden.avatar")
    local draw = Avatar.draw
    local clothing = {[4] = true, [14] = true, [15] = true, [16] = true, [17] = true, [18] = true}
    local body = os.getenv("RPC_BODY_LOD") ~= "0"
    local outfit = body and os.getenv("RPC_OUTFIT_LOD") ~= "0"
    function Avatar:draw(target, player, time)
        if not self.checked then
            local start = clock.now()
            local skin, cloth = {0, 0}, {0, 0}
            for i, part in ipairs(self.parts) do
                local mesh = part.mesh
                while not mesh:lodReady() do assert(clock.now() - start < 5) end
                local count, full = mesh:distantTriangles(), mesh:triangles()
                assert(count <= full)
                if i == 1 then
                    assert(body and count > 0 and count < 30000 or not body and count == 0)
                elseif part.kind == 1 or clothing[part.kind] then
                    assert(outfit or count == 0)
                    local group = part.kind == 1 and skin or cloth
                    group[1] = group[1] + full
                    group[2] = group[2] + (count > 0 and count or full)
                end
            end
            print(("body=%d skin=%d/%d cloth=%d/%d"):format(self.look.body, skin[1], skin[2], cloth[1], cloth[2]))
            self.checked = true
        end
        draw(self, target, player, time, distance)
    end
end
