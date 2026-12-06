extends GutTest
## K-180: kodla yapılmış modellerin palet malzemesi dokulu gölgelendiriciye çevrilir.


func before_each() -> void:
	SurfaceDetail.reset()


func test_material_maps_wood_cell_to_a_layer() -> void:
	var mat: ShaderMaterial = SurfaceDetail.material()
	assert_not_null(mat, "dokular ve palette_names.json var")
	var names: Array = JSON.parse_string(FileAccess.get_file_as_string(SurfaceDetail.NAMES))
	var layers: PackedInt32Array = mat.get_shader_parameter("layer_of")
	assert_true(layers[names.find("wood")] >= 0, "ahşap karesi dokulu")
	assert_eq(layers[names.find("screen_glow")], -1, "ekran ışığı düz renk kalır")


func test_wants_only_listed_folders() -> void:
	assert_true(SurfaceDetail.wants("props/meeting_table.glb"))
	assert_false(SurfaceDetail.wants("town/house_a.glb"), "mahalle modelleri dokulanmaz")
	assert_false(SurfaceDetail.wants("street/tree.glb"), "yaprak kartlı ağaç dokulanmaz")


func test_loaded_model_uses_detail_material() -> void:
	ModelLibrary.clear_cache()
	var node: Node3D = ModelLibrary.instance("props/meeting_table.glb", Vector2(2.4, 1.2), 0.98)
	assert_not_null(node)
	var found: bool = false
	for mi: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		for i: int in mesh.get_surface_count():
			if mesh.surface_get_material(i) == SurfaceDetail.material():
				found = true
	assert_true(found, "toplantı masası dokulu malzemeyle çizilir")
	node.free()
