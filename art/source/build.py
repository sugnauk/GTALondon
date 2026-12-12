"""Run blender -b -t 4 -P art/source/build.py from the repository root.
Author in metres using right, up, back axes. Export one flat-shaded mesh per model.
"""
import bpy, math, os
bpy.ops.wm.read_factory_settings(use_empty=True)
root=os.path.dirname(os.path.abspath(__file__))
verts,faces,colors=[],[],[]
def box(x,y,z,w,h,d,c):
    base=len(verts)
    for i in range(8):
        verts.append((x+w*(.5 if i&1 else -.5),-z+d*(.5 if i&2 else -.5),y+h*(.5 if i&4 else -.5)))
    for f in [(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)]:
        faces.append([base+i for i in f])
    colors.extend([tuple((int(c[k:k+2],16)/255)**2.2 for k in (0,2,4))+(1.,)]*8)
def emit(name,x):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    attr=mesh.color_attributes.new(name='Color',type='BYTE_COLOR',domain='POINT')
    for v,c in zip(attr.data,colors): v.color=c
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(root,'../models/',name+'.glb'),export_format='GLB',use_selection=True,export_materials='NONE',export_attributes=True,export_vertex_color='ACTIVE',export_normals=True)
    obj.location.x=x
    verts.clear()
    faces.clear()
    colors.clear()
red,deep,ink,ivory,gold,blue='c62130','8e1c27','192332','ffeecb','e4ad49','375364'
# Kiosk with stepped crown, lit sign boxes and 24 panes on each face.
box(0,1.28,0,.95,2.56,.95,red)
for j in range(4):
    box(0,2.55+.055*j,0,1.16-.11*j,.065,1.16-.11*j,red)
box(0,.09,0,1.09,.18,1.09,ink)
for s in (-1,1):
    for swap in (0,1):
        def face(a,h,w,d,c):
            if swap: box(.48*s,h,a,.045,d,w,c)
            else: box(a,h,.48*s,w,d,.045,c)
        face(0,2.32,.83,.19,ivory)
        for i in range(3):
            for j in range(8):
                face((i-1)*.262,.47+j*.218,.224,.184,blue if j%4 else '597482')
emit('kiosk',-10)
# Perforated grille and valance fitted to all two-track cars.
box(0,.53,-.018,1.85,.12,.09,ink)
for i in range(11): box((i-5)*.073,.695,-.049,.035,.21,.042,'a4a6a4')
for s in (-1,1):
    box(s*.66,.43,-.045,.38,.085,.05,'353d48')
    box(s*.69,.43,-.079,.18,.042,.03,ivory)
    box(s*.86,.81,-.046,.095,.11,.05,gold)
box(0,.72,-.088,.14,.1,.06,gold)
emit('grille',-7)
# Courier sling with shoulder webbing and stitched pockets.
for i in range(9):
    box(-.19+i*.047,1.32-i*.047,.193,.078,.08,.06,ink)
box(.05,1.045,.238,.395,.26,.126,'212d42')
box(.05,1.125,.314,.416,.096,.05,'374760')
for s in (-1,1):
    box(.05+s*.13,1.074,.35,.04,.084,.035,gold)
box(.05,1,.31,.12,.043,.028,ivory)
emit('satchel',-5)
# Double decker rear bay, route blind, separated decks and engine vents.
box(0,2,0,2.03,3.54,.18,red)
for y in (1.59,2.95):
    box(0,y,.103,1.84,1.01,.1,ink)
    for s in (-1,1): box(s*.438,y,.165,.813,.89,.04,blue)
box(0,.86,.128,1.65,.31,.09,deep)
for i in range(5): box(0,.75+i*.055,.18,1.53,.027,.04,ink)
box(0,2.27,.16,1.78,.234,.05,ivory)
for s in (-1,1):
    for i,c in enumerate([ivory,red,gold]): box(s*.927,.54+i*.137,.17,.13,.111,.06,c)
emit('deck',-2)
# Four-sided Westminster clock with stepped stonework and verdigris spire.
stone='c69961'
box(0,17,0,8.5,34,8.5,stone)
for j in range(11):
    box(0,1+j*2.7,0,9,.21,9,'e1be85')
for i in (-1,1):
    for j in (-1,1):
        box(i*4.25,19,j*4.25,.84,38,.84,'dcb67c')
        for k in range(6): box(i*4.25,38+k*.46,j*4.25,.93-.14*k,.49,.93-.14*k,'496561')
    for axis in (0,1):
        def side(a,h,r,w,d,depth,c):
            if axis: box(r*i,h,a,depth,d,w,c)
            else: box(a,h,r*i,w,d,depth,c)
        for j in range(-3,4):
            side(j,15,4.31,.48,26,.17,'916944')
            side(j,15,4.42,.18,26,.18,'f2c98e')
        side(0,33,4.4,8,8,.34,ink)
        for j in range(-7,8):
            side(0,33+j*.44,4.61,2*math.sqrt(12.25-(j*.44)**2),.445,.16,ivory)
        for j in range(12):
            a=math.tau*j/12
            side(math.sin(a)*2.97,33+math.cos(a)*2.97,4.76,.24,.45,.19,ink)
        side(0,34.18,4.82,.24,2.6,.21,ink)
        side(.95,33,4.82,2,.28,.21,ink)
for j in range(18):
    size=10-.5*j
    box(0,37+j*.64,0,size,.66,size,'385855' if j%4 else gold)
box(0,49,0,.22,5,.22,gold)
emit('clock',9)
# Modular body in white paint space. Body tint comes from the dealership.
for index,(name,cabin,shift,height) in enumerate([
        ('hatch',.72,.19,1.54),('coupe',.54,.15,1.31),
        ('cab',.71,.18,1.79),('saloon',.59,.09,1.48)]):
    white='ffffff'
    box(0,.47,0,1.93,.29,1.91, 'b4b6bd')
    box(0,.68,0,2,.39,2,white)
    box(0,.89,0,1.95,.14,1.96,white)
    box(0,.971,-.75,1.71,.054,.39,'eaeaea')
    for k in range(4):
        box(0,height-.055+k*.035,shift,1.79-.075*k,.05,2*cabin-.18-k*.04,white)
    for s in [-1,1]:
        box(s*.956,.89,.07,.116,.07,1.74,'ececec')
        box(s*.991,.48,0,.061,.08,.76,'787880')
        for end in [-1,1]:
            for j in range(4):
                box(s*(.927-.016*j),1+(height-1)*(j+.5)/4,
                    shift+end*(cabin-j*.042-.024),.095,(height-1)/4+.015,.075,white)
            box(s*.92,(height+.95)/2,shift,.083,height-.95,.077,'ededed')
            box(s*.98,.755,end*.3,.068,.049,.127,'989898')
            box(s*.946,.75,end*.648,.18,.22,.44,white)
            for edge in [-1,1]:
                box(s*.95,.63,end*.648+edge*.211,.17,.17,.09,white)
        if name=='coupe':
            box(s*.75,1.04,.81,.057,.22,.07,'9c9c9c')
            box(s*.83,.49,-.947,.35,.13,.14,'4f4f4f')
        if name=='cab': box(s*.74,height+.1,.12,.07,.129,1.1,'939393')
    if name=='coupe': box(0,1.15,.81,1.84,.06,.19,white)
    emit(name,-16-index*3)
# Hooded puffer torso with quilted ribs, storm flap and pockets.
for j in range(5):
    box(0,.91+j*.092,0,.49,.089,.338,'ffffff' if j%2 else 'f4f4f4')
box(0,1.34,.097,.51,.128,.32,'dddddd')
box(0,1.29,.189,.39,.143,.162,'ededed')
box(0,1.084,-.176,.026,.46,.024,'54545b')
for i in [-1,1]:
    box(i*.143,.981,-.177,.124,.117,.034,'dfdfdf')
    box(i*.141,1.221,-.174,.018,.155,.028,'b7b7b7')
emit('puffer',-28)
# Red post box, wide crown, enamel panel, collection slot.
for j in range(4):
    box(0,.2+j*.3,0,.63,.31,.63,red if j else ink)
box(0,1.26,0,.79,.15,.79,deep)
box(0,1.36,0,.69,.071,.69,red)
box(0,.99,.32,.44,.11,.07,ink)
box(0,1.08,.35,.51,.06,.13,deep)
box(0,.76,.32,.235,.27,.03,ivory)
for j in range(3): box(0,.707+j*.056,.341,.166,.015,.012,blue)
emit('postbox',-31)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(root,'London.blend'),compress=True)
