// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMStableDiffusionInternal : NSObject
- (double)__EXT_NATIVE__sd_is_supported;
- (char*)__EXT_NATIVE__sd_get_version;
- (char*)__EXT_NATIVE__sd_last_error;
- (double)__EXT_NATIVE__sd_get_devices:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_get_memory:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__sd_set_log_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_set_folders:(char*)save_folder arg1:(char*)included_folder;
- (double)__EXT_NATIVE__sd_shutdown;
- (double)__EXT_NATIVE__sd_model_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_model_free:(double)model;
- (double)__EXT_NATIVE__sd_model_get_state:(double)model;
- (double)__EXT_NATIVE__sd_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__sd_model_unload_weights:(double)model;
- (double)__EXT_NATIVE__sd_estimate_memory:(char*)path arg1:(double)width arg2:(double)height;
- (double)__EXT_NATIVE__sd_generate:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_job_cancel:(double)job;
- (double)__EXT_NATIVE__sd_job_get_state:(double)job;
- (double)__EXT_NATIVE__sd_job_get_progress:(double)job arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__sd_job_read_preview:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_get_job_count;
- (double)__EXT_NATIVE__sd_image_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_image_free:(double)image;
- (double)__EXT_NATIVE__sd_image_get_width:(double)image;
- (double)__EXT_NATIVE__sd_image_get_height:(double)image;
- (double)__EXT_NATIVE__sd_image_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__sd_image_resize:(double)image arg1:(double)width arg2:(double)height;
- (double)__EXT_NATIVE__sd_image_remove_background:(double)image arg1:(double)tolerance;
- (double)__EXT_NATIVE__sd_image_save:(double)image arg1:(char*)path;
- (double)__EXT_NATIVE__sd_image_get_stats:(double)image arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__sd_get_image_count;
- (double)__EXT_NATIVE__GMStableDiffusion_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMStableDiffusion_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

