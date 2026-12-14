// RGBA pictures in memory
#include "sdg_engine.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>

#if defined(_MSC_VER)
#pragma warning(push, 0)
#elif defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wmissing-field-initializers"
#if defined(__clang__)
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"
#endif
#endif
#define STB_IMAGE_WRITE_STATIC
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"
#if defined(_MSC_VER)
#pragma warning(pop)
#elif defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

namespace gmsd {

static std::uint32_t crc32(const std::uint8_t* p, std::size_t n)
{
    static const auto table = [] {
        std::array<std::uint32_t, 256> t{};
        for (std::uint32_t i = 0; i < 256; i++)
        {
            std::uint32_t c = i;
            for (int k = 0; k < 8; k++) c = (c & 1) ? 0xEDB88320u ^ (c >> 1) : c >> 1;
            t[i] = c;
        }
        return t;
    }();
    std::uint32_t c = 0xFFFFFFFFu;
    for (std::size_t i = 0; i < n; i++) c = table[(c ^ p[i]) & 255] ^ (c >> 8);
    return c ^ 0xFFFFFFFFu;
}

Stats imageStats(const Image& im)
{
    Stats s;
    const std::size_t n = static_cast<std::size_t>(im.width) * static_cast<std::size_t>(im.height);
    if (n == 0) return s;
    double sum = 0, sum2 = 0, diff = 0;
    const auto luma = [&](std::size_t i) { return 0.299 * im.rgba[i * 4] + 0.587 * im.rgba[i * 4 + 1] + 0.114 * im.rgba[i * 4 + 2]; };
    for (std::size_t i = 0; i < n; i++)
    {
        s.r += im.rgba[i * 4]; s.g += im.rgba[i * 4 + 1]; s.b += im.rgba[i * 4 + 2]; s.a += im.rgba[i * 4 + 3];
        const double l = luma(i);
        sum += l; sum2 += l * l;
        if ((i + 1) % static_cast<std::size_t>(im.width) != 0) diff += std::abs(luma(i + 1) - l);
    }
    const double d = static_cast<double>(n);
    s.r /= d; s.g /= d; s.b /= d; s.a /= d;
    s.deviation = std::sqrt(std::max(0.0, sum2 / d - (sum / d) * (sum / d)));
    s.detail = im.width > 1 ? diff / (static_cast<double>(im.width - 1) * im.height) : 0.0;
    s.checksum = crc32(im.rgba.data(), im.rgba.size());
    return s;
}

// Averages the covered pixels when it gets smaller, blends between neighbours when it gets larger: one filter whose
// width follows the scale. Colours are weighted with alpha, so clear pixels do not bleed into the edges.
Image resizeImage(const Image& im, int width, int height)
{
    if (im.width == width && im.height == height) return im;
    struct Tap { int first; std::vector<float> w; };
    const auto taps = [](int from, int to) {
        std::vector<Tap> r(static_cast<std::size_t>(to));
        const double scale = static_cast<double>(from) / to, radius = std::max(1.0, scale);
        for (int i = 0; i < to; i++)
        {
            const double c = (i + 0.5) * scale - 0.5;
            const int a = std::max(0, static_cast<int>(std::ceil(c - radius))), b = std::min(from - 1, static_cast<int>(std::floor(c + radius)));
            Tap& t = r[static_cast<std::size_t>(i)];
            t.first = std::min(a, from - 1);
            double sum = 0;
            for (int k = t.first; k <= std::max(b, t.first); k++)
            {
                const double w = std::max(0.0, 1.0 - std::abs(k - c) / radius);
                t.w.push_back(static_cast<float>(w));
                sum += w;
            }
            if (sum <= 0) { t.w.assign(1, 1.0f); sum = 1; }
            for (float& w : t.w) w = static_cast<float>(w / sum);
        }
        return r;
    };
    const auto tx = taps(im.width, width), ty = taps(im.height, height);
    std::vector<float> mid(static_cast<std::size_t>(width) * static_cast<std::size_t>(im.height) * 4);
    for (int y = 0; y < im.height; y++)
        for (int x = 0; x < width; x++)
        {
            float c[4] = {};
            const Tap& t = tx[static_cast<std::size_t>(x)];
            for (std::size_t k = 0; k < t.w.size(); k++)
            {
                const std::uint8_t* p = &im.rgba[(static_cast<std::size_t>(y) * static_cast<std::size_t>(im.width) + static_cast<std::size_t>(t.first) + k) * 4];
                const float a = t.w[k] * static_cast<float>(p[3]) / 255.0f;
                c[0] += a * p[0]; c[1] += a * p[1]; c[2] += a * p[2]; c[3] += a;
            }
            std::copy(c, c + 4, &mid[(static_cast<std::size_t>(y) * static_cast<std::size_t>(width) + static_cast<std::size_t>(x)) * 4]);
        }
    Image out;
    out.width = width; out.height = height;
    out.rgba.resize(static_cast<std::size_t>(width) * static_cast<std::size_t>(height) * 4);
    for (int y = 0; y < height; y++)
    {
        const Tap& t = ty[static_cast<std::size_t>(y)];
        for (int x = 0; x < width; x++)
        {
            float c[4] = {};
            for (std::size_t k = 0; k < t.w.size(); k++)
            {
                const float* p = &mid[((static_cast<std::size_t>(t.first) + k) * static_cast<std::size_t>(width) + static_cast<std::size_t>(x)) * 4];
                for (int i = 0; i < 4; i++) c[i] += t.w[k] * p[i];
            }
            std::uint8_t* o = &out.rgba[(static_cast<std::size_t>(y) * static_cast<std::size_t>(width) + static_cast<std::size_t>(x)) * 4];
            const float inv = c[3] > 0.0001f ? 1.0f / c[3] : 0.0f;
            for (int i = 0; i < 3; i++) o[i] = static_cast<std::uint8_t>(std::clamp(c[i] * inv + 0.5f, 0.0f, 255.0f));
            o[3] = static_cast<std::uint8_t>(std::clamp(c[3] * 255.0f + 0.5f, 0.0f, 255.0f));
        }
    }
    return out;
}

// The background's colour is the most common one along the edge. From the edge it spreads to neighbours that look like
// it; soft shadows and gradients may drift twice as far when they change slowly.
int removeBackground(Image& im, double tolerance)
{
    const int w = im.width, h = im.height;
    if (w < 2 || h < 2) return 0;
    const auto at = [&](int x, int y) { return static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x); };
    std::vector<std::size_t> edge;
    for (int x = 0; x < w; x++) { edge.push_back(at(x, 0)); edge.push_back(at(x, h - 1)); }
    for (int y = 1; y < h - 1; y++) { edge.push_back(at(0, y)); edge.push_back(at(w - 1, y)); }
    struct Bin { double r = 0, g = 0, b = 0; int n = 0; };
    std::vector<Bin> bins(16 * 16 * 16);
    for (const auto i : edge)
    {
        const std::uint8_t* p = &im.rgba[i * 4];
        Bin& b = bins[static_cast<std::size_t>((p[0] >> 4) * 256 + (p[1] >> 4) * 16 + (p[2] >> 4))];
        b.r += p[0]; b.g += p[1]; b.b += p[2]; b.n++;
    }
    const Bin& most = *std::max_element(bins.begin(), bins.end(), [](const Bin& a, const Bin& b) { return a.n < b.n; });
    const double rr = most.r / most.n, rg = most.g / most.n, rb = most.b / most.n;
    const auto distance = [&](std::size_t i) {
        const std::uint8_t* p = &im.rgba[i * 4];
        return std::max({ std::abs(p[0] - rr), std::abs(p[1] - rg), std::abs(p[2] - rb) });
    };
    const auto step = [&](std::size_t i, std::size_t k) {
        const std::uint8_t *p = &im.rgba[i * 4], *q = &im.rgba[k * 4];
        return std::max({ std::abs(p[0] - q[0]), std::abs(p[1] - q[1]), std::abs(p[2] - q[2]) });
    };
    std::vector<std::uint8_t> clear(static_cast<std::size_t>(w) * static_cast<std::size_t>(h), 0);
    std::vector<std::size_t> open;
    const auto take = [&](std::size_t i) { if (!clear[i]) { clear[i] = 1; open.push_back(i); } };
    for (const auto i : edge)
        if (im.rgba[i * 4 + 3] == 0 || distance(i) <= tolerance) take(i);
    while (!open.empty())
    {
        const std::size_t i = open.back();
        open.pop_back();
        const int x = static_cast<int>(i % static_cast<std::size_t>(w)), y = static_cast<int>(i / static_cast<std::size_t>(w));
        const auto look = [&](std::size_t k) {
            if (clear[k]) return;
            const double d = distance(k);
            if (im.rgba[k * 4 + 3] == 0 || d <= tolerance || (d <= tolerance * 2 && step(i, k) <= tolerance / 8)) take(k);
        };
        if (x > 0) look(i - 1);
        if (x < w - 1) look(i + 1);
        if (y > 0) look(i - static_cast<std::size_t>(w));
        if (y < h - 1) look(i + static_cast<std::size_t>(w));
    }
    // crumbs: separate pieces much smaller than the object (shadows, specks, a scribbled signature) go as well
    std::vector<int> piece(clear.size(), -1);
    std::vector<std::size_t> sizes;
    for (std::size_t first = 0; first < clear.size(); first++)
    {
        if (clear[first] || piece[first] >= 0) continue;
        const int id = static_cast<int>(sizes.size());
        std::size_t n = 0;
        piece[first] = id;
        open.push_back(first);
        while (!open.empty())
        {
            const std::size_t i = open.back();
            open.pop_back();
            n++;
            const int x = static_cast<int>(i % static_cast<std::size_t>(w)), y = static_cast<int>(i / static_cast<std::size_t>(w));
            const auto join = [&](std::size_t k) { if (!clear[k] && piece[k] < 0) { piece[k] = id; open.push_back(k); } };
            if (x > 0) join(i - 1);
            if (x < w - 1) join(i + 1);
            if (y > 0) join(i - static_cast<std::size_t>(w));
            if (y < h - 1) join(i + static_cast<std::size_t>(w));
        }
        sizes.push_back(n);
    }
    const std::size_t largest = sizes.empty() ? 0 : *std::max_element(sizes.begin(), sizes.end());
    for (std::size_t i = 0; i < clear.size(); i++)
        if (!clear[i] && sizes[static_cast<std::size_t>(piece[i])] * 33 < largest) clear[i] = 1;

    int count = 0;
    for (int y = 0; y < h; y++)
        for (int x = 0; x < w; x++)
        {
            const std::size_t i = at(x, y);
            if (clear[i]) { im.rgba[i * 4 + 3] = 0; count++; continue; }
            // the object's own edge pixels are a mix with the background: half clear when they are close to its colour
            const bool rim = (x > 0 && clear[i - 1]) || (x < w - 1 && clear[i + 1]) || (y > 0 && clear[i - static_cast<std::size_t>(w)]) || (y < h - 1 && clear[i + static_cast<std::size_t>(w)]);
            if (rim) im.rgba[i * 4 + 3] = static_cast<std::uint8_t>(im.rgba[i * 4 + 3] * std::clamp(distance(i) / std::max(1.0, tolerance * 2.5), 0.25, 1.0));
        }
    return count;
}

bool savePng(const Image& im, const std::string& path)
{
    int size = 0;
    unsigned char* png = stbi_write_png_to_mem(im.rgba.data(), im.width * 4, im.width, im.height, 4, &size, nullptr);
    if (!png) return false;
    std::ofstream f(std::filesystem::u8path(path), std::ios::binary | std::ios::trunc);
    f.write(reinterpret_cast<const char*>(png), size);
    f.close();
    std::free(png);
    return f.good();
}

}  // namespace gmsd
