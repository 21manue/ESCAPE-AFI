"""Blender game proxies from the player's own Tripo GLBs. Never rewrites originals.
blender -b --factory-startup -P tools/stock.py -- <folder_of_exports>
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
 if dest.exists():return
 bpy.ops.wm.read_factory_settings(use_empty=True)
 mat=j['materials'][prim['material']]
 if 'TEXCOORD_0' in attr and 'baseColorTexture' in mat['pbrMetallicRoughness']:
  uv=arr(attr['TEXCOORD_0'],2)
  idx=mat['pbrMetallicRoughness']['baseColorTexture']['index']
  view=j['images'][j['textures'][idx]['source']]['bufferView']
  temp=src/(name+'_source.jpg')
  temp.write_bytes(buf(view))
  im=bpy.data.images.load(str(temp))
  w,h=im.size
  pixels=np.empty(w*h*4,dtype=np.float32)
  im.pixels.foreach_get(pixels)
  colors=pixels.reshape(h,w,4)[np.clip(((1-uv[:,1])*h).astype(int),0,h-1),np.clip((uv[:,0]*w).astype(int),0,w-1),:3].copy()
  del pixels
  temp.unlink()
 else: colors=np.ones_like(pos)*.68
 # Cluster the high-density reconstruction on an isotropic grid. Merge UV seam duplicates
 # and transfer the surface tint to a continuous point attribute before quadric decimation.
 detail=bool(re.search('shelf|display|rack|vanity|booth|store|fridge|cabinet',name,re.I))
 target=17500 if detail else 5200
 res=95 if detail else 58
 p=((pos-pos.min(0))*res/np.ptp(pos,axis=0).max()).round().astype(np.int32)
 keys=p[:,0]*65536+p[:,1]*256+p[:,2]
 _,index,counts=np.unique(keys,return_inverse=True,return_counts=True)
 index=index.ravel()
 def mean(q):
  return np.stack([np.bincount(index,weights=s)/counts for s in q.T],axis=1).astype('f')
 points=mean(pos);rgb=mean(colors)
 faces=index[tri].astype('i')
 a,b,c=faces.T
 faces=faces[(a!=b)&(b!=c)&(a!=c)]
 faces=faces[np.unique(np.sort(faces,axis=1),axis=0,return_index=True)[1]]
 # Tripo Studio uses X for depth. Standardise the long axis along Godot X.
 if np.ptp(points[:,0])<np.ptp(points[:,2])*.81:
  points=points[:,[2,1,0]].copy();points[:,0]*=-1
 points[:,1]-=points[:,1].min()
 points[:,[0,2]]-=(points[:,[0,2]].max(0)+points[:,[0,2]].min(0))*.5
 verts=points[:,[0,2,1]].copy();verts[:,1]*=-1
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata(verts.tolist(),[],faces.tolist())
 mesh.validate();mesh.update()
 ob=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(ob)
 bpy.context.view_layer.objects.active=ob;ob.select_set(True)
 col=mesh.color_attributes.new(name='Surface',type='FLOAT_COLOR',domain='POINT')
 col.data.foreach_set('color',np.column_stack((rgb,np.ones(len(rgb)))).astype('f').ravel())
 if len(faces)>target:
  mod=ob.modifiers.new('Game','DECIMATE');mod.ratio=target/len(faces)
  bpy.ops.object.modifier_apply(modifier=mod.name)
 bpy.ops.object.shade_smooth_by_angle(angle=.94)
 m=bpy.data.materials.new('Sorbet');m.use_nodes=True
 node=m.node_tree.nodes.new('ShaderNodeVertexColor');node.layer_name='Surface'
 m.node_tree.links.new(node.outputs[0],m.node_tree.nodes.get('Principled BSDF').inputs[0])
 ob.data.materials.append(m)
 bpy.ops.export_scene.gltf(filepath=str(dest),export_format='GLB',export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
 print('OK',name,len(tri),len(ob.data.polygons),[round(float(x),3) for x in np.ptp(points,axis=0)],flush=True)
for f in sorted(src.glob('*.glb')):
 if 'demo' in f.stem.lower() or '3d model' not in f.stem.lower().replace('_',' '):continue
 try:proxy(f)
 except Exception as e:
  import traceback
  traceback.print_exc()
  print('SKIP',f,e,flush=True)
 gc.collect()
