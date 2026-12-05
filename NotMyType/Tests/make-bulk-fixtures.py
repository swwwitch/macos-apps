"""Create uniquely named copies of the tiny owned test font; no user fonts touched."""
from pathlib import Path
import struct,sys
root=Path(sys.argv[1]);root.mkdir(parents=True,exist_ok=True)
original=(Path(__file__).parent/'Fixtures/NMTProbe20261025.ttf').read_bytes()
def checksum(b):
 b=b+b'\0'*((-len(b))%4)
 return sum(struct.unpack('>'+str(len(b)//4)+'I',b)) & 0xffffffff
for i in range(2436):
 b=bytearray(original.replace(b'20261025',f'9{i:07d}'.encode()).replace('20261025'.encode('utf-16-be'),f'9{i:07d}'.encode('utf-16-be')))
 entries=[];head=0
 for j in range(struct.unpack_from('>H',b,4)[0]):
  at=12+j*16;tag,_,off,length=struct.unpack_from('>4sIII',b,at);entries.append((at,off,length))
  if tag==b'head':head=off;struct.pack_into('>I',b,off+8,0)
 for at,off,length in entries:struct.pack_into('>I',b,at+4,checksum(bytes(b[off:off+length])))
 struct.pack_into('>I',b,head+8,(0xB1B0AFBA-checksum(bytes(b)))&0xffffffff)
 (root/f'{i}.ttf').write_bytes(b)
print(root)
