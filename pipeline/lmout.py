import numpy as np
from PIL import Image
from scipy.ndimage import median_filter
a=np.load('/home/claude/g/work/lm.npy').mean(-1);a=np.where(a>1.4,1.4,a);m=median_filter(a,3);b=np.where(np.abs(a-m)>.12,m,a)
b=np.clip(b,0,1.0)**.80
Image.fromarray((b*255).astype(np.uint8)).save('/home/claude/g/game/tex/env/lm.png')
