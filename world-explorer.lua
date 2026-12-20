--[[
    🌍 WORLD EXPLORER v5.0 - DELTA OPTIMIZED
    Tested for Delta Executor
]]

-- Simple print to verify execution
print("✅ World Explorer v5.0 loading...")

-- Wait for game to load
task.wait(1)

-- Services
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Simple icon function
local function getIcon(obj)
    local class = obj.ClassName
    if class == "Workspace" then return "🌍"
    elseif class == "Model" then return "📦"
    elseif class == "Part" then return "🧱"
    elseif class == "Script" then return "📜"
    elseif class == "LocalScript" then return "📝"
    elseif class == "ModuleScript" then return "📚"
    elseif class == "Folder" then return "📁"
    elseif class == "RemoteEvent" then return "📡"
    elseif class == "RemoteFunction" then return "📡"
    elseif class == "Tool" then return "🔧"
    elseif class == "Sound" then return "🔊"
    elseif class == "Humanoid" then return "🧍"
    elseif class == "ScreenGui" then return "🖥️"
    elseif class == "TextLabel" then return "📝"
    elseif class == "TextButton" then return "🔘"
    elseif class == "Frame" then return "⬜"
    elseif class == "ImageLabel" then return "🖼️"
    elseif class == "IntValue" then return "🔢"
    elseif class == "StringValue" then return "🔤"
    elseif class == "BoolValue" then return "✅"
    elseif class == "NumberValue" then return "🔢"
    elseif class == "ObjectValue" then return "📎"
    elseif class == "Team" then return "👥"
    elseif class == "Player" then return "👤"
    elseif class == "Backpack" then return "🎒"
    elseif class == "StarterGui" then return "🖥️"
    elseif class == "StarterPack" then return "🎒"
    elseif class == "Lighting" then return "💡"
    elseif class == "ReplicatedStorage" then return "📦"
    elseif class == "ServerStorage" then return "📦"
    elseif class == "Players" then return "👥"
    elseif class == "Texture" then return "🎨"
    elseif class == "Decal" then return "🖼️"
    elseif class == "SpecialMesh" then return "🔷"
    elseif class == "Animation" then return "🎬"
    elseif class == "ParticleEmitter" then return "✨"
    elseif class == "Highlight" then return "✨"
    elseif class == "Fire" then return "🔥"
    elseif class == "Smoke" then return "💨"
    elseif class == "Sparkles" then return "✨"
    elseif class == "Trail" then return "✨"
    elseif class == "Beam" then return "🌉"
    elseif class == "Attachment" then return "📎"
    elseif class == "ClickDetector" then return "👆"
    elseif class == "ProximityPrompt" then return "🔔"
    elseif class == "BodyVelocity" then return "💨"
    elseif class == "BodyPosition" then return "📍"
    elseif class == "BodyGyro" then return "🌀"
    elseif class == "ForceField" then return "🛡️"
    elseif class == "HumanoidRootPart" then return "🧍"
    elseif class == "Baseplate" then return "🟦"
    elseif class == "SpawnLocation" then return "📍"
    elseif class == "Seat" then return "🪑"
    elseif class == "VehicleSeat" then return "🚗"
    elseif class == "Accessory" then return "🎩"
    elseif class == "Hat" then return "🎩"
    elseif class == "Shirt" then return "👕"
    elseif class == "Pants" then return "👖"
    elseif class == "BodyColors" then return "🎨"
    elseif class == "Dialog" then return "💬"
    elseif class == "Hint" then return "💡"
    elseif class == "Message" then return "💬"
    elseif class == "BindableEvent" then return "📡"
    elseif class == "BindableFunction" then return "📡"
    elseif class == "DataStore" then return "💾"
    elseif class == "TeleportService" then return "🚀"
    elseif class == "BadgeService" then return "🏅"
    elseif class == "GamePassService" then return "🎟️"
    elseif class == "GroupService" then return "👥"
    elseif class == "Chat" then return "💬"
    elseif class == "UserInputService" then return "🎮"
    elseif class == "GuiService" then return "🖥️"
    elseif class == "CoreGui" then return "🖥️"
    elseif class == "PlayerGui" then return "🖥️"
    elseif class == "StarterPlayerScripts" then return "📝"
    elseif class == "LocalPlayer" then return "👤"
    elseif class == "PlayerScripts" then return "📝"
    elseif class == "Character" then return "🧍"
    elseif class == "Mouse" then return "🖱️"
    elseif class == "ViewportFrame" then return "🖼️"
    elseif class == "TextBox" then return "⌨️"
    elseif class == "ImageButton" then return "🖼️"
    elseif class == "VideoFrame" then return "🎬"
    elseif class == "UIStroke" then return "✏️"
    elseif class == "UICorner" then return "⬜"
    elseif class == "UIPadding" then return "📏"
    elseif class == "UIScale" then return "📏"
    elseif class == "UIGridLayout" then return "📋"
    elseif class == "UIListLayout" then return "📋"
    elseif class == "UIGradient" then return "🌈"
    elseif class == "SurfaceGui" then return "🖥️"
    elseif class == "BillboardGui" then return "📋"
    elseif class == "Service" then return "⚙️"
    elseif class == "Game" then return "🎮"
    elseif class == "Asset" then return "💎"
    elseif class == "Content" then return "🖼️"
    elseif class == "Audio" then return "🎵"
    elseif class == "PlaceId" then return "📍"
    elseif class == "GameId" then return "🆔"
    elseif class == "Creator" then return "👑"
    elseif class == "Light" then return "💡"
    elseif class == "PointLight" then return "💡"
    elseif class == "SpotLight" then return "🔦"
    elseif class == "SurfaceLight" then return "💡"
    elseif class == "Explosion" then return "💥"
    elseif class == "Clouds" then return "☁️"
    elseif class == "Water" then return "🌊"
    elseif class == "Terrain" then return "⛰️"
    elseif class == "Weld" then return "🔩"
    elseif class == "Motor6D" then return "⚙️"
    elseif class == "AnimationController" then return "🎬"
    elseif class == "Animator" then return "🎬"
    elseif class == "HumanoidDescription" then return "📋"
    elseif class == "CharacterMesh" then return "🧍"
    elseif class == "ShirtGraphic" then return "🖼️"
    elseif class == "Head" then return "👤"
    elseif class == "Torso" then return "👕"
    elseif class == "RightArm" then return "💪"
    elseif class == "LeftArm" then return "💪"
    elseif class == "RightLeg" then return "🦵"
    elseif class == "LeftLeg" then return "🦵"
    elseif class == "BasePart" then return "🧱"
    elseif class == "UnionOperation" then return "🔗"
    elseif class == "PartOperation" then return "🔗"
    elseif class == "NegateOperation" then return "🔗"
    elseif class == "SolidModel" then return "📦"
    elseif class == "Mesh" then return "🔷"
    elseif class == "FileMesh" then return "🔷"
    elseif class == "BlockMesh" then return "🔷"
    elseif class == "CylinderMesh" then return "🔷"
    elseif class == "WedgePart" then return "🔺"
    elseif class == "CornerWedgePart" then return "🔻"
    elseif class == "TrussPart" then return "🪜"
    elseif class == "Platform" then return "🟦"
    elseif class == "HopperBin" then return "🎒"
    elseif class == "StarterCharacterScripts" then return "📝"
    elseif class == "StarterPlayer" then return "👤"
    elseif class == "TextChatService" then return "💬"
    elseif class == "VoiceChatService" then return "🎙️"
    elseif class == "VRService" then return "🥽"
    elseif class == "ContextActionService" then return "🔘"
    elseif class == "Stats" then return "📊"
    elseif class == "MemoryStoreService" then return "💾"
    elseif class == "MessagingService" then return "📡"
    elseif class == "SocialService" then return "🌐"
    elseif class == "CollectionService" then return "📚"
    elseif class == "Debris" then return "🗑️"
    elseif class == "PhysicsService" then return "⚙️"
    elseif class == "RunService" then return "⚡"
    elseif class == "TweenService" then return "🎯"
    elseif class == "PathfindingService" then return "🗺️"
    elseif class == "RaycastService" then return "➡️"
    elseif class == "ReplicatedFirst" then return "📦"
    elseif class == "TestService" then return "🧪"
    elseif class == "MarketplaceService" then return "💎"
    elseif class == "InsertService" then return "📥"
    elseif class == "ContentProvider" then return "📤"
    elseif class == "AssetService" then return "💎"
    elseif class == "PolicyService" then return "📋"
    elseif class == "ThumbnailGenerator" then return "🖼️"
    elseif class == "AvatarEditorService" then return "🎨"
    elseif class == "AvatarService" then return "🎨"
    elseif class == "ChatService" then return "💬"
    elseif class == "DataStoreService" then return "💾"
    elseif class == "HttpService" then return "🌐"
    elseif class == "LocalizationService" then return "🌍"
    elseif class == "LogService" then return "📋"
    elseif class == "NetworkClient" then return "📡"
    elseif class == "NetworkServer" then return "📡"
    elseif class == "PluginService" then return "🔌"
    elseif class == "ProximityPromptService" then return "🔔"
    elseif class == "Selection" then return "📦"
    elseif class == "SessionService" then return "📋"
    elseif class == "StatsService" then return "📊"
    elseif class == "StudioService" then return "🛠️"
    elseif class == "TextService" then return "📝"
    elseif class == "TouchInputService" then return "👆"
    elseif class == "UserService" then return "👤"
    elseif class == "Visit" then return "🌍"
    elseif class == "VoiceChatInternal" then return "🎙️"
    else return "📄"
    end
end

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WorldExplorer"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Main frame
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 800, 0, 500)
Main.Position = UDim2.new(0.5, -400, 0.5, -250)
Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "🌍 World Explorer v5.0"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Title.Parent = Main

-- Explorer list
local ExplorerList = Instance.new("ScrollingFrame")
ExplorerList.Size = UDim2.new(0, 350, 1, -30)
ExplorerList.Position = UDim2.new(0, 0, 0, 30)
ExplorerList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ExplorerList.BorderSizePixel = 0
ExplorerList.CanvasSize = UDim2.new(0, 0, 0, 0)
ExplorerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ExplorerList.ScrollBarThickness = 6
ExplorerList.Parent = Main

-- Properties list
local PropsList = Instance.new("ScrollingFrame")
PropsList.Size = UDim2.new(0, 200, 1, -30)
PropsList.Position = UDim2.new(0, 350, 0, 30)
PropsList.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
PropsList.BorderSizePixel = 0
PropsList.CanvasSize = UDim2.new(0, 0, 0, 0)
PropsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PropsList.ScrollBarThickness = 6
PropsList.Parent = Main

-- Script editor
local ScriptBox = Instance.new("TextBox")
ScriptBox.Size = UDim2.new(0, 250, 1, -30)
ScriptBox.Position = UDim2.new(0, 550, 0, 30)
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
ScriptBox.Parent = Main

-- Add row function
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
    
    row.MouseButton1Click:Connect(function()
        PropsList:ClearAllChildren()
        local yPos = 0
        
        local function addProp(name, value)
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0, 80, 0, 20)
            label.Position = UDim2.new(0, 5, 0, yPos)
            label.Text = name
            label.TextColor3 = Color3.fromRGB(255, 200, 100)
            label.TextSize = 10
            label.BackgroundTransparency = 1
            label.Parent = PropsList
            
            local val = Instance.new("TextLabel")
            val.Size = UDim2.new(1, -90, 0, 20)
            val.Position = UDim2.new(0, 85, 0, yPos)
            val.Text = tostring(value)
            val.TextColor3 = Color3.fromRGB(200, 200, 200)
            val.TextSize = 10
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
    
    -- Double click to edit script
    row.MouseButton1DoubleClick:Connect(function()
        if obj:IsA("LuaSourceContainer") then
            ScriptBox.Text = obj.Source
        end
    end)
    
    -- Right click to copy path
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

-- Build immediately
buildExplorer()

print("✅ World Explorer v5.0 loaded!")
print("💎 Objects: " .. #game:GetDescendants())
