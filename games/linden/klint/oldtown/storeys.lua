local Storeys = {}

-- Middle and height of the windows of an upper storey. A tall house lets more light into its main floor than under the roof.
function Storeys.window(b,p,i)
    local scale = p.tall and (i==2 and 1.14 or i==b.floors and 0.86) or 1
    return 5.52+(i-2)*3.1,p.height*scale
end

return Storeys
