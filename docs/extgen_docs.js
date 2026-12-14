/**
 * @function_partial sd_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sd_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sd_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sd_get_devices
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_get_memory
 * @returns {Struct.SDMemory}
 * @function_end
 */

/**
 * @function_partial sd_set_log_callback
 * @param {Real} level
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_set_folders
 * @param {String} save_folder
 * @param {String} included_folder
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_shutdown
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_model_load
 * @param {String} path
 * @param {Struct.SDModelOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_model_free
 * @param {Real} model
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_model_get_state
 * @param {Real} model
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_model_get_info
 * @param {Real} model
 * @returns {Struct.SDModelInfo}
 * @function_end
 */

/**
 * @function_partial sd_model_unload_weights
 * @param {Real} model
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_estimate_memory
 * @param {String} path
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_generate
 * @param {Real} model
 * @param {Struct.SDImageOptions} options
 * @param {Function} on_done
 * @param {Function} [on_progress]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_job_cancel
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_job_get_state
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_job_get_progress
 * @param {Real} job
 * @returns {Struct.SDProgress}
 * @function_end
 */

/**
 * @function_partial sd_job_read_preview
 * @param {Real} job
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Bool} swap_red_blue
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_get_job_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_create
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Bool} swap_red_blue
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_free
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_get_width
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_get_height
 * @param {Real} image
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_read
 * @param {Real} image
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Bool} swap_red_blue
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_resize
 * @param {Real} image
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_remove_background
 * @param {Real} image
 * @param {Real} tolerance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_save
 * @param {Real} image
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sd_image_get_stats
 * @param {Real} image
 * @returns {Struct.SDImageStats}
 * @function_end
 */

/**
 * @function_partial sd_get_image_count
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial SDDevice
 * @member {String} name
 * @member {String} description
 * @member {Enum.SDDeviceType} type
 * @member {Real} memory_total
 * @member {Real} memory_free
 * @struct_end
 */

/**
 * @struct_partial SDMemory
 * @member {Real} total
 * @member {Real} available
 * @member {Real} game
 * @struct_end
 */

/**
 * @struct_partial SDModelOptions
 * @member {String} [device]
 * @member {Real} [threads]
 * @member {Real} [max_vram]
 * @member {Real} [max_ram]
 * @member {Bool} [keep_in_ram]
 * @member {Bool} [check_memory]
 * @member {Bool} [warm_up]
 * @member {Bool} [flash_attention]
 * @member {String} [diffusion_path]
 * @member {String} [vae_path]
 * @member {String} [clip_l_path]
 * @member {String} [clip_g_path]
 * @member {String} [t5xxl_path]
 * @member {String} [llm_path]
 * @member {String} [tiny_decoder_path]
 * @member {Bool} [tiny_decoder_preview_only]
 * @member {String} [controlnet_path]
 * @struct_end
 */

/**
 * @struct_partial SDModelInfo
 * @member {String} path
 * @member {String} family
 * @member {String} device
 * @member {String} device_description
 * @member {Real} threads
 * @member {Real} file_size
 * @member {Real} load_seconds
 * @member {Bool} has_tiny_decoder
 * @member {Bool} has_controlnet
 * @struct_end
 */

/**
 * @struct_partial SDLora
 * @member {String} path
 * @member {Real} strength
 * @struct_end
 */

/**
 * @struct_partial SDProgress
 * @member {Real} job
 * @member {String} stage
 * @member {Real} step
 * @member {Real} steps
 * @member {Real} image_index
 * @member {Real} image_count
 * @member {Real} progress
 * @member {Real} seconds
 * @member {Real} step_seconds
 * @member {Real} preview_serial
 * @member {Real} preview_width
 * @member {Real} preview_height
 * @struct_end
 */

/**
 * @struct_partial SDResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} job
 * @member {Array[Real]} images
 * @member {Real} seed
 * @member {Real} width
 * @member {Real} height
 * @member {Real} seconds
 * @member {Real} sampling_seconds
 * @struct_end
 */

/**
 * @struct_partial SDImageStats
 * @member {Real} mean_r
 * @member {Real} mean_g
 * @member {Real} mean_b
 * @member {Real} mean_a
 * @member {Real} deviation
 * @member {Real} detail
 * @member {Real} checksum
 * @struct_end
 */

/**
 * @struct_partial SDDevicesResult
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Array[Struct.SDDevice]} devices
 * @struct_end
 */

/**
 * @struct_partial SDModelEvent
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} model
 * @member {Struct.SDModelInfo} [info]
 * @struct_end
 */

/**
 * @struct_partial SDImageOptions
 * @member {String} [prompt]
 * @member {String} [negative_prompt]
 * @member {Real} [width]
 * @member {Real} [height]
 * @member {Real} [steps]
 * @member {Real} [cfg_scale]
 * @member {Real} [distilled_guidance]
 * @member {String} [sampler]
 * @member {String} [scheduler]
 * @member {Real} [seed]
 * @member {Real} [count]
 * @member {Real} [clip_skip]
 * @member {Real} [init_image]
 * @member {Real} [strength]
 * @member {Real} [mask_image]
 * @member {Real} [control_image]
 * @member {Real} [control_strength]
 * @member {Array[Struct.SDLora]} [loras]
 * @member {Bool} [tile_x]
 * @member {Bool} [tile_y]
 * @member {Bool} [tiled_decoding]
 * @member {Enum.SDPreview} [preview]
 * @member {Real} [preview_interval]
 * @struct_end
 */

/**
 * @enum_partial SDError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member NotFound
 * @member LoadFailed
 * @member OutOfMemory
 * @member GenerationFailed
 * @member Cancelled
 * @member NotReady
 * @member BufferTooSmall
 * @member UnsupportedModel
 * @member UnsupportedCpu
 * @member Unsupported
 * @member DeviceNotFound
 * @enum_end
 */

/**
 * @enum_partial SDModelState
 * @member None
 * @member Loading
 * @member Ready
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial SDJobState
 * @member None
 * @member Queued
 * @member Running
 * @enum_end
 */

/**
 * @enum_partial SDPreview
 * @member None
 * @member Fast
 * @member TinyDecoder
 * @enum_end
 */

/**
 * @enum_partial SDDeviceType
 * @member Cpu
 * @member Gpu
 * @member IntegratedGpu
 * @enum_end
 */

