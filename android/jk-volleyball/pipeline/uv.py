import numpy as np,sys
from PIL import Image
A='/home/claude/g/work/av/';T='/home/claude/g/dl/rb/Assets/Avatars/Professions/'
r=[]
for n,m in[('Sports_Male_02','m301'),('Sports_Male_04','m026')]:
    d=np.load(A+n+'.npz');im=Image.open(f'{T}{n}/Textures/{m}_body_color.tga').convert('RGB');r.append(im.resize((900,900)))
    print(n,d['body_uv'].min(0),d['body_uv'].max(0),d['body_p'].min(0),d['body_p'].max(0))
h=Image.open(f'{T}Sports_Male_04/Textures/m026_head_color.tga').convert('RGB').resize((900,900));r.append(h)
o=Image.new('RGB',(2700,900));[o.paste(x,(i*900,0)) for i,x in enumerate(r)];o.save('uv.jpg')
