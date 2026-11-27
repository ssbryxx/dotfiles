local M = {}

function M.dispatch(action)
	return "hyprctl eval 'hl.dispatch(hl.dsp.global(\"quickshell:" .. action .. "\"))'"
end

M.lock = M.dispatch("lockscreen")
M.cc = M.dispatch("controlcenter")
M.wallpaper = M.dispatch("wallpaper")
M.launcher = M.dispatch("launcher")
M.gaming = M.dispatch("gaming")

return M
