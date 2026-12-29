-- Binary strings use a length prefix. Decoding never runs code from disk.
local Codec = {}
local signature, maxDepth, maxEntries = "RPC1\n", 24, 131072

local function finite(n)
    return n > -math.huge and n < math.huge
end

local function pack(root, limit)
    local out, seen, left, count = {signature}, {}, limit - #signature, 0
    local function put(chunk)
        left = left - #chunk
        assert(left >= 0)
        out[#out+1] = chunk
    end
    local function encode(v, depth)
        local kind = type(v)
        if kind == "string" then
            put(#v .. ":")
            put(v)
        elseif kind == "number" and finite(v) then
            put(("n%.17g;"):format(v))
        elseif kind == "boolean" then
            put(v and "y" or "x")
        else
            assert(kind == "table" and not getmetatable(v) and not seen[v] and depth < maxDepth)
            seen[v] = true
            put("{")
            for key, value in pairs(v) do
                count = count + 1
                assert(count <= maxEntries and (type(key) == "string" or type(key) == "number"))
                encode(key, depth+1)
                encode(value, depth+1)
            end
            put("}")
            seen[v] = nil
        end
    end
    assert(type(root) == "table")
    encode(root, 0)
    return table.concat(out)
end

local function parse(data, limit)
    assert(#data <= limit and data:sub(1, #signature) == signature)
    local i, count = #signature+1, 0
    local function take(depth)
        local tag = data:sub(i, i)
        i = i+1
        if tag == "{" then
            assert(depth < maxDepth)
            local result = {}
            while data:byte(i) ~= 125 do
                count = count+1
                assert(count <= maxEntries)
                local key = take(depth+1)
                assert((type(key) == "string" or type(key) == "number") and result[key] == nil)
                result[key] = take(depth+1)
            end
            i = i+1
            return result
        elseif tag == "n" then
            local finish = assert(data:find(";", i, true))
            assert(finish-i <= 32)
            local n = tonumber(data:sub(i, finish-1))
            assert(n and finite(n))
            i = finish+1
            return n
        elseif tag == "x" or tag == "y" then
            return tag == "y"
        end
        local size, start = data:match("^(%d+):()", i-1)
        assert(size and #size <= 8)
        i = start + tonumber(size)
        assert(i <= #data+1)
        return data:sub(start, i-1)
    end
    local value = take(0)
    assert(type(value) == "table" and i == #data+1)
    return value
end

function Codec.encode(value, limit)
    local ok, bytes = pcall(pack, value, limit)
    if ok then return bytes end
    return nil, "invalid or oversized record"
end

function Codec.decode(bytes, limit)
    local ok, value = pcall(parse, bytes, limit)
    if ok then return value end
    return nil, "damaged record"
end

return Codec
