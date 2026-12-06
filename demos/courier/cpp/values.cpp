#include <cstdio>
#include <memory>
#include "battery.h"

struct Vector2 {
    double x, y;
};

int main() {
    Vector2 start{16, 32};
    Vector2 target = start;
    target.x = 64;
    std::printf("start (%.1f, %.1f), target (%.1f, %.1f)\n", start.x, start.y, target.x, target.y);

    std::shared_ptr<Battery> battery = std::make_shared<Battery>(100.0);
    std::shared_ptr<Battery> same = battery;
    same->drain(30.0);
    std::printf("battery %.0f, same %.0f\n", battery->get_charge(), same->get_charge());
}
