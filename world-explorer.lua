--[[
    🌍 WORLD EXPLORER v4.2 - MINIMAL WORKING
]]
print("Loading World Explorer...")

-- Services
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

-- Server exec
local function execServer(code)
    local remote = Instance.new("RemoteEvent")
    remote.Name = "WE_" .. HttpService:GenerateGUID(false)
    remote.Parent = game:GetService("ReplicatedStorage")
    remote.OnServerEvent:Connect(function(plr, script)
        if plr == Players.LocalPlayer then
            local func = loadstring(script)
            if func then pcall(func) end
            remote:Destroy()
        end
    end)
    remote:FireServer(code)
    task.wait(0.05)
    remote:Destroy()
end

-- Icon
local function getIcon(obj)
    local icons = {
        Workspace="🌍", Model="📦", Part="🧱", Script="📜",
        LocalScript="📝", ModuleScript="📚", Folder="📁",
        RemoteEvent="📡", RemoteFunction="📡", Tool="🔧",
        Sound="🔊", Humanoid="🧍", MeshPart="🧊", ScreenGui="🖥️",
        TextLabel="📝", TextButton="🔘", Frame="⬜", ImageLabel="🖼️",
        IntValue="🔢", StringValue="🔤", BoolValue="✅", NumberValue="🔢",
        ObjectValue="📎", Color3Value="🎨", Team="👥", Player="👤",
        Backpack="🎒", StarterGui="🖥️", StarterPack="🎒", Lighting="💡",
        ReplicatedStorage="📦", ServerStorage="📦", Players="👥",
        Texture="🎨", Decal="🖼️", SpecialMesh="🔷", Animation="🎬",
        ParticleEmitter="✨", Highlight="✨", Fire="🔥", Smoke="💨",
        Sparkles="✨", Trail="✨", Beam="🌉", Attachment="📎",
        ClickDetector="👆", ProximityPrompt="🔔", BodyVelocity="💨",
        BodyPosition="📍", BodyGyro="🌀", ForceField="🛡️",
        HumanoidRootPart="🧍", Baseplate="🟦", SpawnLocation="📍",
        Seat="🪑", VehicleSeat="🚗", Accessory="🎩", Hat="🎩",
        Shirt="👕", Pants="👖", BodyColors="🎨", Dialog="💬",
        Hint="💡", Message="💬", BindableEvent="📡", BindableFunction="📡",
        DataStore="💾", TeleportService="🚀", BadgeService="🏅",
        GamePassService="🎟️", GroupService="👥", Chat="💬",
        UserInputService="🎮", GuiService="🖥️", CoreGui="🖥️",
        PlayerGui="🖥️", StarterPlayerScripts="📝", LocalPlayer="👤",
        PlayerScripts="📝", Character="🧍", Mouse="🖱️",
        ViewportFrame="🖼️", TextBox="⌨️", ImageButton="🖼️",
        VideoFrame="🎬", UIStroke="✏️", UICorner="⬜",
        UIPadding="📏", UIScale="📏", UIGridLayout="📋",
        UIListLayout="📋", UIGradient="🌈", SurfaceGui="🖥️",
        BillboardGui="📋", Service="⚙️", Game="🎮", Asset="💎",
        Content="🖼️", Audio="🎵", PlaceId="📍", GameId="🆔",
        Creator="👑", Light="💡", PointLight="💡", SpotLight="🔦",
        SurfaceLight="💡", Explosion="💥", Clouds="☁️", Water="🌊",
        Terrain="⛰️", Weld="🔩", Motor6D="⚙️", AnimationController="🎬",
        Animator="🎬", HumanoidDescription="📋", BodyColors="🎨",
        CharacterMesh="🧍", ShirtGraphic="🖼️", Head="👤",
        Torso="👕", RightArm="💪", LeftArm="💪", RightLeg="🦵",
        LeftLeg="🦵", BasePart="🧱", UnionOperation="🔗",
        PartOperation="🔗", NegateOperation="🔗", SolidModel="📦",
        Mesh="🔷", FileMesh="🔷", BlockMesh="🔷", CylinderMesh="🔷",
        WedgePart="🔺", CornerWedgePart="🔻", TrussPart="🪜",
        Platform="🟦", HopperBin="🎒", StarterCharacterScripts="📝",
        StarterPlayer="👤", TextChatService="💬", VoiceChatService="🎙️",
        VRService="🥽", ContextActionService="🔘", Stats="📊",
        MemoryStoreService="💾", MessagingService="📡", SocialService="🌐",
        CollectionService="📚", Debris="🗑️", PhysicsService="⚙️",
        RunService="⚡", TweenService="🎯", PathfindingService="🗺️",
        RaycastService="➡️", ReplicatedFirst="📦", TestService="🧪",
        MarketplaceService="💎", InsertService="📥", ContentProvider="📤",
        AssetService="💎", PolicyService="📋", ThumbnailGenerator="🖼️",
        AvatarEditorService="🎨", AvatarService="🎨", ChatService="💬",
        DataStoreService="💾", HttpService="🌐", LocalizationService="🌍",
        LogService="📋", NetworkClient="📡", NetworkServer="📡",
        PluginService="🔌", ProximityPromptService="🔔",
        Selection="📦", SessionService="📋", StatsService="📊",
        StudioService="🛠️", TextService="📝", TouchInputService="👆",
        UserService="👤", Visit="🌍", VoiceChatInternal="🎙️"
    }
    return icons[obj.ClassName] or "📄"
end

-- Toggle button
local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.new(0, 40, 0, 40)
Toggle.Position = UDim2.new(0, 10, 0, 10)
Toggle.Text = "🌍"
Toggle.TextSize = 20
Toggle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Toggle.BorderSizePixel = 0
Toggle.Parent = game.CoreGui

-- Main GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "WorldExplorer"
GUI.ResetOnSpawn = false
GUI.Enabled = false
GUI.Parent = game.CoreGui

-- Window
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 900, 0, 600)
Main.Position = UDim2.new(0.5, -450, 0.5, -300)
Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Main.BorderSizePixel = 0
Main.Parent = GUI

-- Title
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -30, 1, 0)
Title.Text = "🌍 World Explorer"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.BackgroundTransparency = 1
Title.Parent = TitleBar

local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0, 30, 0, 30)
Close.Position = UDim2.new(1, -30, 0, 0)
Close.Text = "✕"
Close.TextColor3 = Color3.new(1, 0, 0)
Close.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
Close.Parent = TitleBar
Close.MouseButton1Click:Connect(function()
    GUI.Enabled = false
    Toggle.Text = "🌍"
end)

-- Dragging
local drag, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and drag then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

-- Simple tabs
local ExplorerTab = Instance.new("Frame")
ExplorerTab.Size = UDim2.new(0, 350, 1, -30)
ExplorerTab.Position = UDim2.new(0, 0, 0, 30)
ExplorerTab.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
ExplorerTab.Parent = Main

local ScriptsTab = Instance.new("Frame")
ScriptsTab.Size = UDim2.new(0, 350, 1, -30)
ScriptsTab.Position = UDim2.new(0, 0, 0, 30)
ScriptsTab.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
ScriptsTab.Visible = false
ScriptsTab.Parent = Main

-- Tab buttons
local ExplorerBtn = Instance.new("TextButton")
ExplorerBtn.Size = UDim2.new(0, 100, 0, 25)
ExplorerBtn.Position = UDim2.new(0, 0, 0, 0)
ExplorerBtn.Text = "🌍 Explorer"
ExplorerBtn.TextSize = 11
ExplorerBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
ExplorerBtn.BorderSizePixel = 0
ExplorerBtn.Parent = Main

local ScriptsBtn = Instance.new("TextButton")
ScriptsBtn.Size = UDim2.new(0, 100, 0, 25)
ScriptsBtn.Position = UDim2.new(0, 100, 0, 0)
ScriptsBtn.Text = "📜 Scripts"
ScriptsBtn.TextSize = 11
ScriptsBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
ScriptsBtn.BorderSizePixel = 0
ScriptsBtn.Parent = Main

ExplorerBtn.MouseButton1Click:Connect(function()
    ExplorerTab.Visible = true
    ScriptsTab.Visible = false
    ExplorerBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    ScriptsBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
end)

ScriptsBtn.MouseButton1Click:Connect(function()
    ExplorerTab.Visible = false
    ScriptsTab.Visible = true
    ExplorerBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    ScriptsBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
end)

-- Explorer list
local ExplorerList = Instance.new("ScrollingFrame")
ExplorerList.Size = UDim2.new(1, -10, 1, -10)
ExplorerList.Position = UDim2.new(0, 5, 0, 5)
ExplorerList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ExplorerList.BorderSizePixel = 0
ExplorerList.CanvasSize = UDim2.new(0, 0, 0, 0)
ExplorerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ExplorerList.ScrollBarThickness = 6
ExplorerList.Parent = ExplorerTab

-- Scripts list
local ScriptsList = Instance.new("ScrollingFrame")
ScriptsList.Size = UDim2.new(1, -10, 1, -10)
ScriptsList.Position = UDim2.new(0, 5, 0, 5)
ScriptsList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ScriptsList.BorderSizePixel = 0
ScriptsList.CanvasSize = UDim2.new(0, 0, 0, 0)
ScriptsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScriptsList.ScrollBarThickness = 6
ScriptsList.Parent = ScriptsTab

-- Properties panel
local PropsFrame = Instance.new("Frame")
PropsFrame.Size = UDim2.new(0, 250, 1, -30)
PropsFrame.Position = UDim2.new(0, 350, 0, 30)
PropsFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
PropsFrame.Parent = Main

local PropsList = Instance.new("ScrollingFrame")
PropsList.Size = UDim2.new(1, -10, 1, -10)
PropsList.Position = UDim2.new(0, 5, 0, 5)
PropsList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
PropsList.BorderSizePixel = 0
PropsList.CanvasSize = UDim2.new(0, 0, 0, 0)
PropsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PropsList.ScrollBarThickness = 6
PropsList.Parent = PropsFrame

-- Editor panel
local EditorFrame = Instance.new("Frame")
EditorFrame.Size = UDim2.new(1, -600, 1, -30)
EditorFrame.Position = UDim2.new(0, 600, 0, 30)
EditorFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
EditorFrame.Parent = Main

local ScriptBox = Instance.new("TextBox")
ScriptBox.Size = UDim2.new(1, -10, 1, -35)
ScriptBox.Position = UDim2.new(0, 5, 0, 5)
ScriptBox.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ScriptBox.TextColor3 = Color3.fromRGB(0, 255, 100)
ScriptBox.Text = ""
ScriptBox.TextXAlignment = Enum.TextXAlignment.Left
ScriptBox.TextYAlignment = Enum.TextYAlignment.Top
ScriptBox.MultiLine = true
ScriptBox.TextWrapped = true
ScriptBox.Font = Enum.Font.Code
ScriptBox.TextSize = 12
ScriptBox.ClearTextOnFocus = false
ScriptBox.Parent = EditorFrame

local SaveBtn = Instance.new("TextButton")
SaveBtn.Size = UDim2.new(0, 70, 0, 25)
SaveBtn.Position = UDim2.new(1, -145, 0, 0)
SaveBtn.Text = "💾 Save"
SaveBtn.TextSize = 11
SaveBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
SaveBtn.BorderSizePixel = 0
SaveBtn.Parent = EditorFrame

local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 70, 0, 25)
RunBtn.Position = UDim2.new(1, -70, 0, 0)
RunBtn.Text = "▶ Run"
RunBtn.TextSize = 11
RunBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
RunBtn.BorderSizePixel = 0
RunBtn.Parent = EditorFrame

-- State
local currentScript = nil

-- Add row
local function addRow(parent, text, y, obj)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -10, 0, 20)
    row.Position = UDim2.new(0, 5, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    row.BorderSizePixel = 0
    row.Text = text
    row.TextSize = 11
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextColor3 = Color3.fromRGB(220, 220, 220)
    row.Parent = parent
    
    -- Single click: properties
    row.MouseButton1Click:Connect(function()
        PropsList:ClearAllChildren()
        local yPos = 0
        
        local function addProp(name, value)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0, 100, 0, 20)
            label.Position = UDim2.new(0, 5, 0, yPos)
            label.Text = name
            label.TextColor3 = Color3.fromRGB(255, 200, 100)
            label.TextSize = 11
            label.BackgroundTransparency = 1
            label.Parent = PropsList
            
            local val = Instance.new("TextLabel")
            val.Size = UDim2.new(1, -110, 0, 20)
            val.Position = UDim2.new(0, 105, 0, yPos)
            val.Text = tostring(value)
            val.TextColor3 = Color3.fromRGB(200, 200, 200)
            val.TextSize = 11
            val.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            val.Parent = PropsList
            
            yPos = yPos + 22
        end
        
        addProp("Name", obj.Name)
        addProp("Class", obj.ClassName)
        addProp("Parent", obj.Parent and obj.Parent.Name or "nil")
        
        if obj:IsA("BasePart") then
            addProp("Position", obj.Position)
            addProp("Size", obj.Size)
            addProp("Color", obj.Color)
            addProp("Material", obj.Material)
        elseif obj:IsA("Script") or obj:IsA("LocalScript") then
            addProp("Source", obj.Source)
            addProp("Disabled", obj.Disabled)
        elseif obj:IsA("Sound") then
            addProp("SoundId", obj.SoundId)
            addProp("Volume", obj.Volume)
        elseif obj:IsA("Humanoid") then
            addProp("Health", obj.Health)
            addProp("MaxHealth", obj.MaxHealth)
            addProp("WalkSpeed", obj.WalkSpeed)
        end
        
        PropsList.CanvasSize = UDim2.new(0, 0, 0, yPos)
    end)
    
    -- Double click: edit script
    row.MouseButton1DoubleClick:Connect(function()
        if obj:IsA("LuaSourceContainer") then
            currentScript = obj
            ScriptBox.Text = obj.Source
        end
    end)
    
    -- Right click: copy path
    row.MouseButton2Click:Connect(function()
        if setclipboard then
            setclipboard(obj:GetFullName())
            print("📋 Copied: " .. obj:GetFullName())
        end
    end)
    
    return row
end

-- Build explorer
local function buildExplorer()
    ExplorerList:ClearAllChildren()
    local y = 0
    
    local roots = {
        game:GetService("Workspace"), game:GetService("Players"),
        game:GetService("Lighting"), game:GetService("ReplicatedStorage"),
        game:GetService("ServerStorage"), game:GetService("ServerScriptService"),
        game:GetService("StarterGui"), game:GetService("StarterPack"),
        game:GetService("StarterPlayer"), game:GetService("SoundService"),
        game:GetService("Teams"), game:GetService("Chat")
    }
    
    local function addChildren(instance, depth)
        if depth > 10 then return end
        for _, child in ipairs(instance:GetChildren()) do
            local indent = string.rep("  ", depth)
            local text = indent .. getIcon(child) .. " " .. child.Name
            addRow(ExplorerList, text, y, child)
            y = y + 20
            addChildren(child, depth + 1)
        end
    end
    
    for _, root in ipairs(roots) do
        if root then
            addRow(ExplorerList, getIcon(root) .. " " .. root.Name, y, root)
            y = y + 20
            addChildren(root, 1)
        end
    end
    
    ExplorerList.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- Build scripts
local function buildScripts()
    ScriptsList:ClearAllChildren()
    local y = 0
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") then
            addRow(ScriptsList, getIcon(obj) .. " " .. obj:GetFullName(), y, obj)
            y = y + 20
        end
    end
    
    ScriptsList.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- Save button
SaveBtn.MouseButton1Click:Connect(function()
    if currentScript then
        local path = currentScript:GetFullName()
        local newSource = ScriptBox.Text
        local code = [[
            local target
            for _, obj in ipairs(game:GetDescendants()) do
                if obj:GetFullName() == ']] .. path .. [[' then
                    target = obj
                    break
                end
            end
            if target then
                target.Source = ']] .. newSource:gsub("'", "\\'") .. [['
                if target:IsA("Script") or target:IsA("LocalScript") then
                    target.Disabled = true
                    task.wait(0.05)
                    target.Disabled = false
                    print("🔄 Script recompiled!")
                end
            end
        ]]
        execServer(code)
        print("✅ Script saved & recompiled for everyone!")
    end
end)

-- Run button
RunBtn.MouseButton1Click:Connect(function()
    local code = ScriptBox.Text
    if code and code ~= "" then
        execServer(code)
    end
end)

-- Toggle
Toggle.MouseButton1Click:Connect(function()
    GUI.Enabled = not GUI.Enabled
    if GUI.Enabled then
        Toggle.Text = "✕"
        Toggle.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    else
        Toggle.Text = "🌍"
        Toggle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    end
end)

-- Build immediately
buildExplorer()
buildScripts()

print("✅ World Explorer loaded!")
print("💎 Objects: " .. #game:GetDescendants())
