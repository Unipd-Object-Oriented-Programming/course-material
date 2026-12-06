class_name ParcelType
extends Resource
## Kind of parcel: the data shared by all the parcels of the same kind.

## Name shown to the player.
@export var display_name: String = ""
## Colour of the parcel sprite.
@export var color: Color = Color.WHITE
## Factor applied to the speed of the robot carrying the parcel.
@export_range(0.1, 1.0, 0.05) var speed_factor: float = 1.0
## Factor applied to the battery consumption of the robot carrying the parcel.
@export_range(1.0, 3.0, 0.05) var drain_factor: float = 1.0
## Points earned by delivering a parcel of this kind.
@export_range(0, 100, 1) var reward: int = 10
