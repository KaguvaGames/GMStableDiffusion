package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMStableDiffusionBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMStableDiffusion");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMStableDiffusion_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMStableDiffusion_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_is_supported();
    public static native String __EXT_JNI__sd_get_version();
    public static native String __EXT_JNI__sd_last_error();
    public static native double __EXT_JNI__sd_get_devices(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_get_memory(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__sd_set_log_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_set_folders(String save_folder, String included_folder);
    public static native double __EXT_JNI__sd_shutdown();
    public static native double __EXT_JNI__sd_model_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_model_free(double model);
    public static native double __EXT_JNI__sd_model_get_state(double model);
    public static native double __EXT_JNI__sd_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__sd_model_unload_weights(double model);
    public static native double __EXT_JNI__sd_estimate_memory(String path, double width, double height);
    public static native double __EXT_JNI__sd_generate(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_job_cancel(double job);
    public static native double __EXT_JNI__sd_job_get_state(double job);
    public static native double __EXT_JNI__sd_job_get_progress(double job, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__sd_job_read_preview(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_get_job_count();
    public static native double __EXT_JNI__sd_image_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_image_free(double image);
    public static native double __EXT_JNI__sd_image_get_width(double image);
    public static native double __EXT_JNI__sd_image_get_height(double image);
    public static native double __EXT_JNI__sd_image_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__sd_image_resize(double image, double width, double height);
    public static native double __EXT_JNI__sd_image_remove_background(double image, double tolerance);
    public static native double __EXT_JNI__sd_image_save(double image, String path);
    public static native double __EXT_JNI__sd_image_get_stats(double image, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__sd_get_image_count();
}