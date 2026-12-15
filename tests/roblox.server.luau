--!strict

-- Runs the tests when the test place is started. Build it with
-- `rojo build test.project.json -o test.rbxl`, open it in Studio and press Run.

local ServerScriptService = game:GetService("ServerScriptService")

local run = require(ServerScriptService:WaitForChild("tests"):WaitForChild("roblox")) :: any

local start = os.clock()
local passed, failures = run()

for _, failure in failures do
	warn(`FAIL {failure}`)
end
print(
	string.format("ink tests: %d passed, %d failed, %.1f s", passed, #failures, os.clock() - start)
)
