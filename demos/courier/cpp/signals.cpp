#include <algorithm>
#include <cstdio>
#include <functional>
#include <vector>

using ChargeObserver = std::function<void(double, double)>;
using DepletedObserver = std::function<void()>;

// Battery that keeps the lists of its observers, the C++ counterpart of the
// signals of battery.gd.
class Battery {
public:
    explicit Battery(double capacity) : capacity(capacity), charge(capacity) {}

    void connect_charge_changed(ChargeObserver observer) {
        charge_changed.push_back(std::move(observer));
    }

    void connect_depleted(DepletedObserver observer) {
        depleted.push_back(std::move(observer));
    }

    void drain(double amount) {
        if (charge <= 0.0)
            return;
        charge = std::max(charge - amount, 0.0);
        for (const auto& observer : charge_changed)
            observer(charge, capacity);
        if (charge <= 0.0)
            for (const auto& observer : depleted)
                observer();
    }

private:
    double capacity;
    double charge;
    std::vector<ChargeObserver> charge_changed;
    std::vector<DepletedObserver> depleted;
};

int main() {
    Battery battery(10.0);
    battery.connect_charge_changed([](double charge, double capacity) {
        std::printf("  charge changed: %.0f of %.0f\n", charge, capacity);
    });
    battery.connect_depleted([] { std::printf("  depleted\n"); });
    std::printf("drain 4\n");
    battery.drain(4.0);
    std::printf("drain 8\n");
    battery.drain(8.0);
    std::printf("done\n");
}
