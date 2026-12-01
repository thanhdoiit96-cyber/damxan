from pathlib import Path
import urllib.request,io,zipfile
opener=urllib.request.build_opener(urllib.request.ProxyHandler({}))
url='https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz'
r=opener.open(urllib.request.Request(url,method='HEAD'),timeout=30)
final=r.url; size=int(r.headers['Content-Length'])
class Remote(io.RawIOBase):
 def __init__(self): self.pos=0
 def seekable(self): return True
 def seek(self,offset,whence=0):
  self.pos=offset if whence==0 else (self.pos+offset if whence==1 else size+offset)
  return self.pos
 def tell(self): return self.pos
 def read(self,n=-1):
  n=size-self.pos if n<0 else min(n,size-self.pos)
  if n<=0:return b''
  req=urllib.request.Request(final,headers={'Range':f'bytes={self.pos}-{self.pos+n-1}'})
  with opener.open(req,timeout=60) as resp:
   if resp.status!=206: raise RuntimeError('Server did not honor Range')
   data=resp.read()
  self.pos+=len(data);return data
with zipfile.ZipFile(Remote()) as z:
 out=Path('.godot/windows-templates');out.mkdir(exist_ok=True)
 for name in z.namelist():
  if 'windows_' in name and 'x86_64' in name:
   dest=out/Path(name).name
   dest.write_bytes(z.read(name))
   print(dest.name,dest.stat().st_size,flush=True)

