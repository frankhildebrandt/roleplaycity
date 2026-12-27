local function source(name)
    local file = assert(io.open("shaders/" .. name, "rb"))
    local text = assert(file:read("*a"))
    file:close()
    return text
end

-- Expand shared material routines before handing the complete program to OpenGL.
return function(name)
    local program = source(name):gsub('#include "([%w_%.]+)"', source)
    return program
end
