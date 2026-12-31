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
	var _str_gender = "";
	if (!is_string(gender))
	{
		switch gender
		{
			case GENDERS.M:
				_str_gender = "m";
				break;
			case GENDERS.F:
				_str_gender = "f";
				break;
			case GENDERS.N:
				_str_gender = "n";
				break;
		}
	}
	else {_str_gender = gender}
			
	if (string_pos(_str_gender, _genders) > 0) {return true};
	return false;
}