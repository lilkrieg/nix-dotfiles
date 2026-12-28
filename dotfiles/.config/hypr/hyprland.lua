require("module.autostart")
require("module.decorations")
require("module.binds")
require("module.env")
require("module.monitors")

hl.layer_rule({
	match = {
		namespace = "qsbar",
	},

	blur = true,
	ignore_alpha = 0.2,
})

-- For Noctalia Color templates
require("noctalia").apply_theme()