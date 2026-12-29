extends SceneTree
func _initialize():
	var buffer=PackedByteArray()
	buffer.resize(512*512*4)
	var rng=RandomNumberGenerator.new()
	rng.seed=6291
	for i in 3:
		var n=FastNoiseLite.new()
		n.seed=447+i*73521
		n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency=[.014,.028,.092][i]
		n.fractal_octaves=[5,4,3][i]
		n.fractal_gain=.54
		var image=n.get_seamless_image(512,512,false,false,.2,true)
		image.convert(Image.FORMAT_L8)
		var d=image.get_data()
		for k in d.size():
			buffer[4*k+i]=d[k]
			buffer[4*k+3]=rng.randi_range(40,255)
	var page=Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,buffer)
	var err=page.save_png("res://assets/sumi.png")
	print("Paper ",err)
	quit()
