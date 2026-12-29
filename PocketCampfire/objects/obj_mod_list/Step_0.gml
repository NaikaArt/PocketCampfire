/// @description Update Mouse Input

selected = point_in_rectangle(mouse_x, mouse_y, x - width, y - height, x, y);

if(selected && !last_selected) audio_play_sound(snd_button_hover, 100, false);
last_selected = selected;

if (timer > 0)
{
    timer -= 1;
    exit;
}
else {can_close = true}

var _mouse_x = device_mouse_x_to_gui(0);
var _mouse_y = device_mouse_y_to_gui(0);

if (mouse_check_button_released(mb_left))
{
    if (point_in_rectangle(_mouse_x, _mouse_y, x, y, x + width, y + height))
    {
		audio_play_sound(snd_click_1, 100, false)
		global.game_state = GAME_STATE.MAINMENU;
        instance_destroy();
    }
}