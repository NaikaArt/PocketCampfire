function scr_cook(_ingredients) 
{
	//global.game_state = GAME_STATE.LOCKED;
	
	var _ingredient_slot_count = array_length(_ingredients);
	var _ingredient_count = array_length(_ingredients);
	for(var _i = 0; _i < _ingredient_count; _i++) if(_ingredients[_i] == 0) _ingredient_count--;
	var _existing_mons = [];
	
	// Set up the species list and total meal effects
	var _ds_mon_scores = ds_map_create();
	for(var _i = 0; _i < array_length(global.characters); _i++) ds_map_add(_ds_mon_scores, (global.characters[_i].key), 1);
	var _unique_ingredients = array_unique(_ingredients);
	var _unique_ingredient_count = array_length(_unique_ingredients);
	if(array_contains(_ingredients, 0)) _unique_ingredient_count--;
	
	var _rating = 0;
	var _arousal = 0;
	var _affection = 0;
	var _male = 1;
	var _female = 1;
	
	var _encounter_affection = 0;
	var _guarantied_species = undefined;  // Enigma berry (MODDED: undefined instead of -1, since a species can now be a string)
	var _swap_genders = false;
	
	_arousal =  lerp(8, 30, _ingredient_count / _ingredient_slot_count);
	_arousal += lerp(8, 30, _unique_ingredient_count / _ingredient_slot_count);
	
	_rating =  lerp(10, 55, _ingredient_count / _ingredient_slot_count);
	_rating += lerp(10, 55, _unique_ingredient_count / _ingredient_slot_count);
	
	// Going over each item in the list
	for(var _i_item = 0; _i_item < _ingredient_slot_count; _i_item++)
	{
		switch(_ingredients[_i_item])
		{
			case ITEM.RICE:
				_arousal += 10;
				break;
			case ITEM.SWEET_POTATOES:
				_rating += 25;
				break;
			case ITEM.SWAP_SHROOMS:
				_arousal += 30;
				_swap_genders = true;
				break;
			case ITEM.KEBIA_BERRY:
				_female += 2;
				break;
			case ITEM.BELUE_BERRY:
				_male += 2;
				break;
			case ITEM.PECHA_BERRY:
				_rating += 10;
				_encounter_affection += 5;
				break;
			case ITEM.SITRUS_BERRY:
				_arousal += 15;
				break;
			case ITEM.QUALOT_BERRY:
				_affection += 6;
				break;
			case ITEM.ENIGMA_BERRY:
				switch(_i_item)
				{
					
					case 0: _guarantied_species = "alolanvulpix"; break;
					case 1: _guarantied_species = "braixen"; break;
					case 2: _guarantied_species = "cinderace"; break;
					case 3: _guarantied_species = "lucario"; break;
					case 4: _guarantied_species = "nickit"; break;
					case 5: _guarantied_species = "vulpix"; break;
					case 6: _guarantied_species = "zoroark"; break;
					case 7:
					{
						// MODDED: the random slot now picks from every character that can appear
						var _spawnable = GetSpawnableSpecies();
						_guarantied_species = _spawnable[irandom(array_length(_spawnable) - 1)];
						break;
					}
				
				}
				break;
			// If the berry isn't one from above, it will look for favorite berries per mon
			default:
				for (var i=0; i < array_length(global.characters); i++)
				{
					var _character = global.characters[i];
					var _fav_berries = scr_get_berries(_character.key);
					for (var _i_berry=0; _i_berry < array_length(_fav_berries); _i_berry++)
					{
						if (GetBerryName(_ingredients[_i_item]) == _fav_berries[_i_berry])
						{
							_ds_mon_scores[? _character.key] += 1;	
						}
					}
			
				}
			;
		}
	}
	
	// MODDED: modded characters get 1 base point, +1 for each ingredient that is one of their berries
	var _modded_pool = [];

	for(var _c = 0; _c < array_length(global.characters); _c++)
	{
		var _char = global.characters[_c];
		var _char_species = GetCharacterByKey(_char.key);

		if(!is_string(_char_species)) { continue; }   // built-in species are scored above

		// [rarity] = percent chance this character is in the pool this time
		if(!is_undefined(_char.rarity) && irandom_range(1, 100) > _char.rarity) { continue; }

		var _char_points = 1;

		for(var _k = 0; _k < _ingredient_slot_count; _k++)
		{
			if(_ingredients[_k] == 0) { continue; }

			var _berry_name = GetBerryName(_ingredients[_k]);
			if(_berry_name != "" && CharacterLikesBerry(_char, _berry_name)) { _char_points++; }
		}

		array_push(_modded_pool, { species : _char_species, points : _char_points });
	}

	// TEMPORARY - shows who made it into the pool this time
	var _pool_text = "";
	for(var _m = 0; _m < array_length(_modded_pool); _m++)
	{
		_pool_text += _modded_pool[_m].species + "(" + string(_modded_pool[_m].points) + ") ";
	}
	show_debug_message("scr_cook: modded pool: " + (_pool_text == "" ? "(none)" : _pool_text));
	
	// Apply effects to existing 'Mons
	for(var _i = 0; _i < ds_list_size(global.ds_mon); _i++)
	{
		var _map = global.ds_mon[| _i];
		
		// Add arousal and affection
		scr_modify_stat(_map, "arousal", _arousal, "add", noone);
		scr_modify_stat(_map, "affection", _affection, "add", AFFECTION_LEVEL.NEW);
		
		// Swap gender if needed
		if(_swap_genders)
		{
			// Check for if the gender swapping is valid. If invalid, do nothing
			var _new_gender = _map[? "gender"] == GENDERS.M ? GENDERS.F : GENDERS.M;
			if (CanBeGender(_map[? "species"], _new_gender)) {_map[? "gender"] = _new_gender};
			
		}
		
		// Store all unique mons for later
		_existing_mons[_i, 0] = _map[? "species"];
		_existing_mons[_i, 1] = _map[? "gender"];
	}
	
	
	// Determine if we have an encounter
	_rating = clamp(_rating, 0, 100);

	// TEMPORARY - hold Shift while cooking to force a Mew encounter
	var _force_mew = keyboard_check(vk_shift) && !is_undefined(GetCharacterByKey("mew"));

	var _encounter_success = irandom_range(0, 100) <= _rating || _force_mew;
	
	// If the encounter is a success, determine what species
	
	if(_encounter_success)
	{
		var _species_list = [];
		
		// Go over each species and based on points scored, add X times to the species list
		for(var _i_species = 0; _i_species < ds_map_size(_ds_mon_scores); _i_species++)
		{
			var _points = _ds_mon_scores[? global.characters[_i_species].key];
			if(_points == 0) continue;
			
			// For each point, add 'Mon X times
			for(var _x = 0; _x < _points; _x++) array_push(_species_list, global.characters[_i_species].key);
		}
		
		// MODDED: modded characters join the list with the points worked out above
		for(var _m = 0; _m < array_length(_modded_pool); _m++)
		{
			for(var _p = 0; _p < _modded_pool[_m].points; _p++) { array_push(_species_list, _modded_pool[_m].species); }
		}
		
		// Try again on duplicate, scales with how many mon already obtained
		var _retries = 1 + floor(ds_list_size(global.ds_mon) / 2.5);
		var _found_duplicate = true;
		var _gender_valid = false;
		var _species = global.characters[0].key;
		var _gender = GENDERS.M;
		
		
		randomize();
		
		while(_found_duplicate && _retries >= 0)
		{
			// Select a species and gender
			_species = !is_undefined(_guarantied_species) ? 
			_guarantied_species : 
			_species_list[irandom_range(0, array_length(_species_list) - 1)];

			// TEMPORARY - Shift forces Mew
			if(_force_mew) { _species = "mew"; }
			_gender = random_range(0, _male + _female) > _male ? GENDERS.F : GENDERS.M;
			
			_gender_valid = false;
			
			// Check if the gender is valid. If not, swap the gender.
			if (CanBeGender(_species, _gender)){
				_gender_valid = true
			}
			else {
				_gender = (_gender = GENDERS.M) ? GENDERS.F : GENDERS.M;
				
				/*Check again. If still invalid, for now it will simply not
				  allow this mon to be made */
				if (CanBeGender(_species, _gender)){
				_gender_valid = true
				}
			}
				
			
			// Check if this combination exists anywhere in the existing mons
			_found_duplicate = false;

			for(var _i = 0; _i < array_length(_existing_mons); _i++)
			{
				// MODDED: SameSpecies, because a species can be a number or a string
				if(SameSpecies(_existing_mons[_i, 0], _species) && _existing_mons[_i, 1] == _gender)
				{
					_found_duplicate = true;
					break;
				}
			}
			_retries--;
		}
		
		if(!_found_duplicate && _gender_valid) 
		{ 
			// Create the selected mon
			scr_create_mon(_species, _gender);
			global.active_mon = ds_list_find_value(global.ds_mon, ds_list_size(global.ds_mon) - 1);
			global.encounter_imminent = true;
			
			scr_modify_stat(global.active_mon, "affection", _encounter_affection, "add", AFFECTION_LEVEL.MEDIUM);
		}
		else
		{
			global.encounter_imminent = false;
			_encounter_success = false; 
		}
	}
	
	var _fade_time = 10;
	_fade_time += ds_list_size(global.ds_mon) * 0.25;
	_fade_time += (150 / global.game_speed) / global.text_speed;
	
	var _target_room = _encounter_success ? rm_encounter : rm_camp;
	scr_fade_scene(_target_room, 0.5, _fade_time);


	
	// Debug report for checking chances and results
	/*
	show_debug_message("");
	show_debug_message("-- COOKING REPORT -----------------");
	show_debug_message("");
	
	show_debug_message("Ingredients:" + string(_ingredients));
	
	show_debug_message("Rating:" + string(_rating));
	show_debug_message("Arousal Boost:" + string(_arousal));
	show_debug_message("Affection Boost:" + string(_affection));
	show_debug_message("Female Chance:" + string(_female));
	show_debug_message("Male Chance:" + string(_male));
	
	show_debug_message("");
	
	show_debug_message("Encounter Affection:" + string(_encounter_affection));
	show_debug_message("Guarantied Encounter:" + string(_guarantied_species));
	show_debug_message("Swap Genders:" + string(_swap_genders));
	
	show_debug_message("");
	
	show_debug_message(ds_map_size(_ds_mon_scores))
	
	for (var i=0; i < array_length(global.characters); i++)
	{
		var _character = global.characters[i];
		show_debug_message(_character.key + ": " + string(_ds_mon_scores[? _character.key]));
	}

	
	show_debug_message("");
	*/
	
	// MODDED: the score map was never destroyed, so it leaked a little memory on every cook
	ds_map_destroy(_ds_mon_scores);
	
	/*
	show_debug_message("Success? " + string(_encounter_success));
	if(_encounter_success && !is_undefined(global.active_mon))
	{
		var _new_spawned_species = global.active_mon[? "species"];
		show_debug_message("Encounter:" + _new_spawned_species);
	}
	*/
}