package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMStableDiffusionBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMStableDiffusionInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMStableDiffusion_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMStableDiffusion_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMStableDiffusion_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMStableDiffusion_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_is_supported()
    {
        return __EXT_JNI__sd_is_supported();
    }
    public String __EXT_NATIVE__sd_get_version()
    {
        return __EXT_JNI__sd_get_version();
    }
    public String __EXT_NATIVE__sd_last_error()
    {
        return __EXT_JNI__sd_last_error();
    }
    public double __EXT_NATIVE__sd_get_devices(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_get_devices(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_get_memory(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sd_get_memory(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__sd_set_log_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_set_log_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_set_folders(String save_folder, String included_folder)
    {
        return __EXT_JNI__sd_set_folders(save_folder, included_folder);
    }
    public double __EXT_NATIVE__sd_shutdown()
    {
        return __EXT_JNI__sd_shutdown();
    }
    public double __EXT_NATIVE__sd_model_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_model_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_model_free(double model)
    {
        return __EXT_JNI__sd_model_free(model);
    }
    public double __EXT_NATIVE__sd_model_get_state(double model)
    {
        return __EXT_JNI__sd_model_get_state(model);
    }
    public double __EXT_NATIVE__sd_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sd_model_get_info(model, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__sd_model_unload_weights(double model)
    {
        return __EXT_JNI__sd_model_unload_weights(model);
    }
    public double __EXT_NATIVE__sd_estimate_memory(String path, double width, double height)
    {
        return __EXT_JNI__sd_estimate_memory(path, width, height);
    }
    public double __EXT_NATIVE__sd_generate(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_generate(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_job_cancel(double job)
    {
        return __EXT_JNI__sd_job_cancel(job);
    }
    public double __EXT_NATIVE__sd_job_get_state(double job)
    {
        return __EXT_JNI__sd_job_get_state(job);
    }
    public double __EXT_NATIVE__sd_job_get_progress(double job, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sd_job_get_progress(job, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__sd_job_read_preview(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_job_read_preview(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_get_job_count()
    {
        return __EXT_JNI__sd_get_job_count();
    }
    public double __EXT_NATIVE__sd_image_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_image_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_image_free(double image)
    {
        return __EXT_JNI__sd_image_free(image);
    }
    public double __EXT_NATIVE__sd_image_get_width(double image)
    {
        return __EXT_JNI__sd_image_get_width(image);
    }
    public double __EXT_NATIVE__sd_image_get_height(double image)
    {
        return __EXT_JNI__sd_image_get_height(image);
    }
    public double __EXT_NATIVE__sd_image_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sd_image_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sd_image_resize(double image, double width, double height)
    {
        return __EXT_JNI__sd_image_resize(image, width, height);
    }
    public double __EXT_NATIVE__sd_image_remove_background(double image, double tolerance)
    {
        return __EXT_JNI__sd_image_remove_background(image, tolerance);
    }
    public double __EXT_NATIVE__sd_image_save(double image, String path)
    {
        return __EXT_JNI__sd_image_save(image, path);
    }
    public double __EXT_NATIVE__sd_image_get_stats(double image, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__sd_image_get_stats(image, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__sd_get_image_count()
    {
        return __EXT_JNI__sd_get_image_count();
    }
}