// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMProcGenInternal_ios.h"
#import "native/GMProcGenInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMProcGenInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMProcGenInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__procgen_get_version
{
    return __EXT_NATIVE__procgen_get_version();
}
- (char*)__EXT_NATIVE__procgen_last_error
{
    return __EXT_NATIVE__procgen_last_error();
}
- (double)__EXT_NATIVE__procgen_last_error_code
{
    return __EXT_NATIVE__procgen_last_error_code();
}
- (double)__EXT_NATIVE__procgen_handle_count
{
    return __EXT_NATIVE__procgen_handle_count();
}
- (double)__EXT_NATIVE__procgen_is_valid:(double)handle
{
    return __EXT_NATIVE__procgen_is_valid(handle);
}
- (double)__EXT_NATIVE__procgen_destroy_all
{
    return __EXT_NATIVE__procgen_destroy_all();
}
- (double)__EXT_NATIVE__procgen_checksum:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_checksum(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_seed_from_string:(char*)text
{
    return __EXT_NATIVE__procgen_seed_from_string(text);
}
- (double)__EXT_NATIVE__procgen_hash:(double)seed arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__procgen_hash(seed, x, y, z);
}
- (double)__EXT_NATIVE__procgen_format_size:(double)format
{
    return __EXT_NATIVE__procgen_format_size(format);
}
- (double)__EXT_NATIVE__procgen_rng_create:(double)seed arg1:(double)stream
{
    return __EXT_NATIVE__procgen_rng_create(seed, stream);
}
- (double)__EXT_NATIVE__procgen_rng_destroy:(double)rng
{
    return __EXT_NATIVE__procgen_rng_destroy(rng);
}
- (double)__EXT_NATIVE__procgen_rng_real:(double)rng
{
    return __EXT_NATIVE__procgen_rng_real(rng);
}
- (double)__EXT_NATIVE__procgen_rng_range:(double)rng arg1:(double)low arg2:(double)high
{
    return __EXT_NATIVE__procgen_rng_range(rng, low, high);
}
- (double)__EXT_NATIVE__procgen_rng_irange:(double)rng arg1:(double)low arg2:(double)high
{
    return __EXT_NATIVE__procgen_rng_irange(rng, low, high);
}
- (char*)__EXT_NATIVE__procgen_rng_get_state:(double)rng
{
    return __EXT_NATIVE__procgen_rng_get_state(rng);
}
- (double)__EXT_NATIVE__procgen_rng_set_state:(double)rng arg1:(char*)state
{
    return __EXT_NATIVE__procgen_rng_set_state(rng, state);
}
- (double)__EXT_NATIVE__procgen_noise_create:(double)seed
{
    return __EXT_NATIVE__procgen_noise_create(seed);
}
- (double)__EXT_NATIVE__procgen_noise_destroy:(double)noise
{
    return __EXT_NATIVE__procgen_noise_destroy(noise);
}
- (double)__EXT_NATIVE__procgen_noise_set_seed:(double)noise arg1:(double)seed
{
    return __EXT_NATIVE__procgen_noise_set_seed(noise, seed);
}
- (double)__EXT_NATIVE__procgen_noise_set_type:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_set_type(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_set_frequency:(double)noise arg1:(double)frequency
{
    return __EXT_NATIVE__procgen_noise_set_frequency(noise, frequency);
}
- (double)__EXT_NATIVE__procgen_noise_set_rotation:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_set_rotation(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_set_fractal:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_set_fractal(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_set_cellular:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_set_cellular(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_set_warp:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_set_warp(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_set_warp_fractal:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_set_warp_fractal(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_get2:(double)noise arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__procgen_noise_get2(noise, x, y);
}
- (double)__EXT_NATIVE__procgen_noise_get3:(double)noise arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__procgen_noise_get3(noise, x, y, z);
}
- (double)__EXT_NATIVE__procgen_noise_warp2:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_noise_warp2(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_warp3:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_noise_warp3(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_fill2:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_fill2(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_noise_fill3:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_noise_fill3(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_colour_ramp:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_colour_ramp(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_wfc_create_overlapping:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_wfc_create_overlapping(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_tileset_create
{
    return __EXT_NATIVE__procgen_tileset_create();
}
- (double)__EXT_NATIVE__procgen_tileset_destroy:(double)tileset
{
    return __EXT_NATIVE__procgen_tileset_destroy(tileset);
}
- (double)__EXT_NATIVE__procgen_tileset_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_tileset_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_tileset_allow:(double)tileset arg1:(double)a arg2:(double)b arg3:(double)direction
{
    return __EXT_NATIVE__procgen_tileset_allow(tileset, a, b, direction);
}
- (double)__EXT_NATIVE__procgen_tileset_forbid:(double)tileset arg1:(double)a arg2:(double)b arg3:(double)direction
{
    return __EXT_NATIVE__procgen_tileset_forbid(tileset, a, b, direction);
}
- (double)__EXT_NATIVE__procgen_tileset_forbid_tiles:(double)tileset arg1:(double)a arg2:(double)b
{
    return __EXT_NATIVE__procgen_tileset_forbid_tiles(tileset, a, b);
}
- (double)__EXT_NATIVE__procgen_tileset_variant_count:(double)tileset
{
    return __EXT_NATIVE__procgen_tileset_variant_count(tileset);
}
- (double)__EXT_NATIVE__procgen_tileset_variant:(double)tileset arg1:(double)variant arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_tileset_variant(tileset, variant, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_tileset_first_variant:(double)tileset arg1:(double)tile
{
    return __EXT_NATIVE__procgen_tileset_first_variant(tileset, tile);
}
- (double)__EXT_NATIVE__procgen_wfc_create_tiled:(double)tileset arg1:(double)width arg2:(double)height arg3:(double)wrap arg4:(double)seed
{
    return __EXT_NATIVE__procgen_wfc_create_tiled(tileset, width, height, wrap, seed);
}
- (double)__EXT_NATIVE__procgen_wfc_destroy:(double)wfc
{
    return __EXT_NATIVE__procgen_wfc_destroy(wfc);
}
- (double)__EXT_NATIVE__procgen_wfc_set_cell:(double)wfc arg1:(double)x arg2:(double)y arg3:(double)value
{
    return __EXT_NATIVE__procgen_wfc_set_cell(wfc, x, y, value);
}
- (double)__EXT_NATIVE__procgen_wfc_ban_cell:(double)wfc arg1:(double)x arg2:(double)y arg3:(double)value
{
    return __EXT_NATIVE__procgen_wfc_ban_cell(wfc, x, y, value);
}
- (double)__EXT_NATIVE__procgen_wfc_set_tile:(double)wfc arg1:(double)x arg2:(double)y arg3:(double)tile
{
    return __EXT_NATIVE__procgen_wfc_set_tile(wfc, x, y, tile);
}
- (double)__EXT_NATIVE__procgen_wfc_ban_tile:(double)wfc arg1:(double)x arg2:(double)y arg3:(double)tile
{
    return __EXT_NATIVE__procgen_wfc_ban_tile(wfc, x, y, tile);
}
- (double)__EXT_NATIVE__procgen_wfc_set_border:(double)wfc arg1:(double)sides arg2:(char*)label
{
    return __EXT_NATIVE__procgen_wfc_set_border(wfc, sides, label);
}
- (double)__EXT_NATIVE__procgen_wfc_set_pick:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_wfc_set_pick(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_wfc_set_backtracks:(double)wfc arg1:(double)count
{
    return __EXT_NATIVE__procgen_wfc_set_backtracks(wfc, count);
}
- (double)__EXT_NATIVE__procgen_wfc_step:(double)wfc arg1:(double)count
{
    return __EXT_NATIVE__procgen_wfc_step(wfc, count);
}
- (double)__EXT_NATIVE__procgen_wfc_run:(double)wfc arg1:(double)attempts
{
    return __EXT_NATIVE__procgen_wfc_run(wfc, attempts);
}
- (double)__EXT_NATIVE__procgen_wfc_reset:(double)wfc arg1:(double)seed
{
    return __EXT_NATIVE__procgen_wfc_reset(wfc, seed);
}
- (double)__EXT_NATIVE__procgen_wfc_info:(double)wfc arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_wfc_info(wfc, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_wfc_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_wfc_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_wfc_read_options:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_wfc_read_options(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_wfc_read_blend:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_wfc_read_blend(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_poisson:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_poisson(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_poisson_noise:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_poisson_noise(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_poisson_capacity:(double)width arg1:(double)height arg2:(double)radius
{
    return __EXT_NATIVE__procgen_poisson_capacity(width, height, radius);
}
- (double)__EXT_NATIVE__procgen_points_relax:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_points_relax(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_delaunay_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_destroy:(double)delaunay
{
    return __EXT_NATIVE__procgen_delaunay_destroy(delaunay);
}
- (double)__EXT_NATIVE__procgen_delaunay_info:(double)delaunay arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_delaunay_info(delaunay, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_read_triangles:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_delaunay_read_triangles(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_read_edges:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_delaunay_read_edges(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_read_hull:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_delaunay_read_hull(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_read_neighbours:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_delaunay_read_neighbours(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_delaunay_nearest:(double)delaunay arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__procgen_delaunay_nearest(delaunay, x, y);
}
- (double)__EXT_NATIVE__procgen_delaunay_voronoi:(double)delaunay arg1:(double)x arg2:(double)y arg3:(double)width arg4:(double)height
{
    return __EXT_NATIVE__procgen_delaunay_voronoi(delaunay, x, y, width, height);
}
- (double)__EXT_NATIVE__procgen_shape_create
{
    return __EXT_NATIVE__procgen_shape_create();
}
- (double)__EXT_NATIVE__procgen_shape_destroy:(double)shape
{
    return __EXT_NATIVE__procgen_shape_destroy(shape);
}
- (double)__EXT_NATIVE__procgen_shape_add_path:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_shape_add_path(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_shape_clear:(double)shape
{
    return __EXT_NATIVE__procgen_shape_clear(shape);
}
- (double)__EXT_NATIVE__procgen_shape_boolean:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_shape_boolean(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_shape_offset:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_shape_offset(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_shape_simplify:(double)shape arg1:(double)epsilon
{
    return __EXT_NATIVE__procgen_shape_simplify(shape, epsilon);
}
- (double)__EXT_NATIVE__procgen_shape_from_grid:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_shape_from_grid(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_shape_path_count:(double)shape
{
    return __EXT_NATIVE__procgen_shape_path_count(shape);
}
- (double)__EXT_NATIVE__procgen_shape_path_size:(double)shape arg1:(double)path
{
    return __EXT_NATIVE__procgen_shape_path_size(shape, path);
}
- (double)__EXT_NATIVE__procgen_shape_read_path:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_shape_read_path(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_shape_path_area:(double)shape arg1:(double)path
{
    return __EXT_NATIVE__procgen_shape_path_area(shape, path);
}
- (double)__EXT_NATIVE__procgen_shape_area:(double)shape
{
    return __EXT_NATIVE__procgen_shape_area(shape);
}
- (double)__EXT_NATIVE__procgen_shape_bounds:(double)shape arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_shape_bounds(shape, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_shape_contains:(double)shape arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__procgen_shape_contains(shape, x, y);
}
- (double)__EXT_NATIVE__procgen_shape_triangle_count:(double)shape arg1:(double)refine
{
    return __EXT_NATIVE__procgen_shape_triangle_count(shape, refine);
}
- (double)__EXT_NATIVE__procgen_shape_read_triangles:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_shape_read_triangles(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_cave:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_cave(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_maze:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_maze(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_dungeon_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_dungeon_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_dungeon_destroy:(double)dungeon
{
    return __EXT_NATIVE__procgen_dungeon_destroy(dungeon);
}
- (double)__EXT_NATIVE__procgen_dungeon_info:(double)dungeon arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_dungeon_info(dungeon, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_dungeon_room:(double)dungeon arg1:(double)room arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__procgen_dungeon_room(dungeon, room, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__procgen_dungeon_read_links:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_dungeon_read_links(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_dungeon_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_dungeon_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_grid_distances:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_grid_distances(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__procgen_grid_autotile:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__procgen_grid_autotile(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMProcGen_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMProcGen_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

