#pragma once
#include <godot_cpp/core/class_db.hpp>
#include "godot_cpp/classes/ref_counted.hpp"
#include "godot_cpp/classes/wrapped.hpp"
#include "godot_cpp/variant/variant.hpp"
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/vector2i.hpp>
using namespace godot;

class SymmetricShadowcasting : public RefCounted {
	GDCLASS(SymmetricShadowcasting, RefCounted)

protected:
	static void _bind_methods();

private:
    static void scan_iterative(
		int quad,
		Vector2i start_tile,
		int map_width,
		int array_size,
		const int32_t *map_flags,
		int32_t *visible_mask,
		float max_dist,
		bool diag_block);

public:
	SymmetricShadowcasting() = default;
	~SymmetricShadowcasting() override = default;

	
	
    enum Quad { NORTH, EAST, SOUTH, WEST };
    static constexpr int BLOCK_SIGHT = 1 << 0;
    static PackedInt32Array get_visible_tiles(
		Vector2i start_tile,
		int map_width,
		const PackedInt32Array &map_flags_array,
		float max_dist = 100.0f,
		bool diag_block = true
	);

};
