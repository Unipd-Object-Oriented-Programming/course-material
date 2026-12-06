class_name ParcelText
## Alternative design: the description of a parcel is built outside the
## parcel classes, checking the type of the parcel with [code]is[/code].


## Returns a description of [param parcel].
static func describe(parcel: Parcel) -> String:
	var text: String = "%s parcel for bay %s" % [parcel.get_type().display_name, parcel.get_destination()]
	if parcel is ExpressParcel:
		var express: ExpressParcel = parcel as ExpressParcel
		text += ", express within %d seconds" % roundi(express.get_deadline())
	return text
