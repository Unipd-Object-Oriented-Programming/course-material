#include <cmath>
#include <string>

// Kind of parcel: the data shared by all the parcels of the same kind.
struct ParcelType {
    std::string display_name;
    double speed_factor;
    double drain_factor;
    int reward;
};

// Parcel to deliver to a bay.
class Parcel {
public:
    Parcel(const ParcelType& type, std::string destination)
        : type(type), destination(std::move(destination)) {}
    virtual ~Parcel() = default;
    const ParcelType& get_type() const { return type; }
    const std::string& get_destination() const { return destination; }
    virtual int get_reward(double /*seconds*/) const { return type.reward; }
    virtual std::string describe() const {
        return type.display_name + " parcel for bay " + destination;
    }
private:
    const ParcelType& type;
    std::string destination;
};

// Parcel with a deadline: delivered in time, it earns a bonus.
class ExpressParcel : public Parcel {
public:
    ExpressParcel(const ParcelType& type, std::string destination, double deadline, int bonus)
        : Parcel(type, std::move(destination)), deadline(deadline), bonus(bonus) {}

    double get_deadline() const { return deadline; }

    int get_reward(double seconds) const override {
        if (seconds <= deadline)
            return Parcel::get_reward(seconds) + bonus;
        return Parcel::get_reward(seconds);
    }

    std::string describe() const override {
        return Parcel::describe() + ", express within " + std::to_string(std::lround(deadline)) + " seconds";
    }

private:
    double deadline;
    int bonus;
};
