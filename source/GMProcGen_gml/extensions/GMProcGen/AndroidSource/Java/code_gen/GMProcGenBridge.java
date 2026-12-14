package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMProcGenBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMProcGen");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMProcGen_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__procgen_get_version();
    public static native String __EXT_JNI__procgen_last_error();
    public static native double __EXT_JNI__procgen_last_error_code();
    public static native double __EXT_JNI__procgen_handle_count();
    public static native double __EXT_JNI__procgen_is_valid(double handle);
    public static native double __EXT_JNI__procgen_destroy_all();
    public static native double __EXT_JNI__procgen_checksum(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_seed_from_string(String text);
    public static native double __EXT_JNI__procgen_hash(double seed, double x, double y, double z);
    public static native double __EXT_JNI__procgen_format_size(double format);
    public static native double __EXT_JNI__procgen_rng_create(double seed, double stream);
    public static native double __EXT_JNI__procgen_rng_destroy(double rng);
    public static native double __EXT_JNI__procgen_rng_real(double rng);
    public static native double __EXT_JNI__procgen_rng_range(double rng, double low, double high);
    public static native double __EXT_JNI__procgen_rng_irange(double rng, double low, double high);
    public static native String __EXT_JNI__procgen_rng_get_state(double rng);
    public static native double __EXT_JNI__procgen_rng_set_state(double rng, String state);
    public static native double __EXT_JNI__procgen_noise_create(double seed);
    public static native double __EXT_JNI__procgen_noise_destroy(double noise);
    public static native double __EXT_JNI__procgen_noise_set_seed(double noise, double seed);
    public static native double __EXT_JNI__procgen_noise_set_type(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_set_frequency(double noise, double frequency);
    public static native double __EXT_JNI__procgen_noise_set_rotation(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_set_fractal(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_set_cellular(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_set_warp(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_set_warp_fractal(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_get2(double noise, double x, double y);
    public static native double __EXT_JNI__procgen_noise_get3(double noise, double x, double y, double z);
    public static native double __EXT_JNI__procgen_noise_warp2(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_noise_warp3(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_noise_fill2(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_noise_fill3(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_colour_ramp(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_wfc_create_overlapping(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_tileset_create();
    public static native double __EXT_JNI__procgen_tileset_destroy(double tileset);
    public static native double __EXT_JNI__procgen_tileset_add(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_tileset_allow(double tileset, double a, double b, double direction);
    public static native double __EXT_JNI__procgen_tileset_forbid(double tileset, double a, double b, double direction);
    public static native double __EXT_JNI__procgen_tileset_forbid_tiles(double tileset, double a, double b);
    public static native double __EXT_JNI__procgen_tileset_variant_count(double tileset);
    public static native double __EXT_JNI__procgen_tileset_variant(double tileset, double variant, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_tileset_first_variant(double tileset, double tile);
    public static native double __EXT_JNI__procgen_wfc_create_tiled(double tileset, double width, double height, double wrap, double seed);
    public static native double __EXT_JNI__procgen_wfc_destroy(double wfc);
    public static native double __EXT_JNI__procgen_wfc_set_cell(double wfc, double x, double y, double value);
    public static native double __EXT_JNI__procgen_wfc_ban_cell(double wfc, double x, double y, double value);
    public static native double __EXT_JNI__procgen_wfc_set_tile(double wfc, double x, double y, double tile);
    public static native double __EXT_JNI__procgen_wfc_ban_tile(double wfc, double x, double y, double tile);
    public static native double __EXT_JNI__procgen_wfc_set_border(double wfc, double sides, String label);
    public static native double __EXT_JNI__procgen_wfc_set_pick(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_wfc_set_backtracks(double wfc, double count);
    public static native double __EXT_JNI__procgen_wfc_step(double wfc, double count);
    public static native double __EXT_JNI__procgen_wfc_run(double wfc, double attempts);
    public static native double __EXT_JNI__procgen_wfc_reset(double wfc, double seed);
    public static native double __EXT_JNI__procgen_wfc_info(double wfc, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_wfc_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_wfc_read_options(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_wfc_read_blend(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_poisson(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_poisson_noise(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_poisson_capacity(double width, double height, double radius);
    public static native double __EXT_JNI__procgen_points_relax(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_destroy(double delaunay);
    public static native double __EXT_JNI__procgen_delaunay_info(double delaunay, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_read_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_read_edges(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_read_hull(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_read_neighbours(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_delaunay_nearest(double delaunay, double x, double y);
    public static native double __EXT_JNI__procgen_delaunay_voronoi(double delaunay, double x, double y, double width, double height);
    public static native double __EXT_JNI__procgen_shape_create();
    public static native double __EXT_JNI__procgen_shape_destroy(double shape);
    public static native double __EXT_JNI__procgen_shape_add_path(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_shape_clear(double shape);
    public static native double __EXT_JNI__procgen_shape_boolean(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_shape_offset(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_shape_simplify(double shape, double epsilon);
    public static native double __EXT_JNI__procgen_shape_from_grid(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_shape_path_count(double shape);
    public static native double __EXT_JNI__procgen_shape_path_size(double shape, double path);
    public static native double __EXT_JNI__procgen_shape_read_path(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_shape_path_area(double shape, double path);
    public static native double __EXT_JNI__procgen_shape_area(double shape);
    public static native double __EXT_JNI__procgen_shape_bounds(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_shape_contains(double shape, double x, double y);
    public static native double __EXT_JNI__procgen_shape_triangle_count(double shape, double refine);
    public static native double __EXT_JNI__procgen_shape_read_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_cave(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_maze(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_dungeon_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_dungeon_destroy(double dungeon);
    public static native double __EXT_JNI__procgen_dungeon_info(double dungeon, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_dungeon_room(double dungeon, double room, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__procgen_dungeon_read_links(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_dungeon_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_grid_distances(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__procgen_grid_autotile(ByteBuffer __arg_buffer, double __arg_buffer_length);
}