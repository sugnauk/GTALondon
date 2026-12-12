"""Blender 4.3 modeller for the street-level kit. Metres, +Z towards viewer in Godot.
Run: blender -b -t 4 -P art/source/detail.py
The active colour attribute doubles as a preview palette. UV.x selects a dye channel.
"""
import bpy, math, random
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
root=Path(__file__).resolve().parent
out=root.parent/'detail'
out.mkdir(exist_ok=True)
V,F,C,U=[],[],[],[]
def linear(c):
    return tuple(((int(c[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))
def b(x,y,z,w,h,d,c):
    assert min(w,h,d)>0,(x,y,z,w,h,d)
    base=len(V)
    for i in range(8):
        V.append((x+w*(.5 if i&1 else -.5),-z+d*(.5 if i&2 else -.5),y+h*(.5 if i&4 else -.5)))
    tag=0
    if isinstance(c,tuple): c,tag=c
    rgb=linear(c)
    # Slightly occluded undersides and side faces keep the volume legible without shadows.
    for f,light in zip([(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)],(.48,1,.94,.82,.94,.82)):
        F.append([base+i for i in f])
        C.extend([tuple(v*light for v in rgb)+(1.,)]*4)
        U.extend([(tag/10,.5)]*4)

objects={}
def emit(name,loc):
    m=bpy.data.meshes.new(name)
    m.from_pydata(V,[],F)
    m.update()
    col=m.color_attributes.new(name='Color',type='BYTE_COLOR',domain='CORNER')
    col.data.foreach_set('color',[v for c in C for v in c])
    uv=m.uv_layers.new(name='Dye')
    uv.data.foreach_set('uv',[v for c in U for v in c])
    ob=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(ob)
    objects[name]=ob
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.context.view_layer.objects.active=ob
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_materials='NONE',export_vertex_color='ACTIVE',export_normals=True)
    ob.location=loc
    V.clear(); F.clear(); C.clear(); U.clear()

iron,black,cream,stone,gold='28323d','121b28','f5ead2','cebb9e','e3ac54'
lit=('ffd385',5)
glass=('344f67',6)
paint=('ffffff',1)
shade=('c6c6c6',1)
dark=('898989',1)
def sash(x,y,z,w,h,warm=False,bars=True):
    b(x,y,z,w+.26,h+.24,.16,'503f3e')
    b(x,y,z+.08,w+.13,h+.12,.15,cream)
    b(x,y,z+.17,w,h,.055,lit if warm else glass)
    b(x,y+h*.32,z+.202,w*.92,h*.29,.02,'e7ad66' if warm else '577182')
    b(x,y,z+.227,w,.085,.072,cream)
    if bars: b(x,y,z+.225,.054,h,.07,cream)
    b(x,y-h/2-.1,z+.135,w+.38,.14,.44,stone)
    b(x,y+h/2+.14,z+.09,w+.38,.18,.33,cream)
    for i in [-1,1]: b(x+i*(w*.5-.06),y-.18,z+.212,.085,h*.58,.02,'c7b89c' if warm else '798990')

def door(x,z,tone):
    b(x,1.42,z,1.84,2.84,.31,cream)
    b(x,1.34,z+.17,1.54,2.68,.17,black)
    b(x,1.23,z+.27,1.24,2.28,.07,tone)
    b(x,2.54,z+.27,1.25,.21,.07,lit)
    for s in [-1,1]:
        for y in [.65,1.77]:
            b(x+s*.287,y,z+.326,.46,.8,.073,'182936')
            b(x+s*.287,y,z+.376,.385,.731,.038,tone if y<1 else glass)
    b(x,1.15,z+.35,.46,.097,.09,gold)
    b(x+.49,1.08,z+.38,.098,.1,.12,gold)
    for i in range(3): b(x,.045+i*.078,z+.35,1.87,.09,1.03-i*.25,stone)
    for i in range(3): b(x,2.84+i*.085,z+.11,1.93+.18*i,.085,.48+.17*i,cream)
def balcony(x,y,z,w):
    b(x,y,z+.33,w,.18,.9,'9d9286')
    for j in range(2): b(x,y+.28+j*.72,z+.76,w,.07,.07,iron)
    for i in range(int(w*5)+1): b(x-w*.5+i*.2,y+.53,z+.76,.045,1,.05,iron)
    for s in [-1,1]: b(x+s*w*.5,y+1,z+.43,.07,.07,.7,iron)
def pot(x,y,z):
    b(x,y+.24,z,.48,.48,.48,'a45338')
    b(x,y+.47,z,.56,.12,.56,'cc7753')
    b(x,y+.72,z,.57,.43,.54,'42684c')
    b(x+.08,y+.99,z,.35,.23,.41,'799257')

for index,style in enumerate(['terrace','stucco','estate','works','wharf']):
    random.seed(index+77)
    # A matched pair of storeys with its own trim and brick bond.
    b(0,3.3,-.028,7.99,6.6,.15,paint)
    if index<4:
        for j in range(35):
            x=random.randrange(-10,10)*.37+.09*(j%2)
            y=random.randrange(1,35)*.18
            b(x,y,.054,.33,.135,.025,random.choice([shade,('e4e4e4',1),('f4f4f4',1)]))
    for y in [.21,3.26,6.39]:
        b(0,y,.099,8,.2,.28,stone if index<3 else iron)
        b(0,y+.126,.067,8,.067,.43,cream if index<3 else '72808a')
    if style=='terrace':
        door(2.13,.06,'225445')
        for x in [-2.82,-1.27,.26]:
            z=.69 if x==-1.27 else .39
            b(x,1.61,z*.5,1.53,2.94,z,paint)
            sash(x,1.65,z,1.11,1.79,x==.26)
            for j in range(3): b(x,2.84+j*.1,z*.5,1.6,.095,z+.55-.16*j,iron)
        for x in [-2.68,0,2.68]:
            sash(x,4.86,.07,1.43,1.9,x==0)
            for j in range(3): b(x,6.06+j*.066,.18,1.91-j*.4,.07,.3,stone)
        pot(1.05,.05,.66)
        b(2.13,3.07,.41,.39,.06,.27,lit)
    elif style=='stucco':
        for j in range(1,9): b(0,.33*j,.058,7.94,.024,.09,'b9aa97')
        for x in [-2.5,2.5]:
            sash(x,1.63,.1,1.64,2,True)
            pot(x,.03,.65)
        door(0,.08,'393346')
        for x in [-2.5,0,2.5]: sash(x,4.89,.06,1.43,2.27)
        balcony(0,3.38,.15,7.4)
    elif style=='estate':
        for y in [0,3.3]:
            sash(-1.83,y+1.77,.04,2.59,1.45,True,False)
            sash(1.66,y+1.56,.04,2.52,2.3,False)
            balcony(1.66,y+.18,.05,3.8)
            b(3.64,y+1.63,.37,.14,3.14,.8,'b9ae9f')
            for j in range(3): b(1.66,y+.47+j*.175,.87,3.69,.16,.1,'416975')
            pot(.35,y+.25,.47)
    elif style=='works':
        for x in [-3.68,0,3.68]:
            b(x,3.29,.165,.47,6.5,.39,shade)
            for y in [3,6.1]: b(x,y,.25,.63,.28,.42,stone)
        for x in [-1.8,1.8]:
            for y in [1.67,4.93]:
                b(x,y,.15,2.69,2.23,.15,glass)
                for j in range(5): b(x-1.34+.67*j,y,.258,.063,2.24,.087,iron)
                for j in range(4): b(x,y-1.11+.74*j,.258,2.67,.07,.089,iron)
                for j in range(5): b(x,y+1.14+.12*(2-abs(j-2)),.183,.545,.29,.33,shade)
                b(x,y-1.16,.193,2.92,.145,.35,stone)
    else:
        for j in range(5):
            for f in range(2):
                b((j-2)*1.59,1.65+f*3.3,.16,1.55,3.16,.19,lit if (j+f)%7==0 else glass)
                b((j-2)*1.59,2.89+f*3.3,.27,1.55,.6,.054,'628198')
            b((j-2)*1.59-.77,3.3,.27,.084,6.6,.41,'92a5ad')
    if index<4:
        b(-3.82,3.33,.29,.11,6.6,.14,iron)
        for y in [.38,2.91,4.35,6.17]: b(-3.82,y,.29,.17,.1,.21,'4d5054')
    emit(style,((index-2)*8.3,8,0))

# A fitted high-street frontage with stocked display windows, a striped awning and brass trim.
b(0,2,-.1,12.9,4,.24,paint)
for s in [-1,1]:
    x=3.54*s
    b(x,1.62,.11,4.62,2.12,.21,glass)
    for j in range(3):
        b(x,.78+j*.5,.27,4.45,.055,.19,stone)
        for i in range(10):
            h=random.uniform(.18,.41)
            b(x-2+i*.44,.81+j*.5+h/2,.235,.28,h,.124,random.choice(['d67a47','699486','b6ab76','9f4e3e','525d78']))
    for a in [-2.34,-.77,.77,2.34]: b(x+a,1.64,.33,.094,2.24,.15,shade)
    b(x,.545,.25,4.81,.132,.47,gold)
    for j in range(5):
        b(x+(j-2)*.918,.27,.07,.818,.38,.11,dark)
    for j in range(9):
        for k in range(4): b(x+(j-4)*.554,2.955-k*.1,.27+k*.21,.553,.102,.24,cream if j%2 else shade)
        b(x+(j-4)*.554,2.53,.9,.553,.18,.1,cream if j%2 else paint)
    for i in [1.05,6.14]:
        b(i*s,1.48,.27,.37,3,.48,shade)
        b(i*s,1.48,.5,.18,3,.085,paint)
        for y in [.29,2.79]: b(i*s,y,.26,.56,.43,.63,paint)
door(0,.05,'203d39')
b(0,3.48,.2,12.93,1.03,.44,paint)
for y in [3.04,3.92]: b(0,y,.45,12.95,.052,.086,gold)
for i in range(-2,3):
    b(i*2.46,4.12,.48,.09,.12,.75,iron)
    b(i*2.46,4.04,.82,.46,.12,.32,iron)
    b(i*2.46,3.96,.82,.37,.052,.26,lit)
emit('arcade',(0,3,0))

# Vehicle bodies. Axle stations are also used by the Godot wheel pivots.
tyre='151923'
chrome='c2cbd1'
led=('fff4cf',5)
tail=('ed3631',5)
alloy=('ffffff',4)
def wheel():
    # Stepped tyre, inset rim and cut-out spokes. The visible face is +X.
    for i in range(-5,6):
        span=2*math.sqrt(.36**2-(i*.064)**2)
        b(0,i*.064,0,.263,.065,span,tyre)
    for i in range(-4,5):
        span=2*math.sqrt(.245**2-(i*.055)**2)
        b(.136,i*.055,0,.026,.055,span,alloy)
    for i in range(-3,4):
        span=2*math.sqrt(.205**2-(i*.056)**2)
        b(.155,i*.056,0,.02,.056,span,'313848')
    b(.17,0,.133,.017,.202,.069,'cf4834')
    for i in range(5):
        a=i*math.tau/5
        for j in range(1,5): b(.179,math.cos(a)*.047*j,math.sin(a)*.047*j,.028,.049,.049,alloy)
        b(.204,.045*math.cos(a),.045*math.sin(a),.014,.02,.02,chrome)
    b(.185,0,0,.029,.139,.14,iron)
    b(.203,0,0,.025,.058,.058,gold)
wheel()
emit('rim',(-15,-6,.36))

# kind, half width, half length, roof, end of bonnet and back of greenhouse
cars=[
 ('mini',.89,1.8,1.51,-1.03,1.59),('executive',.94,2.24,1.48,-1.15,1.53),
 ('utility',1.01,2.33,1.81,-1.13,2.09),('roadster',.96,2.14,1.26,-.97,1.37),
 ('hyper',1.01,2.24,1.17,-1.34,1.11),('vintage',.92,2.18,1.46,-.67,1.15),
 ('hackney',.96,2.23,1.85,-1.01,1.93),('courier',1.02,2.72,2.37,-1.93,-.29),
 ('haul',1.12,3.28,2.78,-3.09,-1.46),('meridian',1.12,3.72,3.95,-3.61,3.61)]
for index,(name,w,d,h,start,end) in enumerate(cars):
    sport=index in (3,4)
    heavy=index>=7
    bus=index==9
    old=index in (5,6)
    belt=1.04 if heavy else (.844 if sport else .98)
    b(0,.385,0,2*w-.31,.32,2*d-.21,black)
    b(0,(belt+.47)/2,0,2*w-.18,belt-.47,2*d-.06,paint)
    b(0,belt-.064,0,2*w-.065,.147,2*d-.13,paint)
    b(0,.435,0,2*w,.25,d*1.28-.86,shade)
    for s in [-1,1]:
        b(s*(w-.047),.65,0,.095,.3,d*1.28-.86,paint)
        b(s*(w-.022),.306,0,.074,.086,d*1.28-.76,black if not old else chrome)
        b(s*w,belt-.123,0,.033,.058,2*d-.36,chrome if old else shade)
        for t in [-1,1]:
            axle=t*d*.64
            b(s*(w-.09),.515,axle,.174,.499,.866,black)
            for k in range(-3,4):
                y=.81-.028*k*k
                b(s*(w-.043),y,axle+k*.134,.16,.138,.138,shade if index!=2 else iron)
            span=d*.36-.428
            b(s*(w-.065),.6,t*(d-span*.5-.05),.15,.425,span,paint)
        if not bus:
            for z in [start+.09,min(end-.08,start+1.17)]:
                b(s*(w-.002),.641,z,.036,.345,.022,dark)
            if s<0: b(s*(w+.012),belt-.21,start+.945,.047,.052,.198,chrome if old else iron)
            if not sport and not heavy: b(s*(w+.016),belt-.21,end-.44,.046,.054,.21,chrome)
        b(s*(w+.073),belt+.12,start+.32,.235,.05,.073,iron)
        b(s*(w+.181),belt+.177,start+.32,.169,.14,.269,paint)
        b(s*(w+.181),belt+.177,start+.46,.139,.112,.024,'90a4b0')
    # Rising windscreen and sloping rear glass, thin mullions and rubber seals.
    if not bus:
        steps=6 if not heavy else 4
        nose=.2 if old or heavy else (.67 if sport else .49)
        back=.16 if index in (0,2,6,7,8) else .56
        for i in range(steps):
            t=i/(steps-1)
            a=start+t*nose
            e=end-t*back
            ww=w-.078-.072*t
            rise=(h-belt)/steps
            y=belt+(i+.5)*rise
            b(0,y,(a+e)/2,2*ww,rise+.002,e-a,glass)
            for s in [-1,1]:
                for z in [a+.055,e-.065]:
                    b(s*ww,y,z,.078,rise+.004,.131,paint)
                if not sport: b(s*ww,y,start+1.17,.045,rise+.005,.119,black)
                if i==steps-2: b(s*ww,y,(a+e)/2,.023,rise*.51,e-a-.16,'73909e')
        center=(a+e)/2
        b(0,h,center,2*w-.24,.085,e-a+.14,paint)
        b(0,h+.047,center,2*w-.42,.047,e-a-.056,paint)
        if index==6:
            b(0,h+.18,center, .7,.215,.24,black)
            b(0,h+.19,center-.12,.61,.157,.044,('ffc533',5))
        if index==2:
            for s in [-1,1]: b(.71*s,h+.126,.6,.078,.103,2.15,iron)
        if sport:
            for j in range(6): b(0,belt+.046,end+.08+j*.091,1.27,.058,.049,iron)
            for s in [-1,1]: b(s*.68,belt+.13,d-.25,.09,.26,.12,black)
            b(0,belt+.25,d-.25,1.83,.077,.245,shade if index==3 else iron)
        if index in (0,2): b(0,h+.03,end-.086,1.55,.091,.282,shade)
        if index==5:
            for j in range(7): b(0,belt+.04,-1.15-j*.083,.7,.035,.042,chrome)
    if not heavy:
        # Differentiated bonnet pressing, sill profiles and windscreen wipers.
        run=d+start
        center_z=-d+run*.5
        for side in (-1,1):
            b(side*w*.695,belt+.023,center_z,.049,.032,run*.85,shade)
            b(side*w*.396,belt+.038,start-.038,w*.535,.042,.038,black)
            if sport:
                b(side*.5,belt+.046,center_z+.044,.214,.065,run*.46,dark)
                for k in range(5):
                    b(side*.5,belt+.089,center_z+run*(k-2)*.074,.196,.037,.041,iron)
                b(side*(w+.007),.478,.592,.073,.245,.334,black)
                for k in range(4): b(side*(w+.055),.392+k*.058,.6,.045,.022,.272,shade)
            if index in (2,6):
                b(side*.53,belt+.054,center_z,.46,.085,run*.73,paint)
                b(side*(w+.042),.288,0,.19,.057,1.775,chrome)
        if index==0:
            for i in range(6):
                b((i-2.5)*.095,belt+.023,start-.165,.054,.027,.131,iron)
            b(0,belt+.027,-d+.12,.146,.033,.085,chrome)
        if index==1:
            b(0,belt+.041,center_z,.953,.068,run*.77,paint)
            b(0,belt+.087,-d+.147,.068,.14,.058,chrome)
        if index==4:
            for side in [-1,1]:
                b(side*.122,belt+.031,center_z,.183,.042,run*.91,iron)
                b(side*.122,h+.081,center,.183,.027,e-a-.088,iron)
        if index==6:
            for i in range(8): b(0,belt+.04,start-.113-i*.043,.69,.04,.026,chrome)
    if index in [7,8]:
        top=3.25 if index==8 else h
        b(0,(top+.74)/2,(end+d)/2,2*w,top-.74,d-end,paint)
        for s in [-1,1]:
            for j in range(7):
                z=end+.17+(d-end-.34)*j/6
                b(s*w,(top+1)/2,z,.047,top-1.21,.054,shade)
            b(s*w,top-.19,(end+d)/2,.054,.068,d-end,chrome)
            b(s*w,1.04,(end+d)/2,.069,.14,d-end,iron)
            b(s*.51,(top+1)/2,d,.912,top-1,.049,shade)
            b(s*.47,(top+1)/2,d+.043,.098,top-1.14,.065,chrome)
        b(0,1.21,d+.079,.41,.111,.046,black)
    if bus:
        b(0,2.46,0,w*2-.08,2.86,d*2-.12,paint)
        for y in [1.61,3.14]:
            b(0,y,-d,1.97,1.013,.116,glass)
            b(0,y,d,1.86,.985,.123,glass)
            for s in [-1,1]:
                for i in range(8):
                    z=(i-3.5)*.87
                    b(w*s,y,z,.097,1.16,.838,black)
                    b((w+.055)*s,y,z,.031,1.059,.756,glass)
                    b((w+.074)*s,y+.295,z,.017,.045,.79,iron)
        b(0,3.71,-d-.041,1.93,.39,.15,black)
        b(0,h,0,2*w-.22,.13,d*2-.23,'e8e0d3')
        b(0,2.411,d,.976,.36,.17,black)
        for s in [-1,1]:
            b(s*(w+.052),2.398,0,.045,.31,6.3,'efdeb7')
            for j in range(2):
                b(-w-.082,1.322,-3.19+j*.51,.09,1.94,.46,black)
                b(-w-.137,1.413,-3.19+j*.51,.035,1.62,.38,glass)
        for i in range(5): b(0,.54+i*.071,d,.94,.049,.097,iron)
    # Distinct rear treatment, segmented light clusters and front intakes.
    for side in [-1,1]:
        b(0,.402,d*side,2*w-.09,.132,.117,chrome if old else iron)
        b(0,.315,d*side,2*w-.28,.071,.157,tyre)
    b(0,.641,-d,.945,.323,.095,black)
    for i in range(9):
        if old: b(.102*(i-4),.641,-d-.055,.04,.304,.043,chrome)
        else: b(0,.52+i*.03,-d-.053,.89,.013,.025,iron)
    b(0,.687,-d-.09,.136,.082,.058,chrome)
    b(0,.68,d,.79,.266,.055,dark)
    b(0,.852 if not sport else .794,d+.034,.153,.048,.055,chrome)
    for s in [-1,1]:
        xx=s*(w-.238)
        b(xx,.719,-d,.383,.205,.09,iron)
        for i in range(3):
            b(xx+.117*(i-1),.739,-d-.052,.099,.09 if sport else .142,.035,led if i!=2 else gold)
        if not heavy: b(xx,.461,-d-.067,.195,.062,.034,cream)
        b(xx,.708,d,.402,.26,.058,'591829')
        for i in range(3):
            b(xx+.118*(i-1),.74,d+.04,.098,.125,.056,tail if i!=1 else 'b7292e')
        b(xx,.619,d+.048,.295,.039,.041,'f6bb70')
        b(xx,.393,d+.071,.193,.047,.031,tail)
        if sport or s==-1:
            b(xx,.266,d+.023,.197,.117,.169,chrome)
            b(xx,.265,d+.112,.14,.084,.045,black)
    emit(name,((index%5-2)*3.7,-(index//5)*8,0))

# Motorbike with exposed finned motor, stepped tank and fork.
b(0,.56,0,.345,.399,.658,iron)
for i in range(6): b(0,.407+.06*i,.03,.41,.025,.42,chrome)
for s in [-1,1]:
    b(s*.176,.343,.426,.051,.068,.6,black)
    for k in range(6): b(s*.128,.404+k*.106,-.705+k*.039,.043,.124,.084,chrome)
    b(s*.25,.384,.467,.117,.121,.665,'969eac')
    b(s*.25,.385,.823,.089,.076,.062,black)
    b(s*.33,1.075,-.484,.19,.069,.078,iron)
    b(s*.354,1.196,-.484,.037,.19,.037,chrome)
    b(s*.358,1.284,-.5,.154,.104,.044,glass)
b(0,1.07,-.484,.739,.044,.049,chrome)
b(0,.89,-.18,.487,.245,.536,paint)
b(0,1.019,-.18,.39,.073,.41,shade)
b(0,.832,.43,.43,.185,.798,paint)
b(0,.927,.404,.39,.057,.669,tyre)
b(0,.829,.858,.311,.095,.049,tail)
b(0,.93,-.609,.248,.236,.172,led)
emit('moto',(11,-5,0))

# Articulated human kit. Pivot origins are local to shoulders and hips.
skin=('ffffff',2)
skin_shade=('d0b9ad',2)
hair=('ffffff',3)
hair_low=('beb7b1',3)
sole=('ffffff',4)
b(0,1.395,.006,.18,.144,.178,skin_shade)
b(0,1.57,0,.318,.31,.302,skin)
b(0,1.466,-.03,.266,.138,.261,skin)
b(0,1.413,-.056,.201,.058,.198,skin_shade)
for s in [-1,1]:
    b(.168*s,1.544,.007,.054,.109,.072,skin)
    b(.19*s,1.547,.005,.021,.062,.046,skin_shade)
    b(.079*s,1.563,-.159,.081,.043,.029,skin_shade)
    b(.077*s,1.562,-.175,.058,.025,.012,cream)
    b(.073*s,1.562,-.184,.023,.026,.015,black)
    b(.076*s,1.609,-.156,.081,.017,.025,hair_low)
    b(.098*s,1.614,-.159,.037,.018,.024,hair)
    b(.11*s,1.504,-.157,.051,.031,.01,skin_shade)
b(0,1.526,-.177,.045,.066,.049,skin)
b(0,1.492,-.18,.049,.016,.037,skin_shade)
b(0,1.457,-.164,.085,.014,.015,'864e44')
emit('face',(0,-13,0))
for i,style in enumerate(['crop','curls','braids']):
    b(0,1.718,0,.352,.119,.345,hair)
    b(0,1.612,.13,.355,.235,.088,hair_low)
    for s in [-1,1]:
        b(s*.154,1.637,.03,.051,.139,.266,hair_low)
        b(s*.161,1.59,-.081,.039,.122,.044,hair)
    if i==0:
        for j in range(7):
            b(-.144+.048*j,1.719-.005*j,-.108,.049,.136+.01*math.sin(j),.175,hair)
            b(-.144+.048*j,1.776-.006*j,.016,.049,.063,.247,hair_low if j==4 else hair)
        b(-.146,1.705,-.157,.06,.12,.112,hair)
        b(-.093,1.669,-.16,.08,.072,.086,hair)
    if i==1:
        for j in range(6):
            for k in range(6):
                b((j-2.5)*.064,1.751+random.uniform(-.02,.045),(k-2.5)*.064,.077,.167,.074,random.choice([hair,hair_low]))
    if i==2:
        b(0,1.74,.088,.349,.157,.241,hair)
        b(0,1.793,.207,.198,.205,.164,hair_low)
        b(0,1.766,.227,.187,.041,.186,gold)
        for j in range(7):
            b((j-3)*.051,1.53,.165,.045,.346,.084,hair if j%2 else hair_low)
        for s in [-1,1]: b(s*.172,1.535,-.082,.048,.303,.084,hair)
    emit(style,(i*1.3,-13,0))

for idx,name in enumerate(['anorak','bomber','denim']):
    b(0,.895,0,.41,.186,.268,'283042')
    b(0,.887,0,.418,.07,.29,'191e27')
    b(0,.89,-.15,.091,.048,.017,chrome)
    for j in range(7):
        y=.951+j*.062
        w=.4+.013*j
        b(0,y,0,w,.063,.282+.01*j,paint if j%2 or idx else ('e4e4e4',1))
    b(0,.932,.005,.431,.063,.311,shade)
    b(0,1.34,.026,.418,.113,.327,paint)
    b(0,1.38,.052,.323,.072,.276,shade)
    b(0,1.157,-.172,.028,.461,.034,iron)
    b(0,1.276,-.202,.026,.057,.026,chrome)
    for s in [-1,1]:
        b(.122*s,1.048,-.164,.134,.132,.046,shade)
        b(.122*s,1.108,-.193,.14,.028,.025,paint)
        b(.122*s,1.098,-.211,.015,.018,.011,chrome)
        b(.096*s,1.292,-.175,.02,.135,.029,cream)
        b(.096*s,1.218,-.175,.02,.023,.029,iron)
    if idx==0:
        for j in range(4):
            b(0,1.216+j*.059,.164,.243+.057*j,.078,.157,shade if j==0 else paint)
        b(0,1.422,.149,.32,.026,.138,dark)
        b(-.131,1.254,-.179,.104,.042,.025,'f0b84a')
    elif idx==1:
        for y in [.956,.982,1.348]: b(0,y,0,.429,.018,.327,cream)
        for y in [1.057,1.09,1.123]: b(0,y,.171,.281,.016,.022,'e4cc96')
        b(.137,1.251,-.176,.083,.092,.041,cream)
        b(.137,1.251,-.2,.05,.065,.017,'ad5036')
    else:
        for s in [-1,1]:
            b(s*.127,1.224,-.185,.135,.101,.04,dark)
            b(s*.127,1.265,-.212,.138,.031,.021,shade)
            b(s*.117,1.181,.168,.009,.311,.028,stone)
        b(0,1.352,0,.49,.073,.378,'e5d7bc')
        b(0,1.279,.174,.426,.024,.03,'ab8e63')
    emit(name,(idx*1.3,-13,0))
b(0,-.122,.001,.163,.289,.224,paint)
b(0,-.044,.001,.159,.141,.19,paint)
b(0,-.244,0,.166,.046,.224,shade)
b(0,-.359,-.024,.15,.213,.191,paint)
b(0,-.458,-.044,.146,.071,.169,shade)
b(0,-.512,-.052,.128,.055,.161,iron)
b(0,-.59,-.067,.116,.12,.131,skin)
b(0,-.579,-.134,.07,.086,.057,skin_shade)
b(0,-.517,-.143,.073,.039,.018,chrome)
for s in [-1,1]:
    b(s*.083,-.134,0,.014,.088,.104,dark)
    b(s*.093,-.134,0,.014,.028,.067,cream)
emit('sleeve',(.307,-13,1.317))
b(0,-.14,0,.196,.31,.244,'283244')
b(0,-.322,-.01,.183,.146,.223,'30394c')
b(0,-.489,.009,.169,.256,.192,'232b40')
b(0,-.602,.006,.177,.075,.196,'333d51')
b(0,-.64,.001,.146,.076,.191,cream)
for s in [-1,1]:
    b(.097*s,-.171,0,.035,.162,.179,'364257')
    b(.103*s,-.111,0,.04,.035,.193,'465065')
    b(.103*s,-.248,0,.038,.016,.177,'222535')
b(0,-.715,-.033,.188,.105,.289,sole)
b(0,-.736,-.082,.196,.054,.264,sole)
b(0,-.75,-.05,.202,.054,.337,'ded9c8')
b(0,-.783,-.05,.205,.018,.341,'151b27')
b(0,-.691,.108,.127,.057,.023,'c65439')
for k in range(3): b(0,-.653-.014*k,-.067-k*.03,.11,.019,.026,'5b6475')
emit('trousers',(.111,-13,.807))
# The starter flat. Modelled relative to its centre, facing the front door at -Z.
oak='9d603f'
teal='346669'
cloth='cf7441'
for s in [-1,1]:
    x=s*4.34
    # Window recess with a stepped south-bank skyline, curtain pleats and cast radiator.
    b(x,2.32,-6.735,4.38,3.33,.18,'8c5e44')
    b(x,2.32,-6.62,4.19,3.15,.11,('99bed0',5))
    for j in range(12):
        xx=x+(j-5.5)*.338
        height=random.uniform(.58,1.98)
        b(xx,.83+height/2,-6.54,.345,height,.069,'677589')
        if j%3==1: b(xx-.042,height+.934,-6.54,.082,.214,.055,'657284')
        for k in range(int(height/.32)):
            b(xx,1+k*.29,-6.492,.145,.102,.035,lit if (k+j)%4==0 else '90a8ad')
    for j in range(5): b(x+(j-2)*1.01,2.34,-6.413,.083,3.13,.184,cream)
    for y in [.87,2.47,3.854]: b(x,y,-6.407,4.19,.114,.197,cream)
    b(x,.812,-6.279,4.448,.157,.564,oak)
    b(x,4.108,-6.134,4.73,.068,.084,iron)
    for side in [-1,1]:
        for k in range(5): b(x+side*(1.658+k*.142),2.221,-6.14+.084*(k%2),.151,3.738,.152,'254c51' if k%2 else '3a6864')
    for k in range(18): b(x+(k-8.5)*.129,.431,-6.496,.098,.608,.315,'dbc8ab')
    pot(x-.87,.875,-6.25)
    b(s*1.22,1.669,-6.638,.202,3.386,.29,'9b583a')
    b(s*.52,1.113,-6.619,.694,1.522,.068,'163433')
    b(s*.52,1.113,-6.574,.565,1.404,.045,'26504b')
    b(s*.52,2.525,-6.616,.694,.853,.068,'163433')
    b(s*.52,2.525,-6.574,.565,.746,.045,'26504b')
b(0,3.285,-6.602,2.681,.21,.326,oak)
b(0,3.439,-6.551,2.874,.105,.376,cream)
b(.891,1.414,-6.501,.134,.303,.176,gold)
b(.782,1.471,-6.393,.293,.08,.104,gold)
b(0,.415,-6.57,.648,.159,.152,gold)
b(0,.438,-6.477,.56,.048,.052,black)
b(0,2.534,-6.529,.391,.233,.158,gold)
b(0,.026,-5.917,2.376,.043,1.033,'72402a')
for i in range(-7,8): b(.143*i,.054,-5.917,.059,.023,.921,'b98656')
# Three-seater with cushions, books, plants and a shaded floor lamp.
b(-4.854,.369,-1,1.864,.545,4.654,'25474c')
for j in [-1,0,1]:
    b(-4.629,.739,-1+1.409*j,1.402,.29,1.367,teal)
    b(-4.629,.831,-1+1.409*j,1.435,.047,1.391,'5a8a80')
    b(-5.432,1.111,-1+1.411*j,.39,1.197,1.37,teal)
    b(-5.401,1.675,-1+1.411*j,.384,.119,1.338,'467772')
    for k in [-1,1]: b(-5.214,1.291,-1+1.411*j+.273*k,.047,.069,.079,'284746')
for i in [-1,1]:
    b(-4.785,.803,-1+i*2.24,1.986,.664,.334,'254d4e')
    b(-4.785,1.156,-1+i*2.24,2.027,.162,.365,teal)
    b(-4.891,1.205,-1+i*1.613,.357,.699,.719,cloth if i<0 else 'e0b654')
    for j in [-1,1]: b(-4.695,1.205,-1+i*1.613+j*.202,.035,.701,.078,cream)
b(-5.746,.077,-4.314,.734,.148,.734,iron)
b(-5.746,1.378,-4.314,.091,2.63,.091,gold)
for j in range(4): b(-5.746,2.452+.148*j,-4.314,1.084-j*.09,.15,1.084-j*.09,lit)
b(4.729,.573,-1,1.806,.961,5.181,oak)
b(4.729,1.085,-1,1.898,.132,5.29,'d1a771')
for j in range(5):
    b(3.813,.599,-3+j,.063,.769,.877,'734532')
    b(3.752,.584,-3+j,.075,.086,.349,gold)
for j in [-1,1]:
    b(4.941,1.81,-1+j*1.983,.76,1.32,.742,'4c342d')
    for k in range(2):
        for r in range(3):
            b(4.534-.017*r,1.541+k*.604,-1+j*1.983,.063,.509-.097*r,.318+.093*r,black)
        b(4.449,1.541+k*.604,-1+j*1.983,.042,.179,.197,'838785')
b(5.222,2.236,-1,.093,1.786,3.011,black)
b(5.159,2.236,-1,.073,1.643,2.854,'24354a')
for j in range(6): b(4.19,1.175+.065*j,-2.967,.594,.062,.751-.045*j,[teal,cream,cloth,iron][j%4])
b(4.159,1.266,-1,.706,.196,1.02,iron)
for j in range(6): b(3.778,1.266,-1.4+j*.105,.062,.043,.06,lit)
for i in [-1,1]:
    for k in range(11):
        b(2.471*i,.063,(k-5)*.37,.234,.006,.213,'e4bc7b')
        b((k-5)*.428,.063,1.971*i,.314,.006,.113,'e4bc7b')
    for k in range(7):
        b((k-3)*.352,.064,(1.423-abs(k-3)*.218)*i,.31,.009,.191,'dc8952')
emit('bedsit',(0,-23,0))

# Mansion block and rail-side motor works share the shop's 13 metre footprint.
b(0,2,-.079,12.9,4,.19,paint)
for k in range(13):
    b(0,.135+k*.273,.023,12.89,.023,.027,shade)
for s in [-1,1]:
    for i in [2.76,5.05]:
        sash(i*s,1.91,.06,1.331,2.004,(i>4)==(s<0))
        balcony(i*s,.548,.061,1.8)
    b(s*1.218,1.671,.269,.358,3.342,.484,stone)
    for h in [.135,.393,2.977,3.217]: b(s*1.218,h,.286,.556,.163,.576,cream)
    b(s*1.805,2.064,.202,.072,.46,.386,iron)
    b(s*1.805,2.232,.425,.203,.347,.209,lit)
    for h in [2.041,2.41]: b(s*1.805,h,.425,.27,.068,.27,iron)
    for h in range(10): b(s*6.133,.176+.349*h,.106,.517 if h%2 else .722,.314,.137,stone)
    pot(s*1.196,.495,.763)
door(0,.104,'234538')
b(0,3.415,.254,4.51,.527,.431,iron)
for h in [3.158,3.683]: b(0,h,.264,4.576,.047,.447,gold)
for j in range(3): b(0,3.732+j*.121,.15,12.962,.105,.54+j*.185,cream if j%2 else stone)
emit('mansion',(-14,3,0))
b(0,2,-.115,12.91,4,.281,paint)
for j in range(54): b((j-26.5)*.237,1.808,.053,.076,3.493,.104,shade)
for s in [-1,1]:
    x=s*3.611
    b(x,1.462,.145,4.798,2.877,.203,iron)
    for j in range(20):
        b(x,.106+j*.137,.272,4.481,.124,.079,'657482' if j%2 else '73808a')
    for j in range(5):
        b(x+(j-2)*.841,1.965,.315,.788,.427,.05,black)
        b(x+(j-2)*.841,1.965,.347,.683,.334,.024,glass)
    b(x,.241,.342,4.555,.258,.086,black)
    for j in range(10): b(x+(j-4.5)*.444,.239,.395,.23,.204,.04,'e9ae41')
    b(x,2.922,.274,4.981,.283,.524,iron)
    b(x,2.86,.565,3.771,.077,.104,led)
    for a in [-1,1]:
        for j in range(6): b(x+a*2.166,.105+j*.2,.702,.178,.211,.17,gold if j%2 else black)
door(0,.068,'45555b')
b(0,3.493,.233,12.933,.781,.414,dark)
b(0,3.94,.231,13.097,.13,.687,iron)
for s in [-1,1]:
    for j in range(8): b(s*(3.36+j*.337),3.487,.467,.169,.41,.059,gold)
emit('shutter',(14,3,0))

# Linked parts in a single editable Blender scene with a vertex colour material.
def linked(name,loc,mirror=False):
    ob=objects[name].copy()
    bpy.context.collection.objects.link(ob)
    ob.location=loc
    if mirror: ob.scale.x=-1
for i in range(3):
    x=i*1.3
    if i: linked('face',(x,-13,0))
    for s in [-1,1]:
        if not i and s>0: continue
        linked('sleeve',(x+s*.307,-13,1.317))
        linked('trousers',(x+s*.111,-13,.807))
for idx,(name,w,d,*_) in enumerate(cars):
    x,y,z=objects[name].location
    for side in [-1,1]:
        for axle in [-1,1]:
            linked('rim',(x+side*(w-.063),y+axle*d*.64,.365),side<0)
for t in [-1,1]: linked('rim',(11,-5+t*.697,.365))
mat=bpy.data.materials.new('Street palette')
mat.use_nodes=True
nodes=mat.node_tree.nodes
attr=nodes.new('ShaderNodeVertexColor')
attr.layer_name='Color'
mat.node_tree.links.new(attr.outputs[0],nodes.get('Principled BSDF').inputs['Base Color'])
for obj in objects.values(): obj.data.materials.append(mat)
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.shading.color_type='VERTEX'
            area.spaces.active.region_3d.view_distance=34
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Streets.blend'),compress=True)
