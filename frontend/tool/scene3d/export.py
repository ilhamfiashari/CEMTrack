"""Builds web/scene3d.bin: boats, mallards and a gull as compact lit meshes.

Needs `pip install mitsuba numpy`. From `frontend/`:
    python tool/scene3d/export.py web/scene3d.bin
"""
import sys, numpy as np, gzip, json, struct, os
import mitsuba as mi, model as B
OUT=sys.argv[1]
# ---- keep the offline boat model, on a grid light enough to stream
_grid=B.grid
def grid(P):
    n,m,_=P.shape
    pick=lambda k,t:np.unique(np.linspace(0,k-1,min(k,t)).round().astype(int))
    cap=(34,16)
    if n==11 and m==97: P=P[[0,2,4,7,8,9,10]][:,pick(97,41)]
    elif n==40 and m==30: P=P[pick(40,26)][:,pick(30,16)]
    elif n==36 and m==24: P=P[pick(36,22)][:,pick(24,13)]
    else: P=P[pick(n,cap[0])][:,pick(m,cap[1])]
    return _grid(P)
B.grid=grid
KIND=dict(paint=0,cloth=1,glass=2,wood=3,solar=4,drake=5,hen=6,wing=7,bird=8)
def material(b):
    kind='paint'
    if b is B.SAIL or b is B.SAILG: kind='cloth'
    elif b is B.GLASS: kind='glass'
    elif b is B.SOLAR: kind='solar'
    while 'b' in b: b=b['b']
    if b['type']=='diffuse': c=b['reflectance']['value']; r,m=.9,0
    else: c=b['base_color'].get('value',[.42,.24,.11]); r=b['roughness']; m=b['metallic']
    return c,r,m,kind
def cylinder(p0,p1,r,sides):
    a,b=np.array(p0,float),np.array(p1,float); d=b-a; d/=np.linalg.norm(d)
    u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); u/=np.linalg.norm(u); v=np.cross(d,u)
    t=np.arange(sides+1)/sides*2*np.pi; ring=np.cos(t)[:,None]*u+np.sin(t)[:,None]*v
    V=np.concatenate([a+ring*r,b+ring*r]); N=np.concatenate([ring,ring]); k=sides+1; i=np.arange(sides)
    F=np.concatenate([np.stack([i,i+k,i+1],1),np.stack([i+1,i+k,i+k+1],1)])
    c=len(V); V=np.concatenate([V,b[None]+ring*r,b[None]]); N=np.concatenate([N,np.tile(d,(k+1,1))])
    return V,np.concatenate([F,np.stack([c+i+1,c+i,np.full(sides,c+k)],1)]),N
def sphere(c,r,a=12,b=8):
    t=np.linspace(0,np.pi,b); p=np.linspace(0,2*np.pi,a+1)
    N=np.stack([np.sin(t)[:,None]*np.cos(p),np.cos(t)[:,None]*np.ones(a+1),np.sin(t)[:,None]*np.sin(p)],-1)
    V,F=_grid(N); return np.array(c)+V*r,F[:,::-1],V
def cube(M):
    V,N,F=[],[],[]
    for ax in range(3):
        for s in (1,-1):
            n=np.zeros(3); n[ax]=s; u=np.roll(n,1); v=np.cross(n,u); k=len(V)*4 if 0 else sum(map(len,V))
            V.append(np.array([n-u-v,n+u-v,n+u+v,n-u+v])); N.append(np.tile(n,(4,1))); F.append(np.array([[0,1,2],[0,2,3]])+k)
    V,N,F=map(np.concatenate,(V,N,F)); A=M[:3,:3]
    V=V@A.T+M[:3,3]; N=N@np.linalg.inv(A); return V,F,N/np.linalg.norm(N,axis=1,keepdims=True)
def disk(M,a=20):
    # a life ring, so a torus instead of the flat disc of the still renders
    r=np.linalg.norm(M[:3,0]); c=M[:3,3]; t=np.linspace(0,2*np.pi,a+1); q=np.linspace(0,2*np.pi,7)
    n=np.stack([np.cos(t)[:,None]*np.cos(q),np.sin(t)[:,None]*np.cos(q),np.ones(a+1)[:,None]*np.sin(q)],-1)
    P=np.stack([np.cos(t),np.sin(t),0*t],-1)[:,None]*r*.78+n*r*.24; V,F=_grid(P); return V+c,F,n.reshape(-1,3)
def normals(V,F):
    n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); N=np.zeros_like(V)
    for i in range(3): np.add.at(N,F[:,i],n)
    return N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-12)
def orient(V,F,N):
    n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); flip=(n*N[F].sum(1)).sum(1)<0
    F=F.copy(); F[flip]=F[flip][:,::-1]; return F
def boat(objs):
    acc=[]
    for name,o in objs.items():
        if isinstance(o,B.M):
            V,F=o.V.astype(float),o.F; c,r,m,k=material(o.b); N=normals(V,F)
            if name=='deck': k='wood'
            if name.startswith('flag'): k='cloth'
            # outward: away from the boat's centreline and upwards
            if name.startswith(('hull','stripe')): N*=np.sign((N[:,2]*V[:,2]).sum() or 1)
            elif name=='deck': N*=np.sign(N[:,1].sum())
            elif name=='transom': N*=-np.sign(N[:,0].sum())
            elif k!='cloth' and not name.startswith('flag'):
                ctr=V.mean(0); N*=np.sign((N*(V-ctr)).sum())
        else:
            c,r,m,k=material(o['bsdf']); m*=.45; t=o['type']
            if t=='cylinder': rr=o['radius']; V,F,N=cylinder(o['p0'],o['p1'],max(rr,.016),12 if rr>.1 else 7 if rr>.03 else 5)
            elif t=='sphere': V,F,N=sphere(o['center'],o['radius'])
            else:
                M=np.array(o['to_world'].matrix).astype(float).reshape(4,4)
                V,F,N=cube(M) if t=='cube' else disk(M)
        F=orient(V,F,N); acc.append((V,F,N,np.tile(c,(len(V),1)),r,m,k,name))
    return acc
def pack_parts(acc):
    V=[];F=[];N=[];C=[];R=[];W=[];K=[];o=0
    for v,f,n,c,r,m,k,*_ in acc:
        V.append(v);F.append(f+o);N.append(n);C.append(c);R.append(np.tile([r,m],(len(v),1)));K.append(np.full(len(v),KIND[k]));W.append(np.zeros(len(v)));o+=len(v)
    return [np.concatenate(x) for x in (V,F,N,C,R,K,W)]
# ---- organic bodies: smooth-union distance fields, polygonised by surface nets
def nets(f,lo,hi,h):
    lo,hi=np.array(lo),np.array(hi); n=np.ceil((hi-lo)/h).astype(int)+1
    ax=[lo[i]+np.arange(n[i])*h for i in range(3)]; G=np.stack(np.meshgrid(*ax,indexing='ij'),-1); D=f(G)
    ins=D<0; cs=[(i,j,k) for i in (0,1) for j in (0,1) for k in (0,1)]; s=tuple(slice(0,x-1) for x in n)
    at=lambda A,c:A[c[0]:n[0]-1+c[0],c[1]:n[1]-1+c[1],c[2]:n[2]-1+c[2]]
    cnt=sum(at(ins,c).astype(int) for c in cs); act=(cnt>0)&(cnt<8)
    P=np.zeros(act.shape+(3,)); w=np.zeros(act.shape)
    for a in cs:
        for x in range(3):
            if a[x]: continue
            b=list(a); b[x]=1; da,db=at(D,a),at(D,b); cr=(da<0)!=(db<0); t=np.where(cr,da/(da-db+1e-20),0)
            p=np.stack([np.full(act.shape,float(a[q])) for q in range(3)],-1); p[...,x]+=t; P+=p*cr[...,None]; w+=cr
    idx=-np.ones(act.shape,int); idx[act]=np.arange(act.sum()); c=np.argwhere(act); V=lo+(c+P[act]/w[act][:,None])*h
    F=[]
    for x in range(3):
        y,z=(x+1)%3,(x+2)%3; sl=[slice(None)]*3; s2=[slice(None)]*3; sl[x]=slice(0,-1); s2[x]=slice(1,None)
        e=np.argwhere(ins[tuple(sl)]!=ins[tuple(s2)])
        e=e[(e[:,y]>0)&(e[:,z]>0)&(e[:,y]<n[y]-1)&(e[:,z]<n[z]-1)]
        q=[]
        for dy,dz in ((1,1),(0,1),(0,0),(1,0)): r=e.copy(); r[:,y]-=dy; r[:,z]-=dz; q.append(idx[r[:,0],r[:,1],r[:,2]])
        q=np.stack(q,1); F+=[q[:,[0,1,2]],q[:,[0,2,3]]]
    F=np.concatenate(F); F=F[(F>=0).all(1)]; e=h*.4
    N=np.stack([f(V+np.eye(3)[i]*e)-f(V-np.eye(3)[i]*e) for i in range(3)],-1); N/=np.linalg.norm(N,axis=1,keepdims=True)
    V-=N*f(V)[:,None]*.8; return V,orient(V,F,N),N
def ell(p,c,r,pitch=0,yaw=0):
    q=p-np.array(c); a,b=np.cos(pitch),np.sin(pitch); q=np.stack([q[...,0]*a+q[...,1]*b,-q[...,0]*b+q[...,1]*a,q[...,2]],-1)
    if yaw: a,b=np.cos(yaw),np.sin(yaw); q=np.stack([q[...,0]*a+q[...,2]*b,q[...,1],-q[...,0]*b+q[...,2]*a],-1)
    r=np.array(r); k0=np.linalg.norm(q/r,axis=-1); k1=np.linalg.norm(q/r**2,axis=-1); return k0*(k0-1)/(k1+1e-9)
def cap(p,a,b,r0,r1):
    a,b=np.array(a),np.array(b); t=np.clip(((p-a)@(b-a))/((b-a)@(b-a)),0,1); return np.linalg.norm(p-a-t[...,None]*(b-a),axis=-1)-(r0+(r1-r0)*t)
def su(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
mix=lambda a,b,t:np.asarray(a)*(1-t[...,None])+np.asarray(b)*t[...,None]
def duck_sdf(p):
    d=ell(p,(-.02,.048,0),(.205,.082,.104)); d=su(d,ell(p,(.115,.062,0),(.105,.080,.084)),.05)
    d=su(d,ell(p,(-.185,.082,0),(.115,.050,.062),-.22),.04)
    m=p.copy(); m[...,2]=np.abs(m[...,2])
    d=su(d,ell(m,(-.055,.092,.066),(.175,.050,.034),-.10,.10),.012)      # folded wings
    d=su(d,ell(p,(-.295,.118,0),(.075,.011,.040),-.30),.022)             # tail
    n=cap(p,(.150,.080,0),(.186,.170,0),.047,.033); n=su(n,cap(p,(.186,.170,0),(.196,.215,0),.033,.031),.02); d=su(d,n,.035)
    hd=su(ell(p,(.212,.246,0),(.048,.040,.034),.05),ell(p,(.232,.236,0),(.034,.027,.026)),.02); d=su(d,hd,.018)
    bill=ell(p,(.292,.226,0),(.036,.0085,.0165),-.10); bill=su(bill,ell(p,(.266,.234,0),(.020,.014,.013),-.35),.012); return su(d,bill,.006)
def duck(kind):
    V,F,N=nets(duck_sdf,(-.40,-.05,-.13),(.35,.31,.13),.0105); x,y,z=V.T; c=np.zeros_like(V); g=lambda *a:np.tile(a,(len(V),1)).astype(float)
    bill=ss(.252,.260,x)*(y>.19); neckpos=(x-.13)*.5+(y-.10)*.85
    head=ss(.050,.056,neckpos)*(x>.1); ring=ss(.040,.044,neckpos)*(1-head)*(x>.1); wing=((np.abs(z)>.055)&(y>.075)&(x<.10)&(x>-.24))*1.
    rump=ss(-.150,-.215,x); tail=ss(-.255,-.275,x); breast=ss(.035,.095,x+.15*(y-.05))
    if kind=='drake':
        c=g(.60,.59,.56); c=mix(c,(.36,.31,.26),wing*.75); c=mix(c,(.27,.21,.165),ss(.095,.132,y)*ss(.11,.05,x)*.85)
        c=mix(c,(.20,.075,.035),breast); c=mix(c,(.02,.022,.024),rump); c=mix(c,(.80,.79,.76),tail)
        c=mix(c,(.88,.88,.86),ring); c=mix(c,(.012,.115,.055),head); c=mix(c,(.46,.40,.10),bill)
    else:
        c=g(.40,.27,.155); c=mix(c,(.25,.165,.095),wing); c=mix(c,(.43,.32,.20),head); c=mix(c,(.17,.115,.07),head*ss(.262,.274,y))
        c=mix(c,(.50,.40,.28),tail); c=mix(c,(.48,.24,.05),bill)
    spec=ss(-.175,-.155,x)*ss(-.105,-.125,x)*ss(.070,.080,np.abs(z))*ss(.078,.083,y)*ss(.097,.091,y); c=mix(c,(.035,.075,.20),spec*.85)
    eye=(np.abs(x-.231)<.008)&(np.abs(y-.252)<.008)&(np.abs(z)>.018); c[eye]=.006
    r=np.where(head>.5,.32,.62)*np.where(bill>.5,.55,1); r[eye]=.08
    w=ss(.115,.20,y)*(x>.10); return V,F,N,c,np.stack([r,np.zeros_like(r)],1),np.full(len(V),KIND[kind]),w
def gull_sdf(p):
    d=ell(p,(0,0,0),(.175,.050,.050)); d=su(d,ell(p,(.12,.012,0),(.085,.040,.038)),.03); d=su(d,ell(p,(.192,.026,0),(.044,.032,.029)),.02)
    d=su(d,ell(p,(-.205,.006,0),(.100,.010,.052)),.03); return su(d,ell(p,(.246,.018,0),(.030,.0075,.007),-.12),.008)
def gull():
    V,F,N=nets(gull_sdf,(-.33,-.08,-.09),(.30,.09,.09),.0115); x,y,z=V.T; c=np.tile([.86,.87,.88],(len(V),1)); c=mix(c,(.52,.56,.62),ss(.018,.036,y)*(x<.08)*(x>-.18)*1.); c=mix(c,(.80,.50,.07),ss(.226,.232,x))
    eye=(np.abs(x-.206)<.009)&(np.abs(y-.034)<.009)&(np.abs(z)>.012); c[eye]=.01
    acc=[(V,F,N,c,np.tile([.7,0.],(len(V),1)),np.full(len(V),KIND['bird']),np.zeros(len(V)))]
    for s in (1,-1):
        n,m=34,9; u=np.linspace(0,1,n); t=np.linspace(0,1,m); P=np.zeros((n,m,3))
        lead=.070+.055*np.sin(np.clip(u/.45,0,1)*np.pi/2)-.155*np.clip((u-.42)/.58,0,1)**1.35
        chord=.150*(1-.12*u)*(1-np.clip((u-.62)/.38,0,1)**2.4*.86); fingers=1-.16*ss(.60,.75,u)*(.5+.5*np.cos(u*2*np.pi*13))
        for j,q in enumerate(t):
            P[:,j]=np.stack([lead-chord*q*(fingers if j>5 else 1),.022+.022*np.sin(np.pi*np.clip(q,0,1)**.7)*(1-.5*u)-.012*q,s*(.030+u*.60)],1)
        W,G=_grid(P); M=normals(W,G); M*=np.sign(M[:,1].sum()); U=np.repeat(u,m); q=np.tile(t,n)
        k=mix((.56,.60,.66),(.90,.90,.90),ss(.80,.95,q)); k=mix(k,(.045,.05,.06),ss(.80,.86,U)); acc.append((W,orient(W,G,M),M,k,np.tile([.75,0.],(len(W),1)),np.full(len(W),KIND['wing']),U*s))
    o=0; R=[[] for _ in range(7)]
    for part in acc:
        for i,a in enumerate(part): R[i].append(a+o if i==1 else a)
        o+=len(part[0])
    return [np.concatenate(a) for a in R]
# ---- ambient occlusion by ray casting
def occlusion(V,F,N,K,reach,water):
    B.write_ply('/tmp/_ao.ply' if 0 else TMP,V,F,None); sc=mi.load_dict({'type':'scene','m':{'type':'ply','filename':TMP,'face_normals':True}})
    rng=np.random.default_rng(1); n=96; tot=np.zeros(len(V)); both=np.isin(K,[KIND['cloth'],KIND['wing']])
    def cast(S):
        a=np.zeros(len(V))
        for _ in range(n):
            d=rng.normal(size=V.shape); d/=np.linalg.norm(d,axis=1,keepdims=True); d+=S*1.001; d/=np.linalg.norm(d,axis=1,keepdims=True)
            o=V+S*reach*.004; r=mi.Ray3f(mi.Point3f(*o.T.astype('f4')),mi.Vector3f(*d.T.astype('f4'))); r.maxt=float(reach); a+=1-np.array(sc.ray_test(r)).astype(float)
        return a/n
    a=cast(N); b=cast(-N); return np.where(both,np.maximum(a,b),a)
import tempfile; TMP=os.path.join(tempfile.mkdtemp(),'ao.ply')
models={}
def add(name,V,F,N,C,R,K,W,reach):
    keep=np.ones(len(F),bool)
    if name in('sail','ferry'): keep=(V[F][:,:,1]>-.30).any(1)   # nothing deep under water is ever seen
    F=F[keep]; used=np.unique(F); mp=-np.ones(len(V),int); mp[used]=np.arange(len(used)); V,N,C,R,K,W=[a[used] for a in (V,N,C,R,K,W)]; F=mp[F]
    A=occlusion(V,F,N,K,reach,True); scale=np.abs(V).max()/32000
    v=np.zeros(len(V),dtype=[('p','<i2',3),('w','<i2'),('n','i1',3),('x','i1'),('c','u1',3),('a','u1'),('r','u1'),('m','u1'),('k','u1'),('y','u1')])
    v['p']=(V/scale).round(); v['w']=(W*32000).round(); v['n']=(N*127).round(); v['c']=(np.clip(C,0,1)**(1/2.2)*255).round(); v['a']=(A*255).round(); v['r']=(np.clip(R[:,0],.04,1)*255).round(); v['m']=(R[:,1]*255).round(); v['k']=K
    assert len(V)<65536; models[name]=(v.tobytes(),F.astype('<u2').tobytes(),scale,V.min(0),V.max(0)); print(name,len(V),'verts',len(F),'tris','ao',A.mean().round(2))
V,F,N,C,R,K,W=pack_parts(boat(B.sailboat())); add('sail',V,F,N,C,R,K,W,2.2)
V,F,N,C,R,K,W=pack_parts(boat(B.ferry())); add('ferry',V,F,N,C,R,K,W,2.2)
for d in ('drake','hen'): add(d,*duck(d),.16)
add('gull',*gull(),.16)
head={};blob=b''
for k,(v,f,s,lo,hi) in models.items():
    head[k]=dict(v=len(blob),vn=len(v)//20,i=len(blob)+len(v),n=len(f)//2,s=float(s),lo=np.round(lo,4).tolist(),hi=np.round(hi,4).tolist()); blob+=v+f
    blob+=b'\0'*(-len(blob)%4)
h=json.dumps(head,separators=(',',':')).encode(); h+=b' '*(-len(h)%4)
raw=struct.pack('<I',len(h))+h+blob
open(OUT,'wb').write(gzip.compress(raw,9,mtime=0)); print('raw',len(raw),'gz',os.path.getsize(OUT))
