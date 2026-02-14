--// SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// KNIT UTILS
local Knit = require(ReplicatedStorage.Knit.Knit)
local Trove = require(ReplicatedStorage.Knit.Trove)
local Timer = require(ReplicatedStorage.Knit.Timer)
local Input = require(ReplicatedStorage.Knit.Input)

--// SELF
local Controller = Knit.CreateController({
	Name = "JoinController",
})

--// KNIT SERVICES
local JoinService

--// VARIABLE UTILS
local Icon = require(ReplicatedStorage.Package.Modules.Icon)

--// LOCAL VARIABLES
local LocalPlayer = Players.LocalPlayer

--// UI VARIABLES
local Logs = LocalPlayer.PlayerGui:WaitForChild("Menus"):WaitForChild("Group").Logs
local Settings = LocalPlayer.PlayerGui:WaitForChild("Menus"):WaitForChild("Group").Settings

--// METHODS

--// FULL MOVESET CHARACTER ICONS
function Controller:CreateIcon(Self : {}, label : string, imageId : number, characterName : string)
	local icon = Icon.new()
	if imageId then
		icon:setImage(imageId)
	end
	icon:setLabel(label)
	icon:bindEvent("selected", function(selectedIcon)
		selectedIcon:deselect()
		JoinService.Change:Fire(characterName)
	end)

	return icon
end

--// BASE MOVESET CHARACTER ICONS
function Controller:CreateIconBase(Self : {}, label : string, imageId : number, characterName : string)
	local icon = Icon.new()
	if imageId then
		icon:setImage(imageId)
	end
	icon:setLabel(label)
	icon:modifyTheme({ "IconLabel", "TextColor3", Color3.fromRGB(152, 152, 152) })
	icon:bindEvent("selected", function(selectedIcon)
		selectedIcon:deselect()
		JoinService.Change:Fire(characterName)
	end)

	return icon
end

function Controller:CashIcon()
	local Cash : number = LocalPlayer:GetAttribute("Cash") or 0

	if Cash > 9999999 then
		Cash = "inf"
	end

    local shopIcon = Icon.new() -- 74324115918046
    shopIcon:setImage("rbxassetid://74324115918046") --9405933217
	shopIcon:setLabel("$" .. tostring(Cash))
	LocalPlayer:GetAttributeChangedSignal("Cash"):Connect(function()
		Cash = LocalPlayer:GetAttribute("Cash") or 0
		if Cash > 9999999 then
			Cash = "inf"
		end
		shopIcon:setLabel("$" .. tostring(Cash))
	end)

	shopIcon:bindEvent("selected", function()
	end)
	shopIcon:bindEvent("deselected", function()
	end)

	return shopIcon
end

function Controller:CharacterIcon()
    local characterIcon = Icon.new()-- 
    characterIcon:setImage("rbxassetid://7992557358")  --7992557358
	characterIcon:setLabel("Characters")
	characterIcon:setEnabled(false)
	characterIcon:setDropdown({
		self:CreateIcon(self, "Blonde Dood", nil, "Denji"),
		self:CreateIcon(self, "testing dood", nil, "looser"),
	})
	return characterIcon
end

function Controller:SettingsIcon()
	Settings.Visible = false
    local settingIcon = Icon.new()--  our icon
    settingIcon:setImage("rbxassetid://5480743826") --5480743826
	settingIcon:bindEvent("selected", function(icon : {})
		Settings.Visible = true
    end)
    settingIcon:bindEvent("deselected", function(icon : {})
        Settings.Visible = false
    end)
	return settingIcon
end

function Controller:LogsIcon()
    Logs.Visible = false
	local LogsIcon = Icon.new():align("Right")
	LogsIcon:setImage("rbxassetid://11214451393")
	LogsIcon:bindEvent("selected", function(icon : {})
		Logs.Visible = true
    end)
    LogsIcon:bindEvent("deselected", function(icon : {})
        Logs.Visible = false
    end)
	return LogsIcon
end

function Controller:KnitStart()
	self:CharacterIcon()
	self:CashIcon()
	self:SettingsIcon()
	self:LogsIcon()
end

function Controller:KnitInit()
	JoinService = Knit.GetService("JoinService")
end

return Controller