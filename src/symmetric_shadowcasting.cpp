#include "symmetric_shadowcasting.h"
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <cmath>
#include <vector>

void SymmetricShadowcasting::_bind_methods() {
	godot::ClassDB::bind_static_method("SymmetricShadowcasting",D_METHOD("get_visible_tiles", "start_tile",
    "map_width", "map_flags_array", "max_dist",
	"diag_block"), &SymmetricShadowcasting::get_visible_tiles);
}

PackedInt32Array SymmetricShadowcasting::get_visible_tiles(
	Vector2i start_tile,
	int map_width,
	const PackedInt32Array &map_flags_array,
	float max_dist,
	bool diag_block
	) 
	{

		PackedInt32Array visible_tiles_mask;
		visible_tiles_mask.resize(map_flags_array.size());
	
		const int32_t *map_flags = map_flags_array.ptr();
		int32_t *visible_mask = visible_tiles_mask.ptrw();

		for (int quad = 0; quad < 4; ++quad) {
			scan_iterative(quad,
				start_tile,
				map_width,
				map_flags_array.size(),
				map_flags,
				visible_mask,
				max_dist,
                diag_block);
		}

    return visible_tiles_mask;


	}


void SymmetricShadowcasting::scan_iterative(
	int quad,
	Vector2i start_tile,
	int map_width,
	int array_size,
	const int32_t *map_flags,
	int32_t *visible_mask,
	float max_dist,
	bool diag_block)
	{

	std::vector<int> depths;
    std::vector<float> starts;
    std::vector<float> ends;
    
    depths.reserve(128);
    starts.reserve(128);
    ends.reserve(128);

    depths.push_back(1);
    starts.push_back(-1.0f);
    ends.push_back(1.0f);

    const float max_dist_sq = max_dist * max_dist;
    const int map_height = array_size/map_width; 

    while (!depths.empty()) {
        int depth = depths.back();
        float start_slope = starts.back();
        float end_slope = ends.back();
        
        depths.pop_back();
        starts.pop_back();
        ends.pop_back();

        bool prev_visible = false;
        bool prev_blocked = false;

        int min_col = static_cast<int>(std::floor(depth * start_slope + 0.5f));
        int max_col = static_cast<int>(std::ceil(depth * end_slope - 0.5f));

        for (int col = min_col; col <= max_col; ++col) {
            int dir_x = 0, dir_y = 0;
            switch (quad) {
                case NORTH: dir_x = col;  dir_y = -depth; break;
                case SOUTH: dir_x = col;  dir_y =  depth; break;
                case EAST:  dir_x = depth; dir_y =  col; break;
                case WEST:  dir_x = -depth; dir_y = col; break;
            }

            int real_x = start_tile.x + dir_x;
            int real_y = start_tile.y + dir_y;

            bool in_bounds = real_x >= 0 && real_x < map_width && real_y >= 0 && real_y < map_height;
			
    

            int index_in_mask = real_y * map_width + real_x;
			bool blocked;
			if (in_bounds) {
				blocked = (map_flags[index_in_mask] & BLOCK_SIGHT) != 0;
			} else {
				blocked = true;
			}
            bool in_range = (dir_x * dir_x + dir_y * dir_y) <= max_dist_sq;
            bool visible = !blocked && in_range;

          
            bool diag_blocked = false;
            if (diag_block && visible) {
                int sx = (start_tile.x > real_x) - (start_tile.x < real_x); 
                int sy = (start_tile.y > real_y) - (start_tile.y < real_y); 

                if (sx != 0 && sy != 0) {
                    
	                int ax = real_x;
					int ay = real_y + sy;
					int bx = real_x + sx;
					int by = real_y;

					bool a_ok = ax >= 0 && ax < map_width && ay >= 0 && ay < map_height;
					bool b_ok = bx >= 0 && bx < map_width && by >= 0 && by < map_height;
					

                    bool a = a_ok && (map_flags[(real_y + sy) * map_width + real_x] & BLOCK_SIGHT) == 0;
                    bool b = b_ok && (map_flags[real_y * map_width + (real_x + sx)] & BLOCK_SIGHT) == 0;
					
                    visible = a || b;
                    diag_blocked = !visible;
					
					
                   
                }
            }
            
            if (in_bounds && in_range && !diag_blocked && (!visible || (col >= depth * start_slope && col <= depth * end_slope))) {
               
                visible_mask[index_in_mask] = 1;
            }

            if (prev_blocked && visible) {
                start_slope = (2.0f * col - 1.0f) / (2.0f * depth);
            }
            if (prev_visible && !visible) {
                depths.push_back(depth + 1);
                starts.push_back(start_slope);
                ends.push_back((2.0f * col - 1.0f) / (2.0f * depth));
            }
            prev_visible = visible;
            prev_blocked = !visible;
        }

        if (prev_visible) {
            depths.push_back(depth + 1);
            starts.push_back(start_slope);
            ends.push_back(end_slope);
        }
    }
}


	