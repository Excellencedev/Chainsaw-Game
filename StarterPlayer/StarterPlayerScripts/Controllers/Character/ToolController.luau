--// SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

--// KNIT UTILS
local Knit = require(ReplicatedStorage.Knit.Knit)
local Trove = require(ReplicatedStorage.Knit.Trove)
local Timer = require(ReplicatedStorage.Knit.Timer)
local Input = require(ReplicatedStorage.Knit.Input)

--// SELF
local Controller = Knit.CreateController({
	Name = "ToolController",
})

--// KNIT SERVICES
local JoinService

--// VARIABLE UTILS
local MovesetData = {
	["Denji"] = {
		"Chainsaw Bum",
		Color3.fromRGB(85, 255, 255),
		Color3.fromRGB(0, 170, 255),
		true
	},
}

local XBOXKeys = { "LB", "LT", "RT", "RB", "NIL", "NIL", "NIL", "NIL", "NIL" }
local PSKeys = { "L1", "L2", "R2", "R1", "NIL", "NIL", "NIL", "NIL", "NIL" }
local PCKeys = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
	[Enum.KeyCode.ButtonL1] = 1,
	[Enum.KeyCode.ButtonL2] = 2,
	[Enum.KeyCode.ButtonR2] = 3,
	[Enum.KeyCode.ButtonR1] = 4
}

--// LOCAL VARIABLES
local LocalPlayer : Player = Players.LocalPlayer
local CacheService : {} = {}

--// METHODS
function Controller:GetPromisedService(Service : string)
	local GetService = CacheService[Service]
	
	if CacheService[Service] then return CacheService[Service] end
	
	local PromisedService = Knit.GetService(Service)
	CacheService[Service] = PromisedService
	
	return PromisedService
end

function Controller:UseSetService(data : string, ... : {})
	local Character : Model = LocalPlayer.Character
	
	if not Character then return end
	if not LocalPlayer:GetAttribute("Moveset") then return end
	
	local CharacterService = self:GetPromisedService(`{LocalPlayer:GetAttribute("Moveset")}Service`)
	
	if CharacterService and CharacterService[data] then
		CharacterService[data]:Fire(...)
	end
end

function Controller:ReturnKey(Key : number)
	local Character : Model = LocalPlayer.Character
	
	if not Character then return end
	
	for _, skill in Character.Moveset:GetChildren() do
		if skill:GetAttribute("Key") == Key and skill:GetAttribute("Service") then
			return skill
		end
	end
end

function Controller:UseKey(Key : number, Action : {any})
	local Character : Model = LocalPlayer.Character
	
	if not Character then return end
	
	local Humanoid : Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then return end
	
	local KeyPromise : NumberValue = self:ReturnKey(Key)
	if not KeyPromise or KeyPromise:GetAttribute("OnCooldown") then return end
	
	local SkillService : {any} = self:GetPromisedService(tostring(KeyPromise:GetAttribute("Service")))
	
	if SkillService and SkillService[Action] then
		local InAir : Enum.HumanoidStateType = Humanoid.FloorMaterial == Enum.Material.Air
		local Condition : nil = nil
		local Parameters : nil = nil
		
		if Action == "Activated" then
			SkillService[Action]:Fire(KeyPromise, Parameters)
			
		elseif Action == "Deactivated" then
			local Success = pcall(function()
				local GetController = Knit.GetController(KeyPromise:GetAttribute("Service"):sub(1, -8).."Controller")
				if GetController and GetController.ToolDeactivate then
					Parameters = GetController.ToolDeactivate(Character)
				end
			end)
		
		SkillService[Action]:Fire(KeyPromise, Parameters)
		end
	else
		warn("Service not found")
	end
end

function Controller:KnitStart()
	local InputManager = Trove.new()
	local BasicConnManager = Trove.new()
	
	local MainGui = LocalPlayer.PlayerGui:WaitForChild("Main")
	local UltimateBar = MainGui:FindFirstChild("Ultimate"):FindFirstChild("Bar")
	local UltimateTitle = MainGui.Ultimate.Title
	local MobileControls = LocalPlayer.PlayerGui.Controls.Mobile
	local MovesetFrame = MainGui.Moveset
	
	InputManager:Connect(UserInputService.InputBegan, function(input, gameProcessed)
		if gameProcessed then return end
		if PCKeys[input.KeyCode] then
			self:UseKey(PCKeys[input.KeyCode], "Activated")
		end
	end)
	
	local itemCache = {}
	local function createMovesetItem(ability, movesetFolder)
		if not ability:IsA("NumberValue") then
			return warn("Invalid ability value:", ability.Name)
		end

		if MainGui.Moveset:FindFirstChild(ability.Name) then
			return warn("Moveset item already exists for:", ability.Name)
		end

		if not itemCache[ability] then
			local itemClone = MainGui.Preset.Item:Clone()
			itemClone.Name = ability.Name
			itemClone.ItemName.Text = ability.Name
			itemClone.Parent = MainGui.Moveset
			itemCache[ability] = itemClone

			if ability:GetAttribute("Key") then
				itemClone.LayoutOrder = ability:GetAttribute("Key")
				itemClone.Key.Text = ability:GetAttribute("Key")
				if tonumber(ability:GetAttribute("Key")) <= 4 then
					itemClone.XboxKey.Text = XBOXKeys[ability:GetAttribute("Key")]
					itemClone.PlaystationKey.Text = PSKeys[ability:GetAttribute("Key")]
				else
					itemClone.XboxKey.Text = "N/A"
					itemClone.PlaystationKey.Text = "N/A"
				end

				itemClone.ItemName.MouseButton1Down:Connect(function()
					self:UseKey(tonumber(ability:GetAttribute("Key")), "Activated")
				end)

				itemClone.ItemName.MouseButton1Up:Connect(function()
					self:UseKey(tonumber(ability:GetAttribute("Key")), "Deactivated")
				end)
			end

			if ability:GetAttribute("Tip") then
				itemClone.Tip.Text = ability:GetAttribute("Tip")
				itemClone.Tip.Visible = true
			end

			ability:GetPropertyChangedSignal("Value"):Connect(function()
				local cooldown = itemClone.Cooldown

				local tween = TweenService:Create(cooldown, TweenInfo.new(0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(1, 0, 0, 0) })
				tween:Play()

				itemClone.BackgroundColor3 = Color3.new(1, 1, 1)
				TweenService:Create(itemClone, TweenInfo.new(1), { BackgroundColor3 = Color3.fromRGB(31, 31, 31) }):Play()
			end)

			ability:GetPropertyChangedSignal("Name"):Connect(function()
				itemClone.Name = ability.Name
				itemClone.ItemName.Text = ability:GetAttribute("Tag") or ability.Name

				local cooldown = itemClone.Cooldown

				local tween = TweenService:Create(cooldown, TweenInfo.new(0, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, 0) })
				tween:Play()

				itemClone.BackgroundColor3 = Color3.new(1, 1, 1)
				TweenService:Create(itemClone, TweenInfo.new(1), { BackgroundColor3 = Color3.fromRGB(31, 31, 31) }):Play()
			end)

			ability:GetAttributeChangedSignal("LastUse"):Connect(function()
				local cooldown = itemClone.Cooldown
				local duration = ability.Value
				cooldown.Size = UDim2.new(1, 0, math.clamp(duration / ability.Value, 0, 1), 0)
				if itemClone.Parent and duration > 0 then
					local tween = TweenService:Create(cooldown, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, 0) })
					tween:Play()
					tween.Completed:Connect(function()
						itemClone.BackgroundColor3 = Color3.new(1, 1, 1)
						TweenService:Create(itemClone, TweenInfo.new(1), { BackgroundColor3 = Color3.fromRGB(31, 31, 31) }):Play()
					end)
				elseif itemClone.Parent and duration <= 0 then
					itemClone.BackgroundColor3 = Color3.new(1, 1, 1)
					TweenService:Create(itemClone, TweenInfo.new(1), { BackgroundColor3 = Color3.fromRGB(31, 31, 31) }):Play()
				end
			end)
		end
	end

	local function updateUltimate(character)
		local moveset = LocalPlayer:GetAttribute("Moveset")
		if MovesetData[moveset] then
			UltimateTitle.Visible = true
			UltimateBar.Visible = true
			UltimateTitle.Text = MovesetData[moveset][1]
			UltimateBar.Fill.BackgroundColor3 = MovesetData[moveset][2]
			UltimateBar.Fill.UIGradient.Color = ColorSequence.new(MovesetData[moveset][3], Color3.new(1, 1, 1))
			UltimateBar.Parent.Special.Fill.BackgroundColor3 = MovesetData[moveset][2]
			UltimateBar.Parent.Special.Fill.UIGradient.Color = UltimateBar.Fill.UIGradient.Color
			for _, descendant in UltimateBar.Ready:GetDescendants() do
				if descendant:IsA("UIStroke") then
					descendant.Enabled = MovesetData[moveset][4]
				else
					descendant.TextTransparency = MovesetData[moveset][4] and 0 or 1
				end
			end
		else
			UltimateTitle.Visible = false
			UltimateBar.Visible = false
		end
	end
	
	local function onCharacterLoaded(character)
		for _, moveItem in MainGui.Moveset:GetChildren() do
			if moveItem:IsA("Frame") then
				moveItem:Destroy()
			end
		end

		character:GetAttributeChangedSignal("Moveset"):Connect(function()
			updateUltimate(character)
		end)

		updateUltimate(character)

		local movesetFolder = character:WaitForChild("Moveset")
		if #movesetFolder:GetChildren() > 0 then
			for _, ability in movesetFolder:GetChildren() do
				createMovesetItem(ability, movesetFolder)
			end
		end
		
		BasicConnManager:Connect(movesetFolder.ChildAdded, function(ability)
			createMovesetItem(ability, movesetFolder)
		end)
		
		BasicConnManager:Connect(movesetFolder.Destroying, function()
			itemCache = {}
		end)
		
		for _, ability in movesetFolder:GetChildren() do
			if ability:IsA("NumberValue") then
				ability.Destroying:Connect(function()
					itemCache[ability] = nil
				end)
			end
		end
	end
	
	if LocalPlayer.Character then
		onCharacterLoaded(LocalPlayer.Character)
	end
	
	BasicConnManager:Connect(LocalPlayer.CharacterAdded, function(Character : Model)
		onCharacterLoaded(Character)
	end)
end

function Controller:KnitInit()
	JoinService = Knit.GetService("JoinService")
end

return Controller