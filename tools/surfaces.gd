extends SceneTree
# Tileable material data authored in Godot. RGB relief = tangent XY, linear roughness.
const N=512
func _init():
	DirAccess.make_dir_recursive_absolute("res://assets/glaze")
	var rng=RandomNumberGenerator.new()
	rng.seed=1216
	var noise=FastNoiseLite.new()
	noise.frequency=.026
	noise.fractal_octaves=4
	noise.seed=781
	var field=noise.get_seamless_image(N,N,false,false,.35)
	for kind in ["terrazzo","plaster","oak","vinyl","meadow","slats","porcelain"]:
		var base=Image.create_empty(N,N,false,Image.FORMAT_RGB8)
		var aux=Image.create_empty(N,N,false,Image.FORMAT_RGB8)
		var relief=PackedFloat32Array()
		relief.resize(N*N)
		var rough={"terrazzo":.25,"plaster":.8,"oak":.45,"vinyl":.386,"meadow":.85,"slats":.54,"porcelain":.236}[kind]
		for y in N:
			for x in N:
				var a=field.get_pixel(x,y).r-.5
				var b=field.get_pixel(x*5%N,y*5%N).r-.5
				var grain=rng.randf()-.5
				var c=Color.WHITE*(.95+.061*a+.024*b+grain*.022)
				var h=a*.18+b*.09+grain*.019
				match kind:
					"oak":
						var v=TAU*y/N
						var u=TAU*x/N
						var ring=v*17+2.7*sin(u+v*3)+.54*cos(u*3+v*7)+.4*b
						var streak=sin(ring)*.045+pow(.5+.5*cos(ring*2.0),7)*.078
						c=Color("ffead5")*(.956-streak+.11*a+grain*.035)
						h+=streak*.67
					"plaster":
						c*=.995+.08*b+grain*.056
						h+=grain*.05
					"slats":
						var f=absf((x%32)-15.5)
						var seam=smoothstep(12.,15.,f)
						c*=1.0-seam*.56
						h-=seam*.84
					"porcelain","terrazzo":
						var f=minf(mini(x,N-x),mini(y,N-y))
						var seam=1.-smoothstep(1.,3.8,f)
						c*=1.-seam*.246+.078*a
						h-=.61*(1.-smoothstep(.0,6.,f))
					"meadow":
						c=Color("71c441").lerp(Color("aecf3f"),.4+a*.93)*(.94+.53*b+.18*grain)
						h+=b*.56+grain*.14
				base.set_pixel(x,y,c)
				relief[y*N+x]=h
		if kind=="terrazzo" or kind=="meadow":
			var lawn=kind=="meadow"
			var palette=["c3df47","519746","7dbb43","b9df59","8fcf49"] if lawn else ["f1cfb8","daaf9a","bebad4","dadbea","fffef6","ffe6b4","fff7e2"]
			for i in (4900 if lawn else 1050):
				var u=rng.randi_range(0,N-1)
				var v=rng.randi_range(0,N-1)
				var r=rng.randf_range(.55,3.8 if lawn else 2.45)
				var tilt=rng.randf_range(-.7,.7)
				var tone=Color(palette[rng.randi()%palette.size()])
				for y in range(-ceili(r),ceili(r)+1):
					for x in range(-5,6):
						if absf(x+y*tilt)+absf(y)*.6>r*(.72 if lawn else .93):continue
						var xx=posmod(u+x,N)
						var yy=posmod(v+y,N)
						base.set_pixel(xx,yy,tone)
						relief[yy*N+xx]+=.17 if lawn else .025
		for y in N:
			for x in N:
				var i=y*N+x
				var dx=relief[y*N+posmod(x-1,N)]-relief[y*N+(x+1)%N]
				var dy=relief[((y+1)%N)*N+x]-relief[posmod(y-1,N)*N+x]
				aux.set_pixel(x,y,Color(.5+dx*.5,.5+dy*.5,rough-relief[i]*.125))
		base.save_png("res://assets/glaze/"+kind+".png")
		aux.save_png("res://assets/glaze/"+kind+"_nr.png")
		print("Baked ",kind)
	quit()
