procgen_noise_destroy(noise);
buffer_delete(values);
for (var _i = 0; _i < array_length(ramp_buffers); _i++) buffer_delete(ramp_buffers[_i]);
picture.free();
