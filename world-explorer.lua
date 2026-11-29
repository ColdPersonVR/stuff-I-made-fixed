--[[
    World Explorer v2.0
    Full Game File/Asset Scanner + Explorer
    By: ColdPersonVR
    
    Usage:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/ColdPersonVR/stuff-I-made-fixed/main/world-explorer.lua"))()
]]

local VERSION = "2.0"
print("🌍 World Explorer v" .. VERSION .. " loading...")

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

-- Get ALL game assets/files
local function getGameAssets()
    local assets = {}
    
    -- All services
    for _, service in ipairs(game:GetServices()) do
        table.insert(assets, {Type = "Service", Name = service.Name, Instance = service})
    end
    
    -- All descendants
    for _, obj in ipairs(game:GetDescendants()) do
        table.insert(assets, {Type = obj.ClassName, Name = obj.Name, Instance = obj})
    end
    
    -- Game objects
    table.insert(assets, {Type = "Game", Name = game.Name, Instance = game})
    table.insert(assets, {Type = "PlaceId", Name = tostring(game.PlaceId), Instance = game})
    table.insert(assets, {Type = "GameId", Name = tostring(game.GameId), Instance = game})
    table.insert(assets, {Type = "Creator", Name = game.CreatorId and tostring(game.CreatorId) or "Unknown", Instance = game})
    
    -- Marketplace assets
    pcall(function()
        for _, asset in ipairs(game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)) do
            table.insert(assets, {Type = "Asset", Name = asset.Name or "Unknown", Instance = game})
        end
    end)
    
    -- Content IDs from all instances
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("MeshPart") or obj:IsA("Texture") or obj:IsA("Decal") then
            if obj.TextureID or obj.MeshId then
                table.insert(assets, {Type = "Content", Name = obj.TextureID or obj.MeshId, Instance = obj})
            end
        end
        if obj:IsA("Sound") and obj.SoundId then
            table.insert(assets, {Type = "Audio", Name = obj.SoundId, Instance = obj})
        end
        if obj:IsA("Animation") and obj.AnimationId then
            table.insert(assets, {Type = "Animation", Name = obj.AnimationId, Instance = obj})
        end
    end
    
    return assets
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
        ["Service"] = "⚙️", ["Game"] = "🎮", ["Asset"] = "💎",
        ["Content"] = "🖼️", ["Audio"] = "🎵", ["Animation"] = "🎬",
        ["PlaceId"] = "📍", ["GameId"] = "🆔", ["Creator"] = "👑",
        ["Texture"] = "🎨", ["Decal"] = "🖼️", ["Mesh"] = "🔷",
        ["SpecialMesh"] = "🔷", ["SurfaceGui"] = "🖥️", ["BillboardGui"] = "📋",
    }
    return icons[instance.ClassName] or "📄"
end

-- Main Explorer
local Explorer = {}
Explorer.__index = Explorer

function Explorer.new()
    local self = setmetatable({}, Explorer)
    self.Selected = nil
    self.CurrentScript = nil
    self.CurrentView = "Explorer"
    
    -- GUI Setup
    self.ScreenGui = Instance.new("ScreenGui")
    self.ScreenGui.Name = "WorldExplorer"
    self.ScreenGui.ResetOnSpawn = false
    self.ScreenGui.Parent = game.CoreGui
    
    -- Main Window
    self.Main = Instance.new("Frame")
    self.Main.Size = UDim2.new(0, 1000, 0, 650)
    self.Main.Position = UDim2.new(0.5, -500, 0.5, -325)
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
    title.Text = "🌍 World Explorer v" .. VERSION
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
    
    -- Tab Buttons
    local tabs = {
        {"🌍 Explorer", "Explorer"},
        {"💎 Assets", "Assets"},
        {"📜 Scripts", "Scripts"},
        {"🔍 Search", "Search"},
    }
    
    local tabX = 0
    for _, tab in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 100, 0, 25)
        btn.Position = UDim2.new(0, tabX, 0, 32)
        btn.Text = tab[1]
        btn.TextSize = 12
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        btn.Parent = self.Main
        btn.MouseButton1Click:Connect(function()
            self:SwitchView(tab[2])
        end)
        tabX = tabX + 100
    end
    
    -- Create Views
    self:CreateExplorerView()
    self:CreateAssetsView()
    self:CreateScriptsView()
    self:CreateSearchView()
    self:CreatePropertiesView()
    
    -- Load default view
    self:SwitchView("Explorer")
    
    return self
end

function Explorer:SwitchView(view)
    self.CurrentView = view
    self.ExplorerFrame.Visible = (view == "Explorer")
    self.AssetsFrame.Visible = (view == "Assets")
    self.ScriptsFrame.Visible = (view == "Scripts")
    self.SearchFrame.Visible = (view == "Search")
    self.PropsFrame.Visible = (view == "Explorer" or view == "Assets")
end

function Explorer:CreateExplorerView()
    self.ExplorerFrame = Instance.new("Frame")
    self.ExplorerFrame.Size = UDim2.new(0, 350, 1, -60)
    self.ExplorerFrame.Position = UDim2.new(0, 0, 0, 60)
    self.ExplorerFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.ExplorerFrame.BorderSizePixel = 0
    self.ExplorerFrame.Parent = self.Main
    
    self.SearchBox = Instance.new("TextBox")
    self.SearchBox.Size = UDim2.new(1, -10, 0, 25)
    self.SearchBox.Position = UDim2.new(0, 5, 0, 5)
    self.SearchBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    self.SearchBox.Text = ""
    self.SearchBox.PlaceholderText = "🔍 Filter instances..."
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
    
    self:RefreshExplorer()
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
    
    row.MouseButton1Click:Connect(function()
        self.Selected = instance
        self:ShowProperties(instance)
        for _, child in ipairs(parent:GetChildren()) do
            child.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        end
        row.BackgroundColor3 = Color3.fromRGB(100, 100, 200)
    end)
    
    row.MouseButton1DoubleClick:Connect(function()
        if instance:IsA("LuaSourceContainer") then
            self:LoadScript(instance)
        end
    end)
    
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

function Explorer:CreateAssetsView()
    self.AssetsFrame = Instance.new("Frame")
    self.AssetsFrame.Size = UDim2.new(0, 350, 1, -60)
    self.AssetsFrame.Position = UDim2.new(0, 0, 0, 60)
    self.AssetsFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.AssetsFrame.BorderSizePixel = 0
    self.AssetsFrame.Visible = false
    self.AssetsFrame.Parent = self.Main
    
    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 25)
    header.Text = "💎 Game Assets & Files"
    header.TextColor3 = Color3.new(1, 1, 1)
    header.TextSize = 13
    header.Font = Enum.Font.GothamBold
    header.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    header.Parent = self.AssetsFrame
    
    local refreshBtn = Instance.new("TextButton")
    refreshBtn.Size = UDim2.new(0, 80, 0, 25)
    refreshBtn.Position = UDim2.new(1, -85, 0, 0)
    refreshBtn.Text = "⟳ Scan"
    refreshBtn.TextSize = 12
    refreshBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    refreshBtn.Parent = self.AssetsFrame
    refreshBtn.MouseButton1Click:Connect(function()
        self:RefreshAssets()
    end)
    
    self.AssetsContainer = Instance.new("ScrollingFrame")
    self.AssetsContainer.Size = UDim2.new(1, -5, 1, -30)
    self.AssetsContainer.Position = UDim2.new(0, 5, 0, 30)
    self.AssetsContainer.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    self.AssetsContainer.BorderSizePixel = 0
    self.AssetsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.AssetsContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.AssetsContainer.ScrollBarThickness = 6
    self.AssetsContainer.Parent = self.AssetsFrame
    
    self:RefreshAssets()
end

function Explorer:RefreshAssets()
    self.AssetsContainer:ClearAllChildren()
    self.AssetsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    local assets = getGameAssets()
    local y = 0
    
    -- Sort by type
    table.sort(assets, function(a, b)
        return a.Type < b.Type
    end)
    
    local currentType = ""
    for _, asset in ipairs(assets) do
        if asset.Type ~= currentType then
            currentType = asset.Type
            local header = Instance.new("TextLabel")
            header.Size = UDim2.new(1, -10, 0, 22)
            header.Position = UDim2.new(0, 5, 0, y)
            header.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
            header.Text = "── " .. currentType .. " ──"
            header.TextColor3 = Color3.fromRGB(255, 200, 100)
            header.TextSize = 12
            header.Font = Enum.Font.GothamBold
            header.Parent = self.AssetsContainer
            y = y + 22
        end
        
        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, -10, 0, 20)
        row.Position = UDim2.new(0, 5, 0, y)
        row.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        row.BorderSizePixel = 0
        row.Text = getIcon(asset.Instance) .. " " .. asset.Name
        row.TextSize = 11
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextColor3 = Color3.fromRGB(220, 220, 220)
        row.Parent = self.AssetsContainer
        
        row.MouseButton1Click:Connect(function()
            self.Selected = asset.Instance
            self:ShowProperties(asset.Instance)
        end)
        
        row.MouseButton2Click:Connect(function()
            self:ShowContextMenu(asset.Instance, row)
        end)
        
        y = y + 20
    end
    
    self.AssetsContainer.CanvasSize = UDim2.new(0, 0, 0, y)
end

function Explorer:CreateScriptsView()
    self.ScriptsFrame = Instance.new("Frame")
    self.ScriptsFrame.Size = UDim2.new(0, 350, 1, -60)
    self.ScriptsFrame.Position = UDim2.new(0, 0, 0, 60)
    self.ScriptsFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.ScriptsFrame.BorderSizePixel = 0
    self.ScriptsFrame.Visible = false
    self.ScriptsFrame.Parent = self.Main
    
    local header = Instance.new("TextLabel")
    header.Size = UDim2.new(1, 0, 0, 25)
    header.Text = "📜 All Scripts"
    header.TextColor3 = Color3.new(1, 1, 1)
    header.TextSize = 13
    header.Font = Enum.Font.GothamBold
    header.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    header.Parent = self.ScriptsFrame
    
    self.ScriptsContainer = Instance.new("ScrollingFrame")
    self.ScriptsContainer.Size = UDim2.new(1, -5, 1, -30)
    self.ScriptsContainer.Position = UDim2.new(0, 5, 0, 30)
    self.ScriptsContainer.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    self.ScriptsContainer.BorderSizePixel = 0
    self.ScriptsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.ScriptsContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.ScriptsContainer.ScrollBarThickness = 6
    self.ScriptsContainer.Parent = self.ScriptsFrame
    
    local y = 0
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") then
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, -10, 0, 20)
            row.Position = UDim2.new(0, 5, 0, y)
            row.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            row.BorderSizePixel = 0
            row.Text = getIcon(obj) .. " " .. obj:GetFullName()
            row.TextSize = 11
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextColor3 = Color3.fromRGB(220, 220, 220)
            row.Parent = self.ScriptsContainer
            
            row.MouseButton1Click:Connect(function()
                self:LoadScript(obj)
            end)
            
            y = y + 20
        end
    end
    
    self.ScriptsContainer.CanvasSize = UDim2.new(0, 0, 0, y)
end

function Explorer:CreateSearchView()
    self.SearchFrame = Instance.new("Frame")
    self.SearchFrame.Size = UDim2.new(0, 350, 1, -60)
    self.SearchFrame.Position = UDim2.new(0, 0, 0, 60)
    self.SearchFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    self.SearchFrame.BorderSizePixel = 0
    self.SearchFrame.Visible = false
    self.SearchFrame.Parent = self.Main
    
    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, -10, 0, 30)
    searchBox.Position = UDim2.new(0, 5, 0, 5)
    searchBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    searchBox.Text = ""
    searchBox.PlaceholderText = "🔍 Search ALL instances..."
    searchBox.TextColor3 = Color3.new(1, 1, 1)
    searchBox.TextSize = 13
    searchBox.ClearTextOnFocus = false
    searchBox.Parent = self.SearchFrame
    
    self.SearchResults = Instance.new("ScrollingFrame")
    self.SearchResults.Size = UDim2.new(1, -5, 1, -40)
    self.SearchResults.Position = UDim2.new(0, 5, 0, 40)
    self.SearchResults.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    self.SearchResults.BorderSizePixel = 0
    self.SearchResults.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.SearchResults.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.SearchResults.ScrollBarThickness = 6
    self.SearchResults.Parent = self.SearchFrame
    
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        self:DoSearch(searchBox.Text)
    end)
end

function Explorer:DoSearch(query)
    self.SearchResults:ClearAllChildren()
    self.SearchResults.CanvasSize = UDim2.new(0, 0, 0, 0)
    
    if #query < 2 then return end
    
    local query = query:lower()
    local y = 0
    local results = 0
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj.Name:lower():find(query) or obj.ClassName:lower():find(query) then
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, -10, 0, 20)
            row.Position = UDim2.new(0, 5, 0, y)
            row.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            row.BorderSizePixel = 0
            row.Text = getIcon(obj) .. " " .. obj:GetFullName()
            row.TextSize = 11
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextColor3 = Color3.fromRGB(220, 220, 220)
            row.Parent = self.SearchResults
            
            row.MouseButton1Click:Connect(function()
                self.Selected = obj
                self:ShowProperties(obj)
            end)
            
            y = y + 20
            results = results + 1
            if results > 200 then break end
        end
    end
    
    self.SearchResults.CanvasSize = UDim2.new(0, 0, 0, y)
end

function Explorer:CreatePropertiesView()
    self.PropsFrame = Instance.new("Frame")
    self.PropsFrame.Size = UDim2.new(0, 300, 1, -60)
    self.PropsFrame.Position = UDim2.new(0, 350, 0, 60)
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
        if instance.MeshId and instance.MeshId ~= "" then
            table.insert(props, {name = "MeshId", value = instance.MeshId, type = "readonly"})
        end
    elseif instance:IsA("Script") or instance:IsA("LocalScript") then
        table.insert(props, {name = "Source", value = instance.Source, type = "string"})
        table.insert(props, {name = "Disabled", value = instance.Disabled, type = "bool"})
    elseif instance:IsA("Sound") then
        table.insert(props, {name = "SoundId", value = instance.SoundId, type = "readonly"})
        table.insert(props, {name = "Volume", value = instance.Volume, type = "number"})
        table.insert(props, {name = "Pitch", value = instance.Pitch, type = "number"})
        table.insert(props, {name = "Looped", value = instance.Looped, type = "bool"})
    elseif instance:IsA("Humanoid") then
        table.insert(props, {name = "Health", value = instance.Health, type = "number"})
        table.insert(props, {name = "MaxHealth", value = instance.MaxHealth, type = "number"})
        table.insert(props, {name = "WalkSpeed", value = instance.WalkSpeed, type = "number"})
        table.insert(props, {name = "JumpPower", value = instance.JumpPower, type = "number"})
    elseif instance:IsA("Texture") or instance:IsA("Decal") then
        table.insert(props, {name = "TextureID", value = instance.TextureID, type = "readonly"})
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

function Explorer:LoadScript(script)
    self.CurrentScript = script
    self.ScriptBox.Text = script.Source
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

-- Create script editor (right panel)
local scriptFrame = Instance.new("Frame")
scriptFrame.Size = UDim2.new(1, -650, 1, -60)
scriptFrame.Position = UDim2.new(0, 650, 0, 60)
scriptFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
scriptFrame.BorderSizePixel = 0
scriptFrame.Parent = game.CoreGui:FindFirstChild("WorldExplorer").Main

local toolbar = Instance.new("Frame")
toolbar.Size = UDim2.new(1, 0, 0, 35)
toolbar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
toolbar.BorderSizePixel = 0
toolbar.Parent = scriptFrame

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

local scriptBox = Instance.new("TextBox")
scriptBox.Size = UDim2.new(1, -10, 1, -40)
scriptBox.Position = UDim2.new(0, 5, 0, 40)
scriptBox.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
scriptBox.TextColor3 = Color3.fromRGB(0, 255, 100)
scriptBox.Text = ""
scriptBox.TextXAlignment = Enum.TextXAlignment.Left
scriptBox.TextYAlignment = Enum.TextYAlignment.Top
scriptBox.MultiLine = true
scriptBox.TextWrapped = true
scriptBox.Font = Enum.Font.Code
scriptBox.TextSize = 13
scriptBox.ClearTextOnFocus = false
scriptBox.Parent = scriptFrame

openBtn.MouseButton1Click:Connect(function()
    local picker = Instance.new("Frame")
    picker.Size = UDim2.new(0, 400, 0, 500)
    picker.Position = UDim2.new(0.5, -200, 0.5, -250)
    picker.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    picker.BorderSizePixel = 0
    picker.Parent = game.CoreGui:FindFirstChild("WorldExplorer")
    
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
    for _, obj in ipairs(game:GetDescendants()) do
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
                scriptBox.Text = obj.Source
                scriptName.Text = "Editing: " .. obj:GetFullName()
                picker:Destroy()
            end)
            
            y = y + 22
        end
    end
    
    list.CanvasSize = UDim2.new(0, 0, 0, y)
end)

saveBtn.MouseButton1Click:Connect(function()
    local scriptPath = scriptName.Text:gsub("Editing: ", "")
    if scriptPath == "Script Editor" then return end
    
    local source = scriptBox.Text:gsub("'", "\\'")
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
    print("[World Explorer] Script saved:", scriptPath)
end)

runBtn.MouseButton1Click:Connect(function()
    executeServer(scriptBox.Text)
end)

-- Initialize
local explorer = Explorer.new()
explorer.ScriptBox = scriptBox
explorer.ScriptName = scriptName

print("🌍 World Explorer v" .. VERSION .. " loaded!")
print("💎 Scanning all game assets...")
print("📊 Total assets found: " .. #getGameAssets())
