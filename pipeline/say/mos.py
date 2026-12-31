import sys,torch,numpy as np,librosa; sys.path.insert(0,'/home/claude/g/dl/mos/SpeechMOS-1.2.0')
torch.set_num_threads(2)
from speechmos.utmos22.strong.model import UTMOS22Strong
M=UTMOS22Strong(); M.load_state_dict(torch.load('/home/claude/g/dl/mos/u.pt',map_location='cpu')); M.eval()
def mos(x,sr): x=librosa.resample(np.asarray(x,np.float32),orig_sr=sr,target_sr=16000) if sr!=16000 else x; x=np.pad(x,(1600,1600)); return float(M(torch.tensor(x)[None],16000)[0])
