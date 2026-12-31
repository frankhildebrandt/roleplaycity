#include "textile_surface.hpp"

#include <cstdio>
#include <stdexcept>

namespace {
using namespace cloth;

void require(bool ok, const char* reason) {
    if (!ok) throw std::runtime_error(reason);
}

const vec3 dye(0.51, 0.35, 0.32);
constexpr int side = 128;

// One pixel of a wall towards +Z whose image is turned by an angle. Light falls from above at 45 degrees.
float pixelLight(int tag, double x, double y, double pixel, double turn) {
    const double c = std::cos(turn), s = std::sin(turn);
    offset = vec3(c * x - s * y, s * x + c * y, 0.0) * pixel;
    stepX = vec3(c, s, 0.0) * pixel;
    stepY = vec3(-s, c, 0.0) * pixel;
    const auto cloth = woven(tag, dye, vec3(0.0, 0.0, 1.0), normalize(vec3(0.2, 0.1, 1.0)));
    const float light = 0.4f + 0.6f * max(dot(cloth.normal, normalize(vec3(-0.6, 0.6, 0.6))), 0.0);
    return std::pow(cloth.color.g, 2.2f) * light;
}

struct Picture {
    double mean = 0, contrast = 0, coarse = 0, flicker = 0;
};

// Relative figures: contrast between pixels, between blocks of 16 pixels as moire would show, and the change
// when the grid of pixels moves by half of one.
Picture picture(int tag, double pixel, double turn) {
    std::vector<double> light(side * side), blocks(side * side / 256);
    Picture p;
    for (int i = 0; i < side * side; ++i) {
        light[i] = pixelLight(tag, i % side, i / side, pixel, turn);
        p.mean += light[i] / light.size();
        blocks[i / side / 16 * (side / 16) + i % side / 16] += light[i] / 256;
    }
    for (int i = 0; i < side * side; ++i) {
        p.contrast += std::pow(light[i] / p.mean - 1, 2) / light.size();
        const double moved = pixelLight(tag, i % side + 0.5, i / side, pixel, turn);
        p.flicker += std::pow((moved - light[i]) / p.mean, 2) / light.size();
    }
    for (double block : blocks) p.coarse += std::pow(block / p.mean - 1, 2) / blocks.size();
    for (double* v : {&p.contrast, &p.coarse, &p.flicker}) *v = std::sqrt(*v);
    return p;
}

// A pixel covers about one millimetre per metre of distance at 1080 lines.
void distances(int tag, const char* name) {
    double far = 0;
    for (double pixel : {0.0003, 0.0007, 0.0015, 0.003, 0.006, 0.012, 0.016, 0.04}) {
        const auto p = picture(tag, pixel, 0.3);
        std::printf("%-6s %5.1f mm  contrast %5.2f %%  blocks %5.2f %%  half a pixel %5.2f %%\n", name, pixel * 1000,
                    p.contrast * 100, p.coarse * 100, p.flicker * 100);
        if (pixel < 0.002) require(p.contrast > 0.03 && p.contrast < 0.12, "The nap is invisible or too coarse");
        require(p.flicker < 0.06, "The nap sparkles");
        if (pixel >= 0.016) require(p.contrast < 1e-6, "The nap never comes to rest");
        far = p.mean;
    }
    const double near = picture(tag, 0.0007, 0.3).mean;
    require(std::abs(near / far - 1) < 0.04, "The cloth changes its brightness with the distance");
}

// Ribs end before they alias, whatever their angle to the pixels. Until then blocks of them stay even.
void ribs() {
    double worst = 0, last = 0;
    for (double turn = 0; turn < 3.1; turn += 0.13) {
        for (double pixel = 0.0002; pixel < 0.02; pixel *= 1.04) {
            stepX = vec3(std::cos(turn), std::sin(turn), 0.0) * pixel;
            stepY = vec3(-std::sin(turn), std::cos(turn), 0.0) * pixel;
            const Face wall(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0));
            double sum = 0, most = 0;
            for (int i = 0; i < 24 * 24; ++i) {
                offset = stepX * (i % 24) + stepY * (i / 24);
                const double rib = twill(wall);
                sum += rib / (24 * 24);
                most = std::max(most, std::abs(rib));
            }
            if (most > 0) last = std::max(last, pixel);
            if (pixel > 0.0008) worst = std::max(worst, std::abs(sum));
        }
    }
    std::printf("ribs   gone at %.2f mm, uneven by %.2f %% of the colour\n", last * 1000, worst * wool.rib * 100);
    require(last < 0.002 && worst * wool.rib < 0.004, "Moire in the twill");
}

// Turn a surface once around. Neither its colour nor its normal may jump where the projections change.
void folds(int tag) {
    double jump = 0, brightest = 0, tilt = 0;
    for (int place = 0; place < 24; ++place) {
        const double height = place % 3 * 0.4;
        offset = vec3(0.37 * place, 1.21, -0.044 * place);
        Woven before{};
        for (int i = 0; i <= 3142; ++i) {
            const double a = i / 500.0;
            const vec3 n = normalize(vec3(std::sin(a), height, std::cos(a)));
            stepX = normalize(cross(vec3(0.0, 1.0, 0.0), n)) * 0.0007;
            stepY = cross(n, stepX);
            const auto now = woven(tag, vec3(0.9), n, normalize(vec3(0.1, 0.2, 1.0)));
            require(std::abs(length(now.normal) - 1) < 1e-4, "Normal of the wrong length");
            const double step = length(now.normal - before.normal) + std::abs(now.color.r - before.color.r);
            if (i > 0) jump = std::max(jump, step);
            brightest = std::max<double>(brightest, now.color.r);
            tilt = std::max<double>(tilt, std::acos(std::min(1.0f, dot(n, now.normal))) * 180 / std::numbers::pi);
            before = now;
        }
    }
    std::printf("folds  largest step %.4f per 2 mrad, tilt up to %.1f degrees, white returns %.3f\n", jump, tilt,
                brightest);
    require(jump < 0.01, "A seam between two projections");
    require(tilt < 25, "The nap breaks up the shape");
    require(brightest <= 1, "The cloth returns more light than it gets");
}

// Look along a wall until a pixel covers eight times as much of it in one direction. The filter may blur the nap, but
// must not show more of it than the average of many samples within each pixel.
void slants(int tag) {
    constexpr int row = 40, samples = 16;
    double excess = -1;
    for (double ratio : {1, 2, 4, 8}) {
        const vec3 view(std::sqrt(1 - 1 / (ratio * ratio)), 0.0, 1 / ratio);
        for (double width : {0.00025, 0.0005, 0.001, 0.002}) {
            const auto light = [&](double x, double y, double size) {
                offset = vec3(x * width * ratio, y * width, 0.0);
                stepX = vec3(width * ratio * size, 0.0, 0.0);
                stepY = vec3(0.0, width * size, 0.0);
                return std::pow(woven(tag, dye, vec3(0.0, 0.0, 1.0), view).color.g, 2.2);
            };
            double sum[2]{}, squares[2]{};
            for (int i = 0; i < row * row; ++i) {
                double seen[]{light(i % row, i / row, 1), 0};
                for (int j = 0; j < samples * 4; ++j) {
                    const double x = i % row + (j % samples + 0.5) / samples - 0.5;
                    const double y = i / row + (j / samples + 0.5) / 4 - 0.5;
                    seen[1] += light(x, y, 1.0 / samples) / (samples * 4);
                }
                for (int j : {0, 1}) {
                    sum[j] += seen[j] / (row * row);
                    squares[j] += seen[j] * seen[j] / (row * row);
                }
            }
            const auto contrast = [&](int j) { return std::sqrt(squares[j] / (sum[j] * sum[j]) - 1); };
            excess = std::max(excess, contrast(0) - contrast(1));
        }
    }
    std::printf("slants up to 8:1, contrast above the average of each pixel by %.2f %%\n", excess * 100);
    require(excess < 0.01, "The nap aliases at a flat angle");
}

// Even white cloth returns no more light than it gets, from any side and at any distance.
void whites(int tag) {
    float brightest = 0;
    for (int i = 0; i < 100000; ++i) {
        const auto part = [i](double step) { return 2 * std::fmod(i * step, 1.0) - 1; };
        offset = vec3(60 * part(0.137), 5 * part(0.271), 60 * part(0.619));
        const vec3 n = normalize(vec3(part(0.7548777), part(0.5698403), part(0.4301597)));
        const vec3 eye = normalize(vec3(part(0.8191725), part(0.6710436), part(0.5497005)));
        stepX = normalize(cross(n, vec3(0.31, 0.53, 0.79))) * 0.0007;
        stepY = cross(n, stepX);
        brightest = max(brightest, woven(tag, vec3(1.0), n, dot(n, eye) < 0 ? eye * -1 : eye).color.r);
    }
    std::printf("whites return up to %.4f\n", brightest);
    require(brightest < 1.0001, "White cloth returns more light than it gets");
}

// Triangles seen exactly from the side have no footprint. The result has to stay a number.
void degenerate(int tag) {
    offset = vec3(0.1, 0.2, 0.3);
    stepX = stepY = vec3(0.0);
    const auto cloth = woven(tag, dye, vec3(0.0, 0.0, 1.0), vec3(0.0, 0.0, 1.0));
    require(std::isfinite(cloth.color.r) && std::abs(length(cloth.normal) - 1) < 1e-4, "No number without a footprint");
}

// The painted shade of a fold keeps its ratio from the front and nearly so at a flat angle.
void shades(int tag) {
    const vec3 n(0.0, 0.0, 1.0);
    offset = vec3(0.1, 0.2, 0.3);
    stepX = vec3(1.0, 0.0, 0.0);
    stepY = vec3(0.0, 1.0, 0.0);
    for (double angle : {0.0, 0.8, 1.5}) {
        const vec3 view(std::sin(angle), 0.0, std::cos(angle));
        const double ratio = woven(tag, dye * 0.72, n, view).color.r / woven(tag, dye, n, view).color.r;
        std::printf("shade  0.72 painted, %.3f seen at %.0f degrees\n", ratio, angle * 180 / std::numbers::pi);
        require(std::abs(ratio / 0.72 - 1) < 0.12, "The shade of a fold fades");
    }
}
} // namespace

int main() {
    origin = vec3(700.3, 3.1, 12010.7);
    ribs();
    for (int tag : {WOOL, VELVET}) {
        distances(tag, tag == WOOL ? "wool" : "velvet");
        folds(tag);
        slants(tag);
        whites(tag);
        degenerate(tag);
        shades(tag);
    }
}
