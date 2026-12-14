"""Blender game proxies from the player's own Tripo GLBs. Never rewrites originals.
blender -b --factory-startup -P tools/stock_uv.py -- <folder_of_exports>
"""
import bpy, json, struct, sys, re, time, gc, hashlib
import numpy as np
from pathlib import Path
src=Path(sys.argv[-1])
root=Path(__file__).resolve().parents[1]
folder=root/'assets/stock'
folder.mkdir(exist_ok=True)
def proxy(f):
 data=f.read_bytes()
 size=struct.unpack_from('<I',data,12)[0]
 j=json.loads(data[20:20+size])
 def buf(idx):
  v=j['bufferViews'][idx];p=28+size+v.get('byteOffset',0)
  return memoryview(data)[p:p+v['byteLength']]
 def arr(i,n):
  a=j['accessors'][i]
  return np.frombuffer(buf(a['bufferView']),{5126:'<f4',5125:'<u4',5123:'<u2'}[a['componentType']],count=a['count']*n,offset=a.get('byteOffset',0)).reshape((-1,n))
 prim=j['meshes'][0]['primitives'][0];attr=prim['attributes']
 pos=arr(attr['POSITION'],3);tri=arr(prim['indices'],1).reshape(-1,3)
 name=''.join(w.capitalize() for w in re.sub(r'^AFI_\d+_|[ _]3d[ _]model','',f.stem,flags=re.I).replace('_',' ').split() if w.isalpha())
 name+=hashlib.sha1(data).hexdigest()[:5]
 dest=folder/(name+'.glb')
 tex=folder/(name+'.jpg')
 if tex.exists() or 'TEXCOORD_0' not in attr:return
 bpy.ops.wm.read_factory_settings(use_empty=True)
 mat=j['materials'][prim['material']]
 uv=arr(attr['TEXCOORD_0'],2)
 normal=arr(attr['NORMAL'],3).copy()
 idx=mat['pbrMetallicRoughness']['baseColorTexture']['index']
 view=j['images'][j['textures'][idx]['source']]['bufferView']
 points=pos.copy()
 if np.ptp(points[:,0])<np.ptp(points[:,2])*.81:
  points=points[:,[2,1,0]].copy();points[:,0]*=-1
  normal=normal[:,[2,1,0]].copy();normal[:,0]*=-1
 points=np.ascontiguousarray(points,'f')
 points[:,1]-=points[:,1].min()
 points[:,[0,2]]-=(points[:,[0,2]].max(0)+points[:,[0,2]].min(0))*.5
 import ctypes as c
 fn=c.CDLL(str(Path(bpy.app.binary_path).parent/'blender.shared/meshoptimizer.dll')).meshopt_simplify
 P=c.c_void_p
 I=c.c_size_t
 fn.argtypes=[P,P,I,P,I,I,I,c.c_float,c.c_uint,P]
 fn.restype=I
 faces=np.ascontiguousarray(tri,dtype=np.uint32).ravel()
 detail=bool(re.search('shelf|display|rack|vanity|booth|store|fridge|cabinet',name,re.I))
 target=19500 if detail else 5200
 if len(faces)>3*target:
  out=np.empty_like(faces)
  count=fn(out.ctypes.data,faces.ctypes.data,len(faces),points.ctypes.data,len(points),12,3*target,.057,0,None)
  faces=out[:count]
 if len(faces)>target*12:
  # Preserve UV islands on very detailed displays as a near-distance LOD.
  dest=folder/'detail'/(name+'.glb')
  dest.parent.mkdir(exist_ok=True,parents=True)
  tex=dest.with_suffix('.jpg')
  if tex.exists():return
 used,compact=np.unique(faces,return_inverse=True)
 blob=bytearray()
 views=[];access=[]
 def add(arr,n,kind):
  raw=np.ascontiguousarray(arr).tobytes()
  views.append(dict(buffer=0,byteOffset=len(blob),byteLength=len(raw)))
  blob.extend(raw)
  a=dict(bufferView=len(views)-1,componentType=kind,count=len(arr),type=n)
  if not access:a.update(min=arr.min(0).tolist(),max=arr.max(0).tolist())
  access.append(a)
 add(points[used],'VEC3',5126)
 add(normal[used],'VEC3',5126)
 add(uv[used],'VEC2',5126)
 add(compact.flatten().astype('I'),'SCALAR',5125)
 meta=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name=name)],meshes=[dict(name=name,primitives=[dict(attributes={'POSITION':0,'NORMAL':1,'TEXCOORD_0':2},indices=3)])],buffers=[dict(byteLength=len(blob))],bufferViews=views,accessors=access)
 header=json.dumps(meta,separators=(',',':')).encode()
 header+=b' '*(-len(header)%4)
 temp=src/(name+'_source.jpg')
 temp.write_bytes(buf(view))
 im=bpy.data.images.load(str(temp))
 edge=1024 if detail or 'Character' in name else 512
 im.scale(edge,edge)
 im.filepath_raw=str(tex)
 im.file_format='JPEG'
 im.save()
 temp.unlink()
 dest.write_bytes(struct.pack('<4sIII4s',b'glTF',2,len(header)+len(blob)+28,len(header),b'JSON')+header+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
 print('OK',name,len(tri),len(faces)//3,flush=True)
for f in sorted(src.glob('*.glb')):
 if 'demo' in f.stem.lower() or '3d model' not in f.stem.lower().replace('_',' '):continue
 try:proxy(f)
 except Exception as e:
  import traceback
  traceback.print_exc()
  print('SKIP',f,e,flush=True)
 gc.collect()
