import sys,os
from PIL import Image
n=[k for k in sys.argv[2:] if os.path.exists(f'/home/claude/g/s_{k}.png')];c=int(sys.argv[1]);w=1920//c;h=w*9//16;o=Image.new('RGB',(w*c,h*((len(n)+c-1)//c)))
for i,k in enumerate(n):o.paste(Image.open(f'/home/claude/g/s_{k}.png').convert('RGB').resize((w,h),Image.LANCZOS),((i%c)*w,i//c*h))
o.save('/home/claude/g/p.jpg',quality=88);print(n)
