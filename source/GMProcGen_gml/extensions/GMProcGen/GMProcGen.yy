{
  "$GMExtension": "",
  "%Name": "GMProcGen",
  "androidactivityinject": null,
  "androidclassname": "GMProcGen",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMProcGen",
  "copyToTargets": -1,
  "description": "Procedural generation: noise, wave function collapse, Delaunay, Voronoi, Poisson points, polygon booleans and offsets, caves, mazes, dungeons",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMProcGen.ext",
      "final": "procgen_destroy_all",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__procgen_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__procgen_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_handle_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_handle_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_handle_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_destroy_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_destroy_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_destroy_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_checksum",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_checksum",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_checksum",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_seed_from_string",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_seed_from_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_seed_from_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_hash",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} seed\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_hash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_hash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_format_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} format\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_format_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_format_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} seed\n@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_rng_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} rng\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_rng_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_real",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} rng\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_rng_real",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_real",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_range",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} rng\n@param {Real} low\n@param {Real} high\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_rng_range",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_range",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_irange",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} rng\n@param {Real} low\n@param {Real} high\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_rng_irange",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_irange",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_get_state",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} rng\n@returns {String}",
          "externalName": "__EXT_NATIVE__procgen_rng_get_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_rng_set_state",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} rng\n@param {String} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_rng_set_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_rng_set_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_noise_create",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_noise_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_noise_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} noise\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_noise_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_noise_set_seed",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} noise\n@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_seed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_noise_set_seed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_set_type",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_type",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_set_type",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_noise_set_frequency",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} noise\n@param {Real} frequency\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_frequency",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_noise_set_frequency",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_set_rotation",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_rotation",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_set_rotation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_set_fractal",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_fractal",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_set_fractal",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_set_cellular",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_cellular",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_set_cellular",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_set_warp",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_warp",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_set_warp",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_set_warp_fractal",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_set_warp_fractal",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_set_warp_fractal",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_noise_get2",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} noise\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_get2",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_noise_get2",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_noise_get3",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} noise\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_get3",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_noise_get3",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_warp2",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_warp2",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_warp2",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_warp3",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_warp3",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_warp3",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_fill2",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_fill2",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_fill2",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_noise_fill3",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_noise_fill3",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_noise_fill3",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_colour_ramp",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_colour_ramp",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_colour_ramp",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_wfc_create_overlapping",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_create_overlapping",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_wfc_create_overlapping",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} tileset\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_tileset_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_tileset_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_allow",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} tileset\n@param {Real} a\n@param {Real} b\n@param {Real} direction\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_allow",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_allow",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_forbid",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} tileset\n@param {Real} a\n@param {Real} b\n@param {Real} direction\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_forbid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_forbid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_forbid_tiles",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} tileset\n@param {Real} a\n@param {Real} b\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_forbid_tiles",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_forbid_tiles",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_variant_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} tileset\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_variant_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_variant_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_tileset_variant",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} tileset\n@param {Real} variant\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_variant",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_tileset_variant",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_tileset_first_variant",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} tileset\n@param {Real} tile\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_tileset_first_variant",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_tileset_first_variant",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_create_tiled",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} tileset\n@param {Real} width\n@param {Real} height\n@param {Real} wrap\n@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_create_tiled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_create_tiled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} wfc\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_set_cell",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} x\n@param {Real} y\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_set_cell",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_set_cell",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_ban_cell",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} x\n@param {Real} y\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_ban_cell",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_ban_cell",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_set_tile",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} x\n@param {Real} y\n@param {Real} tile\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_set_tile",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_set_tile",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_ban_tile",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} x\n@param {Real} y\n@param {Real} tile\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_ban_tile",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_ban_tile",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_set_border",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} wfc\n@param {Real} sides\n@param {String} label\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_set_border",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_set_border",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_wfc_set_pick",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_set_pick",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_wfc_set_pick",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_set_backtracks",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_set_backtracks",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_set_backtracks",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_step",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_step",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_step",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_run",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} attempts\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_run",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_run",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_wfc_reset",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Real} seed\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_reset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_wfc_reset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_wfc_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} wfc\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_wfc_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_wfc_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_wfc_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_wfc_read_options",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_read_options",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_wfc_read_options",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_wfc_read_blend",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_wfc_read_blend",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_wfc_read_blend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_poisson",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_poisson",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_poisson",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_poisson_noise",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_poisson_noise",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_poisson_noise",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_poisson_capacity",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} height\n@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_poisson_capacity",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_poisson_capacity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_points_relax",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_points_relax",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_points_relax",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_delaunay_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_delaunay_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_delaunay_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} delaunay\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_delaunay_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_delaunay_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} delaunay\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_delaunay_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_delaunay_read_triangles",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_read_triangles",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_delaunay_read_triangles",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_delaunay_read_edges",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_read_edges",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_delaunay_read_edges",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_delaunay_read_hull",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_read_hull",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_delaunay_read_hull",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_delaunay_read_neighbours",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_read_neighbours",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_delaunay_read_neighbours",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_delaunay_nearest",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} delaunay\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_nearest",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_delaunay_nearest",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_delaunay_voronoi",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} delaunay\n@param {Real} x\n@param {Real} y\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_delaunay_voronoi",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_delaunay_voronoi",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_add_path",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_add_path",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_add_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_boolean",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_boolean",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_boolean",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_offset",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_offset",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_offset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_simplify",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} epsilon\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_simplify",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_simplify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_from_grid",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_from_grid",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_from_grid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_path_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_path_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_path_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_path_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_path_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_path_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_read_path",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_read_path",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_read_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_path_area",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_path_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_path_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_area",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_contains",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_contains",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_contains",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_shape_triangle_count",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} refine\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_triangle_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_shape_triangle_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_shape_read_triangles",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_shape_read_triangles",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_shape_read_triangles",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_cave",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_cave",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_cave",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_maze",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_maze",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_maze",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_dungeon_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_dungeon_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_dungeon_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "procgen_dungeon_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} dungeon\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_dungeon_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "procgen_dungeon_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_dungeon_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} dungeon\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_dungeon_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_dungeon_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_dungeon_room",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} dungeon\n@param {Real} room\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_dungeon_room",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_dungeon_room",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_dungeon_read_links",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_dungeon_read_links",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_dungeon_read_links",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_dungeon_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_dungeon_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_dungeon_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_grid_distances",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_grid_distances",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_grid_distances",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__procgen_grid_autotile",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__procgen_grid_autotile",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__procgen_grid_autotile",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMProcGen_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMProcGen_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMProcGen_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMProcGen.dll",
          "name": "GMProcGen.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMProcGen.dylib",
          "name": "libGMProcGen.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMProcGen.so",
          "name": "libGMProcGen.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMProcGen.js",
          "name": "GMProcGen.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMProcGen.xcframework",
      "embed": 0,
      "name": "GMProcGen.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMProcGen",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMProcGen",
    "path": "folders/GMProcGen.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}