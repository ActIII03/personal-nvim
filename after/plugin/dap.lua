-- Debugging (nvim-dap): Python via debugpy. https://github.com/mfussenegger/nvim-dap
local dap = require("dap")

local function activate_virtualenv()
	local cwd = vim.fn.getcwd()
	local activate_script = cwd
		.. ((vim.fn.executable(cwd .. "/venv/bin/python") == 1) and "/venv/bin/activate" or "/.venv/bin/activate")
	local python_executable = vim.fn.trim(vim.fn.system("which python")) -- Get the path to the Python executable

	-- Attempt to source the virtualenv activation script and modify sys.path in one command
	vim.fn.system(
		"bash -c 'source "
			.. activate_script
			.. ' && python -c "import sys; sys.path.append(\\"'
			.. cwd
			.. '/tests\\")"\''
	)

	print("Activated venv with Python executable at: " .. python_executable)
	return python_executable -- Return the path for further use if needed
end

dap.adapters.python = {
	type = "executable",
	command = "python", -- Consider dynamically determining this path based on the active virtualenv
	args = { "-m", "debugpy.adapter" },
}

-- Configuration for Python debugging
-- doc -> :h dap-launch-json
dap.configurations.python = {
	{
		-- This configuration is for debugging Python unittests
		type = "python",
		request = "launch",
		name = "Python: Unittest Discovery",
		id = "1",
		description = "unittest",
		module = "unittest", -- Specify the module to run
		args = { "discover", "-s", "${workspaceFolder}/tests", "-p", "test_*.py" },
		-- Use pythonPath to dynamically set the Python interpreter if needed
		pythonPath = function()
			-- Assumes activate_virtualenv returns the path to the Python executable in the virtual environment
			return activate_virtualenv()
		end,
		cwd = "${workspaceFolder}", -- Ensure the working directory is set to your project root
		stopOnEntry = false,
		console = "integratedTerminal",
	},
}

-- DAP key mappings
local map = function(lhs, fn, desc)
	vim.keymap.set("n", lhs, fn, { silent = true, desc = desc })
end
map("<leader>du", dap.continue, "debug: start / continue")
map("<leader>do", dap.step_over, "debug: step over")
map("<leader>di", dap.step_into, "debug: step into")
map("<leader>df", dap.step_out, "debug: step out")
map("<leader>tb", dap.toggle_breakpoint, "debug: toggle breakpoint")
map("<leader>db", dap.set_breakpoint, "debug: set breakpoint")
map("<leader>lp", function()
	dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, "debug: log point")
map("<leader>dr", dap.repl.open, "debug: open REPL")
map("<leader>dl", dap.run_last, "debug: run last")
