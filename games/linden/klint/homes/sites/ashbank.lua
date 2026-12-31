-- Ashbank: apartment houses with lifts along the avenues, small own houses towards the basin.
local function estate(p)
    p.district,p.kind,p.style,p.d,p.balconies = "Ashbank","apartments","estate",18.24,p.balconies or "some"
    return p
end

local list = {
    estate{number=30,id="ashbank-chain-32",address="32 Chain Street",x=917,front=11795,facing=-1,w=34,seed=30,class="mittel",
        ground={"R2 H1 R3 F2 F3","F3 S1 E1 H1 W1 F2 F2"},upper={{"F3 F2 F3 F3","F3 S1 E1 F3 F3"},{"F2 F3 F3 F3","F3 S1 E1 F4 F2"}},floors=5,roof=true},
    estate{number=31,id="ashbank-chain-36",address="36 Chain Street",x=1051,front=11795,facing=-1,w=36,seed=77,class="mittel",
        ground={"F3 F2 H1 F3 F3","F3 B1 S1 E1 H1 C2 F3"},upper={{"F3 F3 F3 F3","F4 S1 E1 F3 F3"},{"F4 F2 F3 F3","F4 S1 E1 F2 F4"}},floors=6},
    estate{number=32,id="ashbank-cut-49",address="49 East Cut Avenue",x=1051,front=11869,facing=1,w=34,seed=4,class="mittel",
        ground={"R3 H1 G2 F3","B1 F2 S1 E1 H1 W1 F2"},upper={{"F2 F3 F2 F2","F3 S1 E1 F2 F2"},{"F3 F2 F2 F2g","F3 S1 E1 F2 F2"}},floors=5,roof=true},
    estate{number=33,id="ashbank-cut-47",address="47 East Cut Avenue",x=1016,front=11869,facing=1,w=20,seed=122,class="mittel",
        ground={"R3 H1 R2","W1 C1 S1 E1 H1 B1"},upper={{"F3 F3","F2 S1 E1 F2"}},floors=6},
    estate{number=34,id="ashbank-cut-28",address="28 East Cut Avenue",x=952,front=11891,facing=-1,w=20,seed=168,class="arm",
        ground={"F2 H1 F3","B1 W1 S1 E1 H1 C1"},upper={{"F3 F3m","F2 S1 E1 F2"},{"F2 F4m","F2 S1 E1 F2"}},floors=5,roof=true},
}

local function cottage(p)
    p.district,p.layout = "Ashbank","cottage"
    list[#list+1] = p
end

-- A terrace of twelve on the former lots of Boiler Lane. Three colours alternate, no two neighbours match.
for i=0,11 do
    cottage{number=40+i,id="ashbank-row-"..(i+1),kind="row",address=(51+2*i).." Chain Street",x=1005.6+i*6.4,front=11767,facing=1,
        w=6.4,d=10.6,floors=i%4==2 and 1 or 2,class=i%5==4 and "gehoben" or "mittel",seed=61+i*37,skin="terrace",garden=7,
        shared={left=i>0,right=i<11},form="Reihenhaus",flip=i%2==1}
end
for i,p in ipairs({{1144,11746,"43 Chain Street"},{1164,11746,"16 Boiler Lane"},{904,11767,"2 Boiler Lane"},{924,11767,"31 Chain Street"},{944,11767,"4 Boiler Lane"}}) do
    cottage{number=52+i,id="ashbank-semi-"..i,kind="semi",address=p[3],x=p[1],front=p[2],facing=1,w=13.4,d=10.4,floors=1,halves=2,
        class=i==2 and "gehoben" or "mittel",seed=90+i*53,skin="clapboard",garden=5,form="Doppelhaushälfte"}
end
for i,p in ipairs({{1208,11781,"47 Chain Street",1},{1224,11813,"1 Market Mews",1},{1224,11913,"34 East Cut Avenue",-1},{1240,11925,"1 Trinity Lane",1},
        {1208,12154.5,"2 Dale Passage",-1},{1224,12154.5,"4 Dale Passage",-1}}) do
    cottage{number=58+i,id="ashbank-house-"..i,kind="detached",address=p[3],x=p[1],front=p[2],facing=p[4],w=i==3 and 9.4 or 8.4,d=9.8,floors=1,
        class=i%3==0 and "gehoben" or "mittel",seed=40+i*71,skin="clapboard",garden=3,form="Einfamilienhaus",flip=i%2==0}
end

return list
