local now = clock.now

-- Time the native calls inside non-overlapping streaming stages. The Lua remainder includes
-- VM, built-in functions and instrumentation overhead, so profile separately from the benchmark.
return function(scene, phases, current)
    phases[#phases + 1] = "lua_stream"
    phases[#phases + 1] = "native_stream"
    local native

    local function binding(t, key)
        local call = t[key]
        rawset(t, key, function(...)
            if not native then return call(...) end
            local start = now()
            local result = call(...)
            native = native + (now() - start) * 1000
            return result
        end)
    end

    -- Access the shared instance methods on the first real object, without loading a sample asset.
    local function factory(class)
        local new, ready = class.new, false
        local proxy = setmetatable({}, {__index = class})
        proxy.new = function(...)
            local object = new(...)
            if not ready then
                local methods = getmetatable(object).__index
                for key, method in pairs(methods) do
                    if type(method) == "function" and key:sub(1, 2) ~= "__" and key ~= "new" then
                        binding(methods, key)
                    end
                end
                ready = true
            end
            return object
        end
        binding(proxy, "new")
        return proxy
    end

    local function stage(t, key)
        local call = t[key]
        if not call then return end
        t[key] = function(...)
            local row = current()
            if not row then return call(...) end
            native = 0
            local start = now()
            local result = call(...)
            local total = (now() - start) * 1000
            row.lua_stream = (row.lua_stream or 0) + total - native
            row.native_stream = (row.native_stream or 0) + native
            native = nil
            return result
        end
    end

    Geometry, StaticModel = factory(Geometry), factory(StaticModel)
    local renderer = getmetatable(scene.renderer).__index
    binding(renderer, "objects")
    binding(renderer, "draw")
    stage(scene.tiles, "update")
    stage(scene.horizon, "update")
    stage(scene.objects, "update")
    stage(scene.objects, "prepare")
    stage(scene.objects, "draw")
end
