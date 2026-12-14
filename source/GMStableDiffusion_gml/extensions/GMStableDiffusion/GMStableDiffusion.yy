{
  "$GMExtension": "",
  "%Name": "GMStableDiffusion",
  "androidactivityinject": null,
  "androidclassname": "GMStableDiffusion",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMStableDiffusion",
  "copyToTargets": 3035426161732616430,
  "description": "Images made on the player\u0027s computer with stable-diffusion.cpp: text to image, image to image, inpainting, LoRA, ControlNet",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMStableDiffusion.ext",
      "final": "sd_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_is_supported",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_is_supported",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sd_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sd_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_get_devices",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_get_devices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_get_devices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_get_memory",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_get_memory",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_get_memory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_set_log_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_set_log_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_set_log_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_set_folders",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} save_folder\n@param {String} included_folder\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_set_folders",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_set_folders",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_model_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_model_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_model_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_model_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} model\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_model_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_model_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_model_get_state",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} model\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_model_get_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_model_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_model_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} model\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_model_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_model_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_model_unload_weights",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} model\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_model_unload_weights",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_model_unload_weights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_estimate_memory",
          "argCount": 3,
          "args": [
            1,
            2,
            2
          ],
          "documentation": "@param {String} path\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_estimate_memory",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_estimate_memory",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_generate",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_generate",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_generate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_job_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_job_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_job_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_job_get_state",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} job\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_job_get_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_job_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_job_get_progress",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} job\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_job_get_progress",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_job_get_progress",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_job_read_preview",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_job_read_preview",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_job_read_preview",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_get_job_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_get_job_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_get_job_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_image_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_image_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_image_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} image\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_image_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_image_get_width",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} image\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_get_width",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_image_get_width",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_image_get_height",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} image\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_image_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_image_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_image_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_image_resize",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} image\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_resize",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_image_resize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_image_remove_background",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} image\n@param {Real} tolerance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_remove_background",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_image_remove_background",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_image_save",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} image\n@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_image_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sd_image_get_stats",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} image\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_image_get_stats",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sd_image_get_stats",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sd_get_image_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sd_get_image_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sd_get_image_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMStableDiffusion_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMStableDiffusion_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMStableDiffusion_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMStableDiffusion_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMStableDiffusion_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMStableDiffusion_queue_buffer",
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
          "%Name": "GMStableDiffusion.dll",
          "name": "GMStableDiffusion.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMStableDiffusion.dylib",
          "name": "libGMStableDiffusion.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMStableDiffusion.so",
          "name": "libGMStableDiffusion.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMStableDiffusion.js",
          "name": "GMStableDiffusion.js",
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
  "html5Props": true,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Accelerate.framework",
      "embed": 0,
      "name": "Accelerate.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Foundation.framework",
      "embed": 0,
      "name": "Foundation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Metal.framework",
      "embed": 0,
      "name": "Metal.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "MetalKit.framework",
      "embed": 0,
      "name": "MetalKit.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMStableDiffusion.xcframework",
      "embed": 0,
      "name": "GMStableDiffusion.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMStableDiffusion",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMStableDiffusion",
    "path": "folders/GMStableDiffusion.yy"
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