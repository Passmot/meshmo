"""Raster export of the original Android three-node placeholder (no external dependency)."""
import math
from pathlib import Path
import struct
import zlib

def generate(path):
    size=1024
    points=[(54,36,8,(255,138,112)),(38,66,7,(143,168,255)),(70,66,7,(143,168,255))]
    def distance(x,y,a,b):
        dx=b[0]-a[0];dy=b[1]-a[1]
        t=max(0,min(1,((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy)))
        return math.hypot(x-a[0]-t*dx,y-a[1]-t*dy)
    raw=bytearray()
    for row in range(size):
        raw.append(0)
        for col in range(size):
            x=(col+.5)*108/size;y=(row+.5)*108/size
            color=(10,14,26)
            if any(distance(x,y,points[a],points[b])<=2 for a,b in [(0,1),(0,2),(1,2)]):
                color=(143,168,255)
            for px,py,r,c in points:
                if math.hypot(x-px,y-py)<=r: color=c
            raw.extend(color)
    def chunk(name,data):
        return struct.pack('!I',len(data))+name+data+struct.pack('!I',zlib.crc32(name+data)&0xffffffff)
    png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('!2I5B',size,size,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b'')
    Path(path).write_bytes(png)

if __name__=='__main__':
    import sys
    generate(sys.argv[1])
