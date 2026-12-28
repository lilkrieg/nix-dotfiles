-- ThinkPad T14 Gen 3: panel interno eDP-1.
-- Hyprland usa el modo preferido del panel (1920x1200 o 2880x1800) y escala 1.
-- En el panel 2.8K OLED cambiar scale a 2.
hl.monitor({
	output = "eDP-1",
	mode = "preferred",
	position = "auto",
	scale = 1,
})

-- Las salidas externas (HDMI-A-1 / DP-1 / USB-C) se configuran solas al
-- conectarlas. Si querés fijar una, descomentá y ajustá, por ejemplo:
-- hl.monitor({
-- 	output = "HDMI-A-1",
-- 	mode = "preferred",
-- 	position = "auto",
-- 	scale = 1,
-- })

-- Workspaces: sin reglas fijas a un monitor, Hyprland los reparte y recuerda
-- según las pantallas conectadas (útil con la tapa cerrada y monitor externo).
-- Si querés fijarlos al panel interno:
-- for i = 1, 10 do
-- 	hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", persistent = true })
-- end

local suppressMaximizeRule = hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})

hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = false,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
