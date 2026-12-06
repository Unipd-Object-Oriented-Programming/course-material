#include <algorithm>

// Rechargeable battery of the robot (without the signals of battery.gd).
class Battery {
public:
    explicit Battery(double capacity) : capacity(capacity), charge(capacity) {}

    double get_charge() const { return charge; }

    double get_capacity() const { return capacity; }

    bool is_empty() const { return charge <= 0.0; }

    bool is_full() const { return charge >= capacity; }

    void drain(double amount) { charge = std::max(charge - amount, 0.0); }

    void recharge(double amount) { charge = std::min(charge + amount, capacity); }

private:
    double capacity;
    double charge;
};
