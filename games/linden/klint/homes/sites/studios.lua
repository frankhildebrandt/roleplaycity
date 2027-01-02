-- Music studios with flats on top. Heights count from the pavement, near and far are the landings of the central stair,
-- free names the storeys without a tenant behind them.
return {
    {number=138,id="foghorn-sound",title="Foghorn Sound",studio="foghorn",district="Crown Point",kind="tower",address="10 Ravenmere Drive",
        x=341,front=12185,facing=-1,w=34,d=27,style="finance",seed=77,class="gehoben",gap=2.82,pitch=4.5,height=51.3,
        heights={[0]=0,8.4,12.9,17.4,29.5,34,46.1},clearance={[0]=4.34,4.24,4.24,4.24,4.24,4.24,4.78},
        names={[0]="1","3","4","5","8","9","12"},
        stops={[0]="Empfang","Studio · Aufnahme","Studio · Produktion","Studio · Probe und Büro","Ateliers 8A – 8B","Ateliers 9A – 9B","Penthouse"},
        ascent={x=-0.3,z=-1.05,dir=1,side=-1,run=6.3,door=0.4,
            near={[0]=0,8.4,12.9,17.4,25.7,34,42.3},far={[0]=4.6,10.65,15.15,21.9,29.5,38.5,46.1},
            free={{level=0,far=true,name="2"},{level=3,far=true,name="6"},{level=4,name="7"},{level=5,far=true,name="10"},{level=6,name="11"}}},
        lifts={{x=-6.1,z=0.4,w=2.8,out=1},{x=-3.3,z=0.4,w=2.8,out=1}},
        masses={
            {x1=-16.88,x2=16.88,z1=-13.38,z2=13.38,low=0,high=8.4},
            {x1=-16.88,x2=16.88,z1=-9.4,z2=13.38,low=8.4,high=25.7},
            {x1=-13.6,x2=15.6,z1=-8.2,z2=10.2,low=25.7,high=46.1},
            {x1=-9.5,x2=15.6,z1=-8.2,z2=7,low=46.1,high=51.3},
        },
        bright={[6]=true},
        within={[0]=1,2,2,2,3,3,4},
        windows={[0]={width=2.3,low=0.3,high=3.3},{width=1.7,low=0.9,high=3.2},{width=1.7,low=0.9,high=3.2},{width=1.7,low=0.9,high=3.2},
            {width=2.3,low=0.5,high=3.9},{width=2.3,low=0.5,high=3.9},{width=2.2,low=0.1,high=3.9}},
    },
}
