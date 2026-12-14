// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMStableDiffusionInternal_ios.h"
#import "native/GMStableDiffusionInternal_exports.h"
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

@implementation GMStableDiffusionInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMStableDiffusionInternal class];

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

- (double)__EXT_NATIVE__sd_is_supported
{
    return __EXT_NATIVE__sd_is_supported();
}
- (char*)__EXT_NATIVE__sd_get_version
{
    return __EXT_NATIVE__sd_get_version();
}
- (char*)__EXT_NATIVE__sd_last_error
{
    return __EXT_NATIVE__sd_last_error();
}
- (double)__EXT_NATIVE__sd_get_devices:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_get_devices(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_get_memory:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sd_get_memory(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__sd_set_log_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_set_log_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_set_folders:(char*)save_folder arg1:(char*)included_folder
{
    return __EXT_NATIVE__sd_set_folders(save_folder, included_folder);
}
- (double)__EXT_NATIVE__sd_shutdown
{
    return __EXT_NATIVE__sd_shutdown();
}
- (double)__EXT_NATIVE__sd_model_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_model_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_model_free:(double)model
{
    return __EXT_NATIVE__sd_model_free(model);
}
- (double)__EXT_NATIVE__sd_model_get_state:(double)model
{
    return __EXT_NATIVE__sd_model_get_state(model);
}
- (double)__EXT_NATIVE__sd_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sd_model_get_info(model, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__sd_model_unload_weights:(double)model
{
    return __EXT_NATIVE__sd_model_unload_weights(model);
}
- (double)__EXT_NATIVE__sd_estimate_memory:(char*)path arg1:(double)width arg2:(double)height
{
    return __EXT_NATIVE__sd_estimate_memory(path, width, height);
}
- (double)__EXT_NATIVE__sd_generate:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_generate(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_job_cancel:(double)job
{
    return __EXT_NATIVE__sd_job_cancel(job);
}
- (double)__EXT_NATIVE__sd_job_get_state:(double)job
{
    return __EXT_NATIVE__sd_job_get_state(job);
}
- (double)__EXT_NATIVE__sd_job_get_progress:(double)job arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sd_job_get_progress(job, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__sd_job_read_preview:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_job_read_preview(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_get_job_count
{
    return __EXT_NATIVE__sd_get_job_count();
}
- (double)__EXT_NATIVE__sd_image_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_image_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_image_free:(double)image
{
    return __EXT_NATIVE__sd_image_free(image);
}
- (double)__EXT_NATIVE__sd_image_get_width:(double)image
{
    return __EXT_NATIVE__sd_image_get_width(image);
}
- (double)__EXT_NATIVE__sd_image_get_height:(double)image
{
    return __EXT_NATIVE__sd_image_get_height(image);
}
- (double)__EXT_NATIVE__sd_image_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sd_image_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sd_image_resize:(double)image arg1:(double)width arg2:(double)height
{
    return __EXT_NATIVE__sd_image_resize(image, width, height);
}
- (double)__EXT_NATIVE__sd_image_remove_background:(double)image arg1:(double)tolerance
{
    return __EXT_NATIVE__sd_image_remove_background(image, tolerance);
}
- (double)__EXT_NATIVE__sd_image_save:(double)image arg1:(char*)path
{
    return __EXT_NATIVE__sd_image_save(image, path);
}
- (double)__EXT_NATIVE__sd_image_get_stats:(double)image arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__sd_image_get_stats(image, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__sd_get_image_count
{
    return __EXT_NATIVE__sd_get_image_count();
}
- (double)__EXT_NATIVE__GMStableDiffusion_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMStableDiffusion_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMStableDiffusion_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMStableDiffusion_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

