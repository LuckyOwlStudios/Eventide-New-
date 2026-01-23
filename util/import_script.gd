@tool
extends EditorScenePostImport

## This is an extremely useful tool that allows very low-res 
## BlockBench models to correctly display when being imported into the game.

func _post_import(scene):
	# Recursively process all nodes in the imported scene
	_process_node(scene)
	return scene

func _process_node(node):
	# Check if this node is a MeshInstance3D
	if node is MeshInstance3D:
		var mesh_instance = node as MeshInstance3D
		
		# Make the mesh unique
		if mesh_instance.mesh != null:
			mesh_instance.mesh = mesh_instance.mesh.duplicate()
			
			var reflective: bool = mesh_instance.name.contains("_reflective")
			var double_sided: bool = mesh_instance.name.contains("plane")
			
			# Process each surface material
			for i in range(mesh_instance.mesh.get_surface_count()):
				var material = mesh_instance.mesh.surface_get_material(i)
				
				if material != null:
					# Make material unique
					material = material.duplicate()
					mesh_instance.mesh.surface_set_material(i, material)
					
					# Set texture filtering to nearest for all texture parameters
					if material is StandardMaterial3D:
						material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
						material.roughness = 0 if reflective else 1
						material.cull_mode = BaseMaterial3D.CULL_DISABLED if double_sided else BaseMaterial3D.CULL_BACK
	
	# Recursively process children
	for child in node.get_children():
		_process_node(child)
