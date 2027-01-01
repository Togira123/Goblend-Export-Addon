# ext_goblend_camera.gd
#
# Copyright (C) 2026-present Goblend contributers, see https://github.com/Togira123/Goblend-Export-Addon
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>


@tool
class_name GLTFDocumentExtensionEXTGoblendCamera extends GLTFDocumentExtension

var ext_name := "EXT_goblend_camera"

func _import_preflight(_state: GLTFState, extensions: PackedStringArray) -> Error:
	if extensions.has(ext_name):
		return OK
	return ERR_SKIP

func _get_supported_extensions() -> PackedStringArray:
	return PackedStringArray([ext_name])

func _parse_node_extensions(_state: GLTFState, gltf_node: GLTFNode, extensions: Dictionary) -> Error:
	if not extensions.has(ext_name):
		return OK
	var ext: Dictionary = extensions[ext_name]
	gltf_node.set_additional_data(ext_name, ext)
	return OK

func _import_node(_state: GLTFState, gltf_node: GLTFNode, _json: Dictionary, node: Node) -> Error:
	var ext = gltf_node.get_additional_data(ext_name)
	if ext == null:
		return OK
	var shift_x = ext["shift_x"]
	var shift_y = ext["shift_y"]
	var aspect_ratio = ext["aspect_ratio"]
	if node is not Camera3D:
		return ERR_INVALID_DATA
	if not is_zero_approx(shift_x) || not is_zero_approx(shift_y):
		if node.projection == Camera3D.PROJECTION_PERSPECTIVE:
			node.projection = Camera3D.PROJECTION_FRUSTUM
			var view_height = 2.0 * node.near * tan(deg_to_rad(node.fov) / 2.0)
			node.size = view_height
			var fitted = view_height * maxf(aspect_ratio, 1.0)
			node.frustum_offset = Vector2(shift_x * fitted, shift_y * fitted)
		elif node.projection == Camera3D.PROJECTION_ORTHOGONAL:
			var ortho_scale = ext["ortho_scale"]
			node.size = ortho_scale / maxf(aspect_ratio, 1.0)
			node.h_offset = shift_x * ortho_scale
			node.v_offset = shift_y * ortho_scale
	return OK	
