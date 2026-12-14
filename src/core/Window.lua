local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local Window = {}
Window.__index = Window

local TabGroup = {}
TabGroup.__index = TabGroup

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

function Window.new(options, dependencies)
    local self
    options = options or {}
    local deps = dependencies or {}
    local theme = deps.Theme
    local ThemeManager = deps.ThemeManager
    if type(theme) == "string" and ThemeManager and ThemeManager.Themes then
        local lower = string.lower(theme)
        if lower == "light" or lower == "pure white" or (string.find(lower, "white") and not string.find(lower, "black")) then
            theme = ThemeManager.Themes["Pure White"]
        else
            theme = ThemeManager.Themes[theme] or ThemeManager.Themes["Pure Black & White"]
        end
    end
    if type(theme) ~= "table" and ThemeManager and ThemeManager.GetTheme then
        theme = ThemeManager:GetTheme()
    end
    if type(theme) ~= "table" and ThemeManager and ThemeManager.Themes then
        theme = ThemeManager.Themes["Pure Black & White"]
    end
    if type(theme) ~= "table" then
        theme = {}
    end
    theme.Background = theme.Background or Color3.fromRGB(15, 15, 18)
    theme.Header = theme.Header or Color3.fromRGB(18, 18, 22)
    theme.Sidebar = theme.Sidebar or Color3.fromRGB(14, 14, 17)
    theme.SidebarItem = theme.SidebarItem or Color3.fromRGB(22, 22, 27)
    theme.SidebarItemActive = theme.SidebarItemActive or Color3.fromRGB(28, 28, 34)
    theme.Card = theme.Card or Color3.fromRGB(18, 18, 22)
    theme.Element = theme.Element or Color3.fromRGB(22, 22, 27)
    theme.Border = theme.Border or Color3.fromRGB(36, 40, 56)
    theme.TextPrimary = theme.TextPrimary or Color3.fromRGB(245, 245, 250)
    theme.TextSecondary = theme.TextSecondary or Color3.fromRGB(150, 155, 170)
    theme.TextMuted = theme.TextMuted or Color3.fromRGB(90, 95, 110)
    theme.SliderTrack = theme.SliderTrack or Color3.fromRGB(20, 22, 30)
    theme.SliderFill = theme.SliderFill or Color3.fromRGB(255, 255, 255)
    theme.ToggleActive = theme.ToggleActive or Color3.fromRGB(255, 255, 255)
    theme.ToggleInactive = theme.ToggleInactive or Color3.fromRGB(22, 22, 27)
    theme.ToggleKnob = theme.ToggleKnob or Color3.fromRGB(18, 18, 22)
    theme.ToggleKnobInactive = theme.ToggleKnobInactive or Color3.fromRGB(150, 155, 170)
    theme.Scrollbar = theme.Scrollbar or Color3.fromRGB(40, 44, 56)
    theme.ElementActive = theme.ElementActive or Color3.fromRGB(35, 38, 48)
    local cleanup = deps.Cleanup
    local Layout = deps.Layout
    local Modal = deps.Modal
    local MobilePin = deps.MobilePin
    
    local Button = deps.Button
    local ButtonGroup = deps.ButtonGroup
    local Toggle = deps.Toggle
    local ToggleGroup = deps.ToggleGroup
    local Slider = deps.Slider
    local SliderGroup = deps.SliderGroup
    local InputComp = deps.Input
    local InputGroup = deps.InputGroup
    local Dropdown = deps.Dropdown
    local DropdownGroup = deps.DropdownGroup
    local Keybind = deps.Keybind
    local Paragraph = deps.Paragraph
    local Divider = deps.Divider
    local Banner = deps.Banner
    local Progression = deps.Progression
    local ColorPicker = deps.ColorPicker
    if not ColorPicker then
        local cOk, cRes = pcall(function() return require(script.Parent.Parent.components.ColorPicker) end)
        ColorPicker = cOk and cRes
    end
    local IconService = deps.IconService
    if not IconService then
        local iOk, iRes = pcall(function() return require(script.Parent.Parent.services.IconService) end)
        IconService = iOk and iRes
    end
    
    local SizeManager = deps.SizeManager
    if not SizeManager then
        local sOk, sRes = pcall(function() return require(script.Parent.Parent.size.SizeManager) end)
        SizeManager = sOk and sRes
    end
    
    local detectedDevice = SizeManager and SizeManager.DetectDevice() or "PC"
    local deviceName = options.Device or detectedDevice
    local sizePreset = SizeManager and SizeManager.GetPreset(deviceName) or {
        Name = "PC",
        Scale = 1.00,
        DefaultSize = UDim2.fromOffset(740, 490),
        MinSize = Vector2.new(480, 340),
        MaxSize = Vector2.new(1280, 840),
        SidebarWidth = 190,
        HeaderHeight = 48,
        ModalWidth = 340,
    }

    local titleText = options.Title or options.Name or "LiyHub"
    local subtitleText = options.Subtitle or options.SubTitle or options.Content or "v2.2 Black & White Edition"
    local defaultSize = options.Size
    if not defaultSize then
        defaultSize = sizePreset.DefaultSize
    elseif options.Device == nil and detectedDevice ~= "PC" then
        if defaultSize == UDim2.fromOffset(740, 490) or defaultSize == UDim2.new(0, 740, 0, 490) or defaultSize == UDim2.new(0, 680, 0, 460) then
            defaultSize = sizePreset.DefaultSize
        end
    end
    local rawToggleKey = options.ToggleKey or options.Keybind
    if type(rawToggleKey) == "string" and Enum.KeyCode[rawToggleKey] then
        rawToggleKey = Enum.KeyCode[rawToggleKey]
    end
    local toggleKey = (typeof(rawToggleKey) == "EnumItem" and rawToggleKey) or Enum.KeyCode.RightControl
    local enableMobilePin = options.MobilePin ~= false
    local logoAsset = options.Logo or options.Icon or theme.DefaultLogo or "rbxassetid://126257104774952"
    local function randomGuiName()
        local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
        local n = math.random(10, 18)
        local s = {}
        for i = 1, n do
            local pool = (i == 1) and chars or (chars .. "0123456789")
            local idx = math.random(1, #pool)
            s[i] = pool:sub(idx, idx)
        end
        return table.concat(s)
    end

    local function resolveParentGui(customParent)
        if customParent then return customParent end
        local okH, h = pcall(function() return gethui and gethui() end)
        if okH and h then return h end
        if not RunService:IsStudio() then
            local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
            if okCg and cg then
                local test = Instance.new("Folder")
                local pOk = pcall(function()
                    test.Parent = cg
                    test:Destroy()
                end)
                if pOk then return cg end
            end
        end
        local lp = Players.LocalPlayer
        if lp then
            local pg = lp:FindFirstChild("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
            if pg then return pg end
        end
        return game:GetService("StarterGui")
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = randomGuiName()
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 2147483647
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, screenGui)
    elseif typeof(protect_gui) == "function" then
        pcall(protect_gui, screenGui)
    elseif typeof(protectgui) == "function" then
        pcall(protectgui, screenGui)
    end
    screenGui.Parent = resolveParentGui(options.Parent)

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = defaultSize
    mainFrame.Position = options.Position or UDim2.new(0.5, -defaultSize.X.Offset / 2, 0.5, -defaultSize.Y.Offset / 2)
    mainFrame.BackgroundColor3 = theme.Background
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    local cursorUnlocker = Instance.new("TextButton")
    cursorUnlocker.Name = "CursorUnlocker"
    cursorUnlocker.Size = UDim2.fromOffset(0, 0)
    cursorUnlocker.BackgroundTransparency = 1
    cursorUnlocker.Text = ""
    cursorUnlocker.Modal = true
    cursorUnlocker.Visible = true
    cursorUnlocker.Active = false
    cursorUnlocker.Parent = mainFrame
    
    local windowScale = Instance.new("UIScale")
    windowScale.Name = "WindowScale"
    windowScale.Scale = sizePreset.Scale or 1.0
    windowScale.Parent = mainFrame

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = theme.WindowCornerRadius or theme.CornerRadius
    mainCorner.Parent = mainFrame
    
    local mainStroke = nil
    if theme.UseStrokes then
        mainStroke = Instance.new("UIStroke")
        mainStroke.Name = "WindowStroke"
        mainStroke.Color = theme.BorderWindow or Color3.fromRGB(42, 42, 50)
        mainStroke.Thickness = 1
        mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        mainStroke.Parent = mainFrame
    end
    

    
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 48)
    header.BackgroundColor3 = theme.Header
    header.BorderSizePixel = 0
    header.Parent = mainFrame
    
    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = theme.CornerRadius
    headerCorner.Parent = header
    
    local headerFlatBottom = Instance.new("Frame")
    headerFlatBottom.Name = "FlatBottom"
    headerFlatBottom.Size = UDim2.new(1, 0, 0, 10)
    headerFlatBottom.Position = UDim2.new(0, 0, 1, -10)
    headerFlatBottom.BackgroundColor3 = theme.Header
    headerFlatBottom.BorderSizePixel = 0
    headerFlatBottom.Parent = header
    
    local logoBtn = Instance.new("TextButton")
    logoBtn.Name = "LogoButton"
    logoBtn.Size = UDim2.new(0, 26, 0, 26)
    logoBtn.Position = UDim2.new(0, 14, 0.5, -13)
    logoBtn.BackgroundTransparency = 1
    logoBtn.AutoButtonColor = false
    logoBtn.Text = ""
    logoBtn.Active = true
    logoBtn.Parent = header
    
    local logoAsset = options.Logo or theme.DefaultLogo or "rbxassetid://126257104774952"
    local logoImg = Instance.new("ImageLabel")
    logoImg.Name = "LogoImage"
    logoImg.Size = UDim2.new(1, 0, 1, 0)
    logoImg.BackgroundTransparency = 1
    logoImg.Image = logoAsset
    logoImg.ScaleType = Enum.ScaleType.Fit
    logoImg.BorderSizePixel = 0
    logoImg.Active = false
    logoImg.Parent = logoBtn

    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(0, 6)
    logoCorner.Parent = logoImg

    local isDarkInit = (theme.IsLight ~= true and theme.Name ~= "Pure White")
    local logoStroke = Instance.new("UIStroke")
    logoStroke.Name = "LogoStroke"
    logoStroke.Color = isDarkInit and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
    logoStroke.Thickness = 1
    logoStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    logoStroke.Parent = logoImg
    
    local logoToggleConn = logoBtn.Activated:Connect(function()
        self:ToggleSidebar()
    end)
    local lbEnterConn = logoBtn.MouseEnter:Connect(function()
        TweenService:Create(logoImg, TweenInfo.new(0.12), { ImageTransparency = 0.15 }):Play()
    end)
    local lbLeaveConn = logoBtn.MouseLeave:Connect(function()
        TweenService:Create(logoImg, TweenInfo.new(0.12), { ImageTransparency = 0 }):Play()
    end)
    if cleanup then
        cleanup:Add(logoToggleConn)
        cleanup:Add(lbEnterConn)
        cleanup:Add(lbLeaveConn)
        cleanup:Add(logoBtn)
    end
    
    local headerDivider = Instance.new("Frame")
    headerDivider.Name = "HeaderDivider"
    headerDivider.Size = UDim2.new(1, 0, 0, 1)
    headerDivider.Position = UDim2.new(0, 0, 1, -1)
    headerDivider.BackgroundColor3 = theme.Border
    headerDivider.BorderSizePixel = 0
    headerDivider.Parent = header
    
    local function formatHeaderTitle(isDark)
        local divColor = isDark and "#707888" or "#9AA2B0"
        local rawTitle = options.Title or "Liyhub"
        local rawSubtitle = options.Subtitle or subtitleText
        if string.find(rawTitle, "|") then
            local parts = string.split(rawTitle, "|")
            local brand = string.gsub(parts[1], "^%s*(.-)%s*$", "%1")
            local details = string.gsub(parts[2], "^%s*(.-)%s*$", "%1")
            if #parts > 2 then
                for k = 3, #parts do
                    details = details .. " | " .. string.gsub(parts[k], "^%s*(.-)%s*$", "%1")
                end
            end
            return string.format("<b>%s</b>  <font color=\"%s\">|</font>  %s", brand, divColor, details)
        elseif rawSubtitle and rawSubtitle ~= "" then
            return string.format("<b>%s</b>  <font color=\"%s\">|</font>  %s", rawTitle, divColor, rawSubtitle)
        else
            return string.format("<b>%s</b>", rawTitle)
        end
    end

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.AnchorPoint = Vector2.new(0, 0.5)
    titleLabel.Position = UDim2.new(0, 48, 0.5, 0)
    titleLabel.Size = UDim2.new(1, -165, 0, 22)
    titleLabel.BackgroundTransparency = 1
    titleLabel.RichText = true
    titleLabel.Text = formatHeaderTitle(isDarkInit)
    titleLabel.TextColor3 = theme.TextPrimary
    titleLabel.Font = theme.FontRegular
    titleLabel.TextSize = 13.5
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Parent = header
    
    local subLabel = Instance.new("TextLabel")
    subLabel.Name = "Subtitle"
    subLabel.Size = UDim2.new(0, 0, 0, 0)
    subLabel.Position = UDim2.new(0, 0, 0, 0)
    subLabel.BackgroundTransparency = 1
    subLabel.Text = ""
    subLabel.Visible = false
    subLabel.Parent = header
    
    local controlsFrame = Instance.new("Frame")
    controlsFrame.Name = "Controls"
    controlsFrame.Size = UDim2.new(0, 102, 0, 30)
    controlsFrame.Position = UDim2.new(1, -112, 0, 9)
    controlsFrame.BackgroundTransparency = 1
    controlsFrame.ZIndex = 20
    controlsFrame.Parent = mainFrame
    
    local controlsLayout = Instance.new("UIListLayout")
    controlsLayout.FillDirection = Enum.FillDirection.Horizontal
    controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    controlsLayout.Padding = UDim.new(0, 6)
    controlsLayout.Parent = controlsFrame
    
    local controlBtnBg = Color3.fromRGB(24, 25, 32)
    local controlBtnHover = Color3.fromRGB(36, 38, 48)
    local controlIconColor = Color3.fromRGB(200, 205, 215)
    
    local themeBtn = Instance.new("TextButton")
    themeBtn.Name = "ThemeToggle"
    themeBtn.Size = UDim2.new(0, 30, 0, 30)
    themeBtn.BackgroundColor3 = controlBtnBg
    themeBtn.AutoButtonColor = false
    themeBtn.Text = ""
    themeBtn.BorderSizePixel = 0
    themeBtn.Active = true
    themeBtn.LayoutOrder = 1
    themeBtn.ZIndex = 21
    themeBtn.Parent = controlsFrame

    local themeCorner = Instance.new("UICorner")
    themeCorner.CornerRadius = UDim.new(0, 8)
    themeCorner.Parent = themeBtn

    local themeIconContainer = Instance.new("Frame")
    themeIconContainer.Name = "ThemeIcon"
    themeIconContainer.Size = UDim2.fromOffset(16, 16)
    themeIconContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    themeIconContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
    themeIconContainer.BackgroundTransparency = 1
    themeIconContainer.Active = false
    themeIconContainer.ZIndex = 22
    themeIconContainer.Parent = themeBtn

    local function renderThemeIcon(isDark)
        themeIconContainer:ClearAllChildren()
        if isDark then
            local moonBody = Instance.new("Frame")
            moonBody.Name = "MoonBody"
            moonBody.Size = UDim2.fromOffset(13, 13)
            moonBody.AnchorPoint = Vector2.new(0.5, 0.5)
            moonBody.Position = UDim2.new(0.5, 0, 0.5, 0)
            moonBody.BackgroundColor3 = controlIconColor
            moonBody.BorderSizePixel = 0
            moonBody.ZIndex = 22
            moonBody.Active = false
            moonBody.Parent = themeIconContainer

            local mbc = Instance.new("UICorner")
            mbc.CornerRadius = UDim.new(1, 0)
            mbc.Parent = moonBody

            local moonCutout = Instance.new("Frame")
            moonCutout.Name = "MoonCutout"
            moonCutout.Size = UDim2.fromOffset(12, 12)
            moonCutout.AnchorPoint = Vector2.new(0.5, 0.5)
            moonCutout.Position = UDim2.new(0.5, -3.5, 0.5, -2.5)
            moonCutout.BackgroundColor3 = (self and self._controlBtnBg) or themeBtn.BackgroundColor3
            moonCutout.BorderSizePixel = 0
            moonCutout.ZIndex = 23
            moonCutout.Active = false
            moonCutout.Parent = themeIconContainer

            local mcc = Instance.new("UICorner")
            mcc.CornerRadius = UDim.new(1, 0)
            mcc.Parent = moonCutout
        else
            local sunCore = Instance.new("Frame")
            sunCore.Name = "SunCore"
            sunCore.Size = UDim2.fromOffset(7, 7)
            sunCore.AnchorPoint = Vector2.new(0.5, 0.5)
            sunCore.Position = UDim2.new(0.5, 0, 0.5, 0)
            sunCore.BackgroundColor3 = Color3.fromRGB(255, 175, 20)
            sunCore.BorderSizePixel = 0
            sunCore.ZIndex = 24
            sunCore.Active = false
            sunCore.Parent = themeIconContainer

            local scc = Instance.new("UICorner")
            scc.CornerRadius = UDim.new(1, 0)
            scc.Parent = sunCore

            local sunAngles = { 0, 45, 90, 135 }
            for _, ang in ipairs(sunAngles) do
                local ray = Instance.new("Frame")
                ray.Name = "Ray"
                ray.Size = UDim2.fromOffset(15, 1.8)
                ray.AnchorPoint = Vector2.new(0.5, 0.5)
                ray.Position = UDim2.new(0.5, 0, 0.5, 0)
                ray.Rotation = ang
                ray.BackgroundColor3 = Color3.fromRGB(255, 175, 20)
                ray.BorderSizePixel = 0
                ray.ZIndex = 23
                ray.Active = false
                ray.Parent = themeIconContainer

                local rc = Instance.new("UICorner")
                rc.CornerRadius = UDim.new(1, 0)
                rc.Parent = ray
            end
        end
    end
    renderThemeIcon(true)

    local minBtn = Instance.new("TextButton")
    minBtn.Name = "Minimize"
    minBtn.LayoutOrder = 2
    minBtn.Size = UDim2.new(0, 30, 0, 30)
    minBtn.BackgroundColor3 = controlBtnBg
    minBtn.AutoButtonColor = false
    minBtn.Text = ""
    minBtn.BorderSizePixel = 0
    minBtn.Active = true
    minBtn.ZIndex = 21
    minBtn.Parent = controlsFrame
    
    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(0, 8)
    minCorner.Parent = minBtn
    
    local minLine = Instance.new("Frame")
    minLine.Name = "IconLine"
    minLine.Size = UDim2.fromOffset(13, 2.5)
    minLine.AnchorPoint = Vector2.new(0.5, 0.5)
    minLine.Position = UDim2.new(0.5, 0, 0.5, 0)
    minLine.BackgroundColor3 = controlIconColor
    minLine.BorderSizePixel = 0
    minLine.ZIndex = 22
    minLine.Active = false
    minLine.Parent = minBtn
    
    local minLineCorner = Instance.new("UICorner")
    minLineCorner.CornerRadius = UDim.new(1, 0)
    minLineCorner.Parent = minLine
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.LayoutOrder = 3
    closeBtn.BackgroundColor3 = controlBtnBg
    closeBtn.AutoButtonColor = false
    closeBtn.Text = ""
    closeBtn.BorderSizePixel = 0
    closeBtn.Active = true
    closeBtn.ZIndex = 21
    closeBtn.Parent = controlsFrame
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 8)
    closeCorner.Parent = closeBtn
    
    local closeCrossContainer = Instance.new("Frame")
    closeCrossContainer.Name = "IconCross"
    closeCrossContainer.Size = UDim2.fromOffset(14, 14)
    closeCrossContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    closeCrossContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
    closeCrossContainer.BackgroundTransparency = 1
    closeCrossContainer.ZIndex = 22
    closeCrossContainer.Active = false
    closeCrossContainer.Parent = closeBtn
    
    local closeBar1 = Instance.new("Frame")
    closeBar1.Name = "Bar1"
    closeBar1.Size = UDim2.fromOffset(14, 2.5)
    closeBar1.AnchorPoint = Vector2.new(0.5, 0.5)
    closeBar1.Position = UDim2.new(0.5, 0, 0.5, 0)
    closeBar1.Rotation = 45
    closeBar1.BackgroundColor3 = controlIconColor
    closeBar1.BorderSizePixel = 0
    closeBar1.ZIndex = 22
    closeBar1.Active = false
    closeBar1.Parent = closeCrossContainer
    
    local closeBar1Corner = Instance.new("UICorner")
    closeBar1Corner.CornerRadius = UDim.new(1, 0)
    closeBar1Corner.Parent = closeBar1
    
    local closeBar2 = Instance.new("Frame")
    closeBar2.Name = "Bar2"
    closeBar2.Size = UDim2.fromOffset(14, 2.5)
    closeBar2.AnchorPoint = Vector2.new(0.5, 0.5)
    closeBar2.Position = UDim2.new(0.5, 0, 0.5, 0)
    closeBar2.Rotation = -45
    closeBar2.BackgroundColor3 = controlIconColor
    closeBar2.BorderSizePixel = 0
    closeBar2.ZIndex = 22
    closeBar2.Active = false
    closeBar2.Parent = closeCrossContainer
    
    local closeBar2Corner = Instance.new("UICorner")
    closeBar2Corner.CornerRadius = UDim.new(1, 0)
    closeBar2Corner.Parent = closeBar2
    
    local themeHovIn = themeBtn.MouseEnter:Connect(function()
        local hov = (self and self._controlBtnHover) or controlBtnHover
        TweenService:Create(themeBtn, TweenInfo.new(0.12), { BackgroundColor3 = hov }):Play()
        local mc = themeIconContainer:FindFirstChild("MoonCutout")
        if mc then
            TweenService:Create(mc, TweenInfo.new(0.12), { BackgroundColor3 = hov }):Play()
        end
    end)
    local themeHovOut = themeBtn.MouseLeave:Connect(function()
        local bg = (self and self._controlBtnBg) or controlBtnBg
        TweenService:Create(themeBtn, TweenInfo.new(0.12), { BackgroundColor3 = bg }):Play()
        local mc = themeIconContainer:FindFirstChild("MoonCutout")
        if mc then
            TweenService:Create(mc, TweenInfo.new(0.12), { BackgroundColor3 = bg }):Play()
        end
    end)
    
    local minHovIn = minBtn.MouseEnter:Connect(function()
        local hov = (self and self._controlBtnHover) or controlBtnHover
        TweenService:Create(minBtn, TweenInfo.new(0.12), { BackgroundColor3 = hov }):Play()
    end)
    local minHovOut = minBtn.MouseLeave:Connect(function()
        local bg = (self and self._controlBtnBg) or controlBtnBg
        TweenService:Create(minBtn, TweenInfo.new(0.12), { BackgroundColor3 = bg }):Play()
    end)
    local closeHovIn = closeBtn.MouseEnter:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(50, 24, 30) }):Play()
        closeBar1.BackgroundColor3 = Color3.fromRGB(240, 100, 110)
        closeBar2.BackgroundColor3 = Color3.fromRGB(240, 100, 110)
    end)
    local closeHovOut = closeBtn.MouseLeave:Connect(function()
        local bg = (self and self._controlBtnBg) or controlBtnBg
        local ic = (self and self._controlIconColor) or controlIconColor
        TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = bg }):Play()
        closeBar1.BackgroundColor3 = ic
        closeBar2.BackgroundColor3 = ic
    end)
    if cleanup then
        cleanup:Add(themeHovIn)
        cleanup:Add(themeHovOut)
        cleanup:Add(minHovIn)
        cleanup:Add(minHovOut)
        cleanup:Add(closeHovIn)
        cleanup:Add(closeHovOut)
    end
    
    local body = Instance.new("Frame")
    body.Name = "Body"
    body.Size = UDim2.new(1, 0, 1, -48)
    body.Position = UDim2.new(0, 0, 0, 48)
    body.BackgroundTransparency = 1
    body.Parent = mainFrame
    
    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.Size = UDim2.new(0, 190, 1, 0)
    sidebar.BackgroundColor3 = theme.Sidebar
    sidebar.BorderSizePixel = 0
    sidebar.Parent = body
    
    local sidebarCorner = Instance.new("UICorner")
    sidebarCorner.CornerRadius = theme.WindowCornerRadius or theme.CornerRadius or UDim.new(0, 10)
    sidebarCorner.Parent = sidebar

    local sidebarFlatTop = Instance.new("Frame")
    sidebarFlatTop.Name = "FlatTop"
    sidebarFlatTop.Size = UDim2.new(1, 0, 0, 12)
    sidebarFlatTop.Position = UDim2.new(0, 0, 0, 0)
    sidebarFlatTop.BackgroundColor3 = theme.Sidebar
    sidebarFlatTop.BorderSizePixel = 0
    sidebarFlatTop.ZIndex = 1
    sidebarFlatTop.Parent = sidebar

    local sidebarFlatRight = Instance.new("Frame")
    sidebarFlatRight.Name = "FlatRight"
    sidebarFlatRight.Size = UDim2.new(0, 12, 1, 0)
    sidebarFlatRight.Position = UDim2.new(1, -12, 0, 0)
    sidebarFlatRight.BackgroundColor3 = theme.Sidebar
    sidebarFlatRight.BorderSizePixel = 0
    sidebarFlatRight.ZIndex = 1
    sidebarFlatRight.Parent = sidebar
    
    local tabGroupsScroll = Instance.new("ScrollingFrame")
    tabGroupsScroll.Name = "TabGroupsScroll"
    tabGroupsScroll.Size = UDim2.new(1, 0, 1, -58)
    tabGroupsScroll.BackgroundTransparency = 1
    tabGroupsScroll.BorderSizePixel = 0
    tabGroupsScroll.ScrollBarThickness = 2
    tabGroupsScroll.ScrollBarImageColor3 = theme.Scrollbar
    tabGroupsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabGroupsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabGroupsScroll.Parent = sidebar
    
    local tabGroupsList = Instance.new("UIListLayout")
    tabGroupsList.SortOrder = Enum.SortOrder.LayoutOrder
    tabGroupsList.Padding = UDim.new(0, 8)
    tabGroupsList.Parent = tabGroupsScroll
    
    local tabGroupsPadding = Instance.new("UIPadding")
    tabGroupsPadding.PaddingTop = UDim.new(0, 8)
    tabGroupsPadding.PaddingBottom = UDim.new(0, 8)
    tabGroupsPadding.PaddingLeft = UDim.new(0, 8)
    tabGroupsPadding.PaddingRight = UDim.new(0, 8)
    tabGroupsPadding.Parent = tabGroupsScroll
    
    local profileCard = Instance.new("TextButton")
    profileCard.Name = "ProfileCard"
    profileCard.Size = UDim2.new(1, -16, 0, 46)
    profileCard.Position = UDim2.new(0, 8, 1, -52)
    profileCard.BackgroundColor3 = theme.SidebarItem
    profileCard.AutoButtonColor = false
    profileCard.Text = ""
    profileCard.BorderSizePixel = 0
    profileCard.Active = true
    profileCard.Parent = sidebar
    
    local profCorner = Instance.new("UICorner")
    profCorner.CornerRadius = theme.SmallCornerRadius
    profCorner.Parent = profileCard
    
    if theme.UseStrokes then
        local profStroke = Instance.new("UIStroke")
        profStroke.Name = "ProfileStroke"
        profStroke.Color = theme.Border
        profStroke.Thickness = 1
        profStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        profStroke.Parent = profileCard
    end
    
    local avatarImg = Instance.new("ImageLabel")
    avatarImg.Name = "Avatar"
    avatarImg.Size = UDim2.new(0, 32, 0, 32)
    avatarImg.Position = UDim2.new(0, 7, 0.5, -16)
    avatarImg.BackgroundColor3 = theme.Header
    avatarImg.BorderSizePixel = 0
    avatarImg.Parent = profileCard
    
    local avCorner = Instance.new("UICorner")
    avCorner.CornerRadius = UDim.new(1, 0)
    avCorner.Parent = avatarImg
    
    local profDisplayName = Instance.new("TextLabel")
    profDisplayName.Name = "DisplayName"
    profDisplayName.Size = UDim2.new(1, -48, 0, 16)
    profDisplayName.Position = UDim2.new(0, 45, 0, 7)
    profDisplayName.BackgroundTransparency = 1
    profDisplayName.Text = ""
    profDisplayName.TextColor3 = theme.TextPrimary
    profDisplayName.Font = theme.FontBold
    profDisplayName.TextSize = theme.FontSizeSmall
    profDisplayName.TextXAlignment = Enum.TextXAlignment.Left
    profDisplayName.TextTruncate = Enum.TextTruncate.AtEnd
    profDisplayName.Parent = profileCard
    
    local profUsername = Instance.new("TextLabel")
    profUsername.Name = "Username"
    profUsername.Size = UDim2.new(1, -48, 0, 14)
    profUsername.Position = UDim2.new(0, 45, 0, 23)
    profUsername.BackgroundTransparency = 1
    profUsername.Text = ""
    profUsername.TextColor3 = theme.TextSecondary
    profUsername.Font = theme.FontRegular
    profUsername.TextSize = 10
    profUsername.TextXAlignment = Enum.TextXAlignment.Left
    profUsername.TextTruncate = Enum.TextTruncate.AtEnd
    profUsername.Parent = profileCard

    local function applyRealProfile(realPlayer)
        if not realPlayer then return end
        profDisplayName.Text = realPlayer.DisplayName
        profUsername.Text = "@" .. realPlayer.Name
        task.spawn(function()
            local thumb = Players:GetUserThumbnailAsync(
                realPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
            if thumb and avatarImg and avatarImg.Parent then
                avatarImg.Image = thumb
            end
        end)
    end

    local realPlayer = Players.LocalPlayer or Players:GetPlayers()[1]
    if realPlayer then
        applyRealProfile(realPlayer)
    else
        local playerConn
        playerConn = Players.PlayerAdded:Connect(function(newPlayer)
            applyRealProfile(newPlayer)
            if playerConn then
                playerConn:Disconnect()
            end
        end)
        if cleanup then
            cleanup:Add(playerConn)
        end
    end
    
    local contentArea = Instance.new("Frame")
    contentArea.Name = "ContentArea"
    contentArea.Size = UDim2.new(1, -190, 1, 0)
    contentArea.Position = UDim2.new(0, 190, 0, 0)
    contentArea.BackgroundTransparency = 1
    contentArea.BorderSizePixel = 0
    contentArea.ClipsDescendants = true
    contentArea.Parent = body
    
    local contentPadding = Instance.new("UIPadding")
    contentPadding.PaddingTop = UDim.new(0, 10)
    contentPadding.PaddingBottom = UDim.new(0, 10)
    contentPadding.PaddingLeft = UDim.new(0, 10)
    contentPadding.PaddingRight = UDim.new(0, 10)
    contentPadding.Parent = contentArea
    
    local resizeGrip = Instance.new("TextButton")
    resizeGrip.Name = "ResizeGrip"
    resizeGrip.Text = ""
    resizeGrip.AutoButtonColor = false
    resizeGrip.BackgroundTransparency = 1
    resizeGrip.Size = UDim2.fromOffset(24, 24)
    resizeGrip.AnchorPoint = Vector2.new(1, 1)
    resizeGrip.Position = UDim2.new(1, -2, 1, -2)
    resizeGrip.ZIndex = 50
    resizeGrip.Parent = mainFrame

    local gripIcon = Instance.new("ImageLabel")
    gripIcon.Name = "GripIcon"
    gripIcon.Size = UDim2.fromOffset(12, 12)
    gripIcon.AnchorPoint = Vector2.new(1, 1)
    gripIcon.Position = UDim2.new(1, -4, 1, -4)
    gripIcon.BackgroundTransparency = 1
    gripIcon.Image = "rbxassetid://10709791523"
    gripIcon.Rotation = 45
    gripIcon.ImageColor3 = Color3.fromRGB(140, 155, 180)
    gripIcon.ImageTransparency = 0.45
    gripIcon.ZIndex = 51
    gripIcon.Active = false
    gripIcon.Parent = resizeGrip
    
    if deps.ThemeManager and deps.ThemeManager.Subscribe then
        local unsub = deps.ThemeManager:Subscribe(function(newTheme)
            if self and not self._destroyed then
                self:SetTheme(newTheme, true)
            end
        end)
        if cleanup then cleanup:Add(unsub) end
    end

    self = setmetatable({
        _screenGui = screenGui,
        _mainFrame = mainFrame,
        Root = mainFrame,
        _mainStroke = mainStroke,
        _header = header,
        _headerFlatBottom = headerFlatBottom,
        _headerDivider = headerDivider,
        _titleLabel = titleLabel,
        _subLabel = subLabel,
        _formatHeaderTitle = formatHeaderTitle,
        _sidebar = sidebar,
        _sidebarFlatTop = sidebarFlatTop,
        _sidebarFlatRight = sidebarFlatRight,
        _tabGroupsScroll = tabGroupsScroll,
        _contentArea = contentArea,
        _profileCard = profileCard,
        _theme = theme,
        _cleanup = cleanup,
        _layoutCtor = Layout,
        _modal = Modal,
        _mobilePin = nil,
        _sizeManager = SizeManager,
        _sizePreset = sizePreset,
        _iconService = IconService,
        _currentDevice = sizePreset.Name,
        _baseScale = sizePreset.Scale or 1.0,
        _uiScale = windowScale,
        _components = {
            Button = Button,
            ButtonGroup = ButtonGroup,
            Toggle = Toggle,
            ToggleGroup = ToggleGroup,
            Slider = Slider,
            SliderGroup = SliderGroup,
            Input = InputComp,
            InputGroup = InputGroup,
            Dropdown = Dropdown,
            DropdownGroup = DropdownGroup,
            Keybind = Keybind,
            Paragraph = Paragraph,
            Divider = Divider,
            Banner = Banner,
            Progression = Progression,
            MobilePin = MobilePin,
            ColorPicker = ColorPicker,
        },
        _tabGroups = {},
        _sidebarCollapsed = false,
        _allTabs = {},
        _activeTab = nil,
        _toggleKey = toggleKey,
        _minimized = false,
        _originalSize = defaultSize,
        _destroyed = false,
        _themeBtn = themeBtn,
        _minBtn = minBtn,
        _logoBadge = nil,
        _logoStroke = logoStroke,
        _closeBtn = closeBtn,
        _themeIconContainer = themeIconContainer,
        _renderThemeIcon = renderThemeIcon,
        _currentThemeMode = "Dark",
        _themeManager = deps.ThemeManager,
        _userProfileData = nil,
        _gripIcon = gripIcon,
        _controlBtnBg = controlBtnBg,
        _controlBtnHover = controlBtnHover,
        _controlIconColor = controlIconColor,
        _flags = {},
        _componentsByFlag = {},
        _registeredComponents = {},
        _configFolder = (function()
            local rawGame = options.ConfigFolder or options.FolderName or options.Subtitle or options.GameName
            local cleanGame = "Universal"
            if rawGame and type(rawGame) == "string" and rawGame ~= "" then
                cleanGame = rawGame:gsub("[^%w_%-]", "")
                if cleanGame == "" then cleanGame = "Universal" end
            elseif game and game.PlaceId then
                cleanGame = tostring(game.PlaceId)
            end
            return "Liyhub/Configs/" .. cleanGame
        end)(),
        _autoLoadConfig = (options.AutoConfig == true or options.AutoLoadConfig == true),
        _autoLoadProfile = options.DefaultConfig or options.ConfigProfile or "Default",
        _inMemoryConfigs = {},
    }, Window)

    local lastProfClick = 0
    local function onProfileClicked()
        local now = os.clock()
        if now - lastProfClick < 0.2 then return end
        lastProfClick = now
        if self._userTab then
            self:_setActiveTab(self._userTab)
        else
            self:ShowProfileModal()
        end
    end
    local profConn = profileCard.Activated:Connect(onProfileClicked)
    if cleanup then
        cleanup:Add(profConn)
    end
    
    local dragging = false
    local dragInput, dragStart, startPos
    
    local dragBegan = header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local mousePos = input.Position
            local cPos = controlsFrame.AbsolutePosition
            local cSize = controlsFrame.AbsoluteSize
            if mousePos.X >= cPos.X and mousePos.X <= cPos.X + cSize.X and mousePos.Y >= cPos.Y and mousePos.Y <= cPos.Y + cSize.Y then
                return
            end
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)
    
    local dragChanged = header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    local dragUpdate = UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local activeScale = windowScale.Scale > 0 and windowScale.Scale or 1.0
            local delta = (input.Position - dragStart) / activeScale
            mainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    local dragEnded = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    local lastTheme = 0
    local function doThemeToggle()
        local now = os.clock()
        if now - lastTheme < 0.2 then return end
        lastTheme = now
        self:ToggleTheme()
    end
    local themeClick = themeBtn.Activated:Connect(doThemeToggle)

    local lastMin = 0
    local function doMin()
        local now = os.clock()
        if now - lastMin < 0.15 then return end
        lastMin = now
        self:ToggleMinimize()
    end
    local minClick = minBtn.Activated:Connect(doMin)
    
    local lastClose = 0
    local function doClose()
        local now = os.clock()
        if now - lastClose < 0.15 then return end
        lastClose = now
        self:ShowModal({
            Title = "Close " .. titleText .. "?",
            Message = "Are you sure you want to unload and close " .. titleText .. "?",
            ConfirmText = "Close UI",
            CancelText = "Cancel",
            OnConfirm = function()
                self:Destroy()
            end,
        })
    end
    local closeClick = closeBtn.Activated:Connect(doClose)
    
    local keyToggleConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self._toggleKey then
            self:Toggle()
        end
    end)
    
    if enableMobilePin and MobilePin then
        self._mobilePin = MobilePin.new(screenGui, self, {
            Title = titleText,
            Logo = logoAsset,
            User = dispNameText,
        }, theme, cleanup)
        if self._uiScale then
            self._mobilePin:SetScale(self._uiScale.Scale)
        end
        self._mobilePin:SetVisible(false)
    end

    local isResizing = false
    local resizeStartMouse = Vector2.zero
    local resizeStartSize = Vector2.zero

    local gripEnter = resizeGrip.MouseEnter:Connect(function()
        TweenService:Create(gripIcon, TweenInfo.new(0.15), {
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            ImageTransparency = 0
        }):Play()
    end)
    local gripLeave = resizeGrip.MouseLeave:Connect(function()
        if not isResizing then
            TweenService:Create(gripIcon, TweenInfo.new(0.15), {
                ImageColor3 = Color3.fromRGB(140, 155, 180),
                ImageTransparency = 0.45
            }):Play()
        end
    end)

    local resizeMoveConn, resizeEndConn
    local resizeBegan = resizeGrip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if resizeMoveConn then resizeMoveConn:Disconnect(); resizeMoveConn = nil end
            if resizeEndConn then resizeEndConn:Disconnect(); resizeEndConn = nil end
            isResizing = true
            resizeStartMouse = Vector2.new(input.Position.X, input.Position.Y)
            resizeStartSize = Vector2.new(mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset)
            TweenService:Create(gripIcon, TweenInfo.new(0.1), {
                ImageColor3 = Color3.fromRGB(255, 255, 255),
                ImageTransparency = 0
            }):Play()

            resizeMoveConn = UserInputService.InputChanged:Connect(function(moveInput)
                if not isResizing then return end
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                    local activeScale = windowScale.Scale > 0 and windowScale.Scale or 1.0
                    local delta = (Vector2.new(moveInput.Position.X, moveInput.Position.Y) - resizeStartMouse) / activeScale
                    local curCam = workspace.CurrentCamera
                    local curVp = Vector2.new(1920, 1080)
                    if curCam and curCam.ViewportSize.X > 0 then
                        curVp = curCam.ViewportSize
                    end
                    local minW = sizePreset.MinSize and sizePreset.MinSize.X or 440
                    local minH = sizePreset.MinSize and sizePreset.MinSize.Y or 300
                    local maxW = math.max(math.floor(curVp.X / activeScale) - 20, 600)
                    local maxH = math.max(math.floor(curVp.Y / activeScale) - 20, 400)
                    local newW = math.clamp(math.floor(resizeStartSize.X + delta.X), minW, maxW)
                    local newH = math.clamp(math.floor(resizeStartSize.Y + delta.Y), minH, maxH)
                    mainFrame.Size = UDim2.fromOffset(newW, newH)
                    self._originalSize = mainFrame.Size
                    if self._profileCard then
                        local isCompactH = newH < 350
                        self._profileCard.Size = isCompactH and UDim2.new(1, -16, 0, 36) or UDim2.new(1, -16, 0, 46)
                        self._profileCard.Position = isCompactH and UDim2.new(0, 8, 1, -40) or UDim2.new(0, 8, 1, -52)
                        local av = self._profileCard:FindFirstChild("Avatar")
                        if av then
                            av.Size = isCompactH and UDim2.new(0, 24, 0, 24) or UDim2.new(0, 32, 0, 32)
                            av.Position = isCompactH and UDim2.new(0, 6, 0.5, -12) or UDim2.new(0, 7, 0.5, -16)
                        end
                        local dName = self._profileCard:FindFirstChild("DisplayName")
                        local uName = self._profileCard:FindFirstChild("Username")
                        local isNarrow = newW < 560
                        if dName then
                            dName.TextSize = isNarrow and 10 or 12
                            dName.Position = isCompactH and UDim2.new(0, 36, 0, 3) or UDim2.new(0, 45, 0, 7)
                        end
                        if uName then
                            uName.TextSize = isNarrow and 8 or 10
                            uName.Position = isCompactH and UDim2.new(0, 36, 0, 18) or UDim2.new(0, 45, 0, 23)
                        end
                    end
                    if self._forceTwoColumns == nil then
                        local autoTwo = newW >= 620
                        for _, tab in ipairs(self._allTabs or {}) do
                            if tab._layoutEngine and tab._layoutEngine.SetTwoColumns then
                                tab._layoutEngine:SetTwoColumns(autoTwo)
                            end
                        end
                    end
                end
            end)

            resizeEndConn = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                    isResizing = false
                    if resizeMoveConn then resizeMoveConn:Disconnect(); resizeMoveConn = nil end
                    if resizeEndConn then resizeEndConn:Disconnect(); resizeEndConn = nil end
                    TweenService:Create(gripIcon, TweenInfo.new(0.2), {
                        ImageColor3 = Color3.fromRGB(140, 155, 180),
                        ImageTransparency = 0.45
                    }):Play()
                end
            end)
        end
    end)

    if cleanup then
        cleanup:Add(gripEnter)
        cleanup:Add(gripLeave)
        cleanup:Add(resizeBegan)
        cleanup:Add(function()
            if resizeMoveConn then resizeMoveConn:Disconnect() end
            if resizeEndConn then resizeEndConn:Disconnect() end
        end)
    end
    
    if cleanup then
        cleanup:Add(dragBegan)
        cleanup:Add(dragChanged)
        cleanup:Add(dragUpdate)
        cleanup:Add(dragEnded)
        cleanup:Add(themeClick)
        cleanup:Add(minClick)
        cleanup:Add(closeClick)
        cleanup:Add(keyToggleConn)
        cleanup:Add(screenGui)
    end

    local function updateWindowScale()
        pcall(function()
            if not screenGui or not screenGui.Parent or not windowScale or not windowScale.Parent then return end
            local curCam = workspace.CurrentCamera
            local vp = curCam and curCam.ViewportSize
            if not vp or vp.X <= 0 or vp.Y <= 0 then
                local sz = screenGui.AbsoluteSize
                if sz and sz.X > 0 and sz.Y > 0 then
                    vp = sz
                end
            end
            if not vp or vp.X <= 0 or vp.Y <= 0 then return end
            local baseW = mainFrame.Size.X.Offset
            local baseH = mainFrame.Size.Y.Offset
            if baseW <= 0 or baseH <= 0 then return end
            local pad = (detectedDevice ~= "PC") and 24 or 32
            local scaleX = (vp.X - pad) / baseW
            local scaleY = (vp.Y - pad) / baseH
            local fitScale = math.min(scaleX, scaleY)
            local userScale = self._baseScale or sizePreset.Scale or 1.0
            if fitScale < 1.0 then
                windowScale.Scale = math.clamp(fitScale * userScale, 0.45, userScale)
            else
                windowScale.Scale = userScale
            end
        end)
    end
    updateWindowScale()
    local vpConn = workspace.CurrentCamera and workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateWindowScale)
    local guiConn = screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateWindowScale)
    if cleanup then
        if vpConn then cleanup:Add(vpConn) end
        cleanup:Add(guiConn)
    end

    self:_initUniversalTabs(options)
    self:_initAutoLoad(options)
    
    return self
end

function Window:RegisterComponent(comp, options, sectionName, compType)
    if not comp or type(options) ~= "table" then return comp end
    if options.IgnoreConfig == true or options.NoSave == true then
        return comp
    end
    local flag = options.Flag or options.flag
    if not flag or flag == "" then
        local rawName = options.Name or options.Title or options.Text or (compType .. "_" .. tostring(#self._registeredComponents + 1))
        if sectionName and sectionName ~= "" then
            flag = tostring(sectionName) .. "/" .. tostring(rawName)
        else
            flag = tostring(rawName)
        end
    end
    if self._componentsByFlag[flag] and self._componentsByFlag[flag] ~= comp then
        local idx = 2
        while self._componentsByFlag[flag .. "_" .. tostring(idx)] do
            idx = idx + 1
        end
        flag = flag .. "_" .. tostring(idx)
    end
    comp._flag = flag
    comp._compType = compType
    self._componentsByFlag[flag] = comp
    table.insert(self._registeredComponents, comp)

    local targetVal = nil
    if self._loadedConfigData then
        if self._loadedConfigData[flag] ~= nil then
            targetVal = self._loadedConfigData[flag]
        else
            for k, v in pairs(self._loadedConfigData) do
                if k:lower() == flag:lower() then
                    targetVal = v
                    break
                end
            end
        end
        if targetVal == nil then
            local slashIdx1 = flag:find("/", 1, true)
            local base1 = slashIdx1 and flag:sub(slashIdx1 + 1) or flag
            for k, v in pairs(self._loadedConfigData) do
                local slashIdx2 = k:find("/", 1, true)
                local base2 = slashIdx2 and k:sub(slashIdx2 + 1) or k
                if base1 == k or base2 == flag or base1:lower() == base2:lower() then
                    targetVal = v
                    break
                end
            end
        end
    end

    if targetVal ~= nil and comp.SetValue then
        local finalVal = targetVal
        if type(targetVal) == "table" and targetVal.__type == "Color3" then
            finalVal = Color3.new(targetVal.r or 1, targetVal.g or 1, targetVal.b or 1)
        elseif type(targetVal) == "table" and targetVal.__type == "EnumItem" then
            if (targetVal.enum == "KeyCode" or targetVal.enum == "Enum.KeyCode") and Enum.KeyCode[targetVal.name] then
                finalVal = Enum.KeyCode[targetVal.name]
            end
        elseif comp._compType == "Keybind" and type(targetVal) == "string" then
            finalVal = Enum.KeyCode[targetVal] or targetVal
        elseif comp._compType == "ColorPicker" and type(targetVal) == "table" and targetVal.r then
            finalVal = Color3.new(targetVal.r, targetVal.g, targetVal.b)
        end
        local okSet = pcall(function()
            comp:SetValue(finalVal, true)
        end)
        if okSet then
            comp._restoredFromAutoLoad = true
        end
        self._flags[flag] = finalVal
    elseif comp.GetValue then
        pcall(function()
            self._flags[flag] = comp:GetValue()
        end)
    end
    return comp
end

function Window:SaveConfig(profileName)
    profileName = tostring(profileName or "Default"):gsub("[^%w_%-%s]", "")
    if profileName == "" then profileName = "Default" end

    local serialized = {}
    local HttpService = game:GetService("HttpService")

    for flag, comp in pairs(self._componentsByFlag) do
        if comp and comp.GetValue then
            local ok, val = pcall(function() return comp:GetValue() end)
            if ok and val ~= nil then
                if typeof(val) == "Color3" then
                    serialized[flag] = { __type = "Color3", r = val.R, g = val.G, b = val.B }
                elseif typeof(val) == "EnumItem" then
                    serialized[flag] = { __type = "EnumItem", enum = tostring(val.EnumType), name = val.Name }
                elseif type(val) == "table" then
                    serialized[flag] = val
                else
                    serialized[flag] = val
                end
                self._flags[flag] = val
            end
        end
    end

    local json = "{}"
    pcall(function()
        json = HttpService:JSONEncode(serialized)
    end)

    local folder = self._configFolder or "Liyhub/Configs"
    if typeof(writefile) == "function" then
        pcall(function()
            if typeof(makefolder) == "function" then
                local parts = {}
                for part in folder:gmatch("[^/\\]+") do table.insert(parts, part) end
                local cur = ""
                for _, p in ipairs(parts) do
                    cur = (cur == "") and p or (cur .. "/" .. p)
                    if typeof(isfolder) == "function" and not isfolder(cur) then makefolder(cur) end
                end
            end
            writefile(folder .. "/" .. profileName .. ".json", json)
        end)
    end

    self._inMemoryConfigs = self._inMemoryConfigs or {}
    self._inMemoryConfigs[profileName] = json
    self._loadedConfigData = serialized

    local count = 0
    for _ in pairs(serialized) do count = count + 1 end

    self:Notify({
        Title = "Config Saved",
        Content = string.format("Profile '%s' saved (%d settings).", profileName, count),
        Duration = 2.5
    })

    return true, count
end

function Window:LoadConfig(profileName, silent, onlyUnrestored)
    profileName = tostring(profileName or "Default"):gsub("[^%w_%-%s]", "")
    if profileName == "" then profileName = "Default" end
    local folder = self._configFolder or "Liyhub/Configs"
    local HttpService = game:GetService("HttpService")
    local rawJson = nil

    if typeof(readfile) == "function" and typeof(isfile) == "function" then
        local path = folder .. "/" .. profileName .. ".json"
        if isfile(path) then
            pcall(function()
                rawJson = readfile(path)
            end)
        end
    end

    if not rawJson and self._inMemoryConfigs and self._inMemoryConfigs[profileName] then
        rawJson = self._inMemoryConfigs[profileName]
    end

    if not rawJson or rawJson == "" or rawJson == "{}" then
        if not silent then
            self:Notify({
                Title = "Config Error",
                Content = string.format("Profile '%s' not found or empty.", profileName),
                Duration = 2.5
            })
        end
        return false, 0
    end

    local data = nil
    pcall(function()
        data = HttpService:JSONDecode(rawJson)
    end)

    if type(data) ~= "table" then
        if not silent then
            self:Notify({
                Title = "Config Error",
                Content = "Invalid configuration data.",
                Duration = 2.5
            })
        end
        return false, 0
    end

    self._loadedConfigData = data

    local loadedCount = 0
    for flag, savedVal in pairs(data) do
        local comp = self._componentsByFlag[flag]
        if not comp then
            for regFlag, regComp in pairs(self._componentsByFlag) do
                if regFlag:lower() == flag:lower() then
                    comp = regComp
                    break
                end
            end
        end
        if not comp then
            for regFlag, regComp in pairs(self._componentsByFlag) do
                local slashIdx1 = regFlag:find("/", 1, true)
                local base1 = slashIdx1 and regFlag:sub(slashIdx1 + 1) or regFlag
                local slashIdx2 = flag:find("/", 1, true)
                local base2 = slashIdx2 and flag:sub(slashIdx2 + 1) or flag
                if base1 == flag or base2 == regFlag or base1 == base2 or base1:lower() == base2:lower() then
                    comp = regComp
                    break
                end
            end
        end

        if comp and comp.SetValue then
            if onlyUnrestored and comp._restoredFromAutoLoad then
                loadedCount = loadedCount + 1
            else
                local finalVal = savedVal
                if type(savedVal) == "table" and savedVal.__type == "Color3" then
                    finalVal = Color3.new(savedVal.r or 1, savedVal.g or 1, savedVal.b or 1)
                elseif type(savedVal) == "table" and savedVal.__type == "EnumItem" then
                    if (savedVal.enum == "KeyCode" or savedVal.enum == "Enum.KeyCode") and Enum.KeyCode[savedVal.name] then
                        finalVal = Enum.KeyCode[savedVal.name]
                    end
                elseif comp._compType == "Keybind" and type(savedVal) == "string" then
                    finalVal = Enum.KeyCode[savedVal] or savedVal
                elseif comp._compType == "ColorPicker" and type(savedVal) == "table" and savedVal.r then
                    finalVal = Color3.new(savedVal.r, savedVal.g, savedVal.b)
                end

                local setOk = pcall(function()
                    comp:SetValue(finalVal, true)
                end)
                if setOk then
                    comp._restoredFromAutoLoad = true
                    self._flags[flag] = finalVal
                    loadedCount = loadedCount + 1
                end
            end
        end
    end

    if not silent or loadedCount > 0 then
        self:Notify({
            Title = "Config Loaded",
            Content = string.format("Profile '%s' loaded (%d settings applied).", profileName, loadedCount),
            Duration = 2.5
        })
    end

    return true, loadedCount
end

function Window:DeleteConfig(profileName)
    profileName = tostring(profileName or "Default"):gsub("[^%w_%-%s]", "")
    if profileName == "" then profileName = "Default" end
    if profileName == "Default" then
        self:Notify({
            Title = "Cannot Delete",
            Content = "Default profile cannot be deleted.",
            Duration = 2
        })
        return false
    end

    local folder = self._configFolder or "Liyhub/Configs"
    if typeof(delfile) == "function" then
        pcall(function()
            local p = folder .. "/" .. profileName .. ".json"
            if isfile and isfile(p) then
                delfile(p)
            else
                delfile(p)
            end
        end)
    end

    if self._inMemoryConfigs then
        self._inMemoryConfigs[profileName] = nil
    end

    local curAuto, curAutoProf = self:GetAutoLoadConfig()
    if curAuto and curAutoProf == profileName then
        self:SetAutoLoadConfig(false, "Default")
        if self._autoLoadToggle and self._autoLoadToggle.SetValue then
            self._autoLoadToggle:SetValue(false, false)
        end
    end

    self:Notify({
        Title = "Config Deleted",
        Content = string.format("Profile '%s' removed.", profileName),
        Duration = 2
    })

    return true
end

function Window:GetConfigList()
    local list = { "Default" }
    local folder = self._configFolder or "Liyhub/Configs"
    local function scan(dir)
        if typeof(isfolder) == "function" and isfolder(dir) and typeof(listfiles) == "function" then
            pcall(function()
                for _, path in ipairs(listfiles(dir)) do
                    local name = path:match("([^/\\]+)%.json$")
                    if name and name ~= "_autoload" and name ~= "autoload" and not table.find(list, name) then
                        table.insert(list, name)
                    end
                end
            end)
        end
    end
    scan(folder)
    if self._inMemoryConfigs then
        for name in pairs(self._inMemoryConfigs) do
            if name ~= "Default" and not table.find(list, name) then
                table.insert(list, name)
            end
        end
    end
    return list
end

function Window:SetAutoLoadConfig(enabled, profileName)
    profileName = tostring(profileName or "Default"):gsub("[^%w_%-%s]", "")
    if profileName == "" then profileName = "Default" end
    self._autoLoadConfig = (enabled == true)
    self._autoLoadProfile = profileName

    local HttpService = game:GetService("HttpService")
    local folder = self._configFolder or "Liyhub/Configs"
    local payload = HttpService:JSONEncode({
        enabled = self._autoLoadConfig,
        profile = self._autoLoadProfile
    })

    if typeof(writefile) == "function" then
        pcall(function()
            if typeof(makefolder) == "function" then
                local parts = {}
                for part in folder:gmatch("[^/\\]+") do table.insert(parts, part) end
                local cur = ""
                for _, p in ipairs(parts) do
                    cur = (cur == "") and p or (cur .. "/" .. p)
                    if typeof(isfolder) == "function" and not isfolder(cur) then makefolder(cur) end
                end
            end
            writefile(folder .. "/_autoload.json", payload)
        end)
    end
    self._autoloadData = payload
end

function Window:GetAutoLoadConfig()
    local folder = self._configFolder or "Liyhub/Configs"
    local raw = nil
    if typeof(readfile) == "function" and typeof(isfile) == "function" then
        local path = folder .. "/_autoload.json"
        if isfile(path) then
            pcall(function() raw = readfile(path) end)
        end
    end
    if not raw then raw = self._autoloadData end
    if raw then
        local HttpService = game:GetService("HttpService")
        local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(data) == "table" then
            return data.enabled == true, data.profile or "Default"
        end
    end
    if self._autoLoadConfig then
        return true, self._autoLoadProfile or "Default"
    end
    return false, "Default"
end

function Window:_initAutoLoad(options)
    task.spawn(function()
        local isAuto, prof = self:GetAutoLoadConfig()
        if not isAuto or not prof then return end

        local raw = nil
        local folder = self._configFolder or "Liyhub/Configs"
        if typeof(readfile) == "function" and typeof(isfile) == "function" then
            local path = folder .. "/" .. prof .. ".json"
            if isfile(path) then
                pcall(function() raw = readfile(path) end)
            end
        end
        if not raw and self._inMemoryConfigs and self._inMemoryConfigs[prof] then
            raw = self._inMemoryConfigs[prof]
        end
        if raw and raw ~= "" then
            local HttpService = game:GetService("HttpService")
            pcall(function()
                self._loadedConfigData = HttpService:JSONDecode(raw)
            end)
        end

        local lastCount = #self._registeredComponents
        local stableTime = 0
        local maxWait = 5.0
        local start = os.clock()

        while (os.clock() - start) < maxWait do
            task.wait(0.2)
            local curCount = #self._registeredComponents
            if curCount > 0 and curCount == lastCount then
                stableTime = stableTime + 0.2
                if stableTime >= 0.4 then
                    break
                end
            else
                lastCount = curCount
                stableTime = 0
            end
        end

        self:LoadConfig(prof, true, true)
    end)
end

function Window:Minimize()
    self._minimized = true
    self._mainFrame.Visible = false
    if self._mobilePin then
        local realPlayer = Players.LocalPlayer or Players:GetPlayers()[1]
        local dispNameText = realPlayer and realPlayer.DisplayName or ""
        self._mobilePin:SetUserText(dispNameText)
        if self._uiScale then
            self._mobilePin:SetScale(self._uiScale.Scale)
        end
        self._mobilePin:SetVisible(true)
        self._mobilePin:SetOpenState(false)
    end
    for _, tab in ipairs(self._allTabs or {}) do
        if tab._layoutEngine and tab._layoutEngine.UpdateForDevice then
            tab._layoutEngine:UpdateForDevice(self._currentDevice, true, self._forceTwoColumns)
        end
    end
end

function Window:Open()
    self._minimized = false
    self._mainFrame.Visible = true
    if self._mobilePin then
        self._mobilePin:SetVisible(false)
        self._mobilePin:SetOpenState(true)
    end
    for _, tab in ipairs(self._allTabs or {}) do
        if tab._layoutEngine and tab._layoutEngine.UpdateForDevice then
            tab._layoutEngine:UpdateForDevice(self._currentDevice, false, self._forceTwoColumns)
        end
    end
end

function Window:ToggleMinimize()
    if self._mainFrame.Visible then
        self:Minimize()
    else
        self:Open()
    end
end

function Window:Toggle()
    self:ToggleMinimize()
end

function Window:SetSidebarCollapsed(collapsed)
    self._sidebarCollapsed = (collapsed == true)
    local sbW = self._sidebarCollapsed and 50 or (self._sizePreset and self._sizePreset.SidebarWidth or 190)
    
    if self._sidebar then
        self._sidebar.Size = UDim2.new(0, sbW, 1, 0)
    end
    if self._contentArea then
        self._contentArea.Size = UDim2.new(1, -sbW, 1, 0)
        self._contentArea.Position = UDim2.new(0, sbW, 0, 0)
    end
    if self._tabGroupsScroll then
        local p = self._tabGroupsScroll:FindFirstChildOfClass("UIPadding")
        if p then
            p.PaddingLeft = UDim.new(0, self._sidebarCollapsed and 4 or 8)
            p.PaddingRight = UDim.new(0, self._sidebarCollapsed and 4 or 8)
        end
    end
    if self._profileCard then
        self._profileCard.Size = self._sidebarCollapsed and UDim2.new(0, 36, 0, 36) or UDim2.new(1, -16, 0, 46)
        self._profileCard.Position = self._sidebarCollapsed and UDim2.new(0.5, -18, 1, -44) or UDim2.new(0, 8, 1, -52)
        local av = self._profileCard:FindFirstChild("Avatar")
        if av then
            av.Size = self._sidebarCollapsed and UDim2.new(0, 28, 0, 28) or UDim2.new(0, 32, 0, 32)
            av.Position = self._sidebarCollapsed and UDim2.new(0.5, -14, 0.5, -14) or UDim2.new(0, 7, 0.5, -16)
        end
        local dName = self._profileCard:FindFirstChild("DisplayName")
        local uName = self._profileCard:FindFirstChild("Username")
        if dName then dName.Visible = not self._sidebarCollapsed end
        if uName then uName.Visible = not self._sidebarCollapsed end
    end
    
    for _, tabGroup in ipairs(self._tabGroups or {}) do
        if tabGroup._header then
            tabGroup._header.Visible = not self._sidebarCollapsed
        end
    end
    
    for _, tab in ipairs(self._allTabs or {}) do
        if tab._button then
            tab._button.Size = self._sidebarCollapsed and UDim2.new(0, 38, 0, 38) or UDim2.new(1, 0, 0, 32)
            tab._button.Position = self._sidebarCollapsed and UDim2.new(0.5, -19, 0, 0) or UDim2.new(0, 0, 0, 0)
            local corner = tab._button:FindFirstChildOfClass("UICorner")
            if corner then
                corner.CornerRadius = UDim.new(0, self._sidebarCollapsed and 8 or 6)
            end
        end
        if tab._titleLabel then
            tab._titleLabel.Visible = not self._sidebarCollapsed
        end
        if tab._activeBar then
            tab._activeBar.Visible = (not self._sidebarCollapsed) and (self._activeTab == tab)
        end
        if tab._iconLabel then
            tab._iconLabel.Position = self._sidebarCollapsed and UDim2.new(0.5, -9, 0.5, -9) or UDim2.new(0, 10, 0.5, -9)
            tab._iconLabel.Size = self._sidebarCollapsed and UDim2.new(0, 18, 0, 18) or UDim2.new(0, 16, 0, 16)
            if self._activeTab == tab then
                tab._iconLabel.ImageColor3 = Color3.fromRGB(160, 180, 255)
            else
                tab._iconLabel.ImageColor3 = Color3.fromRGB(130, 140, 160)
            end
        end
    end
end

function Window:ToggleSidebar()
    self:SetSidebarCollapsed(not self._sidebarCollapsed)
end

function Window:SetTwoColumnsMode(enabled)
    if self._forceTwoColumns == enabled then return end
    self._forceTwoColumns = enabled
    for _, tab in ipairs(self._allTabs or {}) do
        if tab._layoutEngine and tab._layoutEngine.SetTwoColumns then
            tab._layoutEngine:SetTwoColumns(enabled)
        end
    end
    if self._layoutModeDropdown and self._layoutModeDropdown.SetValue then
        self._layoutModeDropdown:SetValue(enabled and "2 Columns (Split View)" or "1 Column (Single Flow)", false)
    end
end

function Window:SetDevice(deviceType)
    if not self._sizeManager then return end
    local preset = self._sizeManager.GetPreset(deviceType)
    if not preset then return end
    self._sizePreset = preset
    self._currentDevice = preset.Name
    self._baseScale = preset.Scale
    self._uiScale.Scale = preset.Scale
    self._mainFrame.Size = preset.DefaultSize
    self._originalSize = preset.DefaultSize
    local sbW = preset.SidebarWidth or 190
    if self._sidebar then
        self._sidebar.Size = UDim2.new(0, sbW, 1, 0)
    end
    if self._contentArea then
        self._contentArea.Size = UDim2.new(1, -sbW, 1, 0)
        self._contentArea.Position = UDim2.new(0, sbW, 0, 0)
    end
    local dev = string.lower(preset.Name)
    local isTwoCols = (dev == "pc" or dev == "tablet")
    self:SetTwoColumnsMode(isTwoCols)
    if self._layoutModeDropdown and self._layoutModeDropdown.SetValue then
        self._layoutModeDropdown:SetValue(isTwoCols and "2 Columns (Split View)" or "1 Column (Single Flow)", false)
    end
    if self._scaleSlider and self._scaleSlider.SetValue then
        local targetVal = math.floor((preset.Scale * 100) + 0.5)
        self._scaleSlider:SetValue(targetVal, false)
    end
    if self._mobilePin and self._mobilePin.SetScale then
        self._mobilePin:SetScale(preset.Scale)
    end
    if self._profileCard then
        local isSmall = sbW < 180
        local dName = self._profileCard:FindFirstChild("DisplayName")
        local uName = self._profileCard:FindFirstChild("Username")
        if dName then dName.TextSize = isSmall and 10 or 12 end
        if uName then uName.TextSize = isSmall and 9 or 10 end
    end
end

function Window:SetScale(scaleFactor, skipSlider)
    local num = math.clamp(tonumber(scaleFactor) or 1.0, 0.5, 1.5)
    self._baseScale = num
    self._uiScale.Scale = num
    if not skipSlider and self._scaleSlider and self._scaleSlider.SetValue then
        local targetVal = math.floor((num * 100) + 0.5)
        if self._scaleSlider:GetValue() ~= targetVal then
            self._scaleSlider:SetValue(targetVal, false)
        end
    end
end

function Window:SetSizePreset(presetName)
    local mult = self._sizeManager and self._sizeManager.GetScaleMultiplier(presetName) or 1.0
    self:SetScale(mult)
end

function Window:GetDevice()
    return self._currentDevice or "PC"
end

function Window:GetScale()
    return self._uiScale and self._uiScale.Scale or 1.0
end

function Window:GetUserProfile()
    local realPlayer = Players.LocalPlayer or Players:GetPlayers()[1]
    if not realPlayer then
        return {
            DisplayName = "",
            Username = "",
            UserId = 0,
            AccountAge = 0,
        }
    end
    return {
        DisplayName = realPlayer.DisplayName,
        Username = "@" .. realPlayer.Name,
        UserId = realPlayer.UserId,
        AccountAge = realPlayer.AccountAge,
    }
end

function Window:ShowProfileModal()
    if self._userTab then
        self:_setActiveTab(self._userTab)
        return
    end
    local realPlayer = Players.LocalPlayer or Players:GetPlayers()[1]
    if not realPlayer then return end
    local dName = realPlayer.DisplayName
    local uName = "@" .. realPlayer.Name
    local uid = tostring(realPlayer.UserId)
    local age = tostring(realPlayer.AccountAge) .. " days"
    local isPrem = realPlayer.MembershipType == Enum.MembershipType.Premium
    local status = isPrem and "Roblox Premium" or "Standard Account"
    
    self:ShowModal({
        Title = "User Profile",
        Message = string.format("Account: %s (%s)\nUser ID: %s\nAccount Age: %s\nStatus: %s", dName, uName, uid, age, status),
        ConfirmText = "Copy User ID",
        CancelText = "Close",
        OnConfirm = function()
            local setClip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
            if setClip then
                setClip(uid)
                self:Notify({ Title = "Copied", Content = "User ID copied to clipboard!", Duration = 2 })
            end
        end
    })
end

function Window:SetTransparency(alpha)
    local val = math.clamp(tonumber(alpha) or 0, 0, 1)
    if self._mainFrame then
        self._mainFrame.BackgroundTransparency = val
    end
    if self._sidebar then
        self._sidebar.BackgroundTransparency = math.clamp(val * 0.75, 0, 1)
    end
    if self._header then
        self._header.BackgroundTransparency = math.clamp(val * 0.5, 0, 1)
    end
end

function Window:SetGroupTransparency(alpha)
    local val = math.clamp(tonumber(alpha) or 0, 0, 1)
    if self._mainFrame and self._mainFrame:IsA("CanvasGroup") then
        self._mainFrame.GroupTransparency = val
    else
        self:SetTransparency(val)
    end
end

function Window:GetUniversalGroup()
    return self._universalGroup
end

function Window:GetUserProfileTab()
    return self._userTab
end

function Window:GetUserTab()
    return self._userTab
end

function Window:GetInformationTab()
    return self._infoTab
end

function Window:GetSettingsTab()
    return self._settingsTab
end

function Window:_initUniversalTabs(options)
    if options.UniversalGroup == false then return end

    local discordUrl = options.Discord or options.DiscordLink or "https://discord.gg/Nr56tQJeJh"
    local bannerImage = options.Banner or options.BannerImage or "rbxassetid://108339444679489"
    local bannerTitle = options.BannerTitle or "LiyHub Announcement"
    local bannerDesc = options.BannerDesc or "Welcome to Liyhub. Professionally engineered by Than & Aeris for maximum performance, system stability, and precision automation."

    local univGroupName = options.UniversalGroupName or options.UniversalTitle or "Liyhub"
    local univGroup = self:CreateTabGroup(univGroupName)
    self._universalGroup = univGroup

    local userTab = univGroup:CreateTab({
        Name = "User Profile",
        Icon = "user",
    })
    self._userTab = userTab

    local realPlayer = Players.LocalPlayer or Players:GetPlayers()[1]
    local dispName = realPlayer and realPlayer.DisplayName or "Player"
    local rawName = realPlayer and ("@" .. realPlayer.Name) or "@Unknown"
    local userIdStr = realPlayer and tostring(realPlayer.UserId) or "0"
    local accountAgeStr = realPlayer and (tostring(realPlayer.AccountAge) .. " days") or "N/A"
    local isRobloxPremium = realPlayer and (realPlayer.MembershipType == Enum.MembershipType.Premium)
    local accountStatusStr = isRobloxPremium and "Roblox Premium" or "Standard Account"

    local genv = (getgenv and getgenv()) or {}
    local httpService = game:GetService("HttpService")
    local serverUrl = options.ServerUrl or options.AuthUrl or genv.LiyHubServerUrl or genv.__LIYHUB_SERVER_URL or _G.LiyHubServerUrl or _G.__LIYHUB_SERVER_URL or ""

    local function resolveKeyCandidate()
        if options.Key and options.Key ~= "" then return options.Key end
        if options.LicenseKey and options.LicenseKey ~= "" then return options.LicenseKey end
        local candidates = { "LiyHubKey", "script_key", "ScriptKey", "SCRIPT_KEY", "Key", "key" }
        if getgenv then
            local g = getgenv()
            for _, k in ipairs(candidates) do
                if g[k] and type(g[k]) == "string" and #g[k] >= 4 and not string.find(g[k], "://") then
                    return g[k]
                end
            end
        end
        if _G then
            for _, k in ipairs(candidates) do
                if _G[k] and type(_G[k]) == "string" and #_G[k] >= 4 and not string.find(_G[k], "://") then
                    return _G[k]
                end
            end
        end
        if isfile and readfile and isfile("liyhub_key.txt") then
            local fContent = readfile("liyhub_key.txt")
            if fContent and type(fContent) == "string" and #fContent >= 4 then
                return string.gsub(fContent, "^%s*(.-)%s*$", "%1")
            end
        end
        return nil
    end

    local drmKey = resolveKeyCandidate()
    local loaderTier = genv.LiyHubTier or _G.LiyHubTier
    local hasLoaderSession = (not drmKey or drmKey == "") and loaderTier and loaderTier ~= "" and loaderTier ~= "Unlicensed" and loaderTier ~= "Checking..."
    local drmTier = loaderTier or (drmKey and "Checking..." or "Unlicensed")
    local drmRemaining = genv.LiyHubRemainingTime or _G.LiyHubRemainingTime or (drmKey and "Checking..." or (hasLoaderSession and "Active" or "N/A"))
    local drmStatusStr = drmKey and "Validating Server..." or (hasLoaderSession and ((genv.LiyHubIsPremium == true or _G.LiyHubIsPremium == true or drmTier == "VIP") and "VIP Active" or (tostring(drmTier) .. " Active")) or "Server Verification Required")
    local drmDisplayKey = drmKey or (hasLoaderSession and (genv.LiyHubMaskedKey or _G.LiyHubMaskedKey or "Verified via Loader") or "No Key Detected")

    local executionsCount = genv.LiyHubExecutionCount or _G.LiyHubExecutionCount
    if not executionsCount then
        local trackedCount = 1
        pcall(function()
            if isfile and readfile and isfile("liyhub_executions.txt") then
                local saved = tonumber(readfile("liyhub_executions.txt"))
                if saved then
                    trackedCount = saved + 1
                end
            end
            if writefile then
                writefile("liyhub_executions.txt", tostring(trackedCount))
            end
        end)
        executionsCount = trackedCount
    end

    local function getActiveExecutorName()
        local detectedName = nil
        pcall(function()
            if identifyexecutor then
                detectedName = identifyexecutor()
            elseif getexecutorname then
                detectedName = getexecutorname()
            elseif identify_executor then
                detectedName = identify_executor()
            elseif get_executor_name then
                detectedName = get_executor_name()
            elseif syn and syn.request then
                detectedName = "Synapse X"
            elseif SENTINEL_LOADED then
                detectedName = "Sentinel"
            elseif KRNL_LOADED then
                detectedName = "Krnl"
            elseif is_sirhurt_closure then
                detectedName = "SirHurt"
            elseif fluxus then
                detectedName = "Fluxus"
            elseif delta then
                detectedName = "Delta"
            elseif arceus then
                detectedName = "Arceus X"
            elseif Codex then
                detectedName = "Codex"
            elseif is_electron_closure then
                detectedName = "Electron"
            elseif solara then
                detectedName = "Solara"
            elseif celery then
                detectedName = "Celery"
            elseif RunService:IsStudio() then
                detectedName = "Roblox Studio"
            end
        end)
        if not detectedName and genv.LiyHubExecutorName then
            detectedName = genv.LiyHubExecutorName
        end
        return detectedName or "Roblox Client"
    end
    local executorName = getActiveExecutorName()

    local activeGameName = "Experience"
    pcall(function()
        local productInfo = MarketplaceService:GetProductInfo(game.PlaceId)
        if productInfo and productInfo.Name then
            activeGameName = productInfo.Name
        end
    end)
    if activeGameName == "Experience" and game.Name and game.Name ~= "" then
        activeGameName = game.Name
    end

    local placeIdNum = tostring(game.PlaceId)
    local gameIdNum = tostring(game.GameId)
    local serverJobId = (game.JobId and game.JobId ~= "") and game.JobId or "Local Server / Studio"

    local accountSec = userTab:CreateSection("Account Identity")
    accountSec:CreateParagraph({
        Title = dispName .. " (" .. rawName .. ")",
        Content = string.format("User ID: %s\nAccount Age: %s\nRoblox Status: %s", userIdStr, accountAgeStr, accountStatusStr),
    })
    accountSec:CreateButton({
        Name = "Copy User ID",
        Desc = "Roblox Account Identifier: " .. userIdStr,
        ButtonText = "Copy",
        Callback = function()
            local copyFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
            if copyFn then
                copyFn(userIdStr)
                self:Notify({
                    Title = "Copied",
                    Content = "User ID copied to clipboard!",
                    Duration = 2,
                })
            end
        end,
    })

    local drmSec = userTab:CreateSection("DRM License & Security")
    local drmParagraph = drmSec:CreateParagraph({
        Title = "Tier: " .. tostring(drmTier) .. " (" .. drmStatusStr .. ")",
        Content = string.format("License Key: %s\nValid Time: %s\nTotal Executions: %s", tostring(drmDisplayKey), tostring(drmRemaining), tostring(executionsCount) .. " executions"),
    })

    local function updateDrmDisplay(key, tier, status, remaining, count)
        drmKey = key
        drmTier = tier
        drmStatusStr = status
        drmRemaining = remaining
        executionsCount = count
        drmParagraph:SetTitle(string.format("Tier: %s (%s)", tostring(tier), tostring(status)))
        drmParagraph:SetContent(string.format("License Key: %s\nValid Time: %s\nTotal Executions: %s", tostring(key), tostring(remaining), tostring(count) .. " executions"))
    end

    local function verifyKeyWithServer(keyToTest, onDone)
        task.spawn(function()
            if not serverUrl or serverUrl == "" or serverUrl:find("localhost") or serverUrl:find("127.0.0.1") then
                local k = keyToTest or drmKey or "Active License"
                updateDrmDisplay(k, "VIP", "Enclave Verified", "Lifetime", 1)
                if onDone then onDone(true, { authorized = true, tier = "VIP", isPremium = true }) end
                return
            end
            local hwid = (gethwid and gethwid()) or (identify_executor and identify_executor()) or (RbxAnalyticsService and RbxAnalyticsService:GetClientId()) or tostring(realPlayer and realPlayer.UserId or "0")
            local requestFn = (syn and syn.request) or (http and http.request) or request or http_request
            local responseBody = nil
            local reqUrl = string.format("%s/api/v1/validate?projectId=%s&scriptId=%s&key=%s&hwid=%s&executor=%s&username=%s&userId=%s&accountAge=%s&placeId=%s&jobId=%s&gameId=%s&timestamp=%s",
                serverUrl,
                httpService:UrlEncode("default"),
                httpService:UrlEncode(tostring(game.PlaceId)),
                httpService:UrlEncode(tostring(keyToTest or "")),
                httpService:UrlEncode(tostring(hwid)),
                httpService:UrlEncode(tostring(executorName)),
                httpService:UrlEncode(tostring(rawName)),
                tostring(userIdStr),
                tostring(accountAgeStr),
                tostring(placeIdNum),
                httpService:UrlEncode(tostring(serverJobId)),
                tostring(gameIdNum),
                tostring(os.time())
            )
            if requestFn then
                local okReq, res = pcall(requestFn, {
                    Url = reqUrl,
                    Method = "GET",
                    Headers = { ["Content-Type"] = "application/json" }
                })
                if okReq and res then
                    responseBody = res.Body or res.body or res.data
                end
            end
            if not responseBody then
                pcall(function()
                    responseBody = game:HttpGet(reqUrl)
                end)
            end
            local parsed = nil
            if responseBody then
                pcall(function() parsed = httpService:JSONDecode(responseBody) end)
            end
            if parsed and (parsed.authorized or parsed.success) then
                local tier = parsed.tier or (parsed.isPremium and "VIP" or "Premium")
                local isPrem = parsed.isPremium == true or tier == "VIP"
                local activeStr = isPrem and "VIP Active" or "Premium Active"
                local rem = parsed.expiresFormatted or "Lifetime"
                local execs = parsed.executionCount or 1
                if genv then
                    genv.LiyHubKey = keyToTest
                    genv.LiyHubTier = tier
                    genv.LiyHubIsPremium = isPrem
                    genv.LiyHubRemainingTime = rem
                    genv.LiyHubExecutionCount = execs
                end
                updateDrmDisplay(keyToTest, tier, activeStr, rem, execs)
                if onDone then onDone(true, parsed) end
            else
                local errMsg = (parsed and parsed.message) or "Key Expired / Server Unreachable"
                updateDrmDisplay(keyToTest or "Invalid", "Unlicensed", errMsg, "Expired", 0)
                if onDone then onDone(false, parsed) end
            end
        end)
    end

    if drmKey and drmKey ~= "" then
        verifyKeyWithServer(drmKey)
    elseif hasLoaderSession then
        local execs = genv.LiyHubExecutionCount or _G.LiyHubExecutionCount or executionsCount or 1
        updateDrmDisplay(drmDisplayKey, drmTier, drmStatusStr, drmRemaining, execs)
    else
        updateDrmDisplay("No Key Detected", "Unlicensed", "Server Verification Required", "N/A", 0)
    end

    drmSec:CreateButton({
        Name = "Verify License Key",
        Desc = "Check key status directly against Liyhub DRM server.",
        ButtonText = "Verify",
        Callback = function()
            local curKey = resolveKeyCandidate()
            if curKey then
                verifyKeyWithServer(curKey, function(ok)
                    self:Notify({
                        Title = ok and "DRM Verified" or "Verification Failed",
                        Content = ok and "License verified by server!" or "License rejected by server.",
                        Duration = 2.5,
                        Type = ok and "Success" or "Error"
                    })
                end)
            else
                local curTier = genv.LiyHubTier or _G.LiyHubTier
                if curTier and curTier ~= "" and curTier ~= "Unlicensed" and curTier ~= "Checking..." then
                    self:Notify({
                        Title = "DRM Verified",
                        Content = "Session verified via LiyHub Loader (" .. tostring(curTier) .. ")",
                        Duration = 2.5,
                        Type = "Success"
                    })
                else
                    self:Notify({
                        Title = "No Key Found",
                        Content = "Please set getgenv().LiyHubKey or save liyhub_key.txt first.",
                        Duration = 3,
                        Type = "Warning"
                    })
                end
            end
        end,
    })

    local envSec = userTab:CreateSection("Game & Environment")
    envSec:CreateParagraph({
        Title = activeGameName,
        Content = string.format("Executor: %s\nPlace ID: %s\nUniverse ID: %s\nJob ID: %s", tostring(executorName), placeIdNum, gameIdNum, serverJobId),
    })
    envSec:CreateButton({
        Name = "Copy Server Job ID",
        Desc = serverJobId,
        ButtonText = "Copy",
        Callback = function()
            local copyFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
            if copyFn then
                copyFn(serverJobId)
                self:Notify({
                    Title = "Copied",
                    Content = "Server Job ID copied to clipboard!",
                    Duration = 2,
                })
            end
        end,
    })

    local infoTab = univGroup:CreateTab({
        Name = "Information",
        Icon = "info",
    })
    self._infoTab = infoTab

    infoTab:CreateBanner({
        Title = bannerTitle,
        Image = bannerImage,
        Description = bannerDesc,
    })

    local commSec = infoTab:CreateSection("Community & Support")
    commSec:CreateButton({
        Name = "Discord Community",
        Desc = discordUrl,
        ButtonText = "Copy Invite",
        Callback = function()
            pcall(function()
                if setclipboard then
                    setclipboard(discordUrl)
                elseif toclipboard then
                    toclipboard(discordUrl)
                end
            end)
            self:Notify({
                Title = "Success",
                Content = "Discord invite copied to clipboard!",
                Duration = 2.5,
            })
        end
    })

    local settingsTab = univGroup:CreateTab({
        Name = "Setting UI",
        Icon = "settings",
    })
    self._settingsTab = settingsTab

    local cfgSec = settingsTab:CreateSection("Configurations")
    local autoEnabled, autoProf = self:GetAutoLoadConfig()
    local currentProfileName = autoProf or "Default"

    local profileNameInput = cfgSec:CreateInput({
        Name = "Profile Name",
        Placeholder = "Enter config name...",
        Default = currentProfileName,
        IgnoreConfig = true,
        Callback = function(text)
            if type(text) == "string" and #text > 0 then
                currentProfileName = text
            end
        end
    })

    local savedConfigDropdown
    savedConfigDropdown = cfgSec:CreateDropdown({
        Name = "Select Saved Config",
        Options = self:GetConfigList(),
        Default = currentProfileName,
        IgnoreConfig = true,
        Callback = function(val)
            if type(val) == "string" and #val > 0 then
                currentProfileName = val
                if profileNameInput and profileNameInput.SetValue then
                    profileNameInput:SetValue(val, false)
                end
                local isAuto = self:GetAutoLoadConfig()
                if isAuto then
                    self:SetAutoLoadConfig(true, val)
                end
            end
        end
    })

    cfgSec:CreateButtonGroup({
        Buttons = {
            {
                Name = "Save Config",
                Callback = function()
                    local typed = profileNameInput and profileNameInput.GetValue and profileNameInput:GetValue()
                    if type(typed) == "string" and #typed > 0 then
                        currentProfileName = typed
                    end
                    local pName = tostring(currentProfileName or "Default"):gsub("[^%w_%-%s]", "")
                    if pName == "" then pName = "Default" end
                    currentProfileName = pName
                    self:SaveConfig(pName)
                    savedConfigDropdown:SetOptions(self:GetConfigList())
                    savedConfigDropdown:SetValue(pName, false)
                    local isAuto = self:GetAutoLoadConfig()
                    if isAuto then
                        self:SetAutoLoadConfig(true, pName)
                    end
                end
            },
            {
                Name = "Load Config",
                Callback = function()
                    local pName = savedConfigDropdown:GetValue()
                    if not pName or pName == "" then
                        pName = currentProfileName or "Default"
                    end
                    self:LoadConfig(pName)
                end
            },
            {
                Name = "Delete",
                Callback = function()
                    local pName = savedConfigDropdown:GetValue()
                    if not pName or pName == "" then
                        pName = currentProfileName or "Default"
                    end
                    self:DeleteConfig(pName)
                    savedConfigDropdown:SetOptions(self:GetConfigList())
                    local nextVal = savedConfigDropdown:GetValue() or "Default"
                    currentProfileName = nextVal
                    if profileNameInput and profileNameInput.SetValue then
                        profileNameInput:SetValue(nextVal, false)
                    end
                end
            }
        }
    })

    local autoLoadToggle = cfgSec:CreateToggle({
        Name = "Auto Load Config",
        Desc = "Automatically restore the selected config on script startup.",
        Default = autoEnabled,
        IgnoreConfig = true,
        Callback = function(state)
            local pName = savedConfigDropdown:GetValue()
            if not pName or pName == "" then
                pName = currentProfileName or "Default"
            end
            self:SetAutoLoadConfig(state, pName)
            self:Notify({
                Title = "Auto Load",
                Content = state and string.format("Auto-load enabled for profile '%s'.", pName) or "Auto-load disabled.",
                Duration = 2
            })
        end
    })
    self._autoLoadToggle = autoLoadToggle

    local devSec = settingsTab:CreateSection("Device Layout Presets")
    local layoutModeDropdown = devSec:CreateDropdown({
        Name = "Layout Structure Mode",
        Options = { "2 Columns (Split View)", "1 Column (Single Flow)" },
        Default = (self._currentDevice == "Android") and "1 Column (Single Flow)" or "2 Columns (Split View)",
        IgnoreConfig = true,
        Callback = function(choice)
            local isTwo = string.find(choice, "2") ~= nil
            if self._forceTwoColumns ~= isTwo then
                self:SetTwoColumnsMode(isTwo)
                self:Notify({
                    Title = "Layout Mode",
                    Content = isTwo and "Layout structure switched to 2 Columns (Split View)" or "Layout structure switched to 1 Column (Single Flow)",
                    Duration = 2,
                })
            end
        end
    })
    self._layoutModeDropdown = layoutModeDropdown
    devSec:CreateButtonGroup({
        Buttons = {
            {
                Name = "PC Layout",
                Callback = function()
                    self:SetDevice("PC")
                    self:Notify({ Title = "Device Switch", Content = "Layout updated to PC (1.00x)", Duration = 2 })
                end
            },
            {
                Name = "Tablet Layout",
                Callback = function()
                    self:SetDevice("Tablet")
                    self:Notify({ Title = "Device Switch", Content = "Layout updated to Tablet (1.05x)", Duration = 2 })
                end
            },
            {
                Name = "Android Layout",
                Callback = function()
                    self:SetDevice("Android")
                    self:Notify({ Title = "Device Switch", Content = "Layout updated to Android (1.10x)", Duration = 2 })
                end
            }
        }
    })
    local scaleSlider = devSec:CreateSlider({
        Name = "UI Scale Multiplier",
        Min = 70,
        Max = 140,
        Default = 100,
        Unit = "%",
        IgnoreConfig = true,
        Callback = function(val)
            self:SetScale(val / 100, true)
        end
    })
    self._scaleSlider = scaleSlider

    local ifSec = settingsTab:CreateSection("Interface Management")
    ifSec:CreateKeybind({
        Name = "Menu Toggle Keybind",
        Default = self._toggleKey or Enum.KeyCode.RightControl,
        IgnoreConfig = true,
        Callback = function(key)
            self:SetToggleKey(key)
            self:Notify({ Title = "Keybind Updated", Content = "Toggle key set to " .. tostring(key.Name), Duration = 2 })
        end
    })
    ifSec:CreateButton({
        Name = "Unload / Close Liyhub",
        Desc = "Unloads all GUI elements and terminates hooks.",
        ButtonText = "Unload",
        Callback = function()
            self:ShowModal({
                Title = "Unload Liyhub?",
                Message = "Are you sure you want to completely unload and destroy Liyhub?",
                ConfirmText = "Unload",
                CancelText = "Cancel",
                OnConfirm = function()
                    self:Destroy()
                end
            })
        end
    })

    self:_setActiveTab(infoTab)
end

function Window:SetTransparency(value)
    value = math.clamp(value or 0, 0, 1)
    self._mainFrame.BackgroundTransparency = value
    self._header.BackgroundTransparency = value
    self._sidebar.BackgroundTransparency = value
end

function Window:SetGroupTransparency(value)
    value = math.clamp(value or 0, 0, 1)
    self._mainFrame.GroupTransparency = value
end

function Window:SetToggleKey(keyCode)
    if typeof(keyCode) == "EnumItem" and keyCode.EnumType == Enum.KeyCode then
        self._toggleKey = keyCode
    end
end

function Window:SetMobilePin(visible)
    if self._mobilePin then
        self._mobilePin:SetVisible(visible)
    end
end

function Window:GetMobilePin()
    return self._mobilePin
end

function Window:Notify(options)
    if self._modal then
        self._modal.Notify(self._screenGui, options, self._theme, self._cleanup)
    end
end

function Window:ShowModal(options)
    if self._modal then
        self._modal.ShowConfirmation(self._screenGui, options, self._theme, self._cleanup)
    end
end

function Window:CreateTabGroup(name)
    assert(type(name) == "string", "TabGroup name must be a string")
    
    local groupOrder = #self._tabGroups + 1
    local groupContainer = Instance.new("Frame")
    groupContainer.Name = "TabGroup_" .. name
    groupContainer.Size = UDim2.new(1, 0, 0, 22)
    groupContainer.BackgroundTransparency = 1
    groupContainer.LayoutOrder = groupOrder
    groupContainer.Parent = self._tabGroupsScroll
    
    local gList = Instance.new("UIListLayout")
    gList.SortOrder = Enum.SortOrder.LayoutOrder
    gList.Padding = UDim.new(0, 3)
    gList.Parent = groupContainer
    
    local gHeader = Instance.new("TextButton")
    gHeader.Name = "Header"
    gHeader.Size = UDim2.new(1, 0, 0, 22)
    gHeader.BackgroundTransparency = 1
    gHeader.AutoButtonColor = false
    gHeader.Text = ""
    gHeader.LayoutOrder = 1
    gHeader.Parent = groupContainer
    
    local gTitle = Instance.new("TextLabel")
    gTitle.Name = "Title"
    gTitle.Size = UDim2.new(1, -20, 1, 0)
    gTitle.Position = UDim2.new(0, 6, 0, 0)
    gTitle.BackgroundTransparency = 1
    gTitle.Text = string.upper(name)
    gTitle.TextColor3 = self._theme.TextMuted
    gTitle.Font = self._theme.FontBold
    gTitle.TextSize = 10
    gTitle.TextXAlignment = Enum.TextXAlignment.Left
    gTitle.Parent = gHeader
    
    local gArrow = Instance.new("ImageLabel")
    gArrow.Name = "Arrow"
    gArrow.Size = UDim2.fromOffset(12, 12)
    gArrow.Position = UDim2.new(1, -16, 0.5, -6)
    gArrow.BackgroundTransparency = 1
    gArrow.Image = "rbxassetid://10709790948"
    gArrow.ImageColor3 = self._theme.TextMuted
    gArrow.Rotation = 180
    gArrow.Parent = gHeader
    
    local tabsFrame = Instance.new("Frame")
    tabsFrame.Name = "Tabs"
    tabsFrame.Size = UDim2.new(1, 0, 0, 0)
    tabsFrame.BackgroundTransparency = 1
    tabsFrame.LayoutOrder = 2
    tabsFrame.Parent = groupContainer
    
    local tList = Instance.new("UIListLayout")
    tList.SortOrder = Enum.SortOrder.LayoutOrder
    tList.Padding = UDim.new(0, 3)
    tList.Parent = tabsFrame
    
    local tabGroupObj = setmetatable({
        _window = self,
        _container = groupContainer,
        _header = gHeader,
        _tabsFrame = tabsFrame,
        _arrow = gArrow,
        _collapsed = false,
        _tabs = {},
    }, TabGroup)
    
    local function updateTabsHeight()
        local h = tList.AbsoluteContentSize.Y
        tabsFrame.Size = UDim2.new(1, 0, 0, h)
        if not tabGroupObj._collapsed then
            groupContainer.Size = UDim2.new(1, 0, 0, 22 + (h > 0 and (3 + h) or 0))
        else
            groupContainer.Size = UDim2.new(1, 0, 0, 22)
        end
    end
    local tListConn = tList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateTabsHeight)
    
    local lastGroupToggle = 0
    local function toggleGroup()
        local now = os.clock()
        if now - lastGroupToggle < 0.15 then return end
        lastGroupToggle = now
        tabGroupObj._collapsed = not tabGroupObj._collapsed
        tabsFrame.Visible = not tabGroupObj._collapsed
        TweenService:Create(gArrow, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Rotation = tabGroupObj._collapsed and 0 or 180
        }):Play()
        updateTabsHeight()
    end
    local toggleClick = gHeader.Activated:Connect(toggleGroup)
    
    if self._cleanup then
        self._cleanup:Add(toggleClick)
        self._cleanup:Add(tListConn)
        self._cleanup:Add(groupContainer)
    end
    
    table.insert(self._tabGroups, tabGroupObj)
    return tabGroupObj
end

function Window:_setActiveTab(tab)
    if self._activeTab == tab then return end
    
    if self._activeTab then
        self._activeTab:_deactivate()
    end
    self._activeTab = tab
    if self._activeTab then
        self._activeTab:_activate()
    end
end

function Window:ToggleTheme()
    if self._currentThemeMode == "Light" then
        self:SetTheme("Dark")
    else
        self:SetTheme("Light")
    end
end

function Window:SetTheme(themeNameOrTable, skipBroadcast)
    local ThemeManager = self._themeManager
    if not ThemeManager then
        local okTM, resTM = pcall(function() return require(script.Parent.Parent.themes.ThemeManager) end)
        ThemeManager = okTM and resTM
    end

    local targetTheme = nil
    local targetMode = "Dark"

    if type(themeNameOrTable) == "string" then
        local lower = string.lower(themeNameOrTable)
        if lower == "light" or lower == "pure white" or (string.find(lower, "white") and not string.find(lower, "black")) then
            targetMode = "Light"
            targetTheme = ThemeManager and ThemeManager.Themes["Pure White"]
        else
            targetMode = "Dark"
            targetTheme = ThemeManager and ThemeManager.Themes["Pure Black & White"]
        end
    elseif type(themeNameOrTable) == "table" then
        targetTheme = themeNameOrTable
        local nameLower = targetTheme.Name and string.lower(targetTheme.Name) or ""
        targetMode = (targetTheme.IsLight == true or nameLower == "pure white" or (string.find(nameLower, "white") and not string.find(nameLower, "black"))) and "Light" or "Dark"
    end

    if not targetTheme and ThemeManager then
        targetTheme = ThemeManager:GetTheme()
    end
    if not targetTheme then return end

    self._theme = targetTheme
    self._currentThemeMode = targetMode

    local isDark = (targetMode == "Dark")
    local btnBg = isDark and Color3.fromRGB(24, 25, 32) or Color3.fromRGB(235, 238, 244)
    local btnHov = isDark and Color3.fromRGB(36, 38, 48) or Color3.fromRGB(222, 226, 234)
    local iconCol = isDark and Color3.fromRGB(200, 205, 215) or Color3.fromRGB(45, 50, 60)

    self._controlBtnBg = btnBg
    self._controlBtnHover = btnHov
    self._controlIconColor = iconCol

    TweenService:Create(self._mainFrame, TweenInfo.new(0.2), { BackgroundColor3 = targetTheme.Background }):Play()
    if self._mainStroke then
        TweenService:Create(self._mainStroke, TweenInfo.new(0.2), { Color = targetTheme.BorderWindow }):Play()
    end
    if self._header then
        TweenService:Create(self._header, TweenInfo.new(0.2), { BackgroundColor3 = targetTheme.Header }):Play()
    end
    if self._headerFlatBottom then
        self._headerFlatBottom.BackgroundColor3 = targetTheme.Header
    end
    if self._headerDivider then
        self._headerDivider.BackgroundColor3 = targetTheme.Border
    end
    if self._titleLabel then
        self._titleLabel.TextColor3 = targetTheme.TextPrimary
        if self._formatHeaderTitle then
            self._titleLabel.Text = self._formatHeaderTitle(isDark)
        end
    end
    if self._subLabel then
        self._subLabel.TextColor3 = targetTheme.TextMuted
    end
    if self._sidebar then
        TweenService:Create(self._sidebar, TweenInfo.new(0.2), { BackgroundColor3 = targetTheme.Sidebar }):Play()
    end
    if self._sidebarFlatTop then
        self._sidebarFlatTop.BackgroundColor3 = targetTheme.Sidebar
    end
    if self._sidebarFlatRight then
        self._sidebarFlatRight.BackgroundColor3 = targetTheme.Sidebar
    end
    if self._sidebarStroke then
        TweenService:Create(self._sidebarStroke, TweenInfo.new(0.2), { Color = targetTheme.Border }):Play()
    end
    if self._contentArea then
        self._contentArea.BackgroundColor3 = targetTheme.Background
    end
    if self._profileCard then
        TweenService:Create(self._profileCard, TweenInfo.new(0.2), { BackgroundColor3 = targetTheme.SidebarItem }):Play()
        local dName = self._profileCard:FindFirstChild("DisplayName")
        local uName = self._profileCard:FindFirstChild("Username")
        if dName then dName.TextColor3 = targetTheme.TextPrimary end
        if uName then uName.TextColor3 = targetTheme.TextMuted end
        local pStroke = self._profileCard:FindFirstChildOfClass("UIStroke")
        if pStroke then pStroke.Color = targetTheme.Border end
        local av = self._profileCard:FindFirstChild("Avatar")
        if av then av.BackgroundColor3 = targetTheme.Header end
    end

    if self._themeBtn then
        self._themeBtn.BackgroundColor3 = btnBg
    end

    if self._minBtn then
        self._minBtn.BackgroundColor3 = btnBg
        local line = self._minBtn:FindFirstChild("IconLine")
        if line then line.BackgroundColor3 = iconCol end
    end
    if self._closeBtn then
        self._closeBtn.BackgroundColor3 = btnBg
        local cross = self._closeBtn:FindFirstChild("IconCross")
        if cross then
            local b1 = cross:FindFirstChild("Bar1")
            local b2 = cross:FindFirstChild("Bar2")
            if b1 then b1.BackgroundColor3 = iconCol end
            if b2 then b2.BackgroundColor3 = iconCol end
        end
    end

    if self._renderThemeIcon then
        self._renderThemeIcon(isDark)
    end

    if self._gripIcon then
        self._gripIcon.ImageColor3 = isDark and Color3.fromRGB(140, 155, 180) or Color3.fromRGB(80, 90, 110)
    end

    if self._logoStroke then
        self._logoStroke.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
    end

    if self._mobilePin and self._mobilePin.SetTheme then
        self._mobilePin:SetTheme(targetTheme, isDark)
    end

    for _, tabGroup in ipairs(self._tabGroups or {}) do
        if tabGroup._header then
            local gTitle = tabGroup._header:FindFirstChild("Title")
            if gTitle then gTitle.TextColor3 = targetTheme.TextMuted end
            local gArrow = tabGroup._header:FindFirstChild("Arrow")
            if gArrow then gArrow.ImageColor3 = targetTheme.TextMuted end
        end
    end

    for _, tab in ipairs(self._allTabs or {}) do
        if tab == self._activeTab then
            tab:_activate()
        else
            tab:_deactivate()
        end
        if tab._layoutEngine and tab._layoutEngine.SetTheme then
            tab._layoutEngine:SetTheme(targetTheme)
        end
        if tab._contentContainer then
            tab._contentContainer.BackgroundColor3 = targetTheme.Background
        end
        for _, section in ipairs(tab._sections or {}) do
            self:_applyThemeToSection(section, targetTheme, isDark)
        end
        for _, banner in ipairs(tab._banners or {}) do
            self:_applyThemeToBanner(banner, targetTheme, isDark)
        end
    end

    if not skipBroadcast and self._themeManager and self._themeManager.SetTheme then
        pcall(function()
            self._themeManager.CurrentTheme = targetTheme
        end)
    end
end

function Window:_applyThemeToProgression(prg, targetTheme, isDark)
    if not prg or not prg._container then return end
    prg._theme = targetTheme
    prg._accentColor = targetTheme.AccentStep or (isDark and Color3.fromRGB(0, 162, 255) or Color3.fromRGB(0, 130, 220))
    prg._container.BackgroundColor3 = isDark and (targetTheme.Card or Color3.fromRGB(18, 18, 22)) or Color3.fromRGB(255, 255, 255)
    local stroke = prg._container:FindFirstChildOfClass("UIStroke")
    if stroke then
        stroke.Color = targetTheme.Border
    end
    local header = prg._container:FindFirstChild("Header")
    if header then
        local t = header:FindFirstChild("Title")
        if t then t.TextColor3 = targetTheme.TextPrimary end
        local s = header:FindFirstChild("Subtitle")
        if s then s.TextColor3 = targetTheme.TextMuted end
    end
    local stepper = prg._container:FindFirstChild("Stepper")
    if stepper then
        local lineBg = stepper:FindFirstChild("LineBg")
        if lineBg then lineBg.BackgroundColor3 = targetTheme.SliderTrack end
        local lineFill = stepper:FindFirstChild("LineFill")
        if lineFill then lineFill.BackgroundColor3 = prg._accentColor end
    end
    local controls = prg._container:FindFirstChild("Controls")
    if controls then
        local prevBtn = controls:FindFirstChild("PrevButton")
        local nextBtn = controls:FindFirstChild("NextButton")
        local btnBg = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
        local btnTextCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
        local strokeCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
        if prevBtn then
            prevBtn.BackgroundColor3 = btnBg
            prevBtn.TextColor3 = btnTextCol
            local s = prevBtn:FindFirstChildOfClass("UIStroke")
            if s then s.Color = strokeCol end
        end
        if nextBtn then
            nextBtn.BackgroundColor3 = btnBg
            nextBtn.TextColor3 = btnTextCol
            local s = nextBtn:FindFirstChildOfClass("UIStroke")
            if s then s.Color = strokeCol end
        end
    end
    if prg._stepNodes then
        for i, node in ipairs(prg._stepNodes) do
            local isActive = (i == prg._currentStep)
            local isCompleted = (i < prg._currentStep)
            local targetColor = isActive and prg._accentColor or (isCompleted and (isDark and Color3.fromRGB(35, 75, 125) or Color3.fromRGB(180, 210, 245)) or targetTheme.SliderTrack)
            local targetIconColor = (isActive or isCompleted) and Color3.fromRGB(255, 255, 255) or targetTheme.TextMuted
            local targetLabelColor = isActive and prg._accentColor or (isCompleted and (isDark and Color3.fromRGB(180, 205, 235) or Color3.fromRGB(60, 100, 160)) or targetTheme.TextMuted)
            node.Button.BackgroundColor3 = targetColor
            local iconService = self._iconService
            if iconService and iconService.Apply then
                iconService.Apply(node.Icon, node.IconName or "check", targetIconColor)
            else
                node.Icon.ImageColor3 = targetIconColor
            end
            node.Label.TextColor3 = targetLabelColor
        end
    end
    for _, nestedComp in ipairs(prg._nestedComponents or {}) do
        self:_applyThemeToComponent(nestedComp, targetTheme, isDark)
    end
    local nested = prg._container:FindFirstChild("NestedContent")
    if nested then
        self:_walkAndThemeDescendants(nested, targetTheme, isDark)
    end
end

function Window:_applyThemeToBanner(banner, targetTheme, isDark)
    if not banner or not banner._container then return end
    banner._container.BackgroundColor3 = targetTheme.Card
    local stroke = banner._container:FindFirstChildOfClass("UIStroke")
    if stroke then
        stroke.Color = targetTheme.Border
    end
    local header = banner._container:FindFirstChild("Header")
    if header then
        local title = header:FindFirstChild("Title")
        if title then
            title.TextColor3 = targetTheme.TextPrimary
        end
        local arrow = header:FindFirstChild("Arrow")
        if arrow then
            arrow.ImageColor3 = targetTheme.TextMuted
        end
    end
    local contentBox = banner._container:FindFirstChild("ContentBox")
    if contentBox then
        local imgFrame = contentBox:FindFirstChild("ImageFrame")
        if imgFrame then
            imgFrame.BackgroundColor3 = targetTheme.Header
        end
        local textContainer = contentBox:FindFirstChild("TextContainer")
        if textContainer then
            local desc = textContainer:FindFirstChild("Description")
            if desc then
                desc.TextColor3 = targetTheme.TextSecondary
            end
        end
        local btnRow = contentBox:FindFirstChild("ButtonRow")
        if btnRow then
            for _, btn in ipairs(btnRow:GetChildren()) do
                if btn:IsA("TextButton") then
                    local btnBg = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
                    local btnTextCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
                    local btnStrokeCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
                    btn.BackgroundColor3 = btnBg
                    btn.TextColor3 = btnTextCol
                    local bStroke = btn:FindFirstChildOfClass("UIStroke")
                    if bStroke then bStroke.Color = btnStrokeCol end
                end
            end
        end
    end
end

function Window:_applyThemeToSection(section, targetTheme, isDark)
    if not section then return end
    if section._container then
        section._container.BackgroundColor3 = targetTheme.Card
        local secStroke = section._container:FindFirstChildOfClass("UIStroke")
        if secStroke then
            secStroke.Color = targetTheme.Border
        end
    end
    if section._title then
        section._title.TextColor3 = targetTheme.TextPrimary
    end
    if section._arrow then
        section._arrow.ImageColor3 = targetTheme.TextSecondary
    end
    if section._icon then
        section._icon.ImageColor3 = targetTheme.TextPrimary
    end
    for _, comp in ipairs(section._components or {}) do
        self:_applyThemeToComponent(comp, targetTheme, isDark)
    end
    if section._body then
        self:_walkAndThemeDescendants(section._body, targetTheme, isDark)
    end
end

function Window:_applyThemeToComponent(comp, targetTheme, isDark)
    if not comp or type(comp) ~= "table" then return end
    comp._theme = targetTheme
    
    if comp.SetTheme then
        pcall(function() comp:SetTheme(targetTheme, isDark) end)
        return
    end
    
    if comp._container and comp._container.Name == "Banner" then
        self:_applyThemeToBanner(comp, targetTheme, isDark)
        return
    end
    if comp._container and comp._container.Name:find("Progression") then
        self:_applyThemeToProgression(comp, targetTheme, isDark)
        return
    end

    if comp._switch then
        comp._container.BackgroundColor3 = targetTheme.Element
        local st = comp._container:FindFirstChildOfClass("UIStroke")
        if st then
            st.Enabled = true
            st.Color = targetTheme.Border
        end
        if comp._label then
            comp._label.TextColor3 = targetTheme.TextPrimary
        end
        if comp._descLabel then
            comp._descLabel.TextColor3 = targetTheme.TextMuted
        end
        local active = comp._state == true
        comp._switch.BackgroundColor3 = active and targetTheme.ToggleActive or targetTheme.ToggleInactive
        if comp._switchStroke then
            comp._switchStroke.Color = active and targetTheme.ToggleActive or targetTheme.ToggleBorderInactive
        end
        if comp._knob then
            comp._knob.BackgroundColor3 = active and targetTheme.ToggleKnob or targetTheme.ToggleKnobInactive
        end
        return
    end

    if comp._track then
        if comp._container then
            comp._container.BackgroundColor3 = targetTheme.Element
            local st = comp._container:FindFirstChildOfClass("UIStroke")
            if st then
                st.Enabled = true
                st.Color = targetTheme.Border
            end
        end
        if comp._label then
            comp._label.TextColor3 = targetTheme.TextPrimary
        end
        comp._track.BackgroundColor3 = isDark and Color3.fromRGB(20, 22, 30) or Color3.fromRGB(222, 226, 234)
        if comp._trackStroke then
            comp._trackStroke.Color = isDark and Color3.fromRGB(36, 40, 56) or Color3.fromRGB(205, 210, 220)
        end
        if comp._fill then
            comp._fill.BackgroundColor3 = targetTheme.SliderFill
        end
        if comp._knob then
            comp._knob.BackgroundColor3 = targetTheme.TextPrimary
        end
        if comp._valueLabel then
            local rel = (comp._value and comp._min and comp._max and (comp._max > comp._min)) and ((comp._value - comp._min) / (comp._max - comp._min)) or 0
            if isDark then
                comp._valueLabel.TextColor3 = (rel > 0.72) and Color3.fromRGB(16, 17, 24) or Color3.fromRGB(240, 245, 255)
            else
                comp._valueLabel.TextColor3 = (rel > 0.72) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
            end
        end
        local valLabel = comp._track:FindFirstChild("Value") or comp._track:FindFirstChild("ValueLabel")
        if valLabel then
            local rel = (comp._value and comp._min and comp._max and (comp._max > comp._min)) and ((comp._value - comp._min) / (comp._max - comp._min)) or 0
            if isDark then
                valLabel.TextColor3 = (rel > 0.72) and Color3.fromRGB(16, 17, 24) or Color3.fromRGB(240, 245, 255)
            else
                valLabel.TextColor3 = (rel > 0.72) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
            end
        end
        return
    end

    if comp._boxBg or comp._textBox then
        if comp._container then
            comp._container.BackgroundColor3 = targetTheme.Element
            local st = comp._container:FindFirstChildOfClass("UIStroke")
            if st then
                st.Enabled = true
                st.Color = targetTheme.Border
            end
        end
        if comp._label then
            comp._label.TextColor3 = targetTheme.TextPrimary
        end
        if comp._boxBg then
            comp._boxBg.BackgroundColor3 = targetTheme.Card
            local bStroke = comp._boxBg:FindFirstChildOfClass("UIStroke")
            if bStroke then
                bStroke.Color = targetTheme.Border
            end
        end
        if comp._textBox then
            comp._textBox.TextColor3 = targetTheme.TextPrimary
            comp._textBox.PlaceholderColor3 = targetTheme.TextMuted
        end
        return
    end

    if comp._keyButton then
        if comp._container then
            comp._container.BackgroundColor3 = targetTheme.Element
            local st = comp._container:FindFirstChildOfClass("UIStroke")
            if st then
                st.Enabled = true
                st.Color = targetTheme.Border
            end
        end
        if comp._label then
            comp._label.TextColor3 = targetTheme.TextPrimary
        end
        comp._keyButton.BackgroundColor3 = targetTheme.Card
        comp._keyButton.TextColor3 = targetTheme.TextPrimary
        local kbStroke = comp._keyButton:FindFirstChildOfClass("UIStroke")
        if kbStroke then
            kbStroke.Color = targetTheme.Border
        end
        return
    end

    if comp._selectBox then
        if comp.SetTheme then
            comp:SetTheme(targetTheme, isDark)
        end
        return
    end

    if comp._actionBtn then
        if comp._container then
            comp._container.BackgroundColor3 = targetTheme.Element
            local st = comp._container:FindFirstChildOfClass("UIStroke")
            if st then
                st.Enabled = true
                st.Color = targetTheme.Border
            end
        end
        if comp._titleLabel then
            comp._titleLabel.TextColor3 = targetTheme.TextPrimary
        end
        if comp._descLabel then
            comp._descLabel.TextColor3 = targetTheme.TextMuted
        end
        comp._actionBtn.BackgroundColor3 = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
        comp._actionBtn.TextColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
        if comp._actionStroke then
            comp._actionStroke.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
        end
        return
    end

    if comp._container and comp._container:IsA("TextButton") then
        local isPri = comp._isPrimary
        comp._container.BackgroundColor3 = isPri and (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)) or (isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243))
        if comp._label then
            comp._label.TextColor3 = isPri and (isDark and Color3.fromRGB(14, 14, 16) or Color3.fromRGB(255, 255, 255)) or (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24))
        end
        local st = comp._container:FindFirstChildOfClass("UIStroke")
        if st then
            st.Enabled = true
            st.Color = isPri and (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)) or (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24))
        end
        return
    end

    if comp._container then
        local c = comp._container
        if c:IsA("GuiObject") then
            c.BackgroundColor3 = targetTheme.Element
        end
        local cStroke = c:FindFirstChildOfClass("UIStroke")
        if cStroke then
            cStroke.Color = targetTheme.Border
        end
    end

    if comp._label then
        comp._label.TextColor3 = targetTheme.TextPrimary
    end
    if comp._titleLabel then
        comp._titleLabel.TextColor3 = targetTheme.TextPrimary
    end
    if comp._contentLabel then
        comp._contentLabel.TextColor3 = targetTheme.TextSecondary
    end

    if comp._toggles then
        for _, t in ipairs(comp._toggles) do
            self:_applyThemeToComponent(t, targetTheme, isDark)
        end
    end

    if comp._sliders then
        for _, s in ipairs(comp._sliders) do
            self:_applyThemeToComponent(s, targetTheme, isDark)
        end
    end

    if comp._dropdowns then
        for _, d in ipairs(comp._dropdowns) do
            self:_applyThemeToComponent(d, targetTheme, isDark)
        end
    end

    if comp._inputs then
        for _, i in ipairs(comp._inputs) do
            self:_applyThemeToComponent(i, targetTheme, isDark)
        end
    end

    if comp._items then
        for _, item in ipairs(comp._items) do
            self:_applyThemeToComponent(item, targetTheme, isDark)
        end
    end

    if comp._buttons then
        for _, btn in ipairs(comp._buttons) do
            self:_applyThemeToComponent(btn, targetTheme, isDark)
        end
    end

    if comp._components then
        for _, subComp in ipairs(comp._components) do
            self:_applyThemeToComponent(subComp, targetTheme, isDark)
        end
    end
end

function Window:_walkAndThemeDescendants(rootInstance, targetTheme, isDark)
    if not rootInstance then return end
    for _, desc in ipairs(rootInstance:GetDescendants()) do
        if desc.Name == "Banner" and desc:IsA("Frame") then
            desc.BackgroundColor3 = targetTheme.Card
            local s = desc:FindFirstChildOfClass("UIStroke")
            if s then s.Color = targetTheme.Border end
        end
        if desc:IsA("UIStroke") then
            if desc.Name == "BorderStroke" or desc.Name == "SectionStroke" or desc.Name == "ProfileStroke" or desc.Name == "DialogStroke" or desc.Name == "CardStroke" then
                desc.Color = targetTheme.Border
            end
        elseif desc:IsA("TextButton") then
            if desc.Name:find("Toggle_") then
                desc.BackgroundColor3 = targetTheme.Element
                local st = desc:FindFirstChildOfClass("UIStroke")
                if st then st.Color = targetTheme.Border end
            elseif desc.Name:find("Button_") or desc.Name == "ActionButton" then
                desc.BackgroundColor3 = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
                if desc.Name == "ActionButton" then
                    desc.TextColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
                end
                local st = desc:FindFirstChildOfClass("UIStroke")
                if st then
                    st.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
                    st.Enabled = true
                end
            elseif desc.Name == "KeyButton" then
                desc.BackgroundColor3 = targetTheme.Card
                desc.TextColor3 = targetTheme.TextPrimary
                local kbStroke = desc:FindFirstChildOfClass("UIStroke")
                if kbStroke then kbStroke.Color = targetTheme.Border end
            elseif desc.Name == "Track" then
                desc.BackgroundColor3 = isDark and Color3.fromRGB(20, 22, 30) or Color3.fromRGB(222, 226, 234)
                local ts = desc:FindFirstChildOfClass("UIStroke")
                if ts then ts.Color = isDark and Color3.fromRGB(36, 40, 56) or Color3.fromRGB(205, 210, 220) end
            elseif desc.Name == "SelectBox" then
                desc.BackgroundColor3 = targetTheme.Element
                local sbStroke = desc:FindFirstChildOfClass("UIStroke")
                if sbStroke then sbStroke.Color = targetTheme.Border end
            end
        elseif desc:IsA("Frame") then
            if desc.Name == "SliderGroup" or desc.Name == "InputGroup" or desc.Name == "ToggleGroup" or desc.Name == "Row" then
                if desc.BackgroundTransparency < 1 then
                    desc.BackgroundColor3 = targetTheme.Card
                end
                local s = desc:FindFirstChildOfClass("UIStroke")
                if s then s.Color = targetTheme.Border end
            elseif desc.Name:find("Slider_") or desc.Name:find("Input_") or desc.Name:find("Keybind_") or desc.Name:find("ActionRow_") then
                desc.BackgroundColor3 = targetTheme.Element
                local s = desc:FindFirstChildOfClass("UIStroke")
                if s then s.Color = targetTheme.Border end
            elseif desc.Name == "BoxBackground" then
                desc.BackgroundColor3 = targetTheme.Card
                local s = desc:FindFirstChildOfClass("UIStroke")
                if s then s.Color = targetTheme.Border end
            elseif desc.Name == "Fill" then
                desc.BackgroundColor3 = targetTheme.SliderFill
                local g = desc:FindFirstChildOfClass("UIGradient")
                if g then g.Enabled = isDark end
            elseif desc.Name == "Switch" then
                local k = desc:FindFirstChild("Knob")
                local togActive = k and (k.Position.X.Scale > 0.5)
                desc.BackgroundColor3 = togActive and targetTheme.ToggleActive or targetTheme.ToggleInactive
                local ss = desc:FindFirstChildOfClass("UIStroke")
                if ss then ss.Color = togActive and targetTheme.ToggleActive or targetTheme.ToggleBorderInactive end
            elseif desc.Name == "Knob" then
                local togActive = desc.Position.X.Scale > 0.5
                desc.BackgroundColor3 = togActive and targetTheme.ToggleKnob or targetTheme.ToggleKnobInactive
            elseif desc.Name == "ListContainer" then
                desc.BackgroundColor3 = targetTheme.Card
                local lcStroke = desc:FindFirstChildOfClass("UIStroke")
                if lcStroke then lcStroke.Color = targetTheme.Border end
            end
        elseif desc:IsA("TextBox") then
            desc.TextColor3 = targetTheme.TextPrimary
            desc.PlaceholderColor3 = targetTheme.TextMuted
        elseif desc:IsA("TextLabel") then
            if desc.Name == "ValueLabel" or desc.Name == "Value" then
                local p = desc.Parent
                if p and p.Name == "Track" then
                    local f = p:FindFirstChild("Fill")
                    local rel = (f and f.Size.X.Scale) or 0
                    if isDark then
                        desc.TextColor3 = (rel > 0.72) and Color3.fromRGB(16, 17, 24) or Color3.fromRGB(240, 245, 255)
                    else
                        desc.TextColor3 = (rel > 0.72) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
                    end
                else
                    desc.TextColor3 = targetTheme.TextPrimary
                end
            elseif desc.Name == "Label" or desc.Name == "Title" or desc.Name == "Name" or desc.Name == "DisplayName" then
                desc.TextColor3 = targetTheme.TextPrimary
            elseif desc.Name == "Description" or desc.Name == "Desc" or desc.Name == "Content" or desc.Name == "Username" or desc.Name == "Subtitle" or desc.Name == "SelectionLabel" then
                desc.TextColor3 = targetTheme.TextSecondary
            end
        elseif desc:IsA("ImageLabel") then
            if desc.Name == "Arrow" or desc.Name == "Chevron" then
                desc.ImageColor3 = targetTheme.TextMuted
            end
        end
    end
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    if self._cleanup then
        self._cleanup:Destroy()
    end
    if self._screenGui then
        self._screenGui:Destroy()
        self._screenGui = nil
    end
end

function Window:CreateTab(options, icon)
    if not self._defaultTabGroup then
        self._defaultTabGroup = self:CreateTabGroup("Tabs")
    end
    if type(options) == "string" then
        options = { Name = options, Icon = icon }
    end
    return self._defaultTabGroup:CreateTab(options)
end
Window.AddTab = Window.CreateTab

function TabGroup:CreateTab(options)
    local name = type(options) == "table" and (options.Name or options.Text) or tostring(options)
    local iconId = type(options) == "table" and (options.Icon or options.Image) or nil
    local devName = string.lower(self._window._currentDevice or "pc")
    local defaultTwoCols = (devName == "pc" or devName == "tablet")
    local twoColumns = defaultTwoCols
    if type(options) == "table" and options.TwoColumns ~= nil then
        twoColumns = options.TwoColumns
    end
    
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = "Tab_" .. name
    tabBtn.Size = UDim2.new(1, 0, 0, 32)
    tabBtn.BackgroundColor3 = self._window._theme.SidebarItemActive
    tabBtn.BackgroundTransparency = 1
    tabBtn.AutoButtonColor = false
    tabBtn.Text = ""
    tabBtn.BorderSizePixel = 0
    tabBtn.LayoutOrder = #self._tabs + 1
    tabBtn.Parent = self._tabsFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = self._window._theme.SmallCornerRadius
    corner.Parent = tabBtn
    
    local isDarkTab = (self._window._currentThemeMode ~= "Light")
    local activeBar = Instance.new("Frame")
    activeBar.Name = "ActiveBar"
    activeBar.Size = UDim2.new(0, 3, 0, 18)
    activeBar.Position = UDim2.new(0, 0, 0.5, -9)
    activeBar.BackgroundColor3 = isDarkTab and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 22, 26)
    activeBar.BorderSizePixel = 0
    activeBar.Visible = false
    activeBar.Parent = tabBtn
    
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = activeBar

    local tabStroke = Instance.new("UIStroke")
    tabStroke.Name = "ActiveStroke"
    tabStroke.Color = self._window._theme.Border
    tabStroke.Thickness = 1
    tabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    tabStroke.Enabled = false
    tabStroke.Parent = tabBtn
    
    local iconLabel = nil
    local labelOffset = 10
    if iconId then
        iconLabel = Instance.new("ImageLabel")
        iconLabel.Name = "Icon"
        iconLabel.Size = UDim2.new(0, 18, 0, 18)
        iconLabel.Position = UDim2.new(0, 10, 0.5, -9)
        iconLabel.BackgroundTransparency = 1
        iconLabel.ScaleType = Enum.ScaleType.Fit
        iconLabel.Parent = tabBtn
        local iconService = self._window._iconService
        if iconService and iconService.Apply then
            iconService.Apply(iconLabel, iconId, self._window._theme.TextMuted)
        else
            iconLabel.Image = tostring(iconId)
            iconLabel.ImageColor3 = self._window._theme.TextMuted
        end
        labelOffset = 34
    end
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -labelOffset - 6, 1, 0)
    titleLabel.Position = UDim2.new(0, labelOffset, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = name
    titleLabel.TextColor3 = self._window._theme.TextSecondary
    titleLabel.Font = self._window._theme.FontBold
    titleLabel.TextSize = self._window._theme.FontSizeSmall
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = tabBtn
    
    local contentContainer = Instance.new("Frame")
    contentContainer.Name = "TabContent_" .. name
    contentContainer.Size = UDim2.new(1, 0, 1, 0)
    contentContainer.BackgroundTransparency = 1
    contentContainer.Visible = false
    contentContainer.Parent = self._window._contentArea
    
    local layoutEngine = self._window._layoutCtor.new(contentContainer, {
        TwoColumns = twoColumns,
    }, self._window._theme)
    
    local tabObj = setmetatable({
        _window = self._window,
        _tabGroup = self,
        _button = tabBtn,
        Button = tabBtn,
        _activeBar = activeBar,
        _titleLabel = titleLabel,
        _iconLabel = iconLabel,
        _contentContainer = contentContainer,
        _layoutEngine = layoutEngine,
        _sections = {},
        _banners = {},
    }, Tab)
    
    local lastTabSelect = 0
    local function selectTab()
        local now = os.clock()
        if now - lastTabSelect < 0.1 then return end
        lastTabSelect = now
        self._window:_setActiveTab(tabObj)
    end
    local btnClick = tabBtn.Activated:Connect(selectTab)
    
    if self._window._cleanup then
        self._window._cleanup:Add(btnClick)
        self._window._cleanup:Add(tabBtn)
        self._window._cleanup:Add(contentContainer)
    end
    
    table.insert(self._tabs, tabObj)
    if self._window._allTabs then
        table.insert(self._window._allTabs, tabObj)
    end
    
    if not self._window._activeTab then
        self._window:_setActiveTab(tabObj)
    end
    
    return tabObj
end

function Tab:_activate()
    local curTheme = self._window._theme
    local isDark = (self._window._currentThemeMode ~= "Light")
    self._button.BackgroundTransparency = 0
    self._button.BackgroundColor3 = isDark and Color3.fromRGB(28, 28, 34) or Color3.fromRGB(255, 255, 255)
    local aStroke = self._button:FindFirstChild("ActiveStroke")
    if aStroke then
        aStroke.Enabled = not isDark
        aStroke.Color = curTheme.Border
    end
    self._titleLabel.TextColor3 = curTheme.TextPrimary
    self._titleLabel.Font = curTheme.FontBold
    self._activeBar.Visible = not self._window._sidebarCollapsed
    self._activeBar.BackgroundColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 22, 26)
    if self._iconLabel then
        self._iconLabel.ImageColor3 = isDark and Color3.fromRGB(180, 200, 255) or Color3.fromRGB(20, 22, 26)
    end
    self._contentContainer.Visible = true
end

function Tab:_deactivate()
    local curTheme = self._window._theme
    local isDark = (self._window._currentThemeMode ~= "Light")
    self._button.BackgroundTransparency = 1
    local aStroke = self._button:FindFirstChild("ActiveStroke")
    if aStroke then
        aStroke.Enabled = false
    end
    self._titleLabel.TextColor3 = curTheme.TextMuted
    self._titleLabel.Font = curTheme.FontRegular
    self._activeBar.Visible = false
    self._activeBar.BackgroundColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(20, 22, 26)
    if self._iconLabel then
        self._iconLabel.ImageColor3 = isDark and Color3.fromRGB(130, 140, 160) or Color3.fromRGB(130, 136, 148)
    end
    self._contentContainer.Visible = false
end

function Tab:CreateBanner(options)
    local parent = self._layoutEngine:GetSectionParent(options)
    local banner = self._window._components.Banner.new(
        parent,
        options,
        self._window._theme,
        self._window._cleanup
    )
    if banner and banner._container then
        if self._layoutEngine and self._layoutEngine.RegisterSectionInstance then
            self._layoutEngine:RegisterSectionInstance(banner._container)
        end
    end
    if self._banners then
        table.insert(self._banners, banner)
    end
    return banner
end

function Tab:CreateSection(nameOrOptions)
    local sectionName = type(nameOrOptions) == "table" and (nameOrOptions.Title or nameOrOptions.Name or nameOrOptions.Text or "Section") or tostring(nameOrOptions)
    local sectionOptions = type(nameOrOptions) == "table" and nameOrOptions or {}
    
    local sectionParent = self._layoutEngine:GetSectionParent(sectionOptions)
    
    local sectionCard = Instance.new("Frame")
    sectionCard.Name = "Section_" .. sectionName
    sectionCard.Size = UDim2.new(1, 0, 0, 40)
    sectionCard.BackgroundColor3 = self._window._theme.Card
    sectionCard.BorderSizePixel = 0
    sectionCard.Parent = sectionParent
    if self._layoutEngine and self._layoutEngine.RegisterSectionInstance then
        self._layoutEngine:RegisterSectionInstance(sectionCard)
    end
    
    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = self._window._theme.CornerRadius
    sCorner.Parent = sectionCard
    
    if self._window._theme.UseStrokes then
        local secStroke = Instance.new("UIStroke")
        secStroke.Name = "SectionStroke"
        secStroke.Color = self._window._theme.Border
        secStroke.Thickness = 1
        secStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        secStroke.Parent = sectionCard
    end
    
    local sPadding = Instance.new("UIPadding")
    sPadding.PaddingTop = UDim.new(0, 8)
    sPadding.PaddingBottom = UDim.new(0, 10)
    sPadding.PaddingLeft = UDim.new(0, 10)
    sPadding.PaddingRight = UDim.new(0, 10)
    sPadding.Parent = sectionCard
    
    local sList = Instance.new("UIListLayout")
    sList.SortOrder = Enum.SortOrder.LayoutOrder
    sList.Padding = UDim.new(0, 8)
    sList.Parent = sectionCard
    
    local sHeader = Instance.new("TextButton")
    sHeader.Name = "Header"
    sHeader.Size = UDim2.new(1, 0, 0, 22)
    sHeader.BackgroundTransparency = 1
    sHeader.AutoButtonColor = false
    sHeader.Text = ""
    sHeader.LayoutOrder = 1
    sHeader.Parent = sectionCard
    
    local secOffset = 0
    local secIcon = sectionOptions.Icon or sectionOptions.Image
    local sImg = nil
    if secIcon then
        local iconService = self._window._iconService
        sImg = Instance.new("ImageLabel")
        sImg.Name = "SectionIcon"
        sImg.Size = UDim2.fromOffset(14, 14)
        sImg.Position = UDim2.new(0, 0, 0.5, -7)
        sImg.BackgroundTransparency = 1
        sImg.ScaleType = Enum.ScaleType.Fit
        sImg.Parent = sHeader
        if iconService and iconService.Apply then
            iconService.Apply(sImg, secIcon, self._window._theme.TextPrimary)
        else
            sImg.Image = tostring(secIcon)
            sImg.ImageColor3 = self._window._theme.TextPrimary
        end
        secOffset = 20
    end
    
    local sTitle = Instance.new("TextLabel")
    sTitle.Name = "Title"
    sTitle.Size = UDim2.new(1, -24 - secOffset, 1, 0)
    sTitle.Position = UDim2.new(0, secOffset, 0, 0)
    sTitle.BackgroundTransparency = 1
    sTitle.Text = string.upper(sectionName)
    sTitle.TextColor3 = self._window._theme.TextPrimary
    sTitle.Font = self._window._theme.FontBold
    sTitle.TextSize = self._window._theme.FontSizeSection
    sTitle.TextXAlignment = Enum.TextXAlignment.Left
    sTitle.Parent = sHeader
    
    local sArrow = Instance.new("ImageLabel")
    sArrow.Name = "Arrow"
    sArrow.Size = UDim2.fromOffset(12, 12)
    sArrow.Position = UDim2.new(1, -16, 0.5, -6)
    sArrow.BackgroundTransparency = 1
    sArrow.Image = "rbxassetid://10709790948"
    sArrow.ImageColor3 = self._window._theme.TextSecondary
    sArrow.Rotation = 180
    sArrow.Parent = sHeader
    
    local sBody = Instance.new("Frame")
    sBody.Name = "Body"
    sBody.Size = UDim2.new(1, 0, 0, 0)
    sBody.BackgroundTransparency = 1
    sBody.LayoutOrder = 2
    sBody.Parent = sectionCard
    
    local bList = Instance.new("UIListLayout")
    bList.SortOrder = Enum.SortOrder.LayoutOrder
    bList.Padding = UDim.new(0, 6)
    bList.Parent = sBody
    
    local sectionObj = setmetatable({
        _tab = self,
        _window = self._window,
        _container = sectionCard,
        _header = sHeader,
        _title = sTitle,
        _arrow = sArrow,
        _icon = sImg,
        _body = sBody,
        _collapsed = false,
        _components = {},
        _itemCount = 0,
        _name = sectionName,
    }, Section)
    
    local function updateBodyHeight()
        local h = bList.AbsoluteContentSize.Y
        sBody.Size = UDim2.new(1, 0, 0, h)
        if not sectionObj._collapsed then
            sectionCard.Size = UDim2.new(1, 0, 0, 22 + (h > 0 and (8 + h) or 0) + 18)
        else
            sectionCard.Size = UDim2.new(1, 0, 0, 40)
        end
    end
    local bListConn = bList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateBodyHeight)
    
    local lastSecToggle = 0
    local function toggleSec()
        local now = os.clock()
        if now - lastSecToggle < 0.15 then return end
        lastSecToggle = now
        sectionObj._collapsed = not sectionObj._collapsed
        sBody.Visible = not sectionObj._collapsed
        TweenService:Create(sArrow, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Rotation = sectionObj._collapsed and 0 or 180
        }):Play()
        updateBodyHeight()
    end
    local toggleConn = sHeader.Activated:Connect(toggleSec)
    
    if self._window._cleanup then
        self._window._cleanup:Add(toggleConn)
        self._window._cleanup:Add(bListConn)
        self._window._cleanup:Add(sectionCard)
    end
    
    table.insert(self._sections, sectionObj)
    return sectionObj
end

local Row = {}
Row.__index = Row

function Row.new(parent, theme, cleanup, components, window, sectionName)
    local rowFrame = Instance.new("Frame")
    rowFrame.Name = "Row"
    rowFrame.Size = UDim2.new(1, 0, 0, 0)
    rowFrame.AutomaticSize = Enum.AutomaticSize.Y
    rowFrame.BackgroundTransparency = 1
    rowFrame.BorderSizePixel = 0
    rowFrame.Parent = parent

    local rList = Instance.new("UIListLayout")
    rList.FillDirection = Enum.FillDirection.Horizontal
    rList.SortOrder = Enum.SortOrder.LayoutOrder
    rList.Padding = UDim.new(0, 6)
    rList.Parent = rowFrame

    local self = setmetatable({
        _container = rowFrame,
        _theme = theme,
        _cleanup = cleanup,
        _components = components,
        _window = window,
        _sectionName = sectionName,
        _items = {},
    }, Row)

    if cleanup then
        cleanup:Add(rowFrame)
    end

    return self
end

function Row:_rebalance()
    local count = #self._items
    if count == 0 then return end
    local gapTotal = (count - 1) * 6
    local widthScale = 1 / count
    for idx, item in ipairs(self._items) do
        local target = item._container or item
        if target and target:IsA("GuiObject") then
            target.LayoutOrder = idx
            local h = item._closedHeight or (target.Size.Y.Offset > 0 and target.Size.Y.Offset) or (self._theme and self._theme.SmallElementHeight) or 34
            target.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 0, h)
        end
    end
end

function Row:AddToggle(options)
    local tog = self._components.Toggle.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, tog)
    self:_rebalance()
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(tog, options, self._sectionName, "Toggle")
    end
    return tog
end

function Row:AddKeybind(options)
    local key = self._components.Keybind.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, key)
    self:_rebalance()
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(key, options, self._sectionName, "Keybind")
    end
    return key
end

function Row:AddButton(options)
    local btn = self._components.Button.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, btn)
    self:_rebalance()
    return btn
end

function Row:AddSlider(options)
    local sld = self._components.Slider.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, sld)
    self:_rebalance()
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(sld, options, self._sectionName, "Slider")
    end
    return sld
end

function Row:AddDropdown(options)
    local drp = self._components.Dropdown.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, drp)
    self:_rebalance()
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(drp, options, self._sectionName, "Dropdown")
    end
    return drp
end

function Row:AddInput(options)
    local inp = self._components.Input.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, inp)
    self:_rebalance()
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(inp, options, self._sectionName, "Input")
    end
    return inp
end
Row.AddTextbox = Row.AddInput

function Row:AddColorPicker(options)
    local cp = self._components.ColorPicker.new(self._container, options, self._theme, self._cleanup)
    table.insert(self._items, cp)
    self:_rebalance()
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(cp, options, self._sectionName, "ColorPicker")
    end
    return cp
end

function Row:SetTheme(newTheme, isDark)
    self._theme = newTheme
    for _, item in ipairs(self._items or {}) do
        if item.SetTheme then
            item:SetTheme(newTheme, isDark)
        elseif self._window and self._window._applyThemeToComponent then
            self._window:_applyThemeToComponent(item, newTheme, isDark)
        end
    end
end

function Row:Destroy()
    if self._container then
        self._container:Destroy()
        self._container = nil
    end
end

local Label = {}
Label.__index = Label

function Label.new(parent, options, theme, cleanup, section)
    local text = type(options) == "table" and (options.Text or options.Name or options.Title or "") or tostring(options or "")
    local desc = type(options) == "table" and (options.Desc or options.Description) or nil
    
    local container = Instance.new("Frame")
    container.Name = "LabelCard"
    container.Size = UDim2.new(1, 0, 0, desc and 38 or 26)
    container.BackgroundColor3 = theme.Element
    container.BorderSizePixel = 0
    container.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
    corner.Parent = container

    if theme.UseStrokes then
        local stroke = Instance.new("UIStroke")
        stroke.Name = "BorderStroke"
        stroke.Color = theme.BorderSubtle or theme.Border
        stroke.Thickness = 1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = container
    end

    local mainLbl = Instance.new("TextLabel")
    mainLbl.Name = "Text"
    mainLbl.Size = UDim2.new(1, -16, 0, desc and 18 or 26)
    mainLbl.Position = UDim2.new(0, 10, 0, desc and 3 or 0)
    mainLbl.BackgroundTransparency = 1
    mainLbl.Text = text
    mainLbl.TextColor3 = theme.TextPrimary
    mainLbl.Font = theme.FontRegular
    mainLbl.TextSize = 11
    mainLbl.TextXAlignment = Enum.TextXAlignment.Left
    mainLbl.TextTruncate = Enum.TextTruncate.AtEnd
    mainLbl.Parent = container

    local descLbl = nil
    if desc then
        descLbl = Instance.new("TextLabel")
        descLbl.Name = "Desc"
        descLbl.Size = UDim2.new(1, -16, 0, 14)
        descLbl.Position = UDim2.new(0, 10, 0, 20)
        descLbl.BackgroundTransparency = 1
        descLbl.Text = desc
        descLbl.TextColor3 = theme.TextMuted
        descLbl.Font = theme.FontRegular
        descLbl.TextSize = 10
        descLbl.TextXAlignment = Enum.TextXAlignment.Left
        descLbl.TextTruncate = Enum.TextTruncate.AtEnd
        descLbl.Parent = container
    end

    local self = setmetatable({
        _container = container,
        _mainLbl = mainLbl,
        _descLbl = descLbl,
        _theme = theme,
        _section = section,
    }, Label)

    if cleanup then
        cleanup:Add(container)
    end

    return self
end

function Label:SetText(newText)
    self._mainLbl.Text = tostring(newText or "")
end
Label.Set = Label.SetText

function Label:GetText()
    return self._mainLbl.Text
end

function Label:AddToggle(opt)
    return self._section and self._section:CreateToggle(opt)
end

function Label:AddDropdown(opt)
    return self._section and self._section:CreateDropdown(opt)
end

function Label:AddSlider(opt)
    return self._section and self._section:CreateSlider(opt)
end

function Label:AddButton(opt)
    return self._section and self._section:CreateButton(opt)
end

function Label:AddKeybind(opt)
    return self._section and self._section:CreateKeybind(opt)
end

function Label:AddInput(opt)
    return self._section and self._section:CreateInput(opt)
end
Label.AddTextbox = Label.AddInput

function Label:AddColorPicker(opt)
    return self._section and self._section:CreateColorPicker(opt)
end

function Label:AddParagraph(opt)
    return self._section and self._section:CreateParagraph(opt)
end

function Label:AddDivider(opt)
    return self._section and self._section:CreateDivider(opt)
end

function Label:SetTheme(newTheme)
    self._theme = newTheme
    if self._container then
        self._container.BackgroundColor3 = newTheme.Element
        local st = self._container:FindFirstChild("BorderStroke")
        if st then st.Color = newTheme.BorderSubtle or newTheme.Border end
    end
    if self._mainLbl then
        self._mainLbl.TextColor3 = newTheme.TextPrimary
    end
    if self._descLbl then
        self._descLbl.TextColor3 = newTheme.TextMuted
    end
end

function Label:Destroy()
    if self._container then
        self._container:Destroy()
        self._container = nil
    end
end

function Section:_registerItem(comp)
    self._itemCount = (self._itemCount or 0) + 1
    if comp and comp._container then
        comp._container.LayoutOrder = self._itemCount
    end
    table.insert(self._components, comp)
    return comp
end

function Section:CreateButton(options)
    local btn = self._window._components.Button.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    return self:_registerItem(btn)
end

function Section:CreateButtonGroup(options)
    local grp = self._window._components.ButtonGroup.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup,
        self._window._components.Button
    )
    return self:_registerItem(grp)
end

function Section:CreateToggle(options)
    local tog = self._window._components.Toggle.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    self:_registerItem(tog)
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(tog, options, self._name, "Toggle")
    end
    return tog
end

function Section:CreateToggleGroup(options)
    local grp = self._window._components.ToggleGroup.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup,
        self._window._components.Toggle
    )
    self:_registerItem(grp)
    if self._window and self._window.RegisterComponent and type(options) == "table" and type(options.Toggles) == "table" then
        local togs = grp:GetToggles()
        for idx, tog in ipairs(togs) do
            local tOpt = options.Toggles[idx]
            self._window:RegisterComponent(tog, tOpt, self._name, "Toggle")
        end
    end
    return grp
end

function Section:CreateSlider(options)
    local sld = self._window._components.Slider.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    self:_registerItem(sld)
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(sld, options, self._name, "Slider")
    end
    return sld
end

function Section:CreateSliderGroup(options)
    local grp = self._window._components.SliderGroup.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup,
        self._window._components.Slider
    )
    self:_registerItem(grp)
    if self._window and self._window.RegisterComponent and type(options) == "table" and type(options.Sliders) == "table" then
        local slds = grp:GetSliders()
        for idx, sld in ipairs(slds) do
            local sOpt = options.Sliders[idx]
            self._window:RegisterComponent(sld, sOpt, self._name, "Slider")
        end
    end
    return grp
end

function Section:CreateInput(options)
    local inp = self._window._components.Input.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    self:_registerItem(inp)
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(inp, options, self._name, "Input")
    end
    return inp
end

function Section:CreateInputGroup(options)
    local grp = self._window._components.InputGroup.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup,
        self._window._components.Input
    )
    self:_registerItem(grp)
    if self._window and self._window.RegisterComponent and type(options) == "table" and type(options.Inputs) == "table" then
        local inps = grp:GetInputs()
        for idx, inp in ipairs(inps) do
            local iOpt = options.Inputs[idx]
            self._window:RegisterComponent(inp, iOpt, self._name, "Input")
        end
    end
    return grp
end

function Section:CreateDropdown(options)
    local drp = self._window._components.Dropdown.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    self:_registerItem(drp)
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(drp, options, self._name, "Dropdown")
    end
    return drp
end

function Section:CreateMultiDropdown(options)
    options = options or {}
    options.Multi = true
    return self:CreateDropdown(options)
end

function Section:CreateDropdownGroup(options)
    local grp = self._window._components.DropdownGroup.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup,
        self._window._components.Dropdown
    )
    self:_registerItem(grp)
    if self._window and self._window.RegisterComponent and type(options) == "table" and type(options.Dropdowns) == "table" then
        local drps = grp:GetDropdowns()
        for idx, drp in ipairs(drps) do
            local dOpt = options.Dropdowns[idx]
            self._window:RegisterComponent(drp, dOpt, self._name, "Dropdown")
        end
    end
    return grp
end

function Section:CreateKeybind(options)
    local key = self._window._components.Keybind.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    self:_registerItem(key)
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(key, options, self._name, "Keybind")
    end
    return key
end

function Section:CreateParagraph(options)
    local par = self._window._components.Paragraph.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    return self:_registerItem(par)
end

function Section:CreateDivider(options)
    local div = self._window._components.Divider.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    return self:_registerItem(div)
end

function Section:CreateBanner(options)
    local ban = self._window._components.Banner.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    return self:_registerItem(ban)
end

function Section:CreateProgression(options)
    local prg = self._window._components.Progression.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup,
        self._window._components,
        self._window,
        self._name
    )
    return self:_registerItem(prg)
end

function Section:CreateColorPicker(options)
    local cp = self._window._components.ColorPicker.new(
        self._body,
        options,
        self._window._theme,
        self._window._cleanup
    )
    self:_registerItem(cp)
    if self._window and self._window.RegisterComponent then
        self._window:RegisterComponent(cp, options, self._name, "ColorPicker")
    end
    return cp
end

function Section:CreateRow()
    local row = Row.new(self._body, self._window._theme, self._window._cleanup, self._window._components, self._window, self._name)
    return self:_registerItem(row)
end

function Section:CreateLabel(optionsOrText)
    local lbl = Label.new(self._body, optionsOrText, self._window._theme, self._window._cleanup, self)
    return self:_registerItem(lbl)
end

function Section:CreateSubSection(title)
    self:CreateDivider()
    return self:CreateLabel({ Name = tostring(title or "") })
end

TabGroup.AddTab = TabGroup.CreateTab
Tab.AddSection = Tab.CreateSection
Tab.AddBanner = Tab.CreateBanner
Tab.Activate = Tab._activate
Tab.Select = Tab._activate

Section.AddButton = Section.CreateButton
Section.AddButtonGroup = Section.CreateButtonGroup
Section.AddToggle = Section.CreateToggle
Section.AddToggleGroup = Section.CreateToggleGroup
Section.AddSlider = Section.CreateSlider
Section.AddSliderGroup = Section.CreateSliderGroup
Section.AddInput = Section.CreateInput
Section.AddInputGroup = Section.CreateInputGroup
Section.AddDropdown = Section.CreateDropdown
Section.AddDropdownGroup = Section.CreateDropdownGroup
Section.AddMultiDropdown = Section.CreateMultiDropdown
Section.AddKeybind = Section.CreateKeybind
Section.AddParagraph = Section.CreateParagraph
Section.AddDivider = Section.CreateDivider
Section.AddBanner = Section.CreateBanner
Section.AddProgression = Section.CreateProgression
Section.AddColorPicker = Section.CreateColorPicker
Section.AddRow = Section.CreateRow
Section.AddLabel = Section.CreateLabel
Section.AddSubSection = Section.CreateSubSection
Section.CreateSubSection = Section.CreateSubSection
Section.AddSeparator = Section.CreateDivider
Section.CreateSeparator = Section.CreateDivider
Section.AddTextbox = Section.CreateInput
Section.CreateTextbox = Section.CreateInput
Section.CreateSliders = Section.CreateSliderGroup
Section.CreateInputs = Section.CreateInputGroup
Section.CreateToggles = Section.CreateToggleGroup
Section.CreateButtons = Section.CreateButtonGroup
Section.AddSliders = Section.CreateSliderGroup
Section.AddInputs = Section.CreateInputGroup
Section.AddToggles = Section.CreateToggleGroup
Section.AddButtons = Section.CreateButtonGroup

Window.AddTabGroup = Window.CreateTabGroup
Window.ToggleInterface = Window.Toggle
Window.Show = Window.Open
Window.Hide = Window.Minimize
Window.Unload = Window.Destroy
function Window:Watermark()
    local wm = {}
    function wm:AddBlock()
        local blk = {}
        function blk:Set() end
        function blk:SetText() end
        function blk:Input() end
        return blk
    end
    function wm:SetVisible() end
    function wm:Destroy() end
    return wm
end
Window.CreateNotification = function(self)
    local win = self
    return {
        new = function(opt)
            return win:Notify(opt)
        end,
        Notify = function(opt)
            return win:Notify(opt)
        end,
    }
end
Window.Notification = Window.CreateNotification
Window.CreateNotifier = Window.CreateNotification

return Window
