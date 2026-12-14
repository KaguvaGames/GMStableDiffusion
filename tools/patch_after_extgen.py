# Run after every extgen run (tools/mac/extgen.sh does): HTML5, where the library does not run, gets a fallback.
#     python tools/patch_after_extgen.py
#  1. GMStableDiffusion.js: every native function, answering "not supported". Written here from GMStableDiffusion.yy.
#  2. GMStableDiffusion.yy: exports to HTML5 and names that file; sd_shutdown runs when the game ends; the system frameworks for iOS.
#  3. GMStableDiffusion_API.gml: the wrappers do not start in a browser and return SDError.Unsupported, "" or undefined.
import os, re
N = "GMStableDiffusion"
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", N + "_gml")
E = os.path.join(G, "extensions", N)


def load(p): return open(p, encoding="utf8", newline="").read()
def save(p, s): open(p, "w", encoding="utf8", newline="").write(s)


yy = load(os.path.join(E, N + ".yy"))
names = re.findall(r'"externalName":\s*"([^"]+)".*?"returnType":\s*(\d)', yy, re.S)
assert len(names) > 25, "the function list in the .yy looks different"
zero = ("_is_supported", "_count", "_get_state", "_get_width", "_get_height", "_estimate_memory", "_shutdown")
js = ["// GMStableDiffusion does not run in a browser: every call says so. Written by tools/patch_after_extgen.py"]
for n, kind in names:
    if kind == "1": body = 'return "HTML5 is not supported by GMStableDiffusion";' if n.endswith("_last_error") else 'return "";'
    elif not n.startswith("__EXT_NATIVE__sd_") or n.endswith(zero): body = "return 0;"
    else: body = "return -12;"
    js.append("function %s() { %s }" % (n, body))
save(os.path.join(E, N + ".js"), "\n".join(js) + "\n")

if N + ".js" not in yy:
    item = '{"$GMProxyFile":"","%%Name":"%s.js","name":"%s.js","resourceType":"GMProxyFile","resourceVersion":"2.0","TargetMask":5}' % (N, N)
    first = next(m for m in re.finditer(r'"ProxyFiles":\s*\[(.*?)\]', yy, re.S) if N + ".dll" in m.group(1))
    body = first.group(1).rstrip()
    yy = yy[:first.start(1)] + body + ("" if body.endswith(",") else ",") + "\n        " + item + "\n      " + yy[first.end(1):]
top = list(re.finditer(r'^  "copyToTargets":\s*(-?\d+)', yy, re.M))
assert len(top) == 1
v = int(top[0].group(1))
if v != -1 and not v & 32: yy = yy[:top[0].start(1)] + str(v | 32) + yy[top[0].end(1):]
yy = re.sub(r'"html5Props":\s*false', '"html5Props": true', yy)
yy = re.sub(r'"extensionVersion":\s*"[^"]*"', '"extensionVersion": "1.0.0"', yy)
yy = re.sub(r'"final":\s*""', '"final": "sd_shutdown"', yy, count=1)
# Apple's frameworks that the library uses on iOS
if '"iosSystemFrameworkEntries": []' in yy:
    one = '''    {
      "$GMExtensionFrameworkEntry": "",
      "%%Name": "%s.framework",
      "embed": 0,
      "name": "%s.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }'''
    yy = yy.replace('"iosSystemFrameworkEntries": []', '"iosSystemFrameworkEntries": [\n' + ",\n".join(one % (f, f) for f in ("Accelerate", "Foundation", "Metal", "MetalKit")) + "\n  ]")
save(os.path.join(E, N + ".yy"), yy)

# extgen names no iOS version, and CMake then takes the newest one: the library would be built for iPhones of this year only
p = os.path.join(E, "source", "cmake", "apple_mobile", "extgen_xcframework_package.cmake")
c = load(p)
if "DEPLOYMENT_TARGET=15.0" not in c:
    assert c.count("-DCMAKE_SYSTEM_NAME=Darwin") >= 2
    save(p, c.replace("-DCMAKE_SYSTEM_NAME=Darwin", "-DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0"))

p = os.path.join(G, "scripts", N + "_API", N + "_API.gml")
s = load(p)
if '(os_browser == browser_not_a_browser && extension_exists' not in s:
    s, n = re.subn(r'extension_exists\("%s"\)' % N, '(os_browser == browser_not_a_browser && extension_exists("%s"))' % N, s)
    assert n == 1, "extension_exists: %d" % n
    out, kind = [], ""
    for line in s.split("\n"):
        m = re.search(r"@returns \{(.*?)\}", line)
        if m: kind = m.group(1)
        if line.strip() == "if (!__available__) return;" and kind in ("Real", "String"):
            line = line.replace("return;", "return SDError.Unsupported;" if kind == "Real" else 'return "";')
        out.append(line)
    s = "\n".join(out)
    save(p, s)
print("patched:", len(names), "functions,", s.count("return SDError.Unsupported;"), "wrappers")
