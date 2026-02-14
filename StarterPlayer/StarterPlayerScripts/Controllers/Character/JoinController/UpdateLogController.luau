--// SERVICES
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// KNIT UTILS
local Knit = require(game.ReplicatedStorage.Knit.Knit)

local UpdateLogController = Knit.CreateController {
	Name = "UpdateLogController",
}

--// GAME VERSION
UpdateLogController.Ver = "V1.01"

--// UPDATE NOTES
local UpdateNotes = {
    "Cool update",
    "blah blah"
}

--// KNIT SERVICES & CONTROLLERS
local JoinController
local JoinService

--// METHODS
function UpdateLogController:KnitStart()
    local Menus = LocalPlayer.PlayerGui:FindFirstChild("Menus")
	local Logs = Menus:FindFirstChild("Group").Logs
    local UpdateInfo = Logs.ScrollingFrame.UpdateInfo
    
    Logs.ScrollingFrame.UpdateTitle.Text = "V1.01 \n JUST AN UPDATE"
    for i, note in UpdateNotes do --bum ahh ai, thers no pairs son
        UpdateInfo.Text = UpdateInfo.Text .. "\n > " .. note
    end
	
end

function UpdateLogController:KnitInit()
	JoinController = Knit.GetController("JoinController")
	JoinService = Knit.GetService("JoinService")
end
return UpdateLogController