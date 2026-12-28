local function source(name)
    local file = assert(io.open("shaders/" .. name, "rb"))
    local text = assert(file:read("*a"))
    file:close()
    return text
end

-- Expand nested shader modules before handing the complete program to OpenGL.
return function(name)
    local active = {}
    local function expand(path)
        assert(not active[path], "Circular shader include in " .. path)
        active[path] = true
        local program = source(path):gsub('#include "([%w_%.]+)"', expand)
        active[path] = nil
        return program
    end
    return expand(name)
end
