
/// @description Creation

// Own Box Variables
sprite = spr_choicebox_default;
padding = 20;

var screen_width = display_get_gui_width();
var screen_height = display_get_gui_height();

width = screen_width - (padding * 2);
height = screen_height - (padding * 2);

x = padding;
y = padding;

depth = -2;

// State Variables
selected = false;
last_selected = false;
option_id = 0;

// Text Variables
font = fnt_default;
text_height = string_height("M");
text_height_adjustment = 16;

text_color = c_black;
text_color_selected = c_white;

padding_x = 12;
padding_y = 6 - text_height_adjustment;

text_max_width = width - (2 * padding_x);

text = "";

can_close = false;
timer = 10;

global.game_state = GAME_STATE.LOCKED;