-- The cheap edge of town: a motel with weekly rents, a trailer park and small rows near the terminal.
local list = {
    {number=90,id="mist-motel",district="Mist Wharf",kind="motel",name="Tidewater Motor Lodge",address="4 Admiralty Mews",x=147,front=11653.2,facing=-1,
        w=84,d=7.4,bays=20,layout="gallery",class="arm",seed=77,skin="motel",stairs={-1,1},
        ground={"F1 F1s F1 F1 F1s F1 F1 G1 W1 F1 F1 F1s F1 F1 F1 F1s F1 F1 F1 F1"},
        upper={{"F1 F1 F1s F1 F1 F1 F1s F1 F1 F1 F1 F1 F1s F1 F1 F1 F1 F1s F1 F1"}},floors=1},
}
for i,p in ipairs({{-222,12843},{-222,12851},{-206,12843},{-206,12851},{-190,12843},{-190,12851},{-163,12853},{-163,12861},{-186,12864},{-186,12872}}) do
    list[#list+1] = {number=90+i,id="ironhook-trailer-"..i,district="Ironhook",kind="trailer",address=i.." Freight Way",x=p[1]+3,front=p[2]+1.7,facing=1,
        w=11.6+i%3*0.5,d=3.4,floors=0,layout="trailer",class=i%3==0 and "slum" or "arm",seed=19+i*43,skin="trailer",form="Wohnwagen",flip=i%2==0}
end
for i=0,6 do
    list[#list+1] = {number=101+i,id="ironhook-row-"..(i+1),district="Ironhook",kind="row",address=(1+2*i).." Terminal Avenue",x=133+i*6.2,front=13013.5,facing=1,
        w=6.2,d=10.4,layout="cottage",floors=1,class=i%3==1 and "mittel" or "arm",seed=23+i*41,skin="terrace",
        shared={left=i>0,right=i<6},form="Reihenhaus",flip=i%2==1}
end

return list
