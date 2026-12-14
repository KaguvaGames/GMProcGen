package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMProcGenBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMProcGenInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMProcGen_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMProcGen_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__procgen_get_version()
    {
        return __EXT_JNI__procgen_get_version();
    }
    public String __EXT_NATIVE__procgen_last_error()
    {
        return __EXT_JNI__procgen_last_error();
    }
    public double __EXT_NATIVE__procgen_last_error_code()
    {
        return __EXT_JNI__procgen_last_error_code();
    }
    public double __EXT_NATIVE__procgen_handle_count()
    {
        return __EXT_JNI__procgen_handle_count();
    }
    public double __EXT_NATIVE__procgen_is_valid(double handle)
    {
        return __EXT_JNI__procgen_is_valid(handle);
    }
    public double __EXT_NATIVE__procgen_destroy_all()
    {
        return __EXT_JNI__procgen_destroy_all();
    }
    public double __EXT_NATIVE__procgen_checksum(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_checksum(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_seed_from_string(String text)
    {
        return __EXT_JNI__procgen_seed_from_string(text);
    }
    public double __EXT_NATIVE__procgen_hash(double seed, double x, double y, double z)
    {
        return __EXT_JNI__procgen_hash(seed, x, y, z);
    }
    public double __EXT_NATIVE__procgen_format_size(double format)
    {
        return __EXT_JNI__procgen_format_size(format);
    }
    public double __EXT_NATIVE__procgen_rng_create(double seed, double stream)
    {
        return __EXT_JNI__procgen_rng_create(seed, stream);
    }
    public double __EXT_NATIVE__procgen_rng_destroy(double rng)
    {
        return __EXT_JNI__procgen_rng_destroy(rng);
    }
    public double __EXT_NATIVE__procgen_rng_real(double rng)
    {
        return __EXT_JNI__procgen_rng_real(rng);
    }
    public double __EXT_NATIVE__procgen_rng_range(double rng, double low, double high)
    {
        return __EXT_JNI__procgen_rng_range(rng, low, high);
    }
    public double __EXT_NATIVE__procgen_rng_irange(double rng, double low, double high)
    {
        return __EXT_JNI__procgen_rng_irange(rng, low, high);
    }
    public String __EXT_NATIVE__procgen_rng_get_state(double rng)
    {
        return __EXT_JNI__procgen_rng_get_state(rng);
    }
    public double __EXT_NATIVE__procgen_rng_set_state(double rng, String state)
    {
        return __EXT_JNI__procgen_rng_set_state(rng, state);
    }
    public double __EXT_NATIVE__procgen_noise_create(double seed)
    {
        return __EXT_JNI__procgen_noise_create(seed);
    }
    public double __EXT_NATIVE__procgen_noise_destroy(double noise)
    {
        return __EXT_JNI__procgen_noise_destroy(noise);
    }
    public double __EXT_NATIVE__procgen_noise_set_seed(double noise, double seed)
    {
        return __EXT_JNI__procgen_noise_set_seed(noise, seed);
    }
    public double __EXT_NATIVE__procgen_noise_set_type(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_set_type(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_set_frequency(double noise, double frequency)
    {
        return __EXT_JNI__procgen_noise_set_frequency(noise, frequency);
    }
    public double __EXT_NATIVE__procgen_noise_set_rotation(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_set_rotation(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_set_fractal(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_set_fractal(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_set_cellular(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_set_cellular(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_set_warp(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_set_warp(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_set_warp_fractal(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_set_warp_fractal(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_get2(double noise, double x, double y)
    {
        return __EXT_JNI__procgen_noise_get2(noise, x, y);
    }
    public double __EXT_NATIVE__procgen_noise_get3(double noise, double x, double y, double z)
    {
        return __EXT_JNI__procgen_noise_get3(noise, x, y, z);
    }
    public double __EXT_NATIVE__procgen_noise_warp2(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_noise_warp2(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_warp3(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_noise_warp3(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_fill2(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_fill2(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_noise_fill3(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_noise_fill3(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_colour_ramp(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_colour_ramp(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_wfc_create_overlapping(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_wfc_create_overlapping(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_tileset_create()
    {
        return __EXT_JNI__procgen_tileset_create();
    }
    public double __EXT_NATIVE__procgen_tileset_destroy(double tileset)
    {
        return __EXT_JNI__procgen_tileset_destroy(tileset);
    }
    public double __EXT_NATIVE__procgen_tileset_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_tileset_add(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_tileset_allow(double tileset, double a, double b, double direction)
    {
        return __EXT_JNI__procgen_tileset_allow(tileset, a, b, direction);
    }
    public double __EXT_NATIVE__procgen_tileset_forbid(double tileset, double a, double b, double direction)
    {
        return __EXT_JNI__procgen_tileset_forbid(tileset, a, b, direction);
    }
    public double __EXT_NATIVE__procgen_tileset_forbid_tiles(double tileset, double a, double b)
    {
        return __EXT_JNI__procgen_tileset_forbid_tiles(tileset, a, b);
    }
    public double __EXT_NATIVE__procgen_tileset_variant_count(double tileset)
    {
        return __EXT_JNI__procgen_tileset_variant_count(tileset);
    }
    public double __EXT_NATIVE__procgen_tileset_variant(double tileset, double variant, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_tileset_variant(tileset, variant, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_tileset_first_variant(double tileset, double tile)
    {
        return __EXT_JNI__procgen_tileset_first_variant(tileset, tile);
    }
    public double __EXT_NATIVE__procgen_wfc_create_tiled(double tileset, double width, double height, double wrap, double seed)
    {
        return __EXT_JNI__procgen_wfc_create_tiled(tileset, width, height, wrap, seed);
    }
    public double __EXT_NATIVE__procgen_wfc_destroy(double wfc)
    {
        return __EXT_JNI__procgen_wfc_destroy(wfc);
    }
    public double __EXT_NATIVE__procgen_wfc_set_cell(double wfc, double x, double y, double value)
    {
        return __EXT_JNI__procgen_wfc_set_cell(wfc, x, y, value);
    }
    public double __EXT_NATIVE__procgen_wfc_ban_cell(double wfc, double x, double y, double value)
    {
        return __EXT_JNI__procgen_wfc_ban_cell(wfc, x, y, value);
    }
    public double __EXT_NATIVE__procgen_wfc_set_tile(double wfc, double x, double y, double tile)
    {
        return __EXT_JNI__procgen_wfc_set_tile(wfc, x, y, tile);
    }
    public double __EXT_NATIVE__procgen_wfc_ban_tile(double wfc, double x, double y, double tile)
    {
        return __EXT_JNI__procgen_wfc_ban_tile(wfc, x, y, tile);
    }
    public double __EXT_NATIVE__procgen_wfc_set_border(double wfc, double sides, String label)
    {
        return __EXT_JNI__procgen_wfc_set_border(wfc, sides, label);
    }
    public double __EXT_NATIVE__procgen_wfc_set_pick(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_wfc_set_pick(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_wfc_set_backtracks(double wfc, double count)
    {
        return __EXT_JNI__procgen_wfc_set_backtracks(wfc, count);
    }
    public double __EXT_NATIVE__procgen_wfc_step(double wfc, double count)
    {
        return __EXT_JNI__procgen_wfc_step(wfc, count);
    }
    public double __EXT_NATIVE__procgen_wfc_run(double wfc, double attempts)
    {
        return __EXT_JNI__procgen_wfc_run(wfc, attempts);
    }
    public double __EXT_NATIVE__procgen_wfc_reset(double wfc, double seed)
    {
        return __EXT_JNI__procgen_wfc_reset(wfc, seed);
    }
    public double __EXT_NATIVE__procgen_wfc_info(double wfc, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_wfc_info(wfc, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_wfc_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_wfc_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_wfc_read_options(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_wfc_read_options(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_wfc_read_blend(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_wfc_read_blend(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_poisson(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_poisson(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_poisson_noise(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_poisson_noise(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_poisson_capacity(double width, double height, double radius)
    {
        return __EXT_JNI__procgen_poisson_capacity(width, height, radius);
    }
    public double __EXT_NATIVE__procgen_points_relax(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_points_relax(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_delaunay_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_destroy(double delaunay)
    {
        return __EXT_JNI__procgen_delaunay_destroy(delaunay);
    }
    public double __EXT_NATIVE__procgen_delaunay_info(double delaunay, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_delaunay_info(delaunay, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_read_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_delaunay_read_triangles(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_read_edges(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_delaunay_read_edges(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_read_hull(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_delaunay_read_hull(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_read_neighbours(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_delaunay_read_neighbours(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_delaunay_nearest(double delaunay, double x, double y)
    {
        return __EXT_JNI__procgen_delaunay_nearest(delaunay, x, y);
    }
    public double __EXT_NATIVE__procgen_delaunay_voronoi(double delaunay, double x, double y, double width, double height)
    {
        return __EXT_JNI__procgen_delaunay_voronoi(delaunay, x, y, width, height);
    }
    public double __EXT_NATIVE__procgen_shape_create()
    {
        return __EXT_JNI__procgen_shape_create();
    }
    public double __EXT_NATIVE__procgen_shape_destroy(double shape)
    {
        return __EXT_JNI__procgen_shape_destroy(shape);
    }
    public double __EXT_NATIVE__procgen_shape_add_path(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_shape_add_path(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_shape_clear(double shape)
    {
        return __EXT_JNI__procgen_shape_clear(shape);
    }
    public double __EXT_NATIVE__procgen_shape_boolean(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_shape_boolean(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_shape_offset(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_shape_offset(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_shape_simplify(double shape, double epsilon)
    {
        return __EXT_JNI__procgen_shape_simplify(shape, epsilon);
    }
    public double __EXT_NATIVE__procgen_shape_from_grid(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_shape_from_grid(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_shape_path_count(double shape)
    {
        return __EXT_JNI__procgen_shape_path_count(shape);
    }
    public double __EXT_NATIVE__procgen_shape_path_size(double shape, double path)
    {
        return __EXT_JNI__procgen_shape_path_size(shape, path);
    }
    public double __EXT_NATIVE__procgen_shape_read_path(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_shape_read_path(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_shape_path_area(double shape, double path)
    {
        return __EXT_JNI__procgen_shape_path_area(shape, path);
    }
    public double __EXT_NATIVE__procgen_shape_area(double shape)
    {
        return __EXT_JNI__procgen_shape_area(shape);
    }
    public double __EXT_NATIVE__procgen_shape_bounds(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_shape_bounds(shape, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_shape_contains(double shape, double x, double y)
    {
        return __EXT_JNI__procgen_shape_contains(shape, x, y);
    }
    public double __EXT_NATIVE__procgen_shape_triangle_count(double shape, double refine)
    {
        return __EXT_JNI__procgen_shape_triangle_count(shape, refine);
    }
    public double __EXT_NATIVE__procgen_shape_read_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_shape_read_triangles(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_cave(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_cave(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_maze(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_maze(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_dungeon_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_dungeon_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_dungeon_destroy(double dungeon)
    {
        return __EXT_JNI__procgen_dungeon_destroy(dungeon);
    }
    public double __EXT_NATIVE__procgen_dungeon_info(double dungeon, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_dungeon_info(dungeon, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_dungeon_room(double dungeon, double room, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__procgen_dungeon_room(dungeon, room, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__procgen_dungeon_read_links(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_dungeon_read_links(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_dungeon_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_dungeon_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_grid_distances(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_grid_distances(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__procgen_grid_autotile(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__procgen_grid_autotile(__arg_buffer, __arg_buffer_length);
    }
}