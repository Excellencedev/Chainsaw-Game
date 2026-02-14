local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local Knit = require(ReplicatedStorage.Knit.Knit)
local SettingsService

local SettingsController = Knit.CreateController({
    Name = "SettingsController",
})

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Helper functions for creating options
local function CreateToggleOption(optionModule, parentContainer)
    local optionData = require(optionModule)
    local presetFolder = PlayerGui:FindFirstChild("Preset")
    local optionFrame = presetFolder and presetFolder:FindFirstChild("Option")
    if not optionFrame then
        warn("Missing Option preset in PlayerGui.Preset")
        return
    end
    
    local item = optionFrame:Clone()
    item.Option.Text = optionModule.Name
    item.Name = optionModule.Name
    item.Description.Text = optionData.Desc or ""
    item.Parent = parentContainer
    item.LayoutOrder = optionData.SortOrder or 0

    local attributeName = optionData.Val or optionModule.Name
    
    local function UpdateToggleUI()
        local currentValue = LocalPlayer:GetAttribute(attributeName)
        if currentValue == nil then
            currentValue = false
            LocalPlayer:SetAttribute(attributeName, false)
        end

        local toggleFrame = item:FindFirstChild("Toggle")
        if toggleFrame then
            if currentValue then
                toggleFrame.BackgroundColor3 = Color3.fromRGB(85, 255, 0)
                toggleFrame.Side.BackgroundColor3 = Color3.fromRGB(169, 255, 189)
                toggleFrame.Side.Position = UDim2.new(0, 0, 0, 0)
            else
                toggleFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                toggleFrame.Side.BackgroundColor3 = Color3.fromRGB(85, 0, 0)
                toggleFrame.Side.Position = UDim2.new(0.5, 0, 0, 0)
            end
        end

        if optionData.Callback then
            local success, err = pcall(optionData.Callback, currentValue)
            if not success then warn(`Error in callback for {optionModule.Name}: {err}`) end
        end
    end

    local sideBtn = item.Toggle:FindFirstChild("Side")
    if sideBtn then
        sideBtn.MouseButton1Down:Connect(function()
            local currentValue = LocalPlayer:GetAttribute(attributeName)
            SettingsService.Setting:Fire(attributeName, not currentValue)
        end)
    end

    LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(UpdateToggleUI)
    UpdateToggleUI()
end

local function CreateTextInputOption(optionModule, parentContainer)
    local optionData = require(optionModule)
    local presetFolder = PlayerGui:FindFirstChild("Preset")
    local optionFrame = presetFolder and presetFolder:FindFirstChild("OptionString")
    if not optionFrame then
        warn("Missing OptionString preset in PlayerGui.Preset")
        return
    end

    local item = optionFrame:Clone()
    item.Option.Text = optionModule.Name
    item.Name = optionModule.Name
    item.Description.Text = optionData.Desc or ""
    item.Parent = parentContainer
    item.LayoutOrder = optionData.SortOrder or 0

    local attributeName = optionData.Val or optionModule.Name
    local savedValue = LocalPlayer:GetAttribute(attributeName)
    item.TextBox.Text = tostring(savedValue or "")

    item.TextBox.FocusLost:Connect(function()
        local inputText = item.TextBox.Text
        if tonumber(inputText) then
            inputText = tonumber(inputText)
        end
        SettingsService.Setting:Fire(attributeName, inputText)
    end)
end

local function CreateVolumeSliderOption(optionModule, parentContainer)
    local optionData = require(optionModule)
    local presetFolder = PlayerGui:FindFirstChild("Preset")
    local optionFrame = presetFolder and presetFolder:FindFirstChild("OptionValue")
    if not optionFrame then
        warn("Missing OptionValue preset in PlayerGui.Preset")
        return
    end

    local item = optionFrame:Clone()
    item.Option.Text = optionModule.Name
    item.Name = optionModule.Name
    item.Description.Text = optionData.Desc or ""
    item.Parent = parentContainer
    item.LayoutOrder = optionData.SortOrder or 0

    local attributeName = optionData.Val or optionModule.Name
    local Mouse = LocalPlayer:GetMouse()

    local function updateSlider(value)
        item.TextBox.Text = string.format("%.1f", value)
        local bar = item:FindFirstChild("Bar")
        if bar and bar:FindFirstChild("BarClip") then
            bar.BarClip.Size = UDim2.new(value / 2, 0, 1, 0)
            if bar.BarClip:FindFirstChild("Bar") then
                bar.BarClip.Bar.Size = UDim2.new(value > 0 and 2/value or 0, 0, 1, 0)
            end
        end
        
        local soundCategory = optionData.Alt or optionModule.Name
        local sound = SoundService:FindFirstChild(soundCategory)
        if sound then sound.Volume = value end
    end

    local currentVolume = LocalPlayer:GetAttribute(attributeName) or 0.5
    updateSlider(currentVolume)

    item.TextBox.FocusLost:Connect(function()
        local val = tonumber(item.TextBox.Text) or 0.5
        val = math.clamp(val, 0, 2)
        SettingsService.Setting:Fire(attributeName, val)
    end)

    if item:FindFirstChild("Bar") then
        item.Bar.MouseButton1Down:Connect(function()
            local connection
            connection = RunService.RenderStepped:Connect(function()
                local relX = math.clamp((Mouse.X - item.Bar.AbsolutePosition.X) / item.Bar.AbsoluteSize.X, 0, 1)
                local val = math.floor(relX * 20) / 10
                updateSlider(val)
            end)

            local releaseConn
            releaseConn = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    connection:Disconnect()
                    releaseConn:Disconnect()
                    SettingsService.Setting:Fire(attributeName, tonumber(item.TextBox.Text))
                end
            end)
        end)
    end

    LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
        updateSlider(LocalPlayer:GetAttribute(attributeName) or 0.5)
    end)
end

local function CreateButtonOption(optionModule, parentContainer)
    local optionData = require(optionModule)
    local presetFolder = PlayerGui:FindFirstChild("Preset")
    local optionFrame = presetFolder and presetFolder:FindFirstChild("OptionButton")
    if not optionFrame then
        warn("Missing OptionButton preset in PlayerGui.Preset")
        return
    end

    local item = optionFrame:Clone()
    item.Option.Text = optionModule.Name
    item.Name = optionModule.Name
    item.TextButton.Text = optionData.BtnText or optionModule.Name
    item.Description.Text = optionData.Desc or ""
    item.Parent = parentContainer
    item.LayoutOrder = optionData.SortOrder or 0

    item.TextButton.MouseButton1Down:Connect(function()
        if optionData.Callback then
            optionData.Callback()
        end
    end)
end

function SettingsController:KnitStart()
    local Menus = PlayerGui:WaitForChild("Menus")
    local Group = Menus:WaitForChild("Group")
    local SettingsFrame = Group:WaitForChild("Settings")
    
    -- Category switching
    local MainFrame = SettingsFrame:FindFirstChild("Settings")
    local Categories = MainFrame and MainFrame:FindFirstChild("Categories")
    local Items = MainFrame and MainFrame:FindFirstChild("Items")
    
    if Categories and Items then
        for _, btn in ipairs(Categories:GetChildren()) do
            if btn:IsA("GuiButton") then
                btn.MouseButton1Down:Connect(function()
                    for _, otherBtn in ipairs(Categories:GetChildren()) do
                        if otherBtn:IsA("GuiButton") then
                            local sel = otherBtn:FindFirstChild("Select")
                            if sel then sel.Visible = (otherBtn == btn) end
                        end
                    end
                    
                    for _, container in ipairs(Items:GetChildren()) do
                        if container:IsA("GuiObject") then
                            container.Visible = (container.Name == btn.Name)
                        end
                    end
                end)
            end
        end
    end

    -- Load Modular Settings
    -- Path: game.ReplicatedStorage.Package.modules.settings
    local settingsRoot = ReplicatedStorage:FindFirstChild("Package")
    if settingsRoot then settingsRoot = settingsRoot:FindFirstChild("modules") end
    if settingsRoot then settingsRoot = settingsRoot:FindFirstChild("settings") end
    
    if settingsRoot then
        local count = 0
        for _, categoryFolder in ipairs(settingsRoot:GetChildren()) do
            local itemContainer = Items and Items:FindFirstChild(categoryFolder.Name)
            if itemContainer then
                for _, settingModule in ipairs(categoryFolder:GetChildren()) do
                    if settingModule:IsA("ModuleScript") then
                        local success, settingData = pcall(require, settingModule)
                        if success then
                            count += 1
                            if settingData.Btn == 1 then
                                CreateToggleOption(settingModule, itemContainer)
                            elseif settingData.Btn == 2 then
                                CreateTextInputOption(settingModule, itemContainer)
                            elseif settingData.Btn == 3 then
                                CreateVolumeSliderOption(settingModule, itemContainer)
                            elseif settingData.Btn == 4 then
                                CreateButtonOption(settingModule, itemContainer)
                            end
                        end
                    end
                end
            end
        end
        print(`[SettingsController] Loaded {count} modular settings.`)
    end
    
    SettingsFrame:SetAttribute("Loaded", true)
end

function SettingsController:KnitInit()
    SettingsService = Knit.GetService("SettingsService")
end

return SettingsController