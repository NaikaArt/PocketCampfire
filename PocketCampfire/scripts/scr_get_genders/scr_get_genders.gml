function scr_get_genders(species)
{
	if(is_string(species))
	{
		var _c = GetCharacterForSpecies(species);
		return is_undefined(_c) ? 0 : _c.genders;
	}
}

function CanBeGender(species, gender)
{
	var _genders = scr_get_genders(species);
	for (i=0; i < string_length(_genders); i++)
	{
		if (_genders[i] = gender) return true;
	}
	return false;
}