-- Match the NE/SW diagonal of the GPU mesh, including the last row and column.
return function(p, beds, n, step)
    return function(x, z)
        local a, b = (x - p.x) / step, (z - p.z) / step
        local i, j = math.min(n-2, math.max(0, math.floor(a))), math.min(n-2, math.max(0, math.floor(b)))
        local u, v, k, d = a-i, b-j, j*n+i+1, 1
        if u + v > 1 then
            k, d, u, v = k+n+1, -1, 1-u, 1-v
        end
        local y = beds[k]
        return y + (beds[k+d]-y)*u + (beds[k+n*d]-y)*v
    end
end
