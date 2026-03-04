--!strict
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local CoreGui = game:GetService("CoreGui")

local Controller = {}

local CONFIG = {
    MaintenanceEnabled = false,
    MaintenanceMessage = "Habeless Hub is currently under maintenance.",
    DiscordInvite = "https://discord.gg/habelesshub",
    WarningLifetime = 120,
    Version = "1.0.0",
}

local function getGuiParent(): Instance
    local hui = (gethui and gethui()) or nil
    if hui and typeof(hui) == "Instance" then
        return hui
    end
    return CoreGui
end

local function resolveBootstrapGui(services): Instance
    if services and typeof(services.BootstrapGui) == "Instance" then
        return services.BootstrapGui
    end
    return getGuiParent()
end

local function reportError(scope: string, err: any)
    warn(string.format("[Habeless Hub][%s][v%s] %s", scope, CONFIG.Version, tostring(err)))
    -- Future hook: webhook crash reporter / analytics tags.
end

local function copyDiscord(link: string)
    if setclipboard then
        pcall(setclipboard, link)
    end
end

local function destroyOld(parent: Instance, name: string)
    local existing = parent:FindFirstChild(name)
    if existing then
        existing:Destroy()
    end
end

local function createMaintenanceUi(services, message: string, discordLink: string)
    local uiRoot = resolveBootstrapGui(services)
    destroyOld(uiRoot, "HabelessHubMaintenance")

    local gui = Instance.new("ScreenGui")
    gui.Name = "HabelessHubMaintenance"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.Parent = uiRoot

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
    backdrop.Parent = gui

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 24, 38)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 15)),
    })
    gradient.Rotation = 45
    gradient.Parent = backdrop

    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromOffset(500, 260)
    panel.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
    panel.Parent = backdrop

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = panel

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(20, 16)
    title.Size = UDim2.new(1, -40, 0, 38)
    title.Font = Enum.Font.GothamBold
    title.Text = "Habeless Hub"
    title.TextSize = 28
    title.TextColor3 = Color3.fromRGB(245, 245, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local body = Instance.new("TextLabel")
    body.BackgroundTransparency = 1
    body.Position = UDim2.fromOffset(20, 68)
    body.Size = UDim2.new(1, -40, 0, 80)
    body.Font = Enum.Font.Gotham
    body.TextWrapped = true
    body.Text = message
    body.TextSize = 18
    body.TextColor3 = Color3.fromRGB(220, 220, 230)
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.TextYAlignment = Enum.TextYAlignment.Top
    body.Parent = panel

    local discordButton = Instance.new("TextButton")
    discordButton.Size = UDim2.fromOffset(220, 42)
    discordButton.Position = UDim2.fromOffset(20, 186)
    discordButton.Font = Enum.Font.GothamBold
    discordButton.TextSize = 16
    discordButton.Text = "Copy Discord Invite"
    discordButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    discordButton.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    discordButton.Parent = panel

    local discordCorner = Instance.new("UICorner")
    discordCorner.CornerRadius = UDim.new(0, 10)
    discordCorner.Parent = discordButton

    discordButton.MouseButton1Click:Connect(function()
        copyDiscord(discordLink)
        discordButton.Text = "Copied!"
    end)

    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.fromOffset(120, 42)
    closeButton.Position = UDim2.new(1, -140, 0, 186)
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextSize = 16
    closeButton.Text = "Close"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.BackgroundColor3 = Color3.fromRGB(183, 63, 63)
    closeButton.Parent = panel

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 10)
    closeCorner.Parent = closeButton

    closeButton.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)

    Debris:AddItem(gui, CONFIG.WarningLifetime)
end

local function createReferenceWarningUi(services, message: string, discordLink: string)
    local uiRoot = resolveBootstrapGui(services)
    destroyOld(uiRoot, "hh-warning")

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "hh-warning"
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 1000
    screenGui.Parent = uiRoot

    local background = Instance.new("Frame")
    background.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    background.Size = UDim2.fromScale(1, 1)
    background.Parent = screenGui

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(25, 25, 25)),
    })
    gradient.Parent = background

    local center = Instance.new("Frame")
    center.Size = UDim2.fromScale(0.25, 0.09)
    center.AnchorPoint = Vector2.new(0.5, 1)
    center.Position = UDim2.new(0.5, 0, 0.95, 0)
    center.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    center.Parent = background

    local centerCorner = Instance.new("UICorner")
    centerCorner.CornerRadius = UDim.new(0, 8)
    centerCorner.Parent = center

    local warn = Instance.new("TextLabel")
    warn.Text = message
    warn.Size = UDim2.new(0.6, 0, 0.2, 0)
    warn.AnchorPoint = Vector2.new(0.5, 0.5)
    warn.Position = UDim2.fromScale(0.5, 0.5)
    warn.Font = Enum.Font.FredokaOne
    warn.TextColor3 = Color3.fromRGB(230, 230, 230)
    warn.TextScaled = true
    warn.BackgroundTransparency = 1
    warn.Parent = background

    local copyLink = Instance.new("TextButton")
    copyLink.Text = discordLink
    copyLink.Size = UDim2.new(0.8, 0, 0.6, 0)
    copyLink.AnchorPoint = Vector2.new(0.5, 0.5)
    copyLink.Position = UDim2.fromScale(0.5, 0.5)
    copyLink.Font = Enum.Font.FredokaOne
    copyLink.TextColor3 = Color3.fromRGB(180, 180, 180)
    copyLink.TextScaled = true
    copyLink.TextTransparency = 0.2
    copyLink.BackgroundTransparency = 1
    copyLink.Parent = center

    copyLink.Activated:Connect(function()
        if copyLink.Text ~= "Copied!" then
            copyDiscord(discordLink)
            copyLink.Text = "Copied!"
            task.wait(2)
            copyLink.Text = discordLink
        end
    end)

    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.fromScale(0.1, 0.055)
    closeButton.Position = UDim2.fromScale(0.29, 0.99)
    closeButton.AnchorPoint = Vector2.new(1, 1)
    closeButton.Text = "Close"
    closeButton.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    closeButton.TextColor3 = Color3.fromRGB(235, 20, 20)
    closeButton.Font = Enum.Font.FredokaOne
    closeButton.TextScaled = true
    closeButton.TextTransparency = 0.6
    closeButton.Parent = background

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 8)
    closeCorner.Parent = closeButton

    closeButton.Activated:Connect(function()
        local tween = TweenService:Create(background, TweenInfo.new(0.2), {BackgroundTransparency = 1})
        tween:Play()
        tween.Completed:Wait()
        screenGui:Destroy()
    end)

    local localPlayer = Players.LocalPlayer
    if localPlayer then
        screenGui:SetAttribute("Player", localPlayer.Name)
    end

    Debris:AddItem(screenGui, 25)
end

function Controller.Start(services)
    if CONFIG.MaintenanceEnabled then
        createReferenceWarningUi(
            services,
            "Habeless Hub is down for now\njoin our discord for more information!",
            "discord.gg/habelesshub"
        )
        warn("[Habeless Hub] Maintenance mode enabled. Backend load blocked.")
        return false
    end

    local root = script.Parent.Parent
    local backendFolder = root:FindFirstChild("Utils")
    if not backendFolder then
        error("[Habeless Hub] Missing Utils folder")
    end

    local bloxFruitsFolder = backendFolder:FindFirstChild("BloxFruits")
    if not bloxFruitsFolder then
        error("[Habeless Hub] Missing Utils/BloxFruits folder")
    end

    local backendModule = bloxFruitsFolder:FindFirstChild("Module")
    if not backendModule then
        error("[Habeless Hub] Missing Utils/BloxFruits/Module")
    end

    local backend = require(backendModule)
    local ok, err = pcall(function()
        backend.Start(services)
    end)

    if not ok then
        reportError("Backend", err)
        return false
    end

    return true
end

return Controller
