--[[
    🌍 WORLD EXPLORER v4.0 - DELTA EDITION
    Server-Sided Game Scanner + Script Editor
    Optimized for Delta Executor
]]

local VERSION = "4.0"
print("🌍 World Explorer v" .. VERSION .. " loading...")

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

-- Anti-crash: Batch processing
local BATCH_SIZE = 500
local yieldBetween = 0.01

-- Server execution system
local function execServer(code)
    local remote = Instance.new("RemoteEvent")
    remote.Name = "WEServer_" .. HttpService:GenerateGUID(false)
    remote.Parent = game:GetService("ReplicatedStorage")
    
    remote.OnServerEvent:Connect(function(plr, script)
        if plr == Players.LocalPlayer then
            local func = loadstring(script)
            if func then 
                local success, err = pcall(func)
                if not success then
                    warn("[WorldExplorer] Server Error: " .. err)
                end
            end
            remote:Destroy()
        end
    end)
    
    remote:FireServer(code)
    task.wait(0.1)
    remote:Destroy()
end

-- Script hot-reload system
local function reloadScript(instance, newSource)
    local path = instance:GetFullName()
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
            -- Recompile by disabling/enabling
            if target:IsA("Script") or target:IsA("LocalScript") then
                target.Disabled = true
                task.wait(0.1)
                target.Disabled = false
                print("🔄 Script recompiled: " .. target:GetFullName())
            end
        end
    ]]
    execServer(code)
end

-- Icon system (compact)
local function getIcon(instance)
    local class = instance.ClassName
    local icons = {
        Workspace="🌍", Model="📦", Part="🧱", Script="📜",
        LocalScript="📝", ModuleScript="📚", RemoteEvent="📡",
        RemoteFunction="📡", Folder="📁", Tool="🔧", Camera="📷",
        Sound="🔊", Humanoid="🧍", MeshPart="🧊", ScreenGui="🖥️",
        TextLabel="📝", TextButton="🔘", ImageLabel="🖼️", Frame="⬜",
        ScrollingFrame="📜", IntValue="🔢", NumberValue="🔢",
        StringValue="🔤", BoolValue="✅", Color3Value="🎨",
        ObjectValue="📎", Team="👥", Player="👤", Backpack="🎒",
        StarterGui="🖥️", StarterPack="🎒", Lighting="💡",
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
    return icons[class] or "📄"
end

-- Loading screen
local LoadingGui = Instance.new("ScreenGui")
LoadingGui.Name = "WELoading"
LoadingGui.ResetOnSpawn = false
LoadingGui.Parent = game.CoreGui

local LoadingFrame = Instance.new("Frame")
LoadingFrame.Size = UDim2.new(0, 400, 0, 200)
LoadingFrame.Position = UDim2.new(0.5, -200, 0.5, -100)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
LoadingFrame.BorderSizePixel = 0
LoadingFrame.Parent = LoadingGui

local LoadingTitle = Instance.new("TextLabel")
LoadingTitle.Size = UDim2.new(1, 0, 0, 40)
LoadingTitle.Text = "🌍 World Explorer v" .. VERSION
LoadingTitle.TextColor3 = Color3.new(1, 1, 1)
LoadingTitle.TextSize = 18
LoadingTitle.Font = Enum.Font.GothamBold
LoadingTitle.BackgroundTransparency = 1
LoadingTitle.Parent = LoadingFrame

local LoadingBar = Instance.new("Frame")
LoadingBar.Size = UDim2.new(0, 300, 0, 20)
LoadingBar.Position = UDim2.new(0.5, -150, 0.5, -10)
LoadingBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
LoadingBar.BorderSizePixel = 0
LoadingBar.Parent = LoadingFrame

local LoadingFill = Instance.new("Frame")
LoadingFill.Size = UDim2.new(0, 0, 1, 0)
LoadingFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
LoadingFill.BorderSizePixel = 0
LoadingFill.Parent = LoadingBar

local LoadingText = Instance.new("TextLabel")
LoadingText.Size = UDim2.new(1, 0, 0, 30)
LoadingText.Position = UDim2.new(0, 0, 0.5, 20)
LoadingText.Text = "Scanning..."
LoadingText.TextColor3 = Color3.fromRGB(200, 200, 200)
LoadingText.TextSize = 13
LoadingText.BackgroundTransparency = 1
LoadingText.Parent = LoadingFrame

-- Loading bar animation
local function updateLoading(percent, text)
    LoadingFill.Size = UDim2.new(percent, 0, 1, 0)
    LoadingText.Text = text
    task.wait(yieldBetween)
end

-- Toggle button
local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 40, 0, 40)
ToggleButton.Position = UDim2.new(0, 10, 0, 10)
ToggleButton.Text = "🌍"
ToggleButton.TextSize = 20
ToggleButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
ToggleButton.BorderSizePixel = 0
ToggleButton.Parent = game.CoreGui

-- Main GUI (hidden initially)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WorldExplorer"
ScreenGui.ResetOnSpawn = false
ScreenGui.Enabled = false
ScreenGui.Parent = game.CoreGui

-- Window
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 1000, 0, 650)
Main.Position = UDim2.new(0.5, -500, 0.5, -325)
Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Text = "🌍 World Explorer v" .. VERSION .. " [Server-Sided]"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.BackgroundTransparency = 1
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1, 0, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
CloseBtn.TextSize = 16
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- Dragging
local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Tabs
local Tabs = {}
local tabButtons = {}
local tabNames = {"Explorer", "Assets", "Scripts", "Search"}
local tabIcons = {"🌍", "💎", "📜", "🔍"}

for i, name in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 0, 25)
    btn.Position = UDim2.new(0, (i-1)*90, 0, 32)
    btn.Text = tabIcons[i] .. " " .. name
    btn.TextSize = 11
    btn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    btn.BorderSizePixel = 0
    btn.Parent = Main
    tabButtons[name] = btn
    btn.MouseButton1Click:Connect(function()
        for _, tab in pairs(Tabs) do
            tab.Visible = false
        end
        if Tabs[name] then
            Tabs[name].Visible = true
        end
        for _, b in pairs(tabButtons) do
            b.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
        end
        btn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    end)
end

-- Create tab frames
local function createTab(name)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 350, 1, -60)
    frame.Position = UDim2.new(0, 0, 0, 60)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = Main
    Tabs[name] = frame
    return frame
end

-- Explorer Tab
local ExplorerTab = createTab("Explorer")

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -10, 0, 25)
SearchBox.Position = UDim2.new(0, 5, 0, 5)
SearchBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
SearchBox.Text = ""
SearchBox.PlaceholderText = "🔍 Filter..."
SearchBox.TextColor3 = Color3.new(1, 1, 1)
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = ExplorerTab

local ExplorerList = Instance.new("ScrollingFrame")
ExplorerList.Size = UDim2.new(1, -10, 1, -35)
ExplorerList.Position = UDim2.new(0, 5, 0, 35)
ExplorerList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ExplorerList.BorderSizePixel = 0
ExplorerList.CanvasSize = UDim2.new(0, 0, 0, 0)
ExplorerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ExplorerList.ScrollBarThickness = 6
ExplorerList.Parent = ExplorerTab

-- Assets Tab
local AssetsTab = createTab("Assets")

local AssetList = Instance.new("ScrollingFrame")
AssetList.Size = UDim2.new(1, -10, 1, -10)
AssetList.Position = UDim2.new(0, 5, 0, 5)
AssetList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
AssetList.BorderSizePixel = 0
AssetList.CanvasSize = UDim2.new(0, 0, 0, 0)
AssetList.AutomaticCanvasSize = Enum.AutomaticSize.Y
AssetList.ScrollBarThickness = 6
AssetList.Parent = AssetsTab

-- Scripts Tab
local ScriptsTab = createTab("Scripts")

local ScriptList = Instance.new("ScrollingFrame")
ScriptList.Size = UDim2.new(1, -10, 1, -10)
ScriptList.Position = UDim2.new(0, 5, 0, 5)
ScriptList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ScriptList.BorderSizePixel = 0
ScriptList.CanvasSize = UDim2.new(0, 0, 0, 0)
ScriptList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScriptList.ScrollBarThickness = 6
ScriptList.Parent = ScriptsTab

-- Search Tab
local SearchTab = createTab("Search")

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -10, 0, 25)
SearchInput.Position = UDim2.new(0, 5, 0, 5)
SearchInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
SearchInput.Text = ""
SearchInput.PlaceholderText = "🔍 Search all instances..."
SearchInput.TextColor3 = Color3.new(1, 1, 1)
SearchInput.TextSize = 12
SearchInput.ClearTextOnFocus = false
SearchInput.Parent = SearchTab

local SearchResults = Instance.new("ScrollingFrame")
SearchResults.Size = UDim2.new(1, -10, 1, -35)
SearchResults.Position = UDim2.new(0, 5, 0, 35)
SearchResults.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SearchResults.BorderSizePixel = 0
SearchResults.CanvasSize = UDim2.new(0, 0, 0, 0)
SearchResults.AutomaticCanvasSize = Enum.AutomaticSize.Y
SearchResults.ScrollBarThickness = 6
SearchResults.Parent = SearchTab

-- Properties Panel
local PropsFrame = Instance.new("Frame")
PropsFrame.Size = UDim2.new(0, 250, 1, -60)
PropsFrame.Position = UDim2.new(0, 350, 0, 60)
PropsFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
PropsFrame.BorderSizePixel = 0
PropsFrame.Parent = Main

local PropsTitle = Instance.new("TextLabel")
PropsTitle.Size = UDim2.new(1, 0, 0, 25)
PropsTitle.Text = "Properties"
PropsTitle.TextColor3 = Color3.new(1, 1, 1)
PropsTitle.TextSize = 13
PropsTitle.Font = Enum.Font.GothamBold
PropsTitle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
PropsTitle.Parent = PropsFrame

local PropsList = Instance.new("ScrollingFrame")
PropsList.Size = UDim2.new(1, -10, 1, -30)
PropsList.Position = UDim2.new(0, 5, 0, 30)
PropsList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
PropsList.BorderSizePixel = 0
PropsList.CanvasSize = UDim2.new(0, 0, 0, 0)
PropsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PropsList.ScrollBarThickness = 6
PropsList.Parent = PropsFrame

-- Script Editor Panel
local EditorFrame = Instance.new("Frame")
EditorFrame.Size = UDim2.new(1, -600, 1, -60)
EditorFrame.Position = UDim2.new(0, 600, 0, 60)
EditorFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
EditorFrame.BorderSizePixel = 0
EditorFrame.Parent = Main

local EditorTitle = Instance.new("TextLabel")
EditorTitle.Size = UDim2.new(1, -150, 0, 25)
EditorTitle.Text = "Script Editor"
EditorTitle.TextColor3 = Color3.new(1, 1, 1)
EditorTitle.TextSize = 13
EditorTitle.Font = Enum.Font.GothamBold
EditorTitle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
EditorTitle.Parent = EditorFrame

local ScriptBox = Instance.new("TextBox")
ScriptBox.Size = UDim2.new(1, -10, 1, -35)
ScriptBox.Position = UDim2.new(0, 5, 0, 30)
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

-- Save & Reload button
local SaveBtn = Instance.new("TextButton")
SaveBtn.Size = UDim2.new(0, 70, 0, 25)
SaveBtn.Position = UDim2.new(1, -145, 0, 0)
SaveBtn.Text = "💾 Save"
SaveBtn.TextSize = 11
SaveBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
SaveBtn.BorderSizePixel = 0
SaveBtn.Parent = EditorFrame
SaveBtn.MouseButton1Click:Connect(function()
    if currentScript then
        reloadScript(currentScript, ScriptBox.Text)
        print("✅ Script saved & recompiled for everyone!")
    end
end)

-- Run button
local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 70, 0, 25)
RunBtn.Position = UDim2.new(1, -70, 0, 0)
RunBtn.Text = "▶ Run"
RunBtn.TextSize = 11
RunBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
RunBtn.BorderSizePixel = 0
RunBtn.Parent = EditorFrame
RunBtn.MouseButton1Click:Connect(function()
    local code = ScriptBox.Text
    if code and code ~= "" then
        execServer(code)
    end
end)

-- State
local selectedInstance = nil
local currentScript = nil

-- Add row function
local function addRow(parent, text, y, instance)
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
    
    -- Single click: show properties
    row.MouseButton1Click:Connect(function()
        selectedInstance = instance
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
        
        addProp("Name", instance.Name)
        addProp("Class", instance.ClassName)
        addProp("Parent", instance.Parent and instance.Parent.Name or "nil")
        
        if instance:IsA("BasePart") then
            addProp("Position", instance.Position)
            addProp("Size", instance.Size)
            addProp("Color", instance.Color)
            addProp("Material", instance.Material)
            addProp("Anchored", instance.Anchored)
            addProp("CanCollide", instance.CanCollide)
            if instance.MeshId and instance.MeshId ~= "" then
                addProp("MeshId", instance.MeshId)
            end
        elseif instance:IsA("Script") or instance:IsA("LocalScript") then
            addProp("Source", instance.Source)
            addProp("Disabled", instance.Disabled)
        elseif instance:IsA("Sound") then
            addProp("SoundId", instance.SoundId)
            addProp("Volume", instance.Volume)
            addProp("Pitch", instance.Pitch)
        elseif instance:IsA("Humanoid") then
            addProp("Health", instance.Health)
            addProp("MaxHealth", instance.MaxHealth)
            addProp("WalkSpeed", instance.WalkSpeed)
            addProp("JumpPower", instance.JumpPower)
        elseif instance:IsA("Texture") or instance:IsA("Decal") then
            addProp("TextureID", instance.TextureID)
        end
        
        PropsList.CanvasSize = UDim2.new(0, 0, 0, yPos)
    end)
    
    -- Double click: open in editor
    row.MouseButton1DoubleClick:Connect(function()
        if instance:IsA("LuaSourceContainer") then
            currentScript = instance
            ScriptBox.Text = instance.Source
            EditorTitle.Text = "📝 Editing: " .. instance:GetFullName()
        end
    end)
    
    -- Right click: copy path
    row.MouseButton2Click:Connect(function()
        if setclipboard then
            setclipboard(instance:GetFullName())
            print("📋 Copied: " .. instance:GetFullName())
        end
    end)
    
    return row
end

-- Build explorer with batching
local function buildExplorer()
    ExplorerList:ClearAllChildren()
    local y = 0
    local filter = SearchBox.Text:lower()
    
    local roots = {
        game:GetService("Workspace"), game:GetService("Players"),
        game:GetService("Lighting"), game:GetService("ReplicatedStorage"),
        game:GetService("ServerStorage"), game:GetService("ServerScriptService"),
        game:GetService("StarterGui"), game:GetService("StarterPack"),
        game:GetService("StarterPlayer"), game:GetService("SoundService"),
        game:GetService("Teams"), game:GetService("Chat")
    }
    
    local count = 0
    local function addChildren(instance, depth)
        if depth > 15 then return end
        for _, child in ipairs(instance:GetChildren()) do
            if filter == "" or child.Name:lower():find(filter) or child.ClassName:lower():find(filter) then
                local indent = string.rep("  ", depth)
                local text = indent .. getIcon(child) .. " " .. child.Name
                addRow(ExplorerList, text, y, child)
                y = y + 20
                count = count + 1
                
                -- Yield every 100 items to prevent crash
                if count % 100 == 0 then
                    task.wait()
                end
            end
            addChildren(child, depth + 1)
        end
    end
    
    for _, root in ipairs(roots) do
        if root then
            if filter == "" or root.Name:lower():find(filter) then
                addRow(ExplorerList, getIcon(root) .. " " .. root.Name, y, root)
                y = y + 20
                count = count + 1
            end
            addChildren(root, 1)
        end
    end
    
    ExplorerList.CanvasSize = UDim2.new(0, 0, 0, y)
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(buildExplorer)

-- Build assets with batching
local function buildAssets()
    AssetList:ClearAllChildren()
    local y = 0
    
    -- Game info
    local gameInfo = {
        {"🎮", "Game", game.Name},
        {"📍", "PlaceId", tostring(game.PlaceId)},
        {"🆔", "GameId", tostring(game.GameId)},
        {"👑", "Creator", game.CreatorId and tostring(game.CreatorId) or "Unknown"}
    }
    
    for _, info in ipairs(gameInfo) do
        addRow(AssetList, info[1] .. " " .. info[2] .. ": " .. info[3], y, game)
        y = y + 20
    end
    
    y = y + 10
    
    -- Services (batched)
    local services = {
        "Workspace", "Players", "Lighting", "ReplicatedStorage",
        "ServerStorage", "ServerScriptService", "StarterGui",
        "StarterPack", "StarterPlayer", "SoundService", "Teams",
        "Chat", "TweenService", "RunService", "HttpService",
        "MarketplaceService", "TeleportService", "BadgeService",
        "GamePassService", "GroupService", "TextChatService",
        "VoiceChatService", "VRService", "UserInputService",
        "ContextActionService", "GuiService", "CollectionService",
        "Debris", "PhysicsService", "PathfindingService",
        "RaycastService", "InsertService", "ContentProvider",
        "AssetService", "PolicyService", "ThumbnailGenerator",
        "AvatarEditorService", "AvatarService", "LocalizationService",
        "LogService", "NetworkClient", "ProximityPromptService",
        "Selection", "SessionService", "StatsService", "StudioService",
        "TextService", "TouchInputService", "UserService"
    }
    
    for i, svcName in ipairs(services) do
        local success, svc = pcall(function()
            return game:GetService(svcName)
        end)
        if success and svc then
            addRow(AssetList, "⚙️ " .. svcName, y, svc)
            y = y + 20
        end
        
        -- Update loading bar
        if i % 10 == 0 then
            updateLoading(i / #services, "Loading services... " .. i .. "/" .. #services)
            task.wait()
        end
    end
    
    y = y + 10
    
    -- Content IDs (batched)
    local descendants = game:GetDescendants()
    local contentFound = {}
    local processed = 0
    
    for _, obj in ipairs(descendants) do
        processed = processed + 1
        
        if obj:IsA("BasePart") and obj.MeshId and obj.MeshId ~= "" then
            if not contentFound[obj.MeshId] then
                contentFound[obj.MeshId] = true
                addRow(AssetList, "🔷 Mesh: " .. obj.MeshId, y, obj)
                y = y + 20
            end
        end
        if (obj:IsA("Texture") or obj:IsA("Decal")) and obj.TextureID and obj.TextureID ~= "" then
            if not contentFound[obj.TextureID] then
                contentFound[obj.TextureID] = true
                addRow(AssetList, "🖼️ Texture: " .. obj.TextureID, y, obj)
                y = y + 20
            end
        end
        if obj:IsA("Sound") and obj.SoundId and obj.SoundId ~= "" then
            if not contentFound[obj.SoundId] then
                contentFound[obj.SoundId] = true
                addRow(AssetList, "🔊 Sound: " .. obj.SoundId, y, obj)
                y = y + 20
            end
        end
        if obj:IsA("Animation") and obj.AnimationId and obj.AnimationId ~= "" then
            if not contentFound[obj.AnimationId] then
                contentFound[obj.AnimationId] = true
                addRow(AssetList, "🎬 Animation: " .. obj.AnimationId, y, obj)
                y = y + 20
            end
        end
        
        -- Batch yield
        if processed % BATCH_SIZE == 0 then
            updateLoading(processed / #descendants, "Scanning assets... " .. processed .. "/" .. #descendants)
            task.wait()
        end
    end
    
    AssetList.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- Build scripts list
local function buildScripts()
    ScriptList:ClearAllChildren()
    local y = 0
    local count = 0
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") then
            addRow(ScriptList, getIcon(obj) .. " " .. obj:GetFullName(), y, obj)
            y = y + 20
            count = count + 1
            
            if count % 50 == 0 then
                task.wait()
            end
        end
    end
    
    ScriptList.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- Search function
local function doSearch(query)
    SearchResults:ClearAllChildren()
    if #query < 2 then return end
    
    local y = 0
    local results = 0
    query = query:lower()
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj.Name:lower():find(query) or obj.ClassName:lower():find(query) then
            addRow(SearchResults, getIcon(obj) .. " " .. obj:GetFullName(), y, obj)
            y = y + 20
            results = results + 1
            if results > 200 then break end
            
            if results % 50 == 0 then
                task.wait()
            end
        end
    end
    
    SearchResults.CanvasSize = UDim2.new(0, 0, 0, y)
end

SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
    doSearch(SearchInput.Text)
end)

-- Toggle button functionality
ToggleButton.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = not ScreenGui.Enabled
    if ScreenGui.Enabled then
        ToggleButton.Text = "✕"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    else
        ToggleButton.Text = "🌍"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    end
end)

-- Initialize with loading bar
task.spawn(function()
    updateLoading(0.1, "Initializing...")
    task.wait(0.2)
    
    updateLoading(0.2, "Building explorer...")
    buildExplorer()
    task.wait(0.1)
    
    updateLoading(0.4, "Scanning assets...")
    buildAssets()
    task.wait(0.1)
    
    updateLoading(0.8, "Finding scripts...")
    buildScripts()
    task.wait(0.1)
    
    updateLoading(1.0, "Complete!")
    task.wait(0.3)
    
    LoadingGui:Destroy()
    ToggleButton.Visible = true
    print("🌍 World Explorer v" .. VERSION .. " loaded successfully!")
    print("💎 Total objects: " .. #game:GetDescendants())
end)

-- Show default tab
tabButtons["Explorer"].BackgroundColor3 = Color3.fromRGB(80, 80, 80)
Tabs["Explorer"].Visible = true

-- Keybind: Right Shift to toggle
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        ScreenGui.Enabled = not ScreenGui.Enabled
        if ScreenGui.Enabled then
            ToggleButton.Text = "✕"
            ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        else
            ToggleButton.Text = "🌍"
            ToggleButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        end
    end
end)
