/// scr_shiny

// How a character's [rarity] turns into odds. This is the only place that
// decides it, so it's easy to change. Currently "1 in N": rarity 25 is about 4%.
// A missing or zero rarity means never shiny.
function ShinyRollSucceeds(_rarity)
{
	if(is_undefined(_rarity) || _rarity <= 0) { return false; }
	return irandom(max(1, floor(_rarity)) - 1) == 0;
}

// Roll once for a character (pass its key). Call this when a mon is created.
function RollShiny(_species)
{
	var _char = GetCharacterByKey(_species);
	if(is_undefined(_char)) { return false; }
	return ShinyRollSucceeds(_char.rarity);
}

// How far to turn the colors for this character, in radians.
function GetShinyHueRadians(_species)
{
	var _char = GetCharacterByKey(_species);
	return degtorad(is_undefined(_char) ? 120 : _char.shiny_hue);
}