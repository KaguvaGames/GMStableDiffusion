// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMStableDiffusion_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMStableDiffusion_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE__sd_is_supported();
GMEXPORT char* __EXT_NATIVE__sd_get_version();
GMEXPORT char* __EXT_NATIVE__sd_last_error();
GMEXPORT double __EXT_NATIVE__sd_get_devices(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_get_memory(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_set_log_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_set_folders(char* save_folder, char* included_folder);
GMEXPORT double __EXT_NATIVE__sd_shutdown();
GMEXPORT double __EXT_NATIVE__sd_model_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_model_free(double model);
GMEXPORT double __EXT_NATIVE__sd_model_get_state(double model);
GMEXPORT double __EXT_NATIVE__sd_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_model_unload_weights(double model);
GMEXPORT double __EXT_NATIVE__sd_estimate_memory(char* path, double width, double height);
GMEXPORT double __EXT_NATIVE__sd_generate(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_job_cancel(double job);
GMEXPORT double __EXT_NATIVE__sd_job_get_state(double job);
GMEXPORT double __EXT_NATIVE__sd_job_get_progress(double job, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_job_read_preview(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_get_job_count();
GMEXPORT double __EXT_NATIVE__sd_image_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_image_free(double image);
GMEXPORT double __EXT_NATIVE__sd_image_get_width(double image);
GMEXPORT double __EXT_NATIVE__sd_image_get_height(double image);
GMEXPORT double __EXT_NATIVE__sd_image_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_image_resize(double image, double width, double height);
GMEXPORT double __EXT_NATIVE__sd_image_remove_background(double image, double tolerance);
GMEXPORT double __EXT_NATIVE__sd_image_save(double image, char* path);
GMEXPORT double __EXT_NATIVE__sd_image_get_stats(double image, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__sd_get_image_count();

