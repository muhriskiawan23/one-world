extends RefCounted
## Calendar independent of frame rate. Local lab only; production must use server time.
const SECONDS_PER_GAME_DAY: int = 86400
const RATE: int = 24
var epoch_unix: int
var last_real_unix: int

func _init(epoch: int, last_seen: int = 0) -> void:
	epoch_unix = epoch
	last_real_unix = maxi(epoch, last_seen)

func game_seconds(real_unix: int) -> int:
	last_real_unix = maxi(last_real_unix, real_unix)
	return (last_real_unix - epoch_unix) * RATE

func day(real_unix: int) -> int:
	return floori(float(game_seconds(real_unix)) / SECONDS_PER_GAME_DAY)

func day_fraction(real_unix: int) -> float:
	return float(game_seconds(real_unix) % SECONDS_PER_GAME_DAY) / SECONDS_PER_GAME_DAY
