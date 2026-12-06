#include <cstdio>
#include <memory>
#include <vector>
#include "battery.h"
#include "parcel.h"

const ParcelType STANDARD{"standard", 1.0, 1.0, 10};

int main() {
    Battery battery(100.0);
    battery.drain(30.0);
    std::printf("charge: %.0f of %.0f\n", battery.get_charge(), battery.get_capacity());

    std::vector<std::unique_ptr<Parcel>> parcels;
    parcels.push_back(std::make_unique<Parcel>(STANDARD, "A"));
    parcels.push_back(std::make_unique<ExpressParcel>(STANDARD, "B", 20.0, 15));
    for (const std::unique_ptr<Parcel>& parcel : parcels)
        std::printf("%s: %d points\n", parcel->describe().c_str(), parcel->get_reward(12.0));
}
