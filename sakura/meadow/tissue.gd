extends "filaments.gd"

# A shallow blade with a softly wavy lip. Sampling this same function for
# vertices, normals and attached petals keeps their surfaces registered.
func tissue(u:float,t:float,phase:float)->Vector3:
	var point=super.tissue(u,t,phase)
	var edge=smoothstep(.64,1.,t)
	var flute=sin(11.*u+phase+1.41*t)+.41*sin(24.*u+phase*3.2)
	var scallop=.013*sin(14.*u-1.93*phase)+.007*sin(29.*u+phase)
	point.x+=edge*(scallop-.029*exp(-142.*u*u))
	point.y+=.012*edge*sin(6.*u+phase*2.1)
	point.z*=.86
	point.z+=t*t*(.021*flute+.038*sin(3.8*u+phase))-.037*edge
	return point
