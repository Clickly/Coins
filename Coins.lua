local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer

local FILE_NAME = "SavedCoins.json"

local SavedData = {}

if isfile(FILE_NAME) then
	local success, result = pcall(function()
		return HttpService:JSONDecode(readfile(FILE_NAME))
	end)

	if success and type(result) == "table" then
		SavedData = result
	end
end

if SavedData[LP.Name] == nil then
	SavedData[LP.Name] = 0
end

local function saveFile()
	writefile(FILE_NAME, HttpService:JSONEncode(SavedData))
end

local function formatNumber(num)
	return tostring(num):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function createDisplay(amount)
	local char = LP.Character or LP.CharacterAdded:Wait()
	local head = char:WaitForChild("Head",10)

	if not head then
		return
	end

	local old = head:FindFirstChild("CoinDisplay")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "CoinDisplay"
	gui.Size = UDim2.new(0,200,0,50)
	gui.StudsOffset = Vector3.new(0,3,0)
	gui.AlwaysOnTop = true
	gui.Parent = head

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.TextScaled = true
	text.Font = Enum.Font.GothamBold
	text.TextStrokeTransparency = 0
	text.TextColor3 = Color3.fromRGB(255,255,0)
	text.Text = "Coins : "..formatNumber(amount)
	text.Parent = gui
end

local function updateCoins()
	local leaderstats = LP:FindFirstChild("leaderstats")

	if leaderstats then
		local coin = leaderstats:FindFirstChild("Coins")

		if coin and tonumber(coin.Value) then
			local value = tonumber(coin.Value)

			if value ~= SavedData[LP.Name] then
				SavedData[LP.Name] = value
				saveFile()
			end
		end
	end

	createDisplay(SavedData[LP.Name] or 0)
end

LP.CharacterAdded:Connect(function()
	task.wait(2)
	updateCoins()
end)

while true do
	pcall(updateCoins)
	task.wait(2)
end
