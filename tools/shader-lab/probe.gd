# Appended only to the disposable copy of Adventure.gd.
func probe_materials() -> void:
	var mode = "town"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("probe="): mode = arg.trim_prefix("probe=")
	var inventory = {}
	var unique = {}
	var objects = find_children("*","GeometryInstance3D",true,false)
	for node in objects:
		if node is MeshInstance3D and node.mesh:
			for i in node.mesh.get_surface_count():
				var mat = node.get_active_material(i)
				if not mat: continue
				var key = mat.get_class()
				if mat is BaseMaterial3D:
					key += " tex=%s color=%s shading=%s alpha=%s" % [mat.albedo_texture!=null,mat.vertex_color_use_as_albedo,mat.shading_mode,mat.transparency]
				elif mat is ShaderMaterial and mat.shader:
					key += " code="+str(mat.shader.code.hash())
				inventory[key] = inventory.get(key,0)+1
				unique[mat.get_instance_id()] = true
		if mode != "town": node.layers = 0
	print("LAB ",JSON.stringify([objects.size(),unique.size(),inventory,ProjectSettings.get_setting_with_override("rendering/shading/overrides/force_vertex_shading"),ProjectSettings.get_setting_with_override("rendering/shading/overrides/force_lambert_over_burley")]))
	if mode == "town": return
	# Same eight boxes and colors. Vary only the number of shader sources.
	var shared = Shader.new()
	shared.code = "shader_type spatial; uniform vec3 tint; void fragment(){ ALBEDO=tint; ROUGHNESS=0.9; }"
	for i in 8:
		var box = MeshInstance3D.new()
		box.mesh = BoxMesh.new()
		var mat = ShaderMaterial.new()
		var tint = Vector3(0.1+0.1*i,0.3,0.1)
		if mode == "many":
			var variant = Shader.new()
			variant.code = "shader_type spatial; void fragment(){ ALBEDO=vec3(%s,0.3,0.1); ROUGHNESS=0.9; }" % str(tint.x)
			mat.shader = variant
		else:
			mat.shader = shared
			mat.set_shader_parameter("tint",tint)
		box.material_override = mat
		add_child(box)
		box.position = Vector3((i-3.5)*1.3,1,12)
