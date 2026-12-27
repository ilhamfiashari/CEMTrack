"""Procedural boats, metres. x forward, y up, z starboard. Waterline y=0."""
import numpy as np, mitsuba as mi
mi.set_variant('metal_ad_rgb')
from mitsuba import ScalarTransform4f as T

class M:
    def __init__(s,V,F,N,b): s.V,s.F,s.N,s.b=V,F,N,b
def mesh(name,V,F,bsdf,smooth=True):
    V=np.asarray(V,np.float32); F=np.asarray(F,np.int32); N=None
    if smooth:
        N=np.zeros_like(V); a,b,c=V[F[:,0]],V[F[:,1]],V[F[:,2]]; n=np.cross(b-a,c-a)
        for i in range(3): np.add.at(N,F[:,i],n)
        N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
    return M(V,F,N,bsdf)
def write_ply(path,V,F,N):
    n=N is not None; h='ply\nformat binary_little_endian 1.0\nelement vertex %d\nproperty float x\nproperty float y\nproperty float z\n'%len(V)
    if n: h+='property float nx\nproperty float ny\nproperty float nz\n'
    h+='element face %d\nproperty list uchar int vertex_indices\nend_header\n'%len(F)
    f=np.empty(len(F),dtype=[('n','u1'),('i','<i4',3)]); f['n']=3; f['i']=F
    with open(path,'wb') as o: o.write(h.encode()); o.write((np.hstack([V,N]) if n else V).astype('<f4').tobytes()); o.write(f.tobytes())

def grid(P):
    """P: (n,m,3) -> verts, faces"""
    n,m,_=P.shape; V=P.reshape(-1,3); i=np.arange((n-1)*(m-1)); r=i//(m-1); c=i%(m-1); a=r*m+c
    return V, np.concatenate([np.stack([a,a+1,a+m],1),np.stack([a+1,a+m+1,a+m],1)])

def two(b): return {'type':'twosided','b':b}
def pbr(rgb,rough=.4,metal=0.,coat=0.,spec=.5):
    return two({'type':'principled','base_color':{'type':'rgb','value':rgb},'roughness':rough,'metallic':metal,'clearcoat':coat,'clearcoat_gloss':.95,'specular':spec})
WHITE=pbr([.86,.87,.86],.22,coat=1.); GREEN=pbr([.03,.30,.13],.25,coat=1.); NAVY=pbr([.02,.06,.13],.25,coat=1.)
METAL=pbr([.75,.77,.8],.25,1.); GLASS=pbr([.02,.035,.045],.04,spec=1.); SOLAR=pbr([.012,.022,.07],.12,coat=1.,spec=.8)
RUBBER=pbr([.05,.05,.05],.7); CUSHION=pbr([.75,.7,.6],.8); ORANGE=pbr([.85,.2,.03],.5)
def sailcloth(c=(.9,.89,.85)):
    # diffuse reflection + transmission: sunlight glows through the cloth
    return {'type':'blendbsdf','weight':.36,'a':{'type':'twosided','b':{'type':'diffuse','reflectance':{'type':'rgb','value':list(c)}}},
            'bs':{'type':'difftrans' } } if False else {'type':'twosided','b':{'type':'diffuse','reflectance':{'type':'rgb','value':list(c)}}}
def wood():
    # planked teak texture
    rng=np.random.default_rng(3); h,w=256,512; img=np.zeros((h,w,3),np.float32)
    planks=16
    for k in range(planks):
        y0,y1=k*h//planks,(k+1)*h//planks
        base=np.array([.48,.27,.12])*(1+rng.normal(0,.1))
        g=np.cumsum(rng.normal(0,1,w)); g=(g-g.mean())/g.std()*.05
        img[y0:y1]=base*(1+g[None,:,None]+rng.normal(0,.04,(y1-y0,w,1)))
        img[y0:y0+2]*=.25
    return two({'type':'principled','base_color':{'type':'bitmap','bitmap':mi.Bitmap(np.clip(img,0,1)),'raw':True,'wrap_mode':'repeat'},'roughness':.45,'specular':.5})

def hull(L,B,D,free,sheer=.25,transom=.72,rocker=.12,n=60,m=26,fine=1.9):
    """returns function sections and helper"""
    s=np.linspace(0,1,n) # 0 stern ->1 bow
    x=(s-.5)*L
    half=B/2*np.where(s<.45, transom+(1-transom)*np.sin(s/.45*np.pi/2), np.maximum(1e-3,1-((s-.45)/.55)**fine))
    deck=free+sheer*((s-.35)/.65)**2*np.where(s>.35,1.,.35)
    keel=-D*(1-np.clip((s-.7)/.3,0,1)**2)+rocker*(1-s)*.6
    keel=np.where(s>.7, keel*(1-((s-.7)/.3)**3)+deck*0.0, keel)
    return s,x,half,deck,keel
def hull_points(h,v0=0.,v1=1.,m=26,pw=2.3,off=0.):
    s,x,half,deck,keel=h
    v=np.linspace(v0,v1,m); out=[]
    for side in (1,-1):
        P=np.zeros((len(s),m,3))
        for j,t in enumerate(v):
            y=keel+(deck-keel)*t
            w=(1-(1-t)**pw)**(1/1.25)
            rake=.10*t*np.clip((s-.8)/.2,0,1)*(x[-1]-x[0])*.55
            P[:,j]=np.stack([x+rake,y,side*(half*w+off*(w>0))],1)
        out.append(P if side>0 else P[:,::-1])
    return out
def deck_mesh(h,inset=.02,dy=-.02,rake=True):
    s,x,half,deck,_=h; k=9; P=np.zeros((len(s),k,3))
    rk=.10*np.clip((s-.8)/.2,0,1)*(x[-1]-x[0])*.55
    for j,u in enumerate(np.linspace(-1,1,k)):
        P[:,j]=np.stack([x+rk,deck+dy+.04*(1-u*u),u*np.maximum(half-inset,0)],1)
    return P
def cyl(a,b,r,bsdf): return {'type':'cylinder','p0':list(map(float,a)),'p1':list(map(float,b)),'radius':r,'bsdf':bsdf}
def box(c,sz,bsdf,rot=None):
    t=T().translate(list(c))
    if rot: t=t@T().rotate(rot[0],rot[1])
    return {'type':'cube','to_world':t@T().scale([sz[0]/2,sz[1]/2,sz[2]/2]),'bsdf':bsdf}
def rbox(c,sz,r,bsdf,name,taper=(1,1),n=8,shift=0.):
    """rounded, tapered superstructure"""
    a=np.linspace(0,2*np.pi,97)[:-1]; e=.28
    cx=np.sign(np.cos(a))*np.abs(np.cos(a))**e; cz=np.sign(np.sin(a))*np.abs(np.sin(a))**e
    rows=[]
    for t in np.linspace(0,1,n): 
        k=1+(np.array(taper)-1)*t; rows.append(np.stack([c[0]+shift*t+cx*sz[0]/2*k[0],np.full_like(a,c[1]-sz[1]/2+sz[1]*t),c[2]+cz*sz[2]/2*k[1]],1))
    for q in (.97,.9,.0): rows.append(np.stack([c[0]+shift+cx*sz[0]/2*taper[0]*q,np.full_like(a,c[1]+sz[1]/2+(1-q)*r),c[2]+cz*sz[2]/2*taper[1]*q],1))
    P=np.array(rows); P=np.concatenate([P,P[:,:1]],1); V,F=grid(P); return mesh(name,V,F[:,::-1],bsdf)

def sailboat():
    o={}; L=7.4
    h=hull(L,2.35,.42,.72,sheer=.38,transom=.62)
    for i,(P,Q) in enumerate(zip(hull_points(h),hull_points(h,.80,.90,4,off=.012))):
        V,F=grid(P); o[f'hull{i}']=mesh(f'hull{i}',V,F,WHITE)
        V,F=grid(Q); o[f'stripe{i}']=mesh(f'stripe{i}',V,F,GREEN)
    D=deck_mesh(h); V,F=grid(D); m=mesh('deck',V,F,TEAK()); o['deck']=m
    P0=hull_points(h)[0][0]; P1=hull_points(h)[1][0]
    tr=np.stack([P0,P1[::-1]],1); V,F=grid(tr); o['transom']=mesh('transom',V,F,WHITE,False)
    # rub rail
    top0=hull_points(h)[0][:,-1]; 
    for sgn in (1,-1):
        for k in range(0,len(top0)-1,2):
            a=top0[k].copy(); b=top0[min(k+2,len(top0)-1)].copy(); a[2]*=sgn; b[2]*=sgn
            o[f'rail{sgn}{k}']=cyl(a,b,.035,METAL)
    o['cabin']=rbox([.35,1.02,0],[2.7,.5,1.35],.07,WHITE,'cabin',taper=(.86,.84),shift=-.08)
    for sgn in (1,-1):
        for k,xx in enumerate((-.35,.35,1.0)): o[f'win{sgn}{k}']=box([xx,1.06,sgn*.632],[.46,.17,.03],GLASS)
    o['cockpit']=box([-2.1,.83,0],[1.7,.12,1.25],RUBBER)
    for sgn in (1,-1): o[f'seat{sgn}']=box([-2.1,.95,sgn*.68],[1.8,.14,.32],CUSHION)
    o['rudder']=box([-3.72,.44,0],[.18,.82,.05],pbr([.35,.18,.07],.4,coat=.6))
    H=9.3; mx=.55; heel=0
    o['mast']=cyl([mx,.7,0],[mx-.05,H,0],.055,METAL)
    boom=np.deg2rad(17); be=np.array([mx-3.25*np.cos(boom),1.72,3.25*np.sin(boom)])
    o['boom']=cyl([mx,1.65,0],be,.05,METAL)
    # mainsail: cambered, twisted, with battens' roach
    n,m=40,30; P=np.zeros((n,m,3))
    for i,t in enumerate(np.linspace(0,1,n)):
        y=1.78+(H-.25-1.78)*t; chord=3.1*(1-t)**.86+.12+.42*np.sin(np.pi*t)*.8; tw=boom+np.deg2rad(13)*t
        for j,u in enumerate(np.linspace(0,1,m)):
            cam=.115*chord*np.sin(np.pi*u**.8)
            d=np.array([-np.cos(tw),0,np.sin(tw)]); nn=np.array([np.sin(tw),0,np.cos(tw)])
            P[i,j]=np.array([mx-.06-.05*t,y,0])+d*chord*u+nn*cam
    V,F=grid(P); o['main']=mesh('main',V,F,SAIL)
    for k,t in enumerate((.2,.4,.6,.8)):
        i=int(t*(n-1)); 
        for j in range(0,m-1,3): o[f'bat{k}{j}']=cyl(P[i,j],P[i,min(j+3,m-1)],.014,pbr([.55,.55,.52],.6))
    # green leaf-coloured panel near the head
    V,F=grid(P[int(.70*n):int(.80*n)]+np.array([0,0,.012])); o['panel']=mesh('panel',V,F,SAILG)
    V,F=grid(P[int(.70*n):int(.80*n)]-np.array([0,0,.012])); o['panel2']=mesh('panel2',V,F,SAILG)
    # jib
    tack=np.array([3.72,1.15,0]); head=np.array([mx+.05,H-1.5,0]); clew=np.array([mx+.15,1.7,.95])
    n,m=36,24; P=np.zeros((n,m,3))
    for i,t in enumerate(np.linspace(0,1,n)):
        lu=tack+(head-tack)*t; le=clew+(head-clew)*t+np.array([.0,0,.10*np.sin(np.pi*t)])
        for j,u in enumerate(np.linspace(0,1,m)):
            c=np.linalg.norm(le-lu); P[i,j]=lu+(le-lu)*u+np.array([.25,0,1.])*c*.12*np.sin(np.pi*u**.85)
    V,F=grid(P); o['jib']=mesh('jib',V,F,SAIL)
    W=METAL; o['fore']=cyl([3.75,1.12,0],[mx,H-1.4,0],.013,W); o['back']=cyl([-3.6,.95,0],[mx-.05,H,0],.012,W)
    for sgn in (1,-1):
        o[f'shroud{sgn}']=cyl([mx-.15,.8,sgn*1.1],[mx-.05,H-1.6,0],.012,W); o[f'spr{sgn}']=cyl([mx,5.3,0],[mx-.12,5.3,sgn*.62],.02,W)
        for k,xx in enumerate((-3.2,-1.4,1.6,2.9)):
            i=int(np.argmin(abs(h[1]-xx))); z=sgn*(h[2][i]-.06); o[f'st{sgn}{k}']=cyl([xx,h[3][i],z],[xx,h[3][i]+.5,z],.016,W)
    o['ring']={'type':'sphere','center':[-3.35,1.25,.55],'radius':.17,'bsdf':ORANGE}
    skip(o,-1.75,.98,-.62,[.08,.25,.5]); skip(o,-2.35,.98,.62,[.75,.25,.08])
    return o
def skip(o,x,y,z,c):
    k=f'{x:.2f}{z:.2f}'.replace('.','_').replace('-','m')
    o['tor'+k]=rbox([x,y+.34,z],[.24,.52,.36],.05,pbr(c,.85),'tor'+k,taper=(.8,1.05))
    o['hd'+k]={'type':'sphere','center':[x+.02,y+.75,z],'radius':.12,'bsdf':pbr([.45,.27,.18],.6)}
    o['hat'+k]=cyl([x+.02,y+.80,z],[x+.02,y+.83,z],.19,pbr([.8,.72,.5],.8))
    o['leg'+k]=box([x+.18,y+.08,z],[.42,.16,.32],pbr([.1,.11,.14],.8))
def ferry():
    """solar-electric launch: long white hull, open glazed cabin, PV roof"""
    o={}; h=hull(11.5,3.3,.5,.95,sheer=.5,transom=.86,fine=2.6)
    for i,(P,Q) in enumerate(zip(hull_points(h),hull_points(h,.72,.86,4,off=.015))):
        V,F=grid(P); o[f'hull{i}']=mesh(f'hull{i}',V,F,WHITE); V,F=grid(Q); o[f'stripe{i}']=mesh(f'stripe{i}',V,F,GREEN)
    V,F=grid(deck_mesh(h)); o['deck']=mesh('deck',V,F,TEAK())
    P0=hull_points(h)[0][0]; P1=hull_points(h)[1][0]; V,F=grid(np.stack([P0,P1[::-1]],1)); o['transom']=mesh('transom',V,F,WHITE,False)
    o['low']=rbox([-.5,1.32,0],[7.6,.7,2.6],.02,WHITE,'low',taper=(.985,.98))
    o['glass']=rbox([-.55,2.05,0],[7.35,.85,2.46],.02,GLASS,'glass',taper=(.94,.95),shift=-.1)
    for sgn in (1,-1):
        for k,xx in enumerate(np.linspace(-4.0,2.75,8)): o[f'p{sgn}{k}']=box([xx,2.05,sgn*1.215],[.09,.88,.05],WHITE)
    o['roof']=rbox([-.75,2.58,0],[8.6,.16,2.95],.06,WHITE,'roof')
    for a in range(6):
        for b in (-1,1): o[f'pv{a}{b}']=box([-4.05+a*1.32,2.74,b*.66],[1.24,.035,1.2],SOLAR)
    for sgn in (1,-1):
        for k,xx in enumerate((3.6,4.4,5.1)):
            i=int(np.argmin(abs(h[1]-xx))); z=sgn*max(h[2][i]-.08,.05); o[f'st{sgn}{k}']=cyl([xx,h[3][i],z],[xx,h[3][i]+.62,z],.02,METAL)
        i0,i1=[int(np.argmin(abs(h[1]-q))) for q in (3.5,5.2)]
        o[f'hr{sgn}']=cyl([3.5,h[3][i0]+.62,sgn*(h[2][i0]-.08)],[5.2,h[3][i1]+.62,sgn*max(h[2][i1]-.08,.05)],.022,METAL)
        o[f'ring{sgn}']={'type':'disk','to_world':T().translate([-3.2,1.38,sgn*1.33]).rotate([0,1,0],0 if sgn>0 else 180).scale(.24),'bsdf':ORANGE}
    o['mast']=cyl([-3.9,2.7,0],[-3.95,4.1,0],.035,METAL)
    V,F=grid(np.array([[[-3.95-u*.95,4.02-.52*t,.10*np.sin(u*5)*u] for u in np.linspace(0,1,14)] for t in (0,.5,1)]))
    o['flagR']=mesh('flagR',V,F,two({'type':'diffuse','reflectance':{'type':'rgb','value':[.75,.03,.03]}})); 
    V2=V.copy(); V2[:,1]-=.0
    P=np.array([[[-3.95-u*.95,4.02-.26-.26*t,.10*np.sin(u*5)*u+s] for u in np.linspace(0,1,14)] for t in (0,.5,1) for s in (.006,)]); V,F=grid(P); o['flagW']=mesh('flagW',V,F,two({'type':'diffuse','reflectance':{'type':'rgb','value':[.9,.9,.9]}}))
    P[...,2]-=.012; V,F=grid(P); o['flagW2']=mesh('flagW2',V,F,two({'type':'diffuse','reflectance':{'type':'rgb','value':[.9,.9,.9]}}))
    return o
_teak=None
def TEAK():
    global _teak
    if _teak is None: _teak=wood()
    return pbr([.42,.24,.11],.45)
SAIL=sailcloth(); SAILG=sailcloth((.10,.48,.24))
