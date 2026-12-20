extends "stems.gd"
# One set of stems per tile. All LODs share the same transforms and custom data.
# Split only the foreground. Tile visibility and the four LODs change together.
var beds=[]
var last_eye=Vector3.INF
var last_low=false

func _batch(mesh:ArrayMesh,poses:Array[Transform3D],paint:PackedColorArray,start:float,end:float,cast:=false):
	if mesh==film_mesh or mesh==middle_mesh or mesh==distant_mesh:return
	var tiled=mesh==near_mesh and end==24.
	var accents=not tiled and mesh!=litter_mesh and poses.size()>20
	if not tiled and not accents:
		super._batch(mesh,poses,paint,start,end,cast)
		return
	if poses.is_empty():return
	var before=get_child_count()
	super._batch(mesh,poses,paint,0.,0.,false)
	if get_child_count()==before:return
	var base=get_child(before)
	if accents:
		# Large scattered groups are broken into local patches for frustum culling.
		var groups={}
		var src=base.multimesh
		for k in src.instance_count:
			var tr=src.get_instance_transform(k)
			var key=Vector2i(floori(tr.origin.x/12.),floori(tr.origin.z/12.))
			if not groups.has(key):groups[key]=[[],PackedColorArray()]
			groups[key][0].append(tr)
			groups[key][1].append(src.get_instance_custom_data(k))
		for block in groups.values():
			var batch:Array[Transform3D]=[]
			batch.assign(block[0])
			_emit_patch(mesh,batch,block[1])
		base.free()
	else:
		base.layers=4
		var region=base.multimesh.get_aabb().grow(.56)
		base.multimesh.custom_aabb=region
		base.multimesh.mesh=distant_mesh
		# Split once when planting. Store immutable short blocks, without
		# calling get_instance_transform or allocating nodes while moving.
		var blocks={}
		var src=base.multimesh
		for i in src.instance_count:
			var tr=src.get_instance_transform(i)
			var key=Vector2i(floori(tr.origin.x/2.85),floori(tr.origin.z/2.85))
			if not blocks.has(key):blocks[key]=[[],PackedColorArray()]
			blocks[key][0].append(tr)
			blocks[key][1].append(src.get_instance_custom_data(i))
		var cells=[]
		for block in blocks.values():
			var mm=_mesh_block(middle_mesh,block[0],block[1])
			var center=mm.get_aabb().get_center()
			var jitter=sin(12.77*center.x+4.33*center.z)
			cells.append([mm,center,2,jitter,null])
		beds.append([base,region,3,cells])

func _mesh_block(mesh,items,colors):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.instance_count=items.size()
	for i in items.size():
		mm.set_instance_transform(i,items[i])
		mm.set_instance_custom_data(i,colors[i])
	return mm

func _emit_patch(mesh,items,colors):
	var mm=_mesh_block(mesh,items,colors)
	var patch=MultiMeshInstance3D.new()
	patch.multimesh=mm
	patch.layers=4|8
	patch.extra_cull_margin=.48
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(patch)
	return patch

# Small pooled render nodes carry nearby cells only. A bed always draws
# either its coarse batch or the exact same instances in finer subdivisions.
var spare=[]
func setup(land,camera,film_detail:=false):
	super.setup(land,camera,film_detail)
	for i in 384:spare.append(_reserve())

func _reserve():
	var node=MultiMeshInstance3D.new()
	node.layers=4|8
	node.visible=false
	node.extra_cull_margin=.59
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func track(eye:Vector3,low:bool):
	if last_low==low and eye.distance_squared_to(last_eye)<.0121:return
	last_low=low
	last_eye=eye
	var models=[film_mesh,near_mesh,middle_mesh,distant_mesh]
	var radius=11. if low else 17.
	for bed in beds:
		var box:AABB=bed[1]
		var dist=eye.distance_to(eye.clamp(box.position,box.end))
		var old=bed[2]
		var tier=3 if dist>70.+(2. if old==2 else 0.) else 2
		if dist<radius+(3. if old==0 else 1.8):tier=0
		if tier!=old:
			if old==0:
				for cell in bed[3]:
					cell[4].visible=false
					spare.append(cell[4])
					cell[4]=null
			if tier>0:
				bed[0].multimesh.mesh=models[tier]
				# The painted blue ground supplies the far colour in the rippled
				# reflection. Reserve the extra reflection layer for closer beds.
				bed[0].layers=4 if tier==3 else (4|8)
			bed[0].visible=tier!=0
			bed[2]=tier
		if tier!=0:continue
		for cell in bed[3]:
			var distance=eye.distance_to(cell[1])
			var rank=cell[3]
			var target=2
			if distance<radius+rank*.82+(.86 if cell[2]<2 else 0.):target=1
			if not low and distance<4.19+.43*rank+(.46 if cell[2]==0 else 0.):target=0
			if cell[2]!=target:
				cell[0].mesh=models[target]
				cell[2]=target
			if cell[4]==null:
				var patch=_reserve() if spare.is_empty() else spare.pop_back()
				patch.multimesh=cell[0]
				patch.visible=true
				cell[4]=patch
