#include <iostream>
#include <memory>
#include <string>
#include "battery.h"
#include "parcel.h"

const ParcelType STANDARD{"standard", 1.0, 1.0, 10};

template <typename T>
std::string state(const std::weak_ptr<T>& watcher) {
    return watcher.expired() ? "destroyed" : "alive";
}

int main() {
    std::shared_ptr<Parcel> parcel = std::make_shared<Parcel>(STANDARD, "A");
    std::shared_ptr<Parcel> carried = parcel;
    std::weak_ptr<Parcel> watcher = parcel;
    parcel = nullptr;
    std::cout << "after parcel = null: " << state(watcher) << "\n";
    std::cout << "carried: " << carried->describe() << "\n";
    carried = nullptr;
    std::cout << "after carried = null: " << state(watcher) << "\n";
    std::weak_ptr<Battery> battery_watcher;
    {
        std::shared_ptr<Battery> battery = std::make_shared<Battery>(100.0);
        battery_watcher = battery;
        std::cout << "inside the block: " << state(battery_watcher) << "\n";
    }
    std::cout << "after the block: " << state(battery_watcher) << "\n";
}
