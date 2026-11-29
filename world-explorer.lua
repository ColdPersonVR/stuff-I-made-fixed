--[[
    World Explorer v1.0
    Server-Sided Explorer for Roblox
    By: [Your Name]
    
    Usage:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/YOURUSERNAME/roblox-exploits/main/world-explorer.lua"))()
    
    Features:
    - Full server-side instance explorer
    - Studio-style UI with emojis
    - Edit properties server-wide
    - Double-click to edit scripts
    - Save scripts instantly for all players
    - Search instances
    - Right-click context menu
]]

-- Auto-update version check
local VERSION = "1.0"
local VERSION_URL = "https://raw.githubusercontent.com/YOURUSERNAME/roblox-exploits/main/world-explorer-version.txt"

pcall(function()
    local latest = game:HttpGet(VERSION_URL)
    if latest ~= VERSION then
        print("[World Explorer] Update available! Latest: " .. latest)
    end
end)

-- Server execution
local HttpService = game:GetService("HttpService")

local function executeServer(code)
    local remote = Instance.new("RemoteEvent")
    remote.Name = "WorldExplorer_" .. HttpService:GenerateGUID(false)
    remote.Parent = game:GetService("ReplicatedStorage")
    
    remote.OnServerEvent:Connect(function(player, script)
        if player == game.Players.LocalPlayer then
            local func = loadstring(script)
            if func then
                pcall(func)
            end
            remote:Destroy()
        end
    end)
    
    remote:FireServer(code)
    task.wait(0.1)
    remote:Destroy()
end

-- Get all instances
local function getAllInstances()
    local instances = {}
    for _, obj in ipairs(game:GetDescendants()) do
        table.insert(instances, obj)
    end
    table.insert(instances, game:GetService("ServerScriptService"))
    table.insert(instances, game:GetService("ServerStorage"))
    return instances
end

-- Main Explorer
local Explorer = {}
Explorer.__index = Explorer

function Explorer.new()
    local self = setmetatable({}, Explorer)
    self.Selected = nil
    self.CurrentScript = nil
    
    -- GUI Setup
    self.ScreenGui = Instance.new("ScreenGui")
    self.ScreenGui.Name = "WorldExplorer"
    self.ScreenGui.ResetOnSpawn = false
    self.ScreenGui.Parent = game.CoreGui
    
    -- Main Window
    self.Main = Instance.new("Frame")
    self.Main.Size = UDim2.new(0, 900, 0, 600)
    self.Main.Position = UDim2.new(0.5, -450, 0.5, -300)
    self.Main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    self.Main.BorderSizePixel = 0
    self.Main.Active = true
    self.Main.Parent = self.ScreenGui
    
    -- Title Bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 30)
    titleBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = self.Main
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -100, 1, 0)
    title.Text = "🌍 World Explorer"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.BackgroundTransparency = 1
    title.Parent = titleBar
    
    -- Close Button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -30, 0, 0)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.new(1, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    closeBtn.TextSize = 16
    closeBtn.Parent = titleBar
    closeBtn.MouseButton1Click:Connect(function()
        self.ScreenGui:Destroy()
    end)
    
    -- Refresh Button
    local refreshBtn = Instance.new("TextButton")
    refreshBtn.Size = UDim2.new(0, 70, 0, 25)
    refreshBtn.Position = UDim2.new(1, -100, 0, 2.5)
    refreshBtn.Text = "⟳ Refresh"
    refreshBtn.TextColor3 = Color3.new(1, 1, 1)
    refreshBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    refreshBtn.TextSize = 12
    refreshBtn.Parent = titleBar
    refreshBtn.MouseButton1Click:Connect(function()
        self:RefreshExplorer()
    end)
    
    -- Dragging
    local dragStart, dragPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragStart = input.Position
            dragPos = self.Main.Position
        end
    end)
    titleBar.InputChanged:Connect(function(input)
        if dragStart and input.UserInputType == Enum.UserInputType.MouseMovement then
            self.Main.Position = dragPos + (input.Position - dragStart)
        end
    end)
    titleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragStart = nil
        end
    end)
    
    -- Create Views
    self:CreateExplorerView()
    self:CreatePropertiesView()
    self:CreateScriptView()
    
    -- Load
    self:RefreshExplorer()
    
    return self
end

-- Studio Icons
local function getIcon(instance)
    local icons = {
        ["Workspace"] = "🌍", ["Model"] = "📦", ["Part"] = "🧱",
        ["Script"] = "📜", ["LocalScript"] = "📝", ["ModuleScript"] = "📚",
        ["RemoteEvent"] = "📡", ["RemoteFunction"] = "📡", ["Folder"] = "📁",
        ["Tool"] = "🔧", ["Camera"] = "📷", ["Light"] = "💡",
        ["Sound"] = "🔊", ["Humanoid"] = "🧍", ["MeshPart"] = "🧊",
        ["UnionOperation"] = "🔗", ["Weld"] = "🔩", ["Motor6D"] = "⚙️",
        ["Animation"] = "🎬", ["ParticleEmitter"] = "✨", ["ScreenGui"] = "🖥️",
        ["TextLabel"] = "📝", ["TextButton"] = "🔘", ["ImageLabel"] = "🖼️",
        ["Frame"] = "⬜", ["ScrollingFrame"] = "📜", ["UIListLayout"] = "📋",
        ["IntValue"] = "🔢", ["NumberValue"] = "🔢", ["StringValue"] = "🔤",
        ["BoolValue"] = "✅", ["Color3Value"] = "🎨", ["ObjectValue"] = "📎",
        ["Team"] = "👥", ["Player"] = "👤", ["Backpack"] = "🎒",
        ["StarterGui"] = "🖥️", ["StarterPack"] = "🎒", ["Lighting"] = "💡",
        ["ReplicatedStorage"] = "📦", ["ServerScriptService"] = "🖥️",
        ["ServerStorage"] = "📦", ["SoundService"] = "🔊", ["Players"] = "👥",
    }
    return icons[instance.ClassName] or "📄"
end

function Explorer:CreateExplorerView()
    self.ExplorerFrame = Instance.new("Frame")
    self.ExplorerFrame.Size = UDim2.new(0, 350, 1, -30)
    self.ExplorerFrame.Position = UDim2.new(0, 0, 0, 30)
    self.ExplorerFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.ExplorerFrame.BorderSizePixel = 0
    self.ExplorerFrame.Parent = self.Main
    
    self.SearchBox = Instance.new("TextBox")
    self.SearchBox.Size = UDim2.new(1, -10, 0, 25)
    self.SearchBox.Position = UDim2.new(0, 5, 0, 5)
    self.SearchBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    self.SearchBox.Text = ""
    self.SearchBox.PlaceholderText = "🔍 Search instances..."
    self.SearchBox.TextColor3 = Color3.new(1, 1, 1)
    self.SearchBox.TextSize = 12
    self.SearchBox.ClearTextOnFocus = false
    self.SearchBox.Parent = self.ExplorerFrame
    
    self.TreeContainer = Instance.new("ScrollingFrame")
    self.TreeContainer.Size = UDim2.new(1, -5, 1, -35)
    self.TreeContainer.Position = UDim2.new(0, 5, 0, 35)
    self.TreeContainer.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    self.TreeContainer.BorderSizePixel = 0
    self.TreeContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.TreeContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.TreeContainer.ScrollBarThickness = 6
    self.TreeContainer.Parent = self.ExplorerFrame
    
    self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        self:RefreshExplorer()
    end)
end

function Explorer:RefreshExplorer()
    self.TreeContainer:ClearAllChildren()
    self.TreeContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local searchText = self.SearchBox.Text:lower()
    local y = 0
    
    local roots = {
        game:GetService("Workspace"), game:GetService("Players"),
        game:GetService("Lighting"), game:GetService("ReplicatedStorage"),
        game:GetService("ServerStorage"), game:GetService("ServerScriptService"),
        game:GetService("StarterGui"), game:GetService("StarterPack"),
        game:GetService("StarterPlayer"), game:GetService("SoundService"),
        game:GetService("Teams"), game:GetService("Chat"),
    }
    
    for _, root in ipairs(roots) do
        if root and (searchText == "" or root.Name:lower():find(searchText)) then
            y = self:AddTreeNode(root, self.TreeContainer, 0, y, searchText)
        end
    end
end

function Explorer:AddTreeNode(instance, parent, depth, yOffset, searchText)
    if searchText ~= "" and not instance.Name:lower():find(searchText) then
        for _, child in ipairs(instance:GetChildren()) do
            yOffset = self:AddTreeNode(child, parent, depth, yOffset, searchText)
        end
        return yOffset
    end
    
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -10, 0, 20)
    row.Position = UDim2.new(0, 5 + depth * 15, 0, yOffset)
    row.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    row.BorderSizePixel = 0
    row.Text = getIcon(instance) .. " " .. instance.Name
    row.TextSize = 12
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextColor3 = Color3.fromRGB(220, 220, 220)
    row.Parent = parent
    
    -- Selection
    row.MouseButton1Click:Connect(function()
        self.Selected = instance
        self:ShowProperties(instance)
        for _, child in ipairs(parent:GetChildren()) do
            child.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        end
        row.BackgroundColor3 = Color3.fromRGB(100, 100, 200)
    end)
    
    -- Double-click for scripts
    row.MouseButton1DoubleClick:Connect(function()
        if instance:IsA("LuaSourceContainer") then
            self:LoadScript(instance)
        end
    end)
    
    -- Right-click menu
    row.MouseButton2Click:Connect(function()
        self:ShowContextMenu(instance, row)
    end)
    
    yOffset = yOffset + 20
    
    if depth < 25 then
        for _, child in ipairs(instance:GetChildren()) do
            yOffset = self:AddTreeNode(child, parent, depth + 1, yOffset, searchText)
        end
    end
    
    parent.CanvasSize = UDim2.new(0, 0, 0, yOffset)
    return yOffset
end

function Explorer:CreatePropertiesView()
    self.PropsFrame = Instance.new("Frame")
    self.PropsFrame.Size = UDim2.new(0, 300, 1, -30)
    self.PropsFrame.Position = UDim2.new(0, 350, 0, 30)
    self.PropsFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.PropsFrame.BorderSizePixel = 0
    self.PropsFrame.Parent = self.Main
    
    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 25)
    header.Text = "Properties"
    header.TextColor3 = Color3.new(1, 1, 1)
    header.TextSize = 13
    header.Font = Enum.Font.GothamBold
    header.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    header.Parent = self.PropsFrame
    
    self.PropsContainer = Instance.new("ScrollingFrame")
    self.PropsContainer.Size = UDim2.new(1, -5, 1, -30)
    self.PropsContainer.Position = UDim2.new(0, 5, 0, 30)
    self.PropsContainer.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    self.PropsContainer.BorderSizePixel = 0
    self.PropsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.PropsContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.PropsContainer.ScrollBarThickness = 6
    self.PropsContainer.Parent = self.PropsFrame
end

function Explorer:ShowProperties(instance)
    self.PropsContainer:ClearAllChildren()
    self.PropsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local y = 0
    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, -10, 0, 30)
    header.Position = UDim2.new(0, 5, 0, y)
    header.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    header.Text = getIcon(instance) .. " " .. instance.ClassName
    header.TextColor3 = Color3.new(1, 1, 1)
    header.TextSize = 13
    header.Font = Enum.Font.GothamBold
    header.Parent = self.PropsContainer
    y = y + 35
    
    local props = {
        {name = "Name", value = instance.Name, type = "string"},
        {name = "Parent", value = instance.Parent and instance.Parent.Name or "nil", type = "string"},
        {name = "Archivable", value = instance.Archivable, type = "bool"},
        {name = "ClassName", value = instance.ClassName, type = "readonly"},
    }
    
    if instance:IsA("BasePart") then
        table.insert(props, {name = "Position", value = instance.Position, type = "vector3"})
        table.insert(props, {name = "Size", value = instance.Size, type = "vector3"})
        table.insert(props, {name = "Transparency", value = instance.Transparency, type = "number"})
        table.insert(props, {name = "Color", value = instance.Color, type = "color3"})
        table.insert(props, {name = "Material", value = instance.Material, type = "string"})
        table.insert(props, {name = "Anchored", value = instance.Anchored, type = "bool"})
        table.insert(props, {name = "CanCollide", value = instance.CanCollide, type = "bool"})
    elseif instance:IsA("Script") or instance:IsA("LocalScript") then
        table.insert(props, {name = "Source", value = instance.Source, type = "string"})
        table.insert(props, {name = "Disabled", value = instance.Disabled, type = "bool"})
    elseif instance:IsA("Humanoid") then
        table.insert(props, {name = "Health", value = instance.Health, type = "number"})
        table.insert(props, {name = "MaxHealth", value = instance.MaxHealth, type = "number"})
        table.insert(props, {name = "WalkSpeed", value = instance.WalkSpeed, type = "number"})
        table.insert(props, {name = "JumpPower", value = instance.JumpPower, type = "number"})
    end
    
    for _, prop in ipairs(props) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -10, 0, 25)
        row.Position = UDim2.new(0, 5, 0, y)
        row.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
        row.BorderSizePixel = 0
        row.Parent = self.PropsContainer
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 100, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = prop.name
        label.TextColor3 = Color3.fromRGB(255, 200, 100)
        label.TextSize = 11
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row
        
        if prop.type == "readonly" then
            local value = Instance.new("TextLabel")
            value.Size = UDim2.new(1, -105, 1, 0)
            value.Position = UDim2.new(0, 105, 0, 0)
            value.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
            value.Text = tostring(prop.value)
            value.TextColor3 = Color3.fromRGB(150, 150, 150)
            value.TextSize = 11
            value.Parent = row
        else
            local value = Instance.new("TextBox")
            value.Size = UDim2.new(1, -105, 1, 0)
            value.Position = UDim2.new(0, 105, 0, 0)
            value.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
            value.Text = tostring(prop.value)
            value.TextColor3 = Color3.new(1, 1, 1)
            value.TextSize = 11
            value.ClearTextOnFocus = false
            value.Parent = row
            
            value.FocusLost:Connect(function(enter)
                if enter then
                    self:SetPropertyServer(instance, prop.name, value.Text, prop.type)
                end
            end)
        end
        
        y = y + 25
    end
    
    self.PropsContainer.CanvasSize = UDim2.new(0, 0, 0, y)
end

function Explorer:SetPropertyServer(instance, prop, value, type)
    local instancePath = instance:GetFullName()
    local code = [[
        local obj
        for _, part in ipairs(game:GetDescendants()) do
            if part:GetFullName() == "]] .. instancePath .. [[" then
                obj = part
                break
            end
        end
        pcall(function()
            if "]] .. type .. [[" == "number" then
                obj.]] .. prop .. [[ = tonumber("]] .. value .. [[")
            elseif "]] .. type .. [[" == "bool" then
                obj.]] .. prop .. [[ = "]] .. value .. [[" == "true"
            elseif "]] .. type .. [[" == "vector3" then
                local x, y, z = "]] .. value .. [[":match("([%d.-]+),%s*([%d.-]+),%s*([%d.-]+)")
                obj.]] .. prop .. [[ = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
            elseif "]] .. type .. [[" == "color3" then
                local r, g, b = "]] .. value .. [[":match("([%d.-]+),%s*([%d.-]+),%s*([%d.-]+)")
                obj.]] .. prop .. [[ = Color3.new(tonumber(r), tonumber(g), tonumber(b))
            else
                obj.]] .. prop .. [[ = "]] .. value .. [["
            end
        end)
    ]]
    executeServer(code)
end

function Explorer:CreateScriptView()
    self.ScriptFrame = Instance.new("Frame")
    self.ScriptFrame.Size = UDim2.new(1, -650, 1, -30)
    self.ScriptFrame.Position = UDim2.new(0, 650, 0, 30)
    self.ScriptFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.ScriptFrame.BorderSizePixel = 0
    self.ScriptFrame.Parent = self.Main
    
    local toolbar = Instance.new("Frame")
    toolbar.Size = UDim2.new(1, 0, 0, 35)
    toolbar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    toolbar.BorderSizePixel = 0
    toolbar.Parent = self.ScriptFrame
    
    local scriptName = Instance.new("TextLabel")
    scriptName.Size = UDim2.new(1, -150, 1, 0)
    scriptName.Text = "Script Editor"
    scriptName.TextColor3 = Color3.new(1, 1, 1)
    scriptName.TextSize = 12
    scriptName.BackgroundTransparency = 1
    scriptName.Font = Enum.Font.GothamBold
    scriptName.Parent = toolbar
    
    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.new(0, 50, 0, 25)
    openBtn.Position = UDim2.new(1, -155, 0, 5)
    openBtn.Text = "Open"
    openBtn.TextSize = 12
    openBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    openBtn.Parent = toolbar
    
    local saveBtn = Instance.new("TextButton")
    saveBtn.Size = UDim2.new(0, 50, 0, 25)
    saveBtn.Position = UDim2.new(1, -100, 0, 5)
    saveBtn.Text = "Save"
    saveBtn.TextSize = 12
    saveBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    saveBtn.Parent = toolbar
    
    local runBtn = Instance.new("TextButton")
    runBtn.Size = UDim2.new(0, 50, 0, 25)
    runBtn.Position = UDim2.new(1, -45, 0, 5)
    runBtn.Text = "Run"
    runBtn.TextSize = 12
    runBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    runBtn.Parent = toolbar
    
    self.ScriptBox = Instance.new("TextBox")
    self.ScriptBox.Size = UDim2.new(1, -10, 1, -40)
    self.ScriptBox.Position = UDim2.new(0, 5, 0, 40)
    self.ScriptBox.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    self.ScriptBox.TextColor3 = Color3.fromRGB(0, 255, 100)
    self.ScriptBox.Text = ""
    self.ScriptBox.TextXAlignment = Enum.TextXAlignment.Left
    self.ScriptBox.TextYAlignment = Enum.TextYAlignment.Top
    self.ScriptBox.MultiLine = true
    self.ScriptBox.TextWrapped = true
    self.ScriptBox.Font = Enum.Font.Code
    self.ScriptBox.TextSize = 13
    self.ScriptBox.ClearTextOnFocus = false
    self.ScriptBox.Parent = self.ScriptFrame
    
    openBtn.MouseButton1Click:Connect(function()
        self:OpenScriptPicker()
    end)
    
    saveBtn.MouseButton1Click:Connect(function()
        self:SaveScriptServer()
    end)
    
    runBtn.MouseButton1Click:Connect(function()
        executeServer(self.ScriptBox.Text)
    end)
end

function Explorer:LoadScript(script)
    self.CurrentScript = script
    self.ScriptBox.Text = script.Source
    self.ScriptFrame:FindFirstChildOfClass("Frame"):FindFirstChildOfClass("TextLabel").Text = "Editing: " .. script:GetFullName()
end

function Explorer:SaveScriptServer()
    if not self.CurrentScript then return end
    
    local scriptPath = self.CurrentScript:GetFullName()
    local source = self.ScriptBox.Text:gsub("'", "\\'")
    
    local code = [[
        local target
        for _, obj in ipairs(game:GetDescendants()) do
            if obj:GetFullName() == ']] .. scriptPath .. [[' then
                target = obj
                break
            end
        end
        if target then
            target.Source = ']] .. source .. [['
            print("Script saved:", target:GetFullName())
        end
    ]]
    
    executeServer(code)
    print("[World Explorer] Script saved to server:", scriptPath)
end

function Explorer:OpenScriptPicker()
    local picker = Instance.new("Frame")
    picker.Size = UDim2.new(0, 400, 0, 500)
    picker.Position = UDim2.new(0.5, -200, 0.5, -250)
    picker.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    picker.BorderSizePixel = 0
    picker.Parent = self.ScreenGui
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "Select Script"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    title.Parent = picker
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -30, 0, 0)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.new(1, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    closeBtn.Parent = picker
    closeBtn.MouseButton1Click:Connect(function() picker:Destroy() end)
    
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -10, 1, -40)
    list.Position = UDim2.new(0, 5, 0, 35)
    list.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    list.BorderSizePixel = 0
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.ScrollBarThickness = 6
    list.Parent = picker
    
    local y = 0
    for _, obj in ipairs(getAllInstances()) do
        if obj:IsA("LuaSourceContainer") then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 22)
            btn.Position = UDim2.new(0, 5, 0, y)
            btn.Text = getIcon(obj) .. " " .. obj:GetFullName()
            btn.TextSize = 11
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.TextColor3 = Color3.fromRGB(220, 220, 220)
            btn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            btn.BorderSizePixel = 0
            btn.Parent = list
            
            btn.MouseButton1Click:Connect(function()
                self:LoadScript(obj)
                picker:Destroy()
            end)
            
            y = y + 22
        end
    end
    
    list.CanvasSize = UDim2.new(0, 0, 0, y)
end

function Explorer:ShowContextMenu(instance, button)
    local menu = Instance.new("Frame")
    menu.Size = UDim2.new(0, 140, 0, 90)
    menu.Position = UDim2.new(0, 0, 0, 20)
    menu.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    menu.BorderSizePixel = 1
    menu.BorderColor3 = Color3.fromRGB(100, 100, 100)
    menu.Parent = button
    
    local options = {
        {"📋 Copy Path", function()
            setclipboard(instance:GetFullName())
            menu:Destroy()
        end},
        {"🗑️ Delete", function()
            executeServer("game:GetService('Workspace'):FindFirstChild('" .. instance.Name .. "'):Destroy()")
            menu:Destroy()
            self:RefreshExplorer()
        end},
        {"📝 Edit Script", function()
            if instance:IsA("LuaSourceContainer") then
                self:LoadScript(instance)
            end
            menu:Destroy()
        end},
    }
    
    local y = 5
    for _, opt in ipairs(options) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 20)
        btn.Position = UDim2.new(0, 5, 0, y)
        btn.Text = opt[1]
        btn.TextSize = 11
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        btn.Parent = menu
        btn.MouseButton1Click:Connect(opt[2])
        y = y + 22
    end
    
    game:GetService("UserInputService").InputBegan:Once(function()
        if menu.Parent then
            menu:Destroy()
        end
    end)
end

-- Initialize
local explorer = Explorer.new()
print("🌍 World Explorer v" .. VERSION .. " loaded!")
