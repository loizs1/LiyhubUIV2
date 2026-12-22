local _modules = {}
local _cache = {}
local function _require(name)
if _cache[name] then
return _cache[name]
end
local loader = _modules[name]
if not loader then
error("Module '" .. tostring(name) .. "' not found in bundle")
end
local result = loader()
_cache[name] = result
return result
end
local function _liyScale(gui)
local scale = 1
local node = gui
while node do
local uiScale = node:FindFirstChildOfClass("UIScale")
if uiScale then
scale = scale * uiScale.Scale
end
node = node.Parent
end
if scale <= 0 then
return 1
end
return scale
end
local function _liyFitCanvas(scroll, list)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
local queued = false
local function update()
queued = false
if not scroll.Parent then
return
end
local pad = scroll:FindFirstChildOfClass("UIPadding")
local height = list.AbsoluteContentSize.Y / _liyScale(scroll)
if pad then
height = height + pad.PaddingTop.Offset + pad.PaddingBottom.Offset
end
scroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(height))
end
local function schedule()
if not queued then
queued = true
task.defer(update)
end
end
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(schedule)
scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule)
scroll.AncestryChanged:Connect(schedule)
schedule()
end
_modules["src/themes/PureBlackWhite"] = function()
local function _resolveDefaultLogo()
local asset = nil
pcall(function()
if typeof(getcustomasset) == "function" and typeof(writefile) == "function" and typeof(isfile) == "function" then
if not isfile("liyhub_logo_v2.png") then
local urls = {
"https://liyhub.xyz/ui/liyhub_logo.png",
"https://raw.githubusercontent.com/loizs1/LiyhubUIV2/main/Liyhub%20Asset/LiyhubLogo.png"
}
for _, u in ipairs(urls) do
local ok, data = pcall(function() return game:HttpGet(u) end)
if ok and data and #data > 100 then
writefile("liyhub_logo_v2.png", data)
break
end
end
end
if isfile("liyhub_logo_v2.png") then
asset = getcustomasset("liyhub_logo_v2.png")
end
end
end)
if asset and asset ~= "" then return asset end
return "rbxassetid://126257104774952"
end
local _defaultLogoAsset = _resolveDefaultLogo()
local PureBlackWhite = {
Name = "Pure Black & White",
IsDark = true,
IsLight = false,
DefaultLogo = _defaultLogoAsset,
DefaultBanner = "rbxassetid://108339444679489",
FallbackLogo = _defaultLogoAsset,
FallbackBanner = "rbxassetid://108339444679489",
Background = Color3.fromRGB(11, 12, 15),
Header = Color3.fromRGB(13, 14, 18),
Sidebar = Color3.fromRGB(13, 14, 18),
SidebarItem = Color3.fromRGB(18, 19, 24),
SidebarItemActive = Color3.fromRGB(24, 26, 32),
SectionHeader = Color3.fromRGB(16, 17, 21),
Card = Color3.fromRGB(15, 16, 20),
CardHover = Color3.fromRGB(20, 22, 27),
Element = Color3.fromRGB(20, 21, 26),
ElementHover = Color3.fromRGB(26, 28, 34),
ElementActive = Color3.fromRGB(32, 35, 42),
Scrollbar = Color3.fromRGB(48, 52, 62),
Overlay = Color3.fromRGB(0, 0, 0),
Border = Color3.fromRGB(36, 38, 46),
BorderSubtle = Color3.fromRGB(28, 30, 36),
BorderFocus = Color3.fromRGB(0, 170, 255),
BorderWindow = Color3.fromRGB(46, 48, 58),
TextPrimary = Color3.fromRGB(228, 232, 240),
TextSecondary = Color3.fromRGB(152, 158, 170),
TextMuted = Color3.fromRGB(108, 114, 126),
TextDisabled = Color3.fromRGB(70, 72, 84),
Accent = Color3.fromRGB(0, 170, 255),
AccentStep = Color3.fromRGB(0, 170, 255),
AccentStepInactive = Color3.fromRGB(34, 36, 44),
ToggleActive = Color3.fromRGB(0, 170, 255),
ToggleInactive = Color3.fromRGB(34, 36, 44),
ToggleBorderInactive = Color3.fromRGB(54, 57, 68),
ToggleKnob = Color3.fromRGB(240, 244, 250),
ToggleKnobInactive = Color3.fromRGB(185, 190, 202),
SliderTrack = Color3.fromRGB(36, 38, 46),
SliderFill = Color3.fromRGB(0, 170, 255),
Success = Color3.fromRGB(46, 204, 113),
Warning = Color3.fromRGB(241, 196, 15),
Error = Color3.fromRGB(231, 76, 60),
Info = Color3.fromRGB(52, 152, 219),
WindowCornerRadius = UDim.new(0, 10),
CornerRadius = UDim.new(0, 7),
SmallCornerRadius = UDim.new(0, 5),
PillCornerRadius = UDim.new(1, 0),
CardPadding = 10,
ElementPadding = 8,
ElementHeight = 36,
SmallElementHeight = 30,
FontTitle = Enum.Font.GothamBold,
FontHeader = Enum.Font.GothamBold,
FontRegular = Enum.Font.GothamMedium,
FontBold = Enum.Font.GothamBold,
FontSizeTitle = 15,
FontSizeSubtitle = 11,
FontSizeSection = 11,
FontSizeRegular = 12,
FontSizeSmall = 10,
UseStrokes = true,
StrokeThickness = 1,
AnimationFast = 0.15,
AnimationMedium = 0.25,
AnimationSlow = 0.35,
EasingStyle = Enum.EasingStyle.Quad,
EasingDirection = Enum.EasingDirection.Out,
}
return PureBlackWhite
end
_modules["src/themes/PureWhite"] = function()
local PureBlackWhite = nil
pcall(function()
PureBlackWhite = _require("src/themes/PureBlackWhite")
end)
if not PureBlackWhite then
pcall(function()
PureBlackWhite = require(script.Parent.PureBlackWhite)
end)
end
local PureWhite = table.clone(PureBlackWhite or {})
PureWhite.Name = "Pure White"
PureWhite.IsDark = false
PureWhite.IsLight = true
PureWhite.Background = Color3.fromRGB(224, 227, 234)
PureWhite.Header = Color3.fromRGB(232, 235, 241)
PureWhite.Sidebar = Color3.fromRGB(218, 221, 229)
PureWhite.SidebarItem = Color3.fromRGB(208, 212, 220)
PureWhite.SidebarItemActive = Color3.fromRGB(232, 235, 241)
PureWhite.SectionHeader = Color3.fromRGB(230, 233, 239)
PureWhite.Card = Color3.fromRGB(234, 237, 242)
PureWhite.CardHover = Color3.fromRGB(226, 229, 236)
PureWhite.Element = Color3.fromRGB(216, 220, 228)
PureWhite.ElementHover = Color3.fromRGB(206, 210, 220)
PureWhite.ElementActive = Color3.fromRGB(196, 200, 212)
PureWhite.Scrollbar = Color3.fromRGB(178, 184, 196)
PureWhite.Border = Color3.fromRGB(184, 190, 204)
PureWhite.BorderSubtle = Color3.fromRGB(198, 203, 215)
PureWhite.BorderFocus = Color3.fromRGB(122, 130, 148)
PureWhite.BorderWindow = Color3.fromRGB(172, 178, 192)
PureWhite.TextPrimary = Color3.fromRGB(22, 24, 30)
PureWhite.TextSecondary = Color3.fromRGB(76, 82, 94)
PureWhite.TextMuted = Color3.fromRGB(120, 126, 140)
PureWhite.TextDisabled = Color3.fromRGB(168, 174, 186)
PureWhite.Accent = Color3.fromRGB(28, 30, 36)
PureWhite.AccentStep = Color3.fromRGB(0, 130, 220)
PureWhite.AccentStepInactive = Color3.fromRGB(202, 207, 218)
PureWhite.ToggleActive = Color3.fromRGB(28, 30, 36)
PureWhite.ToggleInactive = Color3.fromRGB(200, 204, 214)
PureWhite.ToggleBorderInactive = Color3.fromRGB(174, 180, 192)
PureWhite.SliderTrack = Color3.fromRGB(204, 209, 219)
PureWhite.SliderFill = Color3.fromRGB(28, 30, 36)
PureWhite.Button = Color3.fromRGB(216, 220, 228)
PureWhite.ButtonText = Color3.fromRGB(22, 24, 30)
PureWhite.ButtonHover = Color3.fromRGB(206, 210, 220)
PureWhite.ButtonActive = Color3.fromRGB(196, 200, 212)
PureWhite.ButtonSecondary = Color3.fromRGB(216, 220, 228)
PureWhite.ButtonSecondaryText = Color3.fromRGB(22, 24, 30)
PureWhite.ButtonSecondaryHover = Color3.fromRGB(206, 210, 220)
return PureWhite
end
_modules["src/themes/ThemeManager"] = function()
local PureBlackWhite = nil
pcall(function()
PureBlackWhite = _require("src/themes/PureBlackWhite")
end)
if not PureBlackWhite then
pcall(function()
PureBlackWhite = require(script.Parent.PureBlackWhite)
end)
end
local PureWhite = nil
pcall(function()
PureWhite = _require("src/themes/PureWhite")
end)
if not PureWhite then
pcall(function()
PureWhite = require(script.Parent.PureWhite)
end)
end
local ThemeManager = {
CurrentTheme = PureBlackWhite,
Themes = {
["Pure Black & White"] = PureBlackWhite,
["Default"] = PureBlackWhite,
["Dark"] = PureBlackWhite,
["Pure White"] = PureWhite,
["Light"] = PureWhite,
["White"] = PureWhite,
},
_subscribers = {},
}
function ThemeManager:GetTheme()
return self.CurrentTheme
end
function ThemeManager:RegisterTheme(name, themeTable)
assert(type(name) == "string", "Theme name must be a string")
assert(type(themeTable) == "table", "Theme definition must be a table")
self.Themes[name] = themeTable
end
function ThemeManager:SetTheme(nameOrTable)
local target = nil
if type(nameOrTable) == "string" then
target = self.Themes[nameOrTable]
assert(target, "Theme '" .. tostring(nameOrTable) .. "' is not registered")
elseif type(nameOrTable) == "table" then
target = nameOrTable
else
error("Invalid theme argument: expected string or table")
end
self.CurrentTheme = target
for callback, _ in pairs(self._subscribers) do
task.spawn(callback, target)
end
end
function ThemeManager:Subscribe(callback)
assert(type(callback) == "function", "Callback must be a function")
self._subscribers[callback] = true
return function()
self._subscribers[callback] = nil
end
end
return ThemeManager
end
_modules["src/size/PC"] = function()
local PC = {
Name = "PC",
Scale = 1.00,
DefaultSize = UDim2.fromOffset(740, 490),
MinSize = Vector2.new(480, 340),
MaxSize = Vector2.new(1280, 840),
SidebarWidth = 190,
HeaderHeight = 48,
ModalWidth = 340,
SmallElementHeight = 34,
NormalElementHeight = 46,
Padding = 10,
CornerRadius = 7,
}
return PC
end
_modules["src/size/Android"] = function()
local Android = {
Name = "Android",
Scale = 1.10,
DefaultSize = UDim2.fromOffset(580, 410),
MinSize = Vector2.new(380, 270),
MaxSize = Vector2.new(780, 520),
SidebarWidth = 155,
HeaderHeight = 44,
ModalWidth = 290,
SmallElementHeight = 38,
NormalElementHeight = 50,
Padding = 6,
CornerRadius = 8,
}
return Android
end
_modules["src/size/Tablet"] = function()
local Tablet = {
Name = "Tablet",
Scale = 1.05,
DefaultSize = UDim2.fromOffset(640, 440),
MinSize = Vector2.new(430, 310),
MaxSize = Vector2.new(920, 640),
SidebarWidth = 170,
HeaderHeight = 46,
ModalWidth = 320,
SmallElementHeight = 36,
NormalElementHeight = 48,
Padding = 8,
CornerRadius = 7,
}
return Tablet
end
_modules["src/size/SizeManager"] = function()
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local PC = nil
local Tablet = nil
local Android = nil
local okPc, resPc = pcall(function() return require(script.Parent.PC) end)
PC = okPc and resPc or {
Name = "PC",
Scale = 1.00,
DefaultSize = UDim2.fromOffset(740, 490),
MinSize = Vector2.new(480, 340),
MaxSize = Vector2.new(1280, 840),
SidebarWidth = 190,
HeaderHeight = 48,
ModalWidth = 340,
SmallElementHeight = 34,
NormalElementHeight = 46,
Padding = 10,
CornerRadius = 7,
}
local okTab, resTab = pcall(function() return require(script.Parent.Tablet) end)
Tablet = okTab and resTab or {
Name = "Tablet",
Scale = 1.05,
DefaultSize = UDim2.fromOffset(640, 440),
MinSize = Vector2.new(430, 310),
MaxSize = Vector2.new(920, 640),
SidebarWidth = 170,
HeaderHeight = 46,
ModalWidth = 320,
SmallElementHeight = 36,
NormalElementHeight = 48,
Padding = 8,
CornerRadius = 7,
}
local okAnd, resAnd = pcall(function() return require(script.Parent.Android) end)
Android = okAnd and resAnd or {
Name = "Android",
Scale = 1.10,
DefaultSize = UDim2.fromOffset(580, 410),
MinSize = Vector2.new(380, 270),
MaxSize = Vector2.new(780, 520),
SidebarWidth = 155,
HeaderHeight = 44,
ModalWidth = 290,
SmallElementHeight = 38,
NormalElementHeight = 50,
Padding = 6,
CornerRadius = 8,
}
local SizePresets = {
Small = 0.85,
Normal = 1.00,
Large = 1.15,
}
local SizeManager = {
PC = PC,
Tablet = Tablet,
Android = Android,
SizePresets = SizePresets,
_currentPreset = PC,
}
function SizeManager.DetectDevice()
local isTouch = UserInputService.TouchEnabled
local isKeyboard = UserInputService.KeyboardEnabled
local cam = Workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
if not isTouch then
return "PC"
end
if isTouch and not isKeyboard then
if vp.X < 900 or vp.Y < 550 or (vp.X / math.max(vp.Y, 1) >= 1.6 and vp.Y <= 650) then
return "Android"
else
return "Tablet"
end
end
if isTouch and isKeyboard then
if vp.X < 860 or vp.Y < 520 then
return "Android"
elseif vp.X < 1100 then
return "Tablet"
else
return "PC"
end
end
return "PC"
end
function SizeManager.GetPreset(name)
if type(name) == "table" and name.DefaultSize then
return name
end
if type(name) == "string" then
local lower = string.lower(name)
if lower == "android" or lower == "mobile" or lower == "phone" then
return Android
elseif lower == "tablet" or lower == "ipad" then
return Tablet
else
return PC
end
end
local detected = SizeManager.DetectDevice()
if detected == "Android" then
return Android
elseif detected == "Tablet" then
return Tablet
end
return PC
end
function SizeManager.GetScaleMultiplier(scaleOrPreset)
if type(scaleOrPreset) == "number" then
return math.clamp(scaleOrPreset, 0.5, 1.5)
end
if type(scaleOrPreset) == "string" and SizePresets[scaleOrPreset] then
return SizePresets[scaleOrPreset]
end
return 1.0
end
return SizeManager
end
_modules["src/core/Signals"] = function()
local Signal = {}
Signal.__index = Signal
local Connection = {}
Connection.__index = Connection
function Connection.new(signal, fn)
return setmetatable({
_signal = signal,
_fn = fn,
Connected = true,
}, Connection)
end
function Connection:Disconnect()
if not self.Connected then return end
self.Connected = false
if self._signal and self._signal._connections then
for i, conn in ipairs(self._signal._connections) do
if conn == self then
table.remove(self._signal._connections, i)
break
end
end
end
self._signal = nil
self._fn = nil
end
Connection.Destroy = Connection.Disconnect
function Signal.new()
return setmetatable({
_connections = {},
_destroyed = false,
}, Signal)
end
function Signal:Connect(fn)
assert(type(fn) == "function", "Signal:Connect expected a function")
if self._destroyed then
error("Cannot connect to a destroyed Signal")
end
local conn = Connection.new(self, fn)
table.insert(self._connections, conn)
return conn
end
function Signal:Fire(...)
if self._destroyed then return end
local connections = table.clone(self._connections)
for _, conn in ipairs(connections) do
if conn.Connected and conn._fn then
task.spawn(conn._fn, ...)
end
end
end
function Signal:Wait()
if self._destroyed then return nil end
local runningThread = coroutine.running()
local conn
conn = self:Connect(function(...)
conn:Disconnect()
task.spawn(runningThread, ...)
end)
return coroutine.yield()
end
function Signal:Destroy()
if self._destroyed then return end
self._destroyed = true
for _, conn in ipairs(self._connections) do
conn.Connected = false
conn._signal = nil
conn._fn = nil
end
table.clear(self._connections)
end
return Signal
end
_modules["src/core/Cleanup"] = function()
local Cleanup = {}
Cleanup.__index = Cleanup
function Cleanup.new()
return setmetatable({
_tasks = {},
_destroyed = false,
}, Cleanup)
end
function Cleanup:Add(taskItem)
if self._destroyed then
self:_cleanupItem(taskItem)
return nil
end
table.insert(self._tasks, taskItem)
return taskItem
end
function Cleanup:Remove(taskItem)
for i, item in ipairs(self._tasks) do
if item == taskItem then
table.remove(self._tasks, i)
return item
end
end
return nil
end
function Cleanup:_cleanupItem(item)
if item == nil then return end
local itemType = typeof(item)
if itemType == "RBXScriptConnection" then
if item.Connected then
item:Disconnect()
end
elseif itemType == "Instance" then
pcall(function()
item:Destroy()
end)
elseif itemType == "thread" then
pcall(function()
task.cancel(item)
end)
elseif itemType == "function" then
pcall(item)
elseif itemType == "table" then
if typeof(item.Disconnect) == "function" then
pcall(function() item:Disconnect() end)
elseif typeof(item.destroy) == "function" then
pcall(function() item:destroy() end)
elseif typeof(item.Destroy) == "function" then
pcall(function() item:Destroy() end)
elseif typeof(item.Cancel) == "function" then
pcall(function() item:Cancel() end)
elseif typeof(item.cancel) == "function" then
pcall(function() item:cancel() end)
end
end
end
function Cleanup:Clean()
local tasks = self._tasks
self._tasks = {}
for i = #tasks, 1, -1 do
self:_cleanupItem(tasks[i])
end
end
function Cleanup:Destroy()
if self._destroyed then return end
self._destroyed = true
self:Clean()
end
return Cleanup
end
_modules["src/core/Tween"] = function()
local TweenService = game:GetService("TweenService")
local TweenUtil = {}
function TweenUtil.Tween(instance, duration, properties, easingStyle, easingDirection)
if not instance or not instance.Parent then return nil end
local info = TweenInfo.new(
duration or 0.2,
easingStyle or Enum.EasingStyle.Quad,
easingDirection or Enum.EasingDirection.Out
)
local tween = TweenService:Create(instance, info, properties)
tween:Play()
return tween
end
function TweenUtil.Color(instance, propertyName, targetColor, duration)
return TweenUtil.Tween(instance, duration or 0.2, { [propertyName] = targetColor })
end
function TweenUtil.Transparency(instance, propertyName, targetTransparency, duration)
return TweenUtil.Tween(instance, duration or 0.2, { [propertyName] = targetTransparency })
end
function TweenUtil.Size(instance, targetSize, duration)
return TweenUtil.Tween(instance, duration or 0.2, { Size = targetSize })
end
function TweenUtil.Position(instance, targetPosition, duration)
return TweenUtil.Tween(instance, duration or 0.2, { Position = targetPosition })
end
return TweenUtil
end
_modules["src/core/Layout"] = function()
local Layout = {}
Layout.__index = Layout
function Layout.new(container, options, theme)
options = options or {}
local initialTwoColumns = options.TwoColumns
if initialTwoColumns == nil then
initialTwoColumns = true
end
local self = setmetatable({
_container = container,
_theme = theme,
_twoColumns = initialTwoColumns,
_dualContainer = nil,
_leftColumn = nil,
_rightColumn = nil,
_singleColumn = nil,
_sections = {},
_sectionCount = 0,
_cardMeta = {},
}, Layout)
self:_initialize()
return self
end
function Layout:_initialize()
local sbColor = (self._theme and self._theme.Scrollbar) or Color3.fromRGB(50, 50, 60)
local dualContainer = Instance.new("Frame")
dualContainer.Name = "DualColumnContainer"
dualContainer.BackgroundTransparency = 1
dualContainer.Size = UDim2.new(1, 0, 1, 0)
dualContainer.Visible = self._twoColumns
dualContainer.Parent = self._container
local leftCol = Instance.new("ScrollingFrame")
leftCol.Name = "LeftColumn"
leftCol.BackgroundTransparency = 1
leftCol.BorderSizePixel = 0
leftCol.Size = UDim2.new(0.5, -6, 1, 0)
leftCol.Position = UDim2.new(0, 0, 0, 0)
leftCol.ScrollBarThickness = 3
leftCol.ScrollBarImageColor3 = sbColor
leftCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
leftCol.CanvasSize = UDim2.new(0, 0, 0, 0)
leftCol.Parent = dualContainer
local leftList = Instance.new("UIListLayout")
leftList.SortOrder = Enum.SortOrder.LayoutOrder
leftList.Padding = UDim.new(0, 8)
leftList.Parent = leftCol
local leftPadding = Instance.new("UIPadding")
leftPadding.PaddingTop = UDim.new(0, 4)
leftPadding.PaddingBottom = UDim.new(0, 8)
leftPadding.PaddingLeft = UDim.new(0, 2)
leftPadding.PaddingRight = UDim.new(0, 4)
leftPadding.Parent = leftCol
local rightCol = Instance.new("ScrollingFrame")
rightCol.Name = "RightColumn"
rightCol.BackgroundTransparency = 1
rightCol.BorderSizePixel = 0
rightCol.Size = UDim2.new(0.5, -6, 1, 0)
rightCol.Position = UDim2.new(0.5, 6, 0, 0)
rightCol.ScrollBarThickness = 3
rightCol.ScrollBarImageColor3 = sbColor
rightCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
rightCol.CanvasSize = UDim2.new(0, 0, 0, 0)
rightCol.Parent = dualContainer
local rightList = Instance.new("UIListLayout")
rightList.SortOrder = Enum.SortOrder.LayoutOrder
rightList.Padding = UDim.new(0, 8)
rightList.Parent = rightCol
local rightPadding = Instance.new("UIPadding")
rightPadding.PaddingTop = UDim.new(0, 4)
rightPadding.PaddingBottom = UDim.new(0, 8)
rightPadding.PaddingLeft = UDim.new(0, 4)
rightPadding.PaddingRight = UDim.new(0, 2)
rightPadding.Parent = rightCol
local singleCol = Instance.new("ScrollingFrame")
singleCol.Name = "SingleColumn"
singleCol.BackgroundTransparency = 1
singleCol.BorderSizePixel = 0
singleCol.Size = UDim2.new(1, 0, 1, 0)
singleCol.ScrollBarThickness = 3
singleCol.ScrollBarImageColor3 = sbColor
singleCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
singleCol.CanvasSize = UDim2.new(0, 0, 0, 0)
singleCol.Visible = not self._twoColumns
singleCol.Parent = self._container
local singleList = Instance.new("UIListLayout")
singleList.SortOrder = Enum.SortOrder.LayoutOrder
singleList.Padding = UDim.new(0, 8)
singleList.Parent = singleCol
local singlePadding = Instance.new("UIPadding")
singlePadding.PaddingTop = UDim.new(0, 4)
singlePadding.PaddingBottom = UDim.new(0, 10)
singlePadding.PaddingLeft = UDim.new(0, 2)
singlePadding.PaddingRight = UDim.new(0, 6)
singlePadding.Parent = singleCol
self._dualContainer = dualContainer
self._leftColumn = leftCol
self._rightColumn = rightCol
self._singleColumn = singleCol
_liyFitCanvas(leftCol, leftList)
_liyFitCanvas(rightCol, rightList)
_liyFitCanvas(singleCol, singleList)
end
function Layout:GetSectionParent(sectionOptions)
self._sectionCount = self._sectionCount + 1
local order = self._sectionCount
local side = nil
if sectionOptions and sectionOptions.Side then
side = sectionOptions.Side
end
if not side then
side = (order % 2 == 1) and "Left" or "Right"
end
local targetParent = nil
if self._twoColumns then
targetParent = (string.lower(side) == "right") and self._rightColumn or self._leftColumn
else
targetParent = self._singleColumn
end
local sectionEntry = {
Side = side,
Order = order,
SectionCard = nil,
}
table.insert(self._sections, sectionEntry)
return targetParent
end
function Layout:RegisterSectionInstance(sectionCard)
for _, sec in ipairs(self._sections) do
if sec.SectionCard == nil then
sec.SectionCard = sectionCard
local side = sec.Side or "Left"
self._cardMeta[sectionCard] = { Side = side, Order = sec.Order or 1 }
sectionCard.LayoutOrder = sec.Order or 1
break
end
end
end
function Layout:SetTwoColumns(enabled)
if self._twoColumns == enabled then return end
self._twoColumns = enabled
local allCards = {}
local seen = {}
local function collectFrom(container)
if not container then return end
for _, child in ipairs(container:GetChildren()) do
if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
if not seen[child] then
seen[child] = true
table.insert(allCards, child)
end
end
end
end
collectFrom(self._leftColumn)
collectFrom(self._rightColumn)
collectFrom(self._singleColumn)
table.sort(allCards, function(a, b)
local metaA = self._cardMeta[a]
local metaB = self._cardMeta[b]
local ordA = metaA and metaA.Order or a.LayoutOrder or 0
local ordB = metaB and metaB.Order or b.LayoutOrder or 0
return ordA < ordB
end)
if enabled then
for _, card in ipairs(allCards) do
local meta = self._cardMeta[card]
local side = meta and meta.Side or "Left"
if string.lower(side) == "right" then
card.Parent = self._rightColumn
else
card.Parent = self._leftColumn
end
end
self._dualContainer.Visible = true
self._singleColumn.Visible = false
if self._leftColumn then
self._leftColumn.CanvasPosition = Vector2.new(0, 0)
end
if self._rightColumn then
self._rightColumn.CanvasPosition = Vector2.new(0, 0)
end
else
for _, card in ipairs(allCards) do
card.Parent = self._singleColumn
end
self._dualContainer.Visible = false
self._singleColumn.Visible = true
if self._singleColumn then
self._singleColumn.CanvasPosition = Vector2.new(0, 0)
end
end
end
function Layout:SetTheme(newTheme)
self._theme = newTheme
local sbColor = (newTheme and newTheme.Scrollbar) or Color3.fromRGB(50, 50, 60)
if self._leftColumn then self._leftColumn.ScrollBarImageColor3 = sbColor end
if self._rightColumn then self._rightColumn.ScrollBarImageColor3 = sbColor end
if self._singleColumn then self._singleColumn.ScrollBarImageColor3 = sbColor end
end
function Layout:IsTwoColumns()
return self._twoColumns
end
function Layout:UpdateForDevice(deviceName, isMinimized, forceOverride)
if forceOverride ~= nil then
self:SetTwoColumns(forceOverride)
return
end
local dev = string.lower(deviceName or "pc")
if dev == "pc" or dev == "tablet" then
self:SetTwoColumns(true)
elseif dev == "android" then
if isMinimized then
self:SetTwoColumns(true)
else
self:SetTwoColumns(false)
end
end
end
return Layout
end
_modules["src/components/Modal"] = function()
local TweenService = game:GetService("TweenService")
local Modal = {}
function Modal.ShowConfirmation(parentScreenGui, options, theme, cleanup)
options = options or {}
local title = options.Title or "Confirmation"
local message = options.Message or options.Text or "Are you sure you want to proceed?"
local confirmText = options.ConfirmText or "Confirm"
local cancelText = options.CancelText or "Cancel"
local onConfirm = options.OnConfirm or function() end
local onCancel = options.OnCancel or function() end
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local overlay = Instance.new("TextButton")
overlay.Name = "ModalOverlay"
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 1
overlay.AutoButtonColor = false
overlay.Text = ""
overlay.ZIndex = 100
overlay.Parent = parentScreenGui
local uiScaleVal = options.Scale
if not uiScaleVal then
local mf = parentScreenGui:FindFirstChild("MainFrame")
local ws = mf and mf:FindFirstChild("WindowScale")
if ws and ws:IsA("UIScale") then
uiScaleVal = ws.Scale
end
end
local dialog = Instance.new("Frame")
dialog.Name = "Dialog"
dialog.AnchorPoint = Vector2.new(0.5, 0.5)
dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
dialog.Size = UDim2.new(0.85, 0, 0, 0)
dialog.AutomaticSize = Enum.AutomaticSize.Y
dialog.BackgroundColor3 = isDark and (theme.Header or Color3.fromRGB(16, 16, 19)) or Color3.fromRGB(255, 255, 255)
dialog.BorderSizePixel = 0
dialog.ZIndex = 101
dialog.Parent = overlay
if uiScaleVal and uiScaleVal ~= 1 then
local oScale = Instance.new("UIScale")
oScale.Scale = uiScaleVal
oScale.Parent = dialog
end
local dConstraint = Instance.new("UISizeConstraint")
dConstraint.MinSize = Vector2.new(280, 130)
dConstraint.MaxSize = Vector2.new(420, 500)
dConstraint.Parent = dialog
local dPad = Instance.new("UIPadding")
dPad.PaddingTop = UDim.new(0, 14)
dPad.PaddingBottom = UDim.new(0, 14)
dPad.PaddingLeft = UDim.new(0, 16)
dPad.PaddingRight = UDim.new(0, 16)
dPad.Parent = dialog
local dList = Instance.new("UIListLayout")
dList.SortOrder = Enum.SortOrder.LayoutOrder
dList.Padding = UDim.new(0, 10)
dList.Parent = dialog
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius or UDim.new(0, 7)
corner.Parent = dialog
local stroke = Instance.new("UIStroke")
stroke.Name = "DialogStroke"
stroke.Color = isDark and (theme.BorderWindow or theme.Border or Color3.fromRGB(42, 42, 50)) or Color3.fromRGB(218, 222, 230)
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = dialog
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 22)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = title
titleLabel.TextColor3 = isDark and (theme.TextPrimary or Color3.fromRGB(255, 255, 255)) or Color3.fromRGB(18, 20, 24)
titleLabel.Font = theme.FontBold or Enum.Font.GothamBold
titleLabel.TextSize = theme.FontSizeTitle or 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.LayoutOrder = 1
titleLabel.ZIndex = 102
titleLabel.Parent = dialog
local msgLabel = Instance.new("TextLabel")
msgLabel.Name = "Message"
msgLabel.Size = UDim2.new(1, 0, 0, 0)
msgLabel.AutomaticSize = Enum.AutomaticSize.Y
msgLabel.BackgroundTransparency = 1
msgLabel.Text = message
msgLabel.TextColor3 = isDark and (theme.TextSecondary or Color3.fromRGB(160, 160, 172)) or Color3.fromRGB(80, 85, 96)
msgLabel.Font = theme.FontRegular or Enum.Font.GothamMedium
msgLabel.TextSize = theme.FontSizeRegular or 12
msgLabel.TextXAlignment = Enum.TextXAlignment.Left
msgLabel.TextYAlignment = Enum.TextYAlignment.Top
msgLabel.TextWrapped = true
msgLabel.LayoutOrder = 2
msgLabel.ZIndex = 102
msgLabel.Parent = dialog
local btnRow = Instance.new("Frame")
btnRow.Name = "Buttons"
btnRow.Size = UDim2.new(1, 0, 0, 32)
btnRow.BackgroundTransparency = 1
btnRow.LayoutOrder = 3
btnRow.ZIndex = 102
btnRow.Parent = dialog
local btnLayout = Instance.new("UIListLayout")
btnLayout.FillDirection = Enum.FillDirection.Horizontal
btnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
btnLayout.Padding = UDim.new(0, 8)
btnLayout.Parent = btnRow
local isClosing = false
local function close(callback)
if isClosing then return end
isClosing = true
local t = TweenService:Create(overlay, TweenInfo.new(theme.AnimationFast or 0.15), {
BackgroundTransparency = 1
})
t:Play()
t.Completed:Connect(function()
if overlay and overlay.Parent then
overlay:Destroy()
end
if callback then
task.spawn(callback)
end
end)
end
if options.Buttons and type(options.Buttons) == "table" and #options.Buttons > 0 then
for _, bData in ipairs(options.Buttons) do
local bText = bData.Text or bData.Title or "Button"
local bVariant = bData.Variant or (bData.Accent and "Primary" or "Secondary")
local bCb = bData.Callback or function() end
local isPrimary = (bVariant == "Primary")
local btn = Instance.new("TextButton")
btn.Name = "ModalBtn_" .. bText
btn.Size = UDim2.new(0, math.clamp(#bText * 9 + 20, 80, 160), 1, 0)
btn.BackgroundColor3 = isPrimary and (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)) or (isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243))
btn.TextColor3 = isPrimary and (isDark and Color3.fromRGB(14, 14, 16) or Color3.fromRGB(255, 255, 255)) or (isDark and Color3.fromRGB(200, 200, 210) or Color3.fromRGB(18, 20, 24))
btn.Font = theme.FontBold or Enum.Font.GothamBold
btn.Text = bText
btn.TextSize = theme.FontSizeSmall or 10
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.ZIndex = 103
btn.Parent = btnRow
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
bCorner.Parent = btn
local bStroke = Instance.new("UIStroke")
bStroke.Name = "ButtonStroke"
bStroke.Color = isPrimary and (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)) or (isDark and Color3.fromRGB(42, 42, 50) or Color3.fromRGB(218, 222, 230))
bStroke.Thickness = 1
bStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
bStroke.Parent = btn
local conn = btn.Activated:Connect(function()
close(bCb)
end)
if cleanup then cleanup:Add(conn) end
end
else
local cancelBtn = Instance.new("TextButton")
cancelBtn.Name = "CancelButton"
cancelBtn.Size = UDim2.new(0, 90, 1, 0)
cancelBtn.BackgroundColor3 = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
cancelBtn.AutoButtonColor = false
cancelBtn.Text = cancelText
cancelBtn.TextColor3 = isDark and Color3.fromRGB(200, 200, 210) or Color3.fromRGB(18, 20, 24)
cancelBtn.Font = theme.FontBold or Enum.Font.GothamBold
cancelBtn.TextSize = theme.FontSizeSmall or 10
cancelBtn.BorderSizePixel = 0
cancelBtn.ZIndex = 103
cancelBtn.Parent = btnRow
local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
cCorner.Parent = cancelBtn
local cStroke = Instance.new("UIStroke")
cStroke.Name = "ButtonStroke"
cStroke.Color = isDark and Color3.fromRGB(42, 42, 50) or Color3.fromRGB(218, 222, 230)
cStroke.Thickness = 1
cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
cStroke.Parent = cancelBtn
local confirmBtn = Instance.new("TextButton")
confirmBtn.Name = "ConfirmButton"
confirmBtn.Size = UDim2.new(0, 90, 1, 0)
confirmBtn.BackgroundColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
confirmBtn.AutoButtonColor = false
confirmBtn.Text = confirmText
confirmBtn.TextColor3 = isDark and Color3.fromRGB(14, 14, 16) or Color3.fromRGB(255, 255, 255)
confirmBtn.Font = theme.FontBold or Enum.Font.GothamBold
confirmBtn.TextSize = theme.FontSizeSmall or 10
confirmBtn.BorderSizePixel = 0
confirmBtn.ZIndex = 103
confirmBtn.Parent = btnRow
local cfCorner = Instance.new("UICorner")
cfCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
cfCorner.Parent = confirmBtn
local cfStroke = Instance.new("UIStroke")
cfStroke.Name = "ButtonStroke"
cfStroke.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
cfStroke.Thickness = 1
cfStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
cfStroke.Parent = confirmBtn
local cfConn = confirmBtn.Activated:Connect(function()
close(onConfirm)
end)
local ccConn = cancelBtn.Activated:Connect(function()
close(onCancel)
end)
if cleanup then
cleanup:Add(cfConn)
cleanup:Add(ccConn)
end
end
TweenService:Create(overlay, TweenInfo.new(theme.AnimationFast or 0.15), {
BackgroundTransparency = isDark and 0.5 or 0.65
}):Play()
if cleanup then
cleanup:Add(overlay)
end
end
function Modal.Notify(parentScreenGui, options, theme, cleanup)
options = options or {}
local title = options.Title or "Notification"
local message = options.Content or options.Message or ""
local duration = options.Duration or 3.0
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local holder = parentScreenGui:FindFirstChild("NotificationHolder")
if not holder then
holder = Instance.new("Frame")
holder.Name = "NotificationHolder"
holder.Size = UDim2.new(0, 260, 1, -20)
holder.Position = UDim2.new(1, -270, 0, 10)
holder.BackgroundTransparency = 1
holder.ZIndex = 90
holder.Parent = parentScreenGui
local hList = Instance.new("UIListLayout")
hList.VerticalAlignment = Enum.VerticalAlignment.Bottom
hList.HorizontalAlignment = Enum.HorizontalAlignment.Right
hList.SortOrder = Enum.SortOrder.LayoutOrder
hList.Padding = UDim.new(0, 6)
hList.Parent = holder
end
local toast = Instance.new("Frame")
toast.Name = "Toast"
toast.Size = UDim2.new(1, 0, 0, 48)
toast.Position = UDim2.new(1, 300, 0, 0)
toast.BackgroundColor3 = isDark and (theme.Header or Color3.fromRGB(16, 16, 19)) or Color3.fromRGB(255, 255, 255)
toast.BorderSizePixel = 0
toast.ClipsDescendants = true
toast.ZIndex = 91
toast.Parent = holder
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius or UDim.new(0, 7)
corner.Parent = toast
local stroke = Instance.new("UIStroke")
stroke.Name = "ToastStroke"
stroke.Color = isDark and (theme.BorderWindow or theme.Border or Color3.fromRGB(42, 42, 50)) or Color3.fromRGB(218, 222, 230)
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = toast
local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.Size = UDim2.new(0, 3, 1, -12)
bar.Position = UDim2.new(0, 5, 0, 6)
bar.BackgroundColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
bar.BorderSizePixel = 0
bar.ZIndex = 92
bar.Parent = toast
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = UDim.new(1, 0)
bCorner.Parent = bar
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -20, 0, 16)
titleLabel.Position = UDim2.new(0, 14, 0, 8)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = title
titleLabel.TextColor3 = isDark and (theme.TextPrimary or Color3.fromRGB(255, 255, 255)) or Color3.fromRGB(18, 20, 24)
titleLabel.Font = theme.FontBold or Enum.Font.GothamBold
titleLabel.TextSize = theme.FontSizeSmall or 10
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.ZIndex = 92
titleLabel.Parent = toast
local msgLabel = Instance.new("TextLabel")
msgLabel.Name = "Message"
msgLabel.Size = UDim2.new(1, -20, 0, 14)
msgLabel.Position = UDim2.new(0, 14, 0, 26)
msgLabel.BackgroundTransparency = 1
msgLabel.Text = message
msgLabel.TextColor3 = isDark and (theme.TextSecondary or Color3.fromRGB(160, 160, 172)) or Color3.fromRGB(80, 85, 96)
msgLabel.Font = theme.FontRegular or Enum.Font.GothamMedium
msgLabel.TextSize = 10
msgLabel.TextXAlignment = Enum.TextXAlignment.Left
msgLabel.TextTruncate = Enum.TextTruncate.AtEnd
msgLabel.ZIndex = 92
msgLabel.Parent = toast
TweenService:Create(toast, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.new(0, 0, 0, 0)
}):Play()
local isDismissed = false
task.delay(duration, function()
if isDismissed then return end
isDismissed = true
if toast and toast.Parent then
local t = TweenService:Create(toast, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
Position = UDim2.new(1, 300, 0, 0)
})
t:Play()
t.Completed:Connect(function()
if toast and toast.Parent then
toast:Destroy()
end
end)
end
end)
end
return Modal
end
_modules["src/components/MobilePin"] = function()
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local MobilePin = {}
MobilePin.__index = MobilePin
local SIZE = 46
local function palette(isDark, theme)
local accent = (theme and theme.Accent) or Color3.fromRGB(0, 170, 255)
if isDark then
return {
bg = Color3.fromRGB(16, 17, 21),
bgHover = Color3.fromRGB(24, 26, 32),
ring = accent,
ringIdle = Color3.fromRGB(52, 56, 68),
dotOn = Color3.fromRGB(46, 204, 113),
dotOff = Color3.fromRGB(110, 116, 130),
dotBorder = Color3.fromRGB(16, 17, 21),
}
end
return {
bg = Color3.fromRGB(255, 255, 255),
bgHover = Color3.fromRGB(240, 242, 246),
ring = accent,
ringIdle = Color3.fromRGB(205, 210, 220),
dotOn = Color3.fromRGB(39, 174, 96),
dotOff = Color3.fromRGB(150, 156, 168),
dotBorder = Color3.fromRGB(255, 255, 255),
}
end
function MobilePin.new(screenGui, window, options, theme, cleanup)
options = options or {}
local logoAsset = options.Logo or options.Icon or theme.DefaultLogo or "rbxassetid://126257104774952"
local initialPos = options.Position or UDim2.new(0.5, -SIZE / 2, 0, 14)
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local colors = palette(isDark, theme)
local container = Instance.new("TextButton")
container.Name = "LiyHub_MobilePin"
container.Size = UDim2.fromOffset(SIZE, SIZE)
container.Position = initialPos
container.BackgroundColor3 = colors.bg
container.AutoButtonColor = false
container.Text = ""
container.BorderSizePixel = 0
container.ZIndex = 999999
container.Active = true
container.Modal = false
container.Parent = screenGui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 13)
corner.Parent = container
local pinScale = Instance.new("UIScale")
pinScale.Name = "PinScale"
pinScale.Scale = 1.0
pinScale.Parent = container
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = colors.ring
stroke.Thickness = 1.6
stroke.Transparency = 0.15
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
local iconImg = Instance.new("ImageLabel")
iconImg.Name = "Logo"
iconImg.Size = UDim2.fromOffset(30, 30)
iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
iconImg.Position = UDim2.new(0.5, 0, 0.5, 0)
iconImg.BackgroundTransparency = 1
iconImg.Image = logoAsset
iconImg.ScaleType = Enum.ScaleType.Fit
iconImg.BorderSizePixel = 0
iconImg.Active = false
iconImg.ZIndex = 1000001
iconImg.Parent = container
local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 8)
iconCorner.Parent = iconImg
local dot = Instance.new("Frame")
dot.Name = "StatusDot"
dot.Size = UDim2.fromOffset(11, 11)
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.Position = UDim2.new(1, -5, 1, -5)
dot.BackgroundColor3 = colors.dotOn
dot.BorderSizePixel = 0
dot.Active = false
dot.ZIndex = 1000002
dot.Parent = container
local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot
local dotStroke = Instance.new("UIStroke")
dotStroke.Color = colors.dotBorder
dotStroke.Thickness = 2
dotStroke.Parent = dot
local self = setmetatable({
_container = container,
_window = window,
_stroke = stroke,
_dot = dot,
_dotStroke = dotStroke,
_pinScale = pinScale,
_baseScale = 1.0,
_isDark = isDark,
_colors = colors,
_open = true,
_userText = options.User or "",
_theme = theme,
_dragging = false,
}, MobilePin)
local hoverInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local hovering = false
local function applyHover()
local c = self._colors
TweenService:Create(container, hoverInfo, { BackgroundColor3 = hovering and c.bgHover or c.bg }):Play()
TweenService:Create(pinScale, hoverInfo, { Scale = self._baseScale * (hovering and 1.06 or 1) }):Play()
end
local enterConn = container.MouseEnter:Connect(function()
hovering = true
applyHover()
end)
local leaveConn = container.MouseLeave:Connect(function()
hovering = false
applyHover()
end)
local dragStart, startPos, dragMoved, activeInput = nil, nil, false, nil
local function clampPinPosition(pos)
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
local pGui = container.Parent
local pAbs = (pGui and pGui:IsA("GuiBase2d")) and pGui.AbsolutePosition or Vector2.zero
local pSize = (pGui and pGui:IsA("GuiBase2d") and pGui.AbsoluteSize.X > 0) and pGui.AbsoluteSize or vp
local absSize = container.AbsoluteSize
local w = math.max(absSize.X, 46)
local h = math.max(absSize.Y, 46)
local ox = pos.X.Scale * pSize.X + pos.X.Offset
local oy = pos.Y.Scale * pSize.Y + pos.Y.Offset
local absX = pAbs.X + ox
local absY = pAbs.Y + oy
local clampedAbsX = math.clamp(absX, 8, math.max(8, vp.X - w - 8))
local clampedAbsY = math.clamp(absY, 12, math.max(12, vp.Y - h - 8))
return UDim2.fromOffset(math.floor(clampedAbsX - pAbs.X + 0.5), math.floor(clampedAbsY - pAbs.Y + 0.5))
end
task.defer(function()
if container and container.Parent then
container.Position = clampPinPosition(container.Position)
end
end)
local vpConn = nil
if workspace.CurrentCamera then
vpConn = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
if container and container.Parent then
container.Position = clampPinPosition(container.Position)
end
end)
end
local downConn = container.InputBegan:Connect(function(input)
if activeInput == nil and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
activeInput = input
self._dragging = true
dragMoved = false
dragStart = input.Position
startPos = clampPinPosition(container.Position)
container.Position = startPos
TweenService:Create(pinScale, hoverInfo, { Scale = self._baseScale * 0.92 }):Play()
end
end)
self._downConn = downConn
local moveConn = UserInputService.InputChanged:Connect(function(input)
if not self._dragging or not activeInput or not startPos or not dragStart then
return
end
local isSameTouch = (activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput)
local isMouseDrag = (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
if isSameTouch or isMouseDrag then
local delta = input.Position - dragStart
if delta.Magnitude > 4 then
dragMoved = true
end
container.Position = clampPinPosition(UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y))
end
end)
self._moveConn = moveConn
local function finishDrag(triggerToggle)
if self._dragging then
self._dragging = false
activeInput = nil
applyHover()
if container and container.Parent then
container.Position = clampPinPosition(container.Position)
end
if triggerToggle and not dragMoved and window then
window:Toggle()
end
else
activeInput = nil
end
end
local upConn = UserInputService.InputEnded:Connect(function(input)
if activeInput and input == activeInput then
finishDrag(true)
end
end)
self._upConn = upConn
local focusConn = UserInputService.WindowFocusReleased:Connect(function()
finishDrag(false)
end)
self._focusConn = focusConn
self._vpConn = vpConn
if cleanup then
cleanup:Add(enterConn)
cleanup:Add(leaveConn)
cleanup:Add(downConn)
cleanup:Add(moveConn)
cleanup:Add(upConn)
cleanup:Add(focusConn)
if vpConn then
cleanup:Add(vpConn)
end
cleanup:Add(container)
end
return self
end
function MobilePin:_paint()
local c = self._colors
if not self._container then
return
end
self._container.BackgroundColor3 = c.bg
self._stroke.Color = c.ring
self._dot.BackgroundColor3 = c.dotOn
self._dotStroke.Color = c.dotBorder
end
function MobilePin:SetTheme(targetTheme, isDark)
self._theme = targetTheme
if isDark == nil then
isDark = (targetTheme.IsLight ~= true and targetTheme.Name ~= "Pure White")
end
self._isDark = isDark
self._colors = palette(isDark, targetTheme)
self:_paint()
end
function MobilePin:SetVisible(visible)
self._container.Visible = visible == true
end
function MobilePin:SetUserText(userText)
self._userText = userText or ""
end
function MobilePin:SetScale(scaleFactor)
local s = math.clamp(tonumber(scaleFactor) or 1.0, 0.7, 1.5)
self._baseScale = s
if self._pinScale then
self._pinScale.Scale = s
end
end
function MobilePin:SetOpenState(isOpen)
self._open = isOpen == true
self:_paint()
end
function MobilePin:Destroy()
if self._downConn then
pcall(function() self._downConn:Disconnect() end)
self._downConn = nil
end
if self._moveConn then
pcall(function() self._moveConn:Disconnect() end)
self._moveConn = nil
end
if self._upConn then
pcall(function() self._upConn:Disconnect() end)
self._upConn = nil
end
if self._focusConn then
pcall(function() self._focusConn:Disconnect() end)
self._focusConn = nil
end
if self._vpConn then
pcall(function() self._vpConn:Disconnect() end)
self._vpConn = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
return MobilePin
end
_modules["src/components/Button"] = function()
local TweenService = game:GetService("TweenService")
local Button = {}
Button.__index = Button
function Button.new(parent, options, theme, cleanup)
local self
options = options or {}
local isActionRow = (options.ButtonText ~= nil) or (options.Description ~= nil and options.Title ~= nil)
local callback = options.Callback or options.OnClick or function() end
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local defaultBg = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
local defaultHover = isDark and Color3.fromRGB(30, 30, 38) or Color3.fromRGB(224, 226, 234)
local defaultActive = isDark and Color3.fromRGB(38, 38, 48) or Color3.fromRGB(212, 215, 224)
local defaultTextCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
local defaultBorderCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
if isActionRow then
local titleText = options.Title or options.Name or "Action"
local descText = options.Description or options.Desc or ""
local btnText = options.ButtonText or options.Text or "Click"
local rowContainer = Instance.new("Frame")
rowContainer.Name = "ActionRow_" .. titleText
rowContainer.Size = UDim2.new(1, 0, 0, descText ~= "" and 46 or 36)
rowContainer.BackgroundColor3 = theme.Element
rowContainer.BorderSizePixel = 0
rowContainer.Parent = parent
local rCorner = Instance.new("UICorner")
rCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
rCorner.Parent = rowContainer
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = rowContainer
end
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -92, 0, 18)
titleLabel.Position = UDim2.new(0, 10, 0, descText ~= "" and 6 or 9)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontBold
titleLabel.TextSize = theme.FontSizeRegular
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = rowContainer
if descText ~= "" then
local descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, -90, 0, 14)
descLabel.Position = UDim2.new(0, 10, 0, 25)
descLabel.BackgroundTransparency = 1
descLabel.Text = descText
descLabel.TextColor3 = theme.TextMuted
descLabel.Font = theme.FontRegular
descLabel.TextSize = theme.FontSizeSmall
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextTruncate = Enum.TextTruncate.AtEnd
descLabel.Active = false
descLabel.Parent = rowContainer
end
local actionBtn = Instance.new("TextButton")
actionBtn.Name = "ActionButton"
actionBtn.Size = UDim2.new(0, 68, 0, 26)
actionBtn.Position = UDim2.new(1, -78, 0.5, -13)
actionBtn.BackgroundColor3 = defaultBg
actionBtn.AutoButtonColor = false
actionBtn.Text = btnText
actionBtn.TextColor3 = defaultTextCol
actionBtn.Font = theme.FontBold
actionBtn.TextSize = theme.FontSizeSmall
actionBtn.BorderSizePixel = 0
actionBtn.Active = true
actionBtn.ZIndex = 5
actionBtn.Parent = rowContainer
local abCorner = Instance.new("UICorner")
abCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 4)
abCorner.Parent = actionBtn
local abStroke = Instance.new("UIStroke")
abStroke.Name = "ButtonStroke"
abStroke.Color = defaultBorderCol
abStroke.Thickness = 1
abStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
abStroke.Parent = actionBtn
local lastTrigger = 0
local function trigger()
local now = os.clock()
if now - lastTrigger < 0.12 then return end
lastTrigger = now
task.spawn(callback)
end
local clickConn = actionBtn.Activated:Connect(trigger)
local hConn = actionBtn.MouseEnter:Connect(function()
local curDark = (self and self._theme and (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White"))
if curDark == nil then curDark = isDark end
local curHov = curDark and Color3.fromRGB(30, 30, 38) or Color3.fromRGB(224, 226, 234)
local anim = (self and self._theme and self._theme.AnimationFast) or theme.AnimationFast
TweenService:Create(actionBtn, TweenInfo.new(anim), { BackgroundColor3 = curHov }):Play()
end)
local lConn = actionBtn.MouseLeave:Connect(function()
local curDark = (self and self._theme and (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White"))
if curDark == nil then curDark = isDark end
local curBg = curDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
local anim = (self and self._theme and self._theme.AnimationFast) or theme.AnimationFast
TweenService:Create(actionBtn, TweenInfo.new(anim), { BackgroundColor3 = curBg }):Play()
end)
if cleanup then
cleanup:Add(clickConn)
cleanup:Add(hConn)
cleanup:Add(lConn)
cleanup:Add(rowContainer)
end
self = setmetatable({
_container = rowContainer,
_actionBtn = actionBtn,
_actionStroke = abStroke,
_theme = theme,
_callback = callback,
_conns = { clickConn, hConn, lConn },
}, Button)
return self
end
local text = options.Text or options.Name or options.Title or "Button"
local container = Instance.new("TextButton")
container.Name = "Button_" .. text
container.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 32)
container.BackgroundColor3 = defaultBg
container.AutoButtonColor = false
container.Text = ""
container.BorderSizePixel = 0
container.Active = true
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
corner.Parent = container
local stroke = Instance.new("UIStroke")
stroke.Name = "ButtonStroke"
stroke.Color = defaultBorderCol
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(1, -8, 1, 0)
label.Position = UDim2.new(0, 4, 0, 0)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = defaultTextCol
label.Font = theme.FontBold
label.TextScaled = true
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Center
label.Active = false
label.Parent = container
local sizeConstraint = Instance.new("UITextSizeConstraint")
sizeConstraint.MinTextSize = 9
sizeConstraint.MaxTextSize = options.TextSize or (theme.FontSizeRegular or 13)
sizeConstraint.Parent = label
self = setmetatable({
_container = container,
_label = label,
_stroke = stroke,
_theme = theme,
_callback = callback,
_disabled = false,
_conns = {},
}, Button)
local hoverConn = container.MouseEnter:Connect(function()
if self._disabled then return end
local curDark = (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White")
local curHover = curDark and Color3.fromRGB(30, 30, 38) or Color3.fromRGB(224, 226, 234)
TweenService:Create(container, TweenInfo.new(self._theme.AnimationFast), { BackgroundColor3 = curHover }):Play()
end)
local leaveConn = container.MouseLeave:Connect(function()
if self._disabled then return end
local curDark = (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White")
local curBg = curDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
TweenService:Create(container, TweenInfo.new(self._theme.AnimationFast), { BackgroundColor3 = curBg }):Play()
end)
local downConn = container.MouseButton1Down:Connect(function()
if self._disabled then return end
local curDark = (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White")
local curActive = curDark and Color3.fromRGB(38, 38, 48) or Color3.fromRGB(212, 215, 224)
TweenService:Create(container, TweenInfo.new(self._theme.AnimationFast), { BackgroundColor3 = curActive }):Play()
end)
local upConn = container.MouseButton1Up:Connect(function()
if self._disabled then return end
local curDark = (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White")
local curHover = curDark and Color3.fromRGB(30, 30, 38) or Color3.fromRGB(224, 226, 234)
TweenService:Create(container, TweenInfo.new(self._theme.AnimationFast), { BackgroundColor3 = curHover }):Play()
end)
local lastBtn = 0
local function triggerBtn()
local now = os.clock()
if now - lastBtn < 0.12 then return end
lastBtn = now
if self._disabled then return end
task.spawn(self._callback)
end
local clickConn = container.Activated:Connect(triggerBtn)
self._conns = { hoverConn, leaveConn, downConn, upConn, clickConn }
if cleanup then
cleanup:Add(hoverConn)
cleanup:Add(leaveConn)
cleanup:Add(downConn)
cleanup:Add(upConn)
cleanup:Add(clickConn)
cleanup:Add(container)
end
return self
end
function Button:SetText(text)
if self._label then self._label.Text = text end
if self._actionBtn then self._actionBtn.Text = text end
end
function Button:SetDisabled(state)
self._disabled = state == true
if self._container:IsA("TextButton") then
self._container.AutoButtonColor = not self._disabled
end
if self._label then
self._label.TextColor3 = self._disabled and self._theme.TextDisabled or (self._theme.IsLight and Color3.fromRGB(18, 20, 24) or Color3.fromRGB(255, 255, 255))
end
end
function Button:SetTheme(newTheme, isDark)
self._theme = newTheme
if isDark == nil then
isDark = (newTheme.IsLight ~= true and newTheme.Name ~= "Pure White")
end
local defaultBg = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
local defaultTextCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
local defaultBorderCol = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
if self._actionBtn then
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
local title = self._container and self._container:FindFirstChild("Title")
if title then title.TextColor3 = newTheme.TextPrimary end
local desc = self._container and self._container:FindFirstChild("Description")
if desc then desc.TextColor3 = newTheme.TextMuted end
self._actionBtn.BackgroundColor3 = defaultBg
self._actionBtn.TextColor3 = defaultTextCol
if self._actionStroke then self._actionStroke.Color = defaultBorderCol end
else
if self._container then
self._container.BackgroundColor3 = defaultBg
end
if self._stroke then
self._stroke.Color = defaultBorderCol
end
if self._label then
self._label.TextColor3 = defaultTextCol
end
end
end
function Button:Destroy()
if self._conns then
for _, c in ipairs(self._conns) do
if c and c.Connected then c:Disconnect() end
end
self._conns = {}
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Button
end
_modules["src/components/ButtonGroup"] = function()
local Button = nil
pcall(function()
Button = require(script.Parent.Button)
end)
local ButtonGroup = {}
ButtonGroup.__index = ButtonGroup
function ButtonGroup.new(parent, options, theme, cleanup, buttonModule)
options = options or {}
local buttonCtor = buttonModule or Button
local row = Instance.new("Frame")
row.Name = "ButtonGroup"
row.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 32)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.Parent = parent
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = row
local self = setmetatable({
_container = row,
_buttons = {},
_theme = theme,
_cleanup = cleanup,
_buttonCtor = buttonCtor,
}, ButtonGroup)
if cleanup then
cleanup:Add(row)
end
if options.Buttons and type(options.Buttons) == "table" then
for _, btnOpt in ipairs(options.Buttons) do
self:AddButton(btnOpt)
end
end
return self
end
function ButtonGroup:_rebalanceSizes()
local count = #self._buttons
if count == 0 then return end
local gapTotal = (count - 1) * 6
local widthScale = 1 / count
for idx, btn in ipairs(self._buttons) do
btn._container.LayoutOrder = idx
btn._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 1, 0)
end
end
function ButtonGroup:AddButton(options)
options = options or {}
local btn = self._buttonCtor.new(self._container, options, self._theme, self._cleanup)
table.insert(self._buttons, btn)
self:_rebalanceSizes()
return btn
end
function ButtonGroup:SetTheme(newTheme, isDark)
self._theme = newTheme
for _, btn in ipairs(self._buttons or {}) do
if btn.SetTheme then
btn:SetTheme(newTheme, isDark)
end
end
end
function ButtonGroup:Destroy()
if self._container then
self._container:Destroy()
end
end
return ButtonGroup
end
_modules["src/components/Toggle"] = function()
local TweenService = game:GetService("TweenService")
local Toggle = {}
Toggle.__index = Toggle
function Toggle.new(parent, options, theme, cleanup)
options = options or {}
local text = options.Title or options.Text or options.Name or "Toggle"
local desc = options.Desc or options.Description
local defaultState = options.Default == true
local callback = options.Callback or options.OnChange or function() end
local container = Instance.new("TextButton")
container.Name = "Toggle_" .. text
container.Size = UDim2.new(1, 0, 0, desc and 46 or (theme.SmallElementHeight or 34))
container.BackgroundColor3 = theme.Element
container.AutoButtonColor = false
container.Text = ""
container.BorderSizePixel = 0
container.Active = true
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(1, -54, 0, 18)
label.Position = UDim2.new(0, 10, 0, desc and 6 or 8)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontBold
label.TextSize = 11
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Active = false
label.Parent = container
local descLabel = nil
if desc then
descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, -54, 0, 14)
descLabel.Position = UDim2.new(0, 10, 0, 26)
descLabel.BackgroundTransparency = 1
descLabel.Text = desc
descLabel.TextColor3 = theme.TextMuted
descLabel.Font = theme.FontRegular
descLabel.TextSize = theme.FontSizeSmall
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextTruncate = Enum.TextTruncate.AtEnd
descLabel.Active = false
descLabel.Parent = container
end
local switch = Instance.new("Frame")
switch.Name = "Switch"
switch.Size = UDim2.new(0, 32, 0, 16)
switch.Position = UDim2.new(1, -40, 0.5, -8)
switch.BackgroundColor3 = defaultState and theme.ToggleActive or theme.ToggleInactive
switch.BorderSizePixel = 0
switch.Active = false
switch.Parent = container
local switchCorner = Instance.new("UICorner")
switchCorner.CornerRadius = UDim.new(1, 0)
switchCorner.Parent = switch
local switchStroke = Instance.new("UIStroke")
switchStroke.Name = "SwitchStroke"
switchStroke.Color = defaultState and theme.ToggleActive or theme.ToggleBorderInactive
switchStroke.Thickness = 1
switchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
switchStroke.Parent = switch
local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.Size = UDim2.new(0, 12, 0, 12)
knob.Position = defaultState and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
knob.BackgroundColor3 = defaultState and theme.ToggleKnob or theme.ToggleKnobInactive
knob.BorderSizePixel = 0
knob.Active = false
knob.Parent = switch
local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = knob
local self = setmetatable({
_container = container,
_label = label,
_descLabel = descLabel,
_switch = switch,
_switchStroke = switchStroke,
_knob = knob,
_theme = theme,
_state = defaultState,
_callback = callback,
_disabled = false,
_clickConn = nil,
}, Toggle)
local function updateVisual(animate)
local animTime = animate and (self._theme.AnimationFast or 0.15) or 0
local targetSwitchColor = self._state and self._theme.ToggleActive or self._theme.ToggleInactive
local targetStrokeColor = self._state and self._theme.ToggleActive or self._theme.ToggleBorderInactive
local targetKnobColor = self._state and self._theme.ToggleKnob or self._theme.ToggleKnobInactive
local targetKnobPos = self._state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
if animTime > 0 then
TweenService:Create(switch, TweenInfo.new(animTime), { BackgroundColor3 = targetSwitchColor }):Play()
TweenService:Create(switchStroke, TweenInfo.new(animTime), { Color = targetStrokeColor }):Play()
TweenService:Create(knob, TweenInfo.new(animTime), {
BackgroundColor3 = targetKnobColor,
Position = targetKnobPos,
}):Play()
else
switch.BackgroundColor3 = targetSwitchColor
switchStroke.Color = targetStrokeColor
knob.BackgroundColor3 = targetKnobColor
knob.Position = targetKnobPos
end
end
self._updateVisual = updateVisual
local lastToggle = 0
local function toggleState()
local now = os.clock()
if now - lastToggle < 0.12 then return end
lastToggle = now
if self._disabled then return end
self._state = not self._state
updateVisual(true)
task.spawn(self._callback, self._state)
end
local clickConn = container.Activated:Connect(toggleState)
self._clickConn = clickConn
if cleanup then
cleanup:Add(clickConn)
cleanup:Add(container)
end
return self
end
function Toggle:SetValue(state)
self._state = state == true
local animTime = self._theme.AnimationFast or 0.15
local targetSwitchColor = self._state and self._theme.ToggleActive or self._theme.ToggleInactive
local targetStrokeColor = self._state and self._theme.ToggleActive or self._theme.ToggleBorderInactive
local targetKnobColor = self._state and self._theme.ToggleKnob or self._theme.ToggleKnobInactive
local targetKnobPos = self._state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
TweenService:Create(self._switch, TweenInfo.new(animTime), { BackgroundColor3 = targetSwitchColor }):Play()
TweenService:Create(self._switchStroke, TweenInfo.new(animTime), { Color = targetStrokeColor }):Play()
TweenService:Create(self._knob, TweenInfo.new(animTime), {
BackgroundColor3 = targetKnobColor,
Position = targetKnobPos,
}):Play()
task.spawn(self._callback, self._state)
end
function Toggle:GetValue()
return self._state
end
function Toggle:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._label then
self._label.TextColor3 = newTheme.TextPrimary
end
if self._descLabel then
self._descLabel.TextColor3 = newTheme.TextMuted
end
if self._updateVisual then
self._updateVisual(false)
end
end
function Toggle:Destroy()
if self._clickConn and self._clickConn.Connected then
self._clickConn:Disconnect()
self._clickConn = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
Toggle.Set = Toggle.SetValue
Toggle.Get = Toggle.GetValue
return Toggle
end
_modules["src/components/ToggleGroup"] = function()
local Toggle = nil
pcall(function()
Toggle = require(script.Parent.Toggle)
end)
local ToggleGroup = {}
ToggleGroup.__index = ToggleGroup
function ToggleGroup.new(parent, options, theme, cleanup, toggleModule)
options = options or {}
local toggleCtor = toggleModule or Toggle
local isDown = options.Direction == "Down"
local h = theme.SmallElementHeight or 34
local row = Instance.new("Frame")
row.Name = "ToggleGroup"
row.Size = UDim2.new(1, 0, 0, h)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.Parent = parent
local layout = Instance.new("UIListLayout")
layout.FillDirection = isDown and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = row
local self = setmetatable({
_container = row,
_toggles = {},
_theme = theme,
_cleanup = cleanup,
_toggleCtor = toggleCtor,
_isDown = isDown,
}, ToggleGroup)
if cleanup then
cleanup:Add(row)
end
if options.Toggles and type(options.Toggles) == "table" then
for _, tOpt in ipairs(options.Toggles) do
self:AddToggle(tOpt)
end
end
return self
end
function ToggleGroup:_rebalanceSizes()
local count = #self._toggles
if count == 0 then return end
local defaultH = self._theme.SmallElementHeight or 34
if self._isDown then
local totalH = 0
for idx, t in ipairs(self._toggles) do
local itemH = (t._container and t._container.Size.Y.Offset > 0) and t._container.Size.Y.Offset or defaultH
t._container.LayoutOrder = idx
t._container.Size = UDim2.new(1, 0, 0, itemH)
totalH = totalH + itemH + (idx > 1 and 6 or 0)
end
self._container.Size = UDim2.new(1, 0, 0, totalH)
else
local maxH = defaultH
for _, t in ipairs(self._toggles) do
local itemH = (t._container and t._container.Size.Y.Offset > 0) and t._container.Size.Y.Offset or defaultH
if itemH > maxH then maxH = itemH end
end
self._container.Size = UDim2.new(1, 0, 0, maxH)
local gapTotal = (count - 1) * 6
local widthScale = 1 / count
for idx, t in ipairs(self._toggles) do
t._container.LayoutOrder = idx
t._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 1, 0)
end
end
end
function ToggleGroup:AddToggle(options)
local t = self._toggleCtor.new(self._container, options, self._theme, self._cleanup)
table.insert(self._toggles, t)
self:_rebalanceSizes()
return t
end
function ToggleGroup:GetToggles()
return self._toggles
end
function ToggleGroup:SetTheme(newTheme, isDark)
self._theme = newTheme
for _, t in ipairs(self._toggles or {}) do
if t.SetTheme then
t:SetTheme(newTheme, isDark)
end
end
end
function ToggleGroup:Destroy()
if self._container then
self._container:Destroy()
end
end
return ToggleGroup
end
_modules["src/components/Slider"] = function()
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Slider = {}
Slider.__index = Slider
local function formatValue(val, step, suffix, decimals)
local dec = decimals
if not dec then
local stepStr = tostring(step)
local dot = string.find(stepStr, "%.")
if dot then
dec = #stepStr - dot
else
dec = 0
end
end
local formatted = (dec > 0) and string.format("%." .. dec .. "f", val) or tostring(math.floor(val + 0.5))
local sfx = suffix or ""
if sfx ~= "" and string.sub(sfx, 1, 1) ~= "%" and string.sub(sfx, 1, 1) ~= " " then
sfx = " " .. sfx
end
return formatted .. sfx
end
function Slider.new(parent, options, theme, cleanup)
options = options or {}
local text = options.Title or options.Text or options.Name or "Slider"
local minVal = options.Min or 0
local maxVal = options.Max or 100
if maxVal <= minVal then
maxVal = minVal + 1
end
local stepVal = options.Step or 1
local defaultVal = options.Default or minVal
local suffix = options.Suffix or options.Unit or ""
local decimals = options.Decimals
local callback = options.Callback or options.OnChange or function() end
local customGradient = options.Gradient
local container = Instance.new("Frame")
container.Name = "Slider_" .. text
container.Size = UDim2.new(1, 0, 0, 44)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.ClipsDescendants = false
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(1, -90, 0, 16)
label.Position = UDim2.new(0, 10, 0, 5)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontBold
label.TextSize = theme.FontSizeSmall or 12
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Parent = container
local track = Instance.new("TextButton")
track.Name = "Track"
track.Size = UDim2.new(1, -20, 0, 16)
track.Position = UDim2.new(0, 10, 0, 23)
track.BackgroundTransparency = 1
track.AutoButtonColor = false
track.Text = ""
track.BorderSizePixel = 0
track.Parent = container
local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.Size = UDim2.new(1, 0, 0, 6)
bar.AnchorPoint = Vector2.new(0, 0.5)
bar.Position = UDim2.new(0, 0, 0.5, 0)
bar.BackgroundColor3 = theme.SliderTrack or Color3.fromRGB(20, 22, 30)
bar.BorderSizePixel = 0
bar.Active = false
bar.Parent = track
local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = bar
local trackStroke = Instance.new("UIStroke")
trackStroke.Name = "TrackStroke"
trackStroke.Color = theme.Border or Color3.fromRGB(36, 40, 56)
trackStroke.Thickness = 1
trackStroke.Transparency = 0.4
trackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
trackStroke.Parent = bar
local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.new(0, 0, 1, 0)
fill.BackgroundColor3 = theme.SliderFill or Color3.fromRGB(255, 255, 255)
fill.BorderSizePixel = 0
fill.Active = false
fill.ZIndex = 2
fill.Parent = bar
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = fill
local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.Size = UDim2.fromOffset(12, 12)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(1, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
knob.BorderSizePixel = 0
knob.Active = false
knob.ZIndex = 4
knob.Parent = fill
local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = knob
local knobStroke = Instance.new("UIStroke")
knobStroke.Name = "KnobStroke"
knobStroke.Color = theme.SliderFill or Color3.fromRGB(0, 170, 255)
knobStroke.Thickness = 2
knobStroke.Parent = knob
local isLightInit = (theme and (theme.IsLight == true or theme.Name == "Pure White"))
local defaultGradient = isLightInit and ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 44, 52)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 22, 26)),
}) or ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 220, 235)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
local fillGrad = Instance.new("UIGradient")
fillGrad.Name = "FillGradient"
fillGrad.Color = customGradient or defaultGradient
fillGrad.Parent = fill
local initRel = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
local valueLabel = Instance.new("TextLabel")
valueLabel.Name = "ValueLabel"
valueLabel.Size = UDim2.new(0, 76, 0, 16)
valueLabel.Position = UDim2.new(1, -10, 0, 5)
valueLabel.AnchorPoint = Vector2.new(1, 0)
valueLabel.BackgroundTransparency = 1
valueLabel.Text = formatValue(defaultVal, stepVal, suffix, decimals)
local isLightInit = (theme and (theme.IsLight == true or theme.Name == "Pure White"))
valueLabel.TextColor3 = (theme.TextSecondary or Color3.fromRGB(152, 158, 170))
valueLabel.Font = theme.FontBold
valueLabel.TextSize = 12
valueLabel.TextXAlignment = Enum.TextXAlignment.Right
valueLabel.ZIndex = 10
valueLabel.Parent = container
local self = setmetatable({
_container = container,
_label = label,
_valueLabel = valueLabel,
_track = bar,
_hitbox = track,
_knobStroke = knobStroke,
_trackStroke = trackStroke,
_fill = fill,
_fillGrad = fillGrad,
_customGradient = customGradient,
_theme = theme,
_min = minVal,
_max = maxVal,
_step = stepVal,
_suffix = suffix,
_decimals = decimals,
_value = defaultVal,
_callback = callback,
_dragging = false,
_disabled = false,
}, Slider)
local function updateFromInput(inputX)
local trackAbsPos = track.AbsolutePosition.X
local trackAbsWidth = track.AbsoluteSize.X
if trackAbsWidth <= 0 then return end
local rel = math.clamp((inputX - trackAbsPos) / trackAbsWidth, 0, 1)
local rawVal = self._min + (self._max - self._min) * rel
local quantized = math.floor((rawVal - self._min) / self._step + 0.5) * self._step + self._min
quantized = math.clamp(quantized, self._min, self._max)
self._value = quantized
local finalRel = (quantized - self._min) / (self._max - self._min)
fill.Size = UDim2.new(finalRel, 0, 1, 0)
valueLabel.Text = formatValue(quantized, self._step, self._suffix, self._decimals)
local isLight = self._theme and (self._theme.IsLight == true or self._theme.Name == "Pure White")
valueLabel.TextColor3 = (self._theme.TextSecondary or Color3.fromRGB(152, 158, 170))
task.spawn(self._callback, quantized)
end
fill.Size = UDim2.new(initRel, 0, 1, 0)
local trackDown = track.MouseButton1Down:Connect(function()
if self._disabled then return end
self._dragging = true
local mousePos = UserInputService:GetMouseLocation()
updateFromInput(mousePos.X)
end)
self._trackDown = trackDown
local moveConn = UserInputService.InputChanged:Connect(function(input)
if self._dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
updateFromInput(input.Position.X)
end
end)
self._moveConn = moveConn
local upConn = UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
if self._dragging then
self._dragging = false
end
end
end)
self._upConn = upConn
if cleanup then
cleanup:Add(trackDown)
cleanup:Add(moveConn)
cleanup:Add(upConn)
cleanup:Add(container)
end
return self
end
function Slider:SetValue(val)
val = math.clamp(val, self._min, self._max)
self._value = val
local rel = (val - self._min) / (self._max - self._min)
self._fill.Size = UDim2.new(rel, 0, 1, 0)
self._valueLabel.Text = formatValue(val, self._step, self._suffix, self._decimals)
local isLight = self._theme and (self._theme.IsLight == true or self._theme.Name == "Pure White")
self._valueLabel.TextColor3 = (self._theme.TextSecondary or Color3.fromRGB(152, 158, 170))
task.spawn(self._callback, val)
end
function Slider:GetValue()
return self._value
end
function Slider:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._label then
self._label.TextColor3 = newTheme.TextPrimary
end
if self._track then
self._track.BackgroundColor3 = newTheme.SliderTrack or Color3.fromRGB(20, 22, 30)
end
if self._trackStroke then
self._trackStroke.Color = newTheme.Border
end
if self._fill then
self._fill.BackgroundColor3 = newTheme.SliderFill or Color3.fromRGB(255, 255, 255)
end
if self._knobStroke then
self._knobStroke.Color = newTheme.SliderFill or Color3.fromRGB(0, 170, 255)
end
if self._fillGrad and not self._customGradient then
local isLight = (newTheme and (newTheme.IsLight == true or newTheme.Name == "Pure White"))
self._fillGrad.Color = isLight and ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 44, 52)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 22, 26)),
}) or ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 220, 235)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
end
if self._valueLabel then
local rel = (self._value - self._min) / (self._max - self._min)
local isLight = self._theme and (self._theme.IsLight == true or self._theme.Name == "Pure White")
self._valueLabel.TextColor3 = (self._theme.TextSecondary or Color3.fromRGB(152, 158, 170))
end
end
function Slider:Destroy()
if self._trackDown then
pcall(function() self._trackDown:Disconnect() end)
self._trackDown = nil
end
if self._moveConn then
pcall(function() self._moveConn:Disconnect() end)
self._moveConn = nil
end
if self._upConn then
pcall(function() self._upConn:Disconnect() end)
self._upConn = nil
end
if self._focusConn then
pcall(function() self._focusConn:Disconnect() end)
self._focusConn = nil
end
if self._vpConn then
pcall(function() self._vpConn:Disconnect() end)
self._vpConn = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
Slider.Set = Slider.SetValue
Slider.Get = Slider.GetValue
return Slider
end
_modules["src/components/SliderGroup"] = function()
local Slider = nil
pcall(function()
Slider = require(script.Parent.Slider)
end)
local SliderGroup = {}
SliderGroup.__index = SliderGroup
function SliderGroup.new(parent, options, theme, cleanup, sliderModule)
options = options or {}
local sliderCtor = sliderModule or Slider
local isDown = options.Direction == "Down"
local container = Instance.new("Frame")
container.Name = "SliderGroup"
container.Size = UDim2.new(1, 0, 0, 68)
container.BackgroundColor3 = theme.Card
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingBottom = UDim.new(0, 6)
padding.PaddingLeft = UDim.new(0, 6)
padding.PaddingRight = UDim.new(0, 6)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.FillDirection = isDown and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 6)
list.Parent = container
local self = setmetatable({
_container = container,
_sliders = {},
_theme = theme,
_cleanup = cleanup,
_sliderCtor = sliderCtor,
_isDown = isDown,
}, SliderGroup)
if cleanup then
cleanup:Add(container)
end
if options.Sliders and type(options.Sliders) == "table" then
for _, sOpt in ipairs(options.Sliders) do
self:AddSlider(sOpt)
end
end
return self
end
function SliderGroup:_rebalanceSizes()
local count = #self._sliders
if count == 0 then return end
if self._isDown then
local totalH = count * 56 + (count - 1) * 6 + 12
self._container.Size = UDim2.new(1, 0, 0, totalH)
for idx, s in ipairs(self._sliders) do
s._container.LayoutOrder = idx
s._container.Size = UDim2.new(1, 0, 0, 56)
end
else
self._container.Size = UDim2.new(1, 0, 0, 68)
local gapTotal = (count - 1) * 6
local widthScale = 1 / count
for idx, s in ipairs(self._sliders) do
s._container.LayoutOrder = idx
s._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 0, 56)
end
end
end
function SliderGroup:AddSlider(options)
local s = self._sliderCtor.new(self._container, options, self._theme, self._cleanup)
table.insert(self._sliders, s)
self:_rebalanceSizes()
return s
end
function SliderGroup:GetSliders()
return self._sliders
end
function SliderGroup:SetTheme(newTheme, isDark)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Card
local st = self._container:FindFirstChildOfClass("UIStroke")
if st then st.Color = newTheme.Border end
end
for _, s in ipairs(self._sliders or {}) do
if s.SetTheme then
s:SetTheme(newTheme, isDark)
end
end
end
function SliderGroup:Destroy()
if self._container then
self._container:Destroy()
self._container = nil
end
end
return SliderGroup
end
_modules["src/components/Input"] = function()
local TweenService = game:GetService("TweenService")
local Input = {}
Input.__index = Input
function Input.new(parent, options, theme, cleanup)
options = options or {}
local text = options.Title or options.Text or options.Name or "Input"
local placeholder = options.Placeholder or "Type here..."
local defaultText = options.Default or ""
local clearOnFocus = options.ClearOnFocus == true
local callback = options.Callback or options.OnChange or function() end
local onSubmit = options.OnSubmit or options.OnEnter or function() end
local container = Instance.new("Frame")
container.Name = "Input_" .. text
container.Size = UDim2.new(1, 0, 0, theme.ElementHeight or 36)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(0.45, -16, 1, 0)
label.Position = UDim2.new(0, 12, 0, 0)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontBold
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Parent = container
local boxBg = Instance.new("Frame")
boxBg.Name = "BoxBackground"
boxBg.Size = UDim2.new(0.55, -20, 0, 26)
boxBg.Position = UDim2.new(0.45, 8, 0.5, -13)
boxBg.BackgroundColor3 = theme.Card
boxBg.BorderSizePixel = 0
boxBg.Parent = container
local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = theme.SmallCornerRadius
boxCorner.Parent = boxBg
local textBox = Instance.new("TextBox")
textBox.Name = "TextBox"
textBox.Size = UDim2.new(1, -12, 1, 0)
textBox.Position = UDim2.new(0, 6, 0, 0)
textBox.BackgroundTransparency = 1
textBox.Text = defaultText
textBox.PlaceholderText = placeholder
textBox.PlaceholderColor3 = theme.TextMuted
textBox.TextColor3 = theme.TextPrimary
textBox.Font = theme.FontRegular
textBox.TextSize = theme.FontSizeSmall
textBox.ClearTextOnFocus = clearOnFocus
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.Parent = boxBg
local self = setmetatable({
_container = container,
_label = label,
_boxBg = boxBg,
_textBox = textBox,
_theme = theme,
_value = defaultText,
_callback = callback,
_onSubmit = onSubmit,
_disabled = false,
_focusInConn = nil,
_focusLostConn = nil,
}, Input)
local focusInConn = textBox.Focused:Connect(function()
if self._disabled then return end
TweenService:Create(boxBg, TweenInfo.new(self._theme.AnimationFast or 0.15), {
BackgroundColor3 = self._theme.ElementActive
}):Play()
end)
local focusLostConn = textBox.FocusLost:Connect(function(enterPressed)
if self._disabled then return end
TweenService:Create(boxBg, TweenInfo.new(self._theme.AnimationFast or 0.15), {
BackgroundColor3 = self._theme.Card
}):Play()
self._value = textBox.Text
task.spawn(self._callback, self._value)
if enterPressed then
task.spawn(self._onSubmit, self._value)
end
end)
self._focusInConn = focusInConn
self._focusLostConn = focusLostConn
if cleanup then
cleanup:Add(focusInConn)
cleanup:Add(focusLostConn)
cleanup:Add(container)
end
return self
end
function Input:GetValue()
return self._value
end
function Input:SetValue(val, fireCallback)
self._value = tostring(val or "")
self._textBox.Text = self._value
if fireCallback ~= false then
task.spawn(self._callback, self._value)
end
end
function Input:SetPlaceholder(text)
self._textBox.PlaceholderText = tostring(text)
end
function Input:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._label then
self._label.TextColor3 = newTheme.TextPrimary
end
if self._boxBg then
self._boxBg.BackgroundColor3 = newTheme.Card
end
if self._textBox then
self._textBox.TextColor3 = newTheme.TextPrimary
self._textBox.PlaceholderColor3 = newTheme.TextMuted
end
end
function Input:Destroy()
if self._focusInConn and self._focusInConn.Connected then
self._focusInConn:Disconnect()
self._focusInConn = nil
end
if self._focusLostConn and self._focusLostConn.Connected then
self._focusLostConn:Disconnect()
self._focusLostConn = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
Input.Set = Input.SetValue
Input.Get = Input.GetValue
Input.SetText = Input.SetValue
Input.GetText = Input.GetValue
return Input
end
_modules["src/components/InputGroup"] = function()
local Input = nil
pcall(function()
Input = require(script.Parent.Input)
end)
local InputGroup = {}
InputGroup.__index = InputGroup
function InputGroup.new(parent, options, theme, cleanup, inputModule)
options = options or {}
local inputCtor = inputModule or Input
local isDown = options.Direction == "Down"
local h = theme.SmallElementHeight or 34
local container = Instance.new("Frame")
container.Name = "InputGroup"
container.Size = UDim2.new(1, 0, 0, h + 12)
container.BackgroundColor3 = theme.Card
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingBottom = UDim.new(0, 6)
padding.PaddingLeft = UDim.new(0, 6)
padding.PaddingRight = UDim.new(0, 6)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.FillDirection = isDown and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 6)
list.Parent = container
local self = setmetatable({
_container = container,
_inputs = {},
_theme = theme,
_cleanup = cleanup,
_inputCtor = inputCtor,
_isDown = isDown,
}, InputGroup)
if cleanup then
cleanup:Add(container)
end
if options.Inputs and type(options.Inputs) == "table" then
for _, iOpt in ipairs(options.Inputs) do
self:AddInput(iOpt)
end
end
return self
end
function InputGroup:_rebalanceSizes()
local count = #self._inputs
if count == 0 then return end
local h = self._theme.SmallElementHeight or 34
if self._isDown then
local totalH = count * h + (count - 1) * 6 + 12
self._container.Size = UDim2.new(1, 0, 0, totalH)
for idx, inp in ipairs(self._inputs) do
inp._container.LayoutOrder = idx
inp._container.Size = UDim2.new(1, 0, 0, h)
end
else
self._container.Size = UDim2.new(1, 0, 0, h + 12)
local gapTotal = (count - 1) * 6
local widthScale = 1 / count
for idx, inp in ipairs(self._inputs) do
inp._container.LayoutOrder = idx
inp._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 0, h)
end
end
end
function InputGroup:AddInput(options)
local inp = self._inputCtor.new(self._container, options, self._theme, self._cleanup)
table.insert(self._inputs, inp)
self:_rebalanceSizes()
return inp
end
function InputGroup:GetInputs()
return self._inputs
end
function InputGroup:SetTheme(newTheme, isDark)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Card
local st = self._container:FindFirstChildOfClass("UIStroke")
if st then st.Color = newTheme.Border end
end
for _, inp in ipairs(self._inputs or {}) do
if inp.SetTheme then
inp:SetTheme(newTheme, isDark)
end
end
end
function InputGroup:Destroy()
if self._container then
self._container:Destroy()
self._container = nil
end
end
return InputGroup
end
_modules["src/components/Dropdown"] = function()
local TweenService = game:GetService("TweenService")
local Dropdown = {}
Dropdown.__index = Dropdown
local LucideSheet = "rbxassetid://136111683851629"
local ChevronRectSize = Vector2.new(24, 24)
local ChevronRectOffset = Vector2.new(625, 25)
local CheckRectSize = Vector2.new(24, 24)
local CheckRectOffset = Vector2.new(175, 450)
local SearchRectSize = Vector2.new(24, 24)
local SearchRectOffset = Vector2.new(650, 825)
function Dropdown.new(parent, options, theme, cleanup)
options = options or {}
local text = options.Title or options.Name or options.Text or "Dropdown"
local rawOptions = options.Values or options.Options or options.Items or {}
local isMulti = options.MultiSelect == true or options.Multi == true
local defaultVal = options.Default
local callback = options.Callback or options.OnChange or function() end
local hasTitle = (options.NoTitle ~= true and options.HideTitle ~= true and text ~= "")
local closedH = (hasTitle and 20 or 0) + (theme.SmallElementHeight or 32)
local container = Instance.new("Frame")
container.Name = "Dropdown_" .. text
container.Size = UDim2.new(1, 0, 0, closedH)
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.ClipsDescendants = false
container.Parent = parent
local cList = Instance.new("UIListLayout")
cList.SortOrder = Enum.SortOrder.LayoutOrder
cList.Padding = UDim.new(0, 4)
cList.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 16)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = text
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontBold
titleLabel.TextSize = theme.FontSizeSmall or 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Visible = hasTitle
titleLabel.LayoutOrder = 1
titleLabel.Parent = container
local selectBox = Instance.new("TextButton")
selectBox.Name = "SelectBox"
selectBox.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 32)
selectBox.BackgroundColor3 = theme.Element
selectBox.AutoButtonColor = false
selectBox.Text = ""
selectBox.BorderSizePixel = 0
selectBox.Active = true
selectBox.ZIndex = 5
selectBox.LayoutOrder = 2
selectBox.Parent = container
local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
sbCorner.Parent = selectBox
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = selectBox
end
local selectionLabel = Instance.new("TextLabel")
selectionLabel.Name = "SelectionLabel"
selectionLabel.Size = UDim2.new(1, -34, 1, 0)
selectionLabel.Position = UDim2.new(0, 10, 0, 0)
selectionLabel.BackgroundTransparency = 1
selectionLabel.Text = "Select..."
selectionLabel.TextColor3 = theme.TextSecondary
selectionLabel.Font = theme.FontRegular
selectionLabel.TextSize = theme.FontSizeSmall
selectionLabel.TextXAlignment = Enum.TextXAlignment.Left
selectionLabel.TextTruncate = Enum.TextTruncate.AtEnd
selectionLabel.Active = false
selectionLabel.ZIndex = 6
selectionLabel.Parent = selectBox
local chevron = Instance.new("ImageLabel")
chevron.Name = "Chevron"
chevron.Size = UDim2.fromOffset(14, 14)
chevron.Position = UDim2.new(1, -22, 0.5, -7)
chevron.BackgroundTransparency = 1
chevron.Image = LucideSheet
chevron.ImageRectSize = ChevronRectSize
chevron.ImageRectOffset = ChevronRectOffset
chevron.ImageColor3 = theme.TextMuted
chevron.ScaleType = Enum.ScaleType.Fit
chevron.Active = false
chevron.ZIndex = 6
chevron.Parent = selectBox
local listContainer = Instance.new("Frame")
listContainer.Name = "ListContainer"
listContainer.Size = UDim2.new(1, 0, 0, 0)
listContainer.BackgroundColor3 = theme.Header
listContainer.BorderSizePixel = 0
listContainer.Visible = false
listContainer.ClipsDescendants = true
listContainer.ZIndex = 25
listContainer.LayoutOrder = 3
listContainer.Parent = container
local lcCorner = Instance.new("UICorner")
lcCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
lcCorner.Parent = listContainer
if theme.UseStrokes then
local lcStroke = Instance.new("UIStroke")
lcStroke.Name = "BorderStroke"
lcStroke.Color = theme.Border
lcStroke.Thickness = 1
lcStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
lcStroke.Parent = listContainer
end
local lcList = Instance.new("UIListLayout")
lcList.SortOrder = Enum.SortOrder.LayoutOrder
lcList.Padding = UDim.new(0, 4)
lcList.Parent = listContainer
local lcPad = Instance.new("UIPadding")
lcPad.PaddingTop = UDim.new(0, 4)
lcPad.PaddingBottom = UDim.new(0, 4)
lcPad.PaddingLeft = UDim.new(0, 4)
lcPad.PaddingRight = UDim.new(0, 4)
lcPad.Parent = listContainer
local actionsBar = nil
if isMulti and #rawOptions >= 3 then
actionsBar = Instance.new("Frame")
actionsBar.Name = "ActionsBar"
actionsBar.Size = UDim2.new(1, 0, 0, 22)
actionsBar.BackgroundTransparency = 1
actionsBar.LayoutOrder = 1
actionsBar.ZIndex = 26
actionsBar.Parent = listContainer
local abLayout = Instance.new("UIListLayout")
abLayout.FillDirection = Enum.FillDirection.Horizontal
abLayout.SortOrder = Enum.SortOrder.LayoutOrder
abLayout.Padding = UDim.new(0, 6)
abLayout.Parent = actionsBar
local selectAllBtn = Instance.new("TextButton")
selectAllBtn.Name = "SelectAll"
selectAllBtn.Size = UDim2.new(0.5, -3, 1, 0)
selectAllBtn.BackgroundColor3 = theme.Element
selectAllBtn.AutoButtonColor = false
selectAllBtn.Text = "Select All"
selectAllBtn.TextColor3 = theme.TextPrimary
selectAllBtn.Font = theme.FontBold
selectAllBtn.TextSize = 10
selectAllBtn.BorderSizePixel = 0
selectAllBtn.ZIndex = 27
selectAllBtn.Parent = actionsBar
local saCorner = Instance.new("UICorner")
saCorner.CornerRadius = UDim.new(0, 4)
saCorner.Parent = selectAllBtn
local clearBtn = Instance.new("TextButton")
clearBtn.Name = "Clear"
clearBtn.Size = UDim2.new(0.5, -3, 1, 0)
clearBtn.BackgroundColor3 = theme.Element
clearBtn.AutoButtonColor = false
clearBtn.Text = "Clear"
clearBtn.TextColor3 = theme.TextMuted
clearBtn.Font = theme.FontBold
clearBtn.TextSize = 10
clearBtn.BorderSizePixel = 0
clearBtn.ZIndex = 27
clearBtn.Parent = actionsBar
local clCorner = Instance.new("UICorner")
clCorner.CornerRadius = UDim.new(0, 4)
clCorner.Parent = clearBtn
end
local searchBar = Instance.new("Frame")
searchBar.Name = "SearchBar"
searchBar.Size = UDim2.new(1, 0, 0, 24)
searchBar.BackgroundColor3 = theme.Element
searchBar.BorderSizePixel = 0
searchBar.LayoutOrder = 2
searchBar.ZIndex = 26
searchBar.Visible = (#rawOptions >= 3)
searchBar.Parent = listContainer
local sbBarCorner = Instance.new("UICorner")
sbBarCorner.CornerRadius = UDim.new(0, 4)
sbBarCorner.Parent = searchBar
local sbBarStroke = Instance.new("UIStroke")
sbBarStroke.Name = "BorderStroke"
sbBarStroke.Color = theme.Border
sbBarStroke.Thickness = 1
sbBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
sbBarStroke.Parent = searchBar
local searchIcon = Instance.new("ImageLabel")
searchIcon.Name = "SearchIcon"
searchIcon.Size = UDim2.fromOffset(12, 12)
searchIcon.Position = UDim2.new(0, 6, 0.5, -6)
searchIcon.BackgroundTransparency = 1
searchIcon.Image = LucideSheet
searchIcon.ImageRectSize = SearchRectSize
searchIcon.ImageRectOffset = SearchRectOffset
searchIcon.ImageColor3 = theme.TextMuted
searchIcon.ScaleType = Enum.ScaleType.Fit
searchIcon.Active = false
searchIcon.ZIndex = 27
searchIcon.Parent = searchBar
local searchBox = Instance.new("TextBox")
searchBox.Name = "SearchInput"
searchBox.Size = UDim2.new(1, -26, 1, 0)
searchBox.Position = UDim2.new(0, 22, 0, 0)
searchBox.BackgroundTransparency = 1
searchBox.Text = ""
searchBox.PlaceholderText = "Search..."
searchBox.TextColor3 = theme.TextPrimary
searchBox.PlaceholderColor3 = theme.TextMuted
searchBox.Font = theme.FontRegular
searchBox.TextSize = 10
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.ClearTextOnFocus = false
searchBox.ZIndex = 27
searchBox.Parent = searchBar
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "Scroll"
scrollFrame.Size = UDim2.new(1, 0, 0, 100)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 3
scrollFrame.ScrollBarImageColor3 = theme.Scrollbar
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.LayoutOrder = 3
scrollFrame.ZIndex = 26
scrollFrame.Parent = listContainer
local sfList = Instance.new("UIListLayout")
sfList.SortOrder = Enum.SortOrder.LayoutOrder
sfList.Padding = UDim.new(0, 2)
sfList.Parent = scrollFrame
_liyFitCanvas(scrollFrame, sfList)
local self = setmetatable({
_container = container,
_titleLabel = titleLabel,
_selectBox = selectBox,
_selectionLabel = selectionLabel,
_chevron = chevron,
_listContainer = listContainer,
_scrollFrame = scrollFrame,
_actionsBar = actionsBar,
_searchBar = searchBar,
_searchBox = searchBox,
_searchIcon = searchIcon,
_searchStroke = sbBarStroke,
_closedHeight = closedH,
_theme = theme,
_options = rawOptions,
_isMulti = isMulti,
_selected = isMulti and {} or nil,
_callback = callback,
_open = false,
_optionButtons = {},
_optionConns = {},
_cleanup = cleanup,
}, Dropdown)
if isMulti then
if type(defaultVal) == "table" then
for _, item in ipairs(defaultVal) do
self._selected[item] = true
end
elseif defaultVal ~= nil then
self._selected[defaultVal] = true
end
else
self._selected = defaultVal or rawOptions[1]
end
function self:_updateSummary()
if self._isMulti then
local activeList = {}
for _, opt in ipairs(self._options) do
if self._selected[opt] then
table.insert(activeList, tostring(opt))
end
end
if #activeList == 0 then
self._selectionLabel.Text = "Select..."
self._selectionLabel.TextColor3 = self._theme.TextSecondary
elseif #activeList == 1 then
self._selectionLabel.Text = activeList[1]
self._selectionLabel.TextColor3 = self._theme.TextPrimary
elseif #activeList == 2 then
self._selectionLabel.Text = activeList[1] .. ", " .. activeList[2]
self._selectionLabel.TextColor3 = self._theme.TextPrimary
else
self._selectionLabel.Text = tostring(#activeList) .. " Selected"
self._selectionLabel.TextColor3 = self._theme.TextPrimary
end
else
if self._selected ~= nil then
self._selectionLabel.Text = tostring(self._selected)
self._selectionLabel.TextColor3 = self._theme.TextPrimary
else
self._selectionLabel.Text = "Select..."
self._selectionLabel.TextColor3 = self._theme.TextSecondary
end
end
end
function self:_syncVisuals()
for _, optData in ipairs(self._optionButtons) do
local isChecked = false
if self._isMulti then
isChecked = self._selected[optData.value] == true
else
isChecked = (self._selected == optData.value)
end
optData.button.BackgroundColor3 = isChecked and self._theme.ElementActive or self._theme.Element
optData.label.TextColor3 = isChecked and self._theme.TextPrimary or self._theme.TextSecondary
optData.label.Font = isChecked and self._theme.FontBold or self._theme.FontRegular
optData.check.ImageColor3 = self._theme.TextPrimary
optData.check.Visible = isChecked
end
end
function self:_filterOptions(query)
query = string.lower(query or "")
local visibleCount = 0
for _, optData in ipairs(self._optionButtons) do
local optStr = tostring(optData.value)
local match = (query == "") or (string.find(string.lower(optStr), query, 1, true) ~= nil)
optData.button.Visible = match
if match then
visibleCount = visibleCount + 1
end
end
if self._open then
local scrollHeight = math.clamp(visibleCount * 28 + math.max(0, visibleCount - 1) * 2, 28, 140)
self._scrollFrame.Size = UDim2.new(1, 0, 0, scrollHeight)
local extraH = 8 + ((self._actionsBar and self._actionsBar.Visible) and 26 or 0) + ((self._searchBar and self._searchBar.Visible) and 28 or 0)
local totalHeight = scrollHeight + extraH
self._listContainer.Size = UDim2.new(1, 0, 0, totalHeight)
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight + 4 + totalHeight)
end
end
function self:_rebuildOptions()
if not self._open then
self._optionsDirty = true
return
end
self._optionsDirty = false
for _, conn in ipairs(self._optionConns) do
pcall(function() conn:Disconnect() end)
end
self._optionConns = {}
for _, optData in ipairs(self._optionButtons) do
pcall(function() optData.button:Destroy() end)
end
self._optionButtons = {}
for idx, opt in ipairs(self._options) do
local optStr = tostring(opt)
local isChecked = false
if self._isMulti then
isChecked = self._selected[opt] == true
else
isChecked = (self._selected == opt)
end
local optBtn = Instance.new("TextButton")
optBtn.Name = "Opt_" .. optStr
optBtn.Size = UDim2.new(1, 0, 0, 26)
optBtn.BackgroundColor3 = isChecked and self._theme.ElementActive or self._theme.Element
optBtn.AutoButtonColor = false
optBtn.Text = ""
optBtn.BorderSizePixel = 0
optBtn.Active = true
optBtn.LayoutOrder = idx
optBtn.ZIndex = 27
optBtn.Parent = self._scrollFrame
local obCorner = Instance.new("UICorner")
obCorner.CornerRadius = UDim.new(0, 4)
obCorner.Parent = optBtn
local optLabel = Instance.new("TextLabel")
optLabel.Name = "Label"
optLabel.Size = UDim2.new(1, -30, 1, 0)
optLabel.Position = UDim2.new(0, 8, 0, 0)
optLabel.BackgroundTransparency = 1
optLabel.Text = optStr
optLabel.TextColor3 = isChecked and self._theme.TextPrimary or self._theme.TextSecondary
optLabel.Font = isChecked and self._theme.FontBold or self._theme.FontRegular
optLabel.TextSize = self._theme.FontSizeSmall
optLabel.TextXAlignment = Enum.TextXAlignment.Left
optLabel.TextTruncate = Enum.TextTruncate.AtEnd
optLabel.Active = false
optLabel.ZIndex = 28
optLabel.Parent = optBtn
local checkIcon = Instance.new("ImageLabel")
checkIcon.Name = "Checkmark"
checkIcon.Size = UDim2.fromOffset(14, 14)
checkIcon.Position = UDim2.new(1, -22, 0.5, -7)
checkIcon.BackgroundTransparency = 1
checkIcon.Image = LucideSheet
checkIcon.ImageRectSize = CheckRectSize
checkIcon.ImageRectOffset = CheckRectOffset
checkIcon.ImageColor3 = self._theme.TextPrimary
checkIcon.ScaleType = Enum.ScaleType.Fit
checkIcon.Visible = isChecked
checkIcon.Active = false
checkIcon.ZIndex = 28
checkIcon.Parent = optBtn
local lastOptClick = 0
local function onOptionClicked()
local now = os.clock()
if now - lastOptClick < 0.1 then return end
lastOptClick = now
if self._isMulti then
self._selected[opt] = not self._selected[opt]
local activeList = {}
for _, item in ipairs(self._options) do
if self._selected[item] then
table.insert(activeList, item)
end
end
self:_updateSummary()
self:_syncVisuals()
task.spawn(self._callback, activeList)
else
self._selected = opt
self:_updateSummary()
self:_syncVisuals()
self:Close()
task.spawn(self._callback, opt)
end
end
local optClick = optBtn.Activated:Connect(onOptionClicked)
table.insert(self._optionConns, optClick)
table.insert(self._optionButtons, {
button = optBtn,
label = optLabel,
check = checkIcon,
value = opt,
})
end
end
if actionsBar then
local saBtn = actionsBar:FindFirstChild("SelectAll")
if saBtn then
saBtn.Activated:Connect(function()
for _, item in ipairs(self._options) do
self._selected[item] = true
end
self:_updateSummary()
self:_syncVisuals()
local outList = {}
for _, item in ipairs(self._options) do
table.insert(outList, item)
end
task.spawn(self._callback, outList)
end)
end
local clBtn = actionsBar:FindFirstChild("Clear")
if clBtn then
clBtn.Activated:Connect(function()
self._selected = {}
self:_updateSummary()
self:_syncVisuals()
task.spawn(self._callback, {})
end)
end
end
local searchConn = searchBox:GetPropertyChangedSignal("Text"):Connect(function()
self:_filterOptions(searchBox.Text)
end)
self._searchConn = searchConn
self:_updateSummary()
self:_rebuildOptions()
local lastHeader = 0
local function toggleDropdown()
local now = os.clock()
if now - lastHeader < 0.15 then return end
lastHeader = now
if self._open then
self:Close()
else
self:Open()
end
end
local headerClick = selectBox.Activated:Connect(toggleDropdown)
self._headerClick = headerClick
if cleanup then
cleanup:Add(headerClick)
cleanup:Add(searchConn)
cleanup:Add(container)
end
return self
end
function Dropdown:Open()
self._open = true
if self._optionsDirty or #self._optionButtons == 0 and #self._options > 0 then
self:_rebuildOptions()
end
self._chevron.Rotation = 180
self._listContainer.Visible = true
if self._searchBox then
self._searchBox.Text = ""
end
self:_filterOptions("")
local itemCount = #self._options
local scrollHeight = math.clamp(itemCount * 28 + math.max(0, itemCount - 1) * 2, 28, 140)
self._scrollFrame.Size = UDim2.new(1, 0, 0, scrollHeight)
local extraH = 8 + ((self._actionsBar and self._actionsBar.Visible) and 26 or 0) + ((self._searchBar and self._searchBar.Visible) and 28 or 0)
local totalHeight = scrollHeight + extraH
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight + 4 + totalHeight)
if self._section and self._section.UpdateHeight then
pcall(function() self._section:UpdateHeight() end)
end
TweenService:Create(self._listContainer, TweenInfo.new(self._theme.AnimationFast), {
Size = UDim2.new(1, 0, 0, totalHeight)
}):Play()
end
function Dropdown:Close()
self._open = false
self._chevron.Rotation = 0
if self._searchBox then
self._searchBox.Text = ""
end
self:_filterOptions("")
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight)
if self._section and self._section.UpdateHeight then
pcall(function() self._section:UpdateHeight() end)
end
local t = TweenService:Create(self._listContainer, TweenInfo.new(self._theme.AnimationFast), {
Size = UDim2.new(1, 0, 0, 0)
})
t:Play()
t.Completed:Connect(function()
if not self._open then
self._listContainer.Visible = false
end
end)
end
function Dropdown:Toggle()
if self._open then self:Close() else self:Open() end
end
function Dropdown:SelectAll(fireCallback)
if not self._isMulti then return end
self._selected = {}
for _, item in ipairs(self._options) do
self._selected[item] = true
end
self:_updateSummary()
self:_syncVisuals()
if fireCallback ~= false and self._callback then
task.spawn(self._callback, self:GetValue())
end
end
function Dropdown:Clear(fireCallback)
if self._isMulti then
self._selected = {}
else
self._selected = nil
end
self:_updateSummary()
self:_syncVisuals()
if fireCallback ~= false and self._callback then
task.spawn(self._callback, self:GetValue())
end
end
function Dropdown:SetValue(value, fireCallback)
if self._isMulti then
self._selected = {}
if type(value) == "table" then
for _, item in ipairs(value) do
self._selected[item] = true
end
elseif value ~= nil then
self._selected[value] = true
end
else
self._selected = value
end
self:_updateSummary()
self:_syncVisuals()
if fireCallback == true and self._callback then
task.spawn(self._callback, self:GetValue())
end
end
function Dropdown:GetValue()
if self._isMulti then
local out = {}
for _, opt in ipairs(self._options) do
if self._selected[opt] then
table.insert(out, opt)
end
end
return out
end
return self._selected
end
function Dropdown:SetOptions(newOptions)
self._options = newOptions or {}
if not self._isMulti then
local found = false
for _, v in ipairs(self._options) do
if v == self._selected then
found = true
break
end
end
if not found then
self._selected = self._options[1]
end
else
for k in pairs(self._selected) do
local found = false
for _, v in ipairs(self._options) do
if v == k then found = true break end
end
if not found then self._selected[k] = nil end
end
end
if self._searchBar then
self._searchBar.Visible = (#self._options >= 3)
end
self:_updateSummary()
self:_rebuildOptions()
if self._open then
local itemCount = #self._options
local scrollHeight = math.clamp(itemCount * 28 + math.max(0, itemCount - 1) * 2, 28, 140)
self._scrollFrame.Size = UDim2.new(1, 0, 0, scrollHeight)
local extraH = 8 + ((self._actionsBar and self._actionsBar.Visible) and 26 or 0) + ((self._searchBar and self._searchBar.Visible) and 28 or 0)
local totalHeight = scrollHeight + extraH
self._listContainer.Size = UDim2.new(1, 0, 0, totalHeight)
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight + 4 + totalHeight)
end
end
function Dropdown:SetTheme(newTheme)
self._theme = newTheme
if self._titleLabel then
self._titleLabel.TextColor3 = newTheme.TextPrimary
end
if self._selectBox then
self._selectBox.BackgroundColor3 = newTheme.Element
local stroke = self._selectBox:FindFirstChild("BorderStroke")
if stroke then stroke.Color = newTheme.Border end
end
if self._chevron then
self._chevron.ImageColor3 = newTheme.TextMuted
end
if self._listContainer then
self._listContainer.BackgroundColor3 = newTheme.Header
local stroke = self._listContainer:FindFirstChild("BorderStroke")
if stroke then stroke.Color = newTheme.Border end
end
if self._searchBar then
self._searchBar.BackgroundColor3 = newTheme.Element
if self._searchStroke then
self._searchStroke.Color = newTheme.Border
end
end
if self._searchIcon then
self._searchIcon.ImageColor3 = newTheme.TextMuted
end
if self._searchBox then
self._searchBox.TextColor3 = newTheme.TextPrimary
self._searchBox.PlaceholderColor3 = newTheme.TextMuted
end
if self._scrollFrame then
self._scrollFrame.ScrollBarImageColor3 = newTheme.Scrollbar
end
if self._actionsBar then
local sa = self._actionsBar:FindFirstChild("SelectAll")
if sa then
sa.BackgroundColor3 = newTheme.Element
sa.TextColor3 = newTheme.TextPrimary
end
local cl = self._actionsBar:FindFirstChild("Clear")
if cl then
cl.BackgroundColor3 = newTheme.Element
cl.TextColor3 = newTheme.TextMuted
end
end
self:_updateSummary()
self:_syncVisuals()
end
function Dropdown:Destroy()
for _, conn in ipairs(self._optionConns or {}) do
pcall(function() conn:Disconnect() end)
end
self._optionConns = {}
if self._searchConn then
pcall(function() self._searchConn:Disconnect() end)
self._searchConn = nil
end
if self._headerClick then
pcall(function() self._headerClick:Disconnect() end)
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
Dropdown.Refresh = Dropdown.SetOptions
Dropdown.SetValues = Dropdown.SetOptions
Dropdown.SetItems = Dropdown.SetOptions
function Dropdown:Set(value, fireCallback)
self:SetValue(value, fireCallback ~= false)
end
Dropdown.Get = Dropdown.GetValue
return Dropdown
end
_modules["src/components/DropdownGroup"] = function()
local Dropdown = nil
pcall(function()
Dropdown = require(script.Parent.Dropdown)
end)
local DropdownGroup = {}
DropdownGroup.__index = DropdownGroup
function DropdownGroup.new(parent, options, theme, cleanup, dropdownModule)
options = options or {}
local dropdownCtor = dropdownModule or Dropdown
local row = Instance.new("Frame")
row.Name = "DropdownGroup"
row.Size = UDim2.new(1, 0, 0, 52)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.Parent = parent
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)
layout.Parent = row
local self = setmetatable({
_container = row,
_dropdowns = {},
_theme = theme,
_cleanup = cleanup,
_dropdownCtor = dropdownCtor,
}, DropdownGroup)
if cleanup then
cleanup:Add(row)
end
if options.Dropdowns and type(options.Dropdowns) == "table" then
for _, dOpt in ipairs(options.Dropdowns) do
self:AddDropdown(dOpt)
end
end
return self
end
function DropdownGroup:_rebalanceSizes()
local count = #self._dropdowns
if count == 0 then return end
local gapTotal = (count - 1) * 8
local widthScale = 1 / count
for idx, d in ipairs(self._dropdowns) do
d._container.LayoutOrder = idx
d._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 1, 0)
end
end
function DropdownGroup:AddDropdown(options)
local d = self._dropdownCtor.new(self._container, options, self._theme, self._cleanup)
table.insert(self._dropdowns, d)
self:_rebalanceSizes()
return d
end
function DropdownGroup:SetTheme(newTheme, isDark)
self._theme = newTheme
for _, d in ipairs(self._dropdowns or {}) do
if d.SetTheme then
d:SetTheme(newTheme, isDark)
end
end
end
function DropdownGroup:Destroy()
if self._container then
self._container:Destroy()
end
end
return DropdownGroup
end
_modules["src/components/Keybind"] = function()
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Keybind = {}
Keybind.__index = Keybind
function Keybind.new(parent, options, theme, cleanup)
options = options or {}
local text = options.Text or options.Name or "Keybind"
local defaultKey = options.Default or Enum.KeyCode.RightControl
local callback = options.Callback or options.OnChange or function() end
local onTrigger = options.OnTrigger or function() end
local container = Instance.new("Frame")
container.Name = "Keybind_" .. text
container.Size = UDim2.new(1, 0, 0, theme.ElementHeight or 36)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(0.6, -16, 1, 0)
label.Position = UDim2.new(0, 12, 0, 0)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontBold
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Parent = container
local keyButton = Instance.new("TextButton")
keyButton.Name = "KeyButton"
keyButton.Size = UDim2.new(0.4, -20, 0, 24)
keyButton.Position = UDim2.new(0.6, 10, 0.5, -12)
keyButton.BackgroundColor3 = theme.Card
keyButton.AutoButtonColor = false
keyButton.Text = defaultKey.Name
keyButton.TextColor3 = theme.TextPrimary
keyButton.Font = theme.FontBold
keyButton.TextSize = theme.FontSizeSmall
keyButton.BorderSizePixel = 0
keyButton.Parent = container
local keyCorner = Instance.new("UICorner")
keyCorner.CornerRadius = theme.SmallCornerRadius
keyCorner.Parent = keyButton
local self = setmetatable({
_container = container,
_label = label,
_keyButton = keyButton,
_theme = theme,
_key = defaultKey,
_listening = false,
_callback = callback,
_onTrigger = onTrigger,
_disabled = false,
}, Keybind)
local keyClickConn = keyButton.Activated:Connect(function()
if self._disabled then return end
self._listening = true
self._keyButton.Text = "..."
TweenService:Create(self._keyButton, TweenInfo.new(self._theme.AnimationFast or 0.15), {
BackgroundColor3 = self._theme.ElementActive
}):Play()
end)
self._keyClickConn = keyClickConn
local inputBeganConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
if self._listening then
if input.UserInputType == Enum.UserInputType.Keyboard then
self._listening = false
if input.KeyCode ~= Enum.KeyCode.Unknown then
self:SetValue(input.KeyCode, true)
else
self:SetValue(self._key, false)
end
TweenService:Create(self._keyButton, TweenInfo.new(self._theme.AnimationFast or 0.15), {
BackgroundColor3 = self._theme.Card
}):Play()
end
else
if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self._key then
task.spawn(self._onTrigger)
end
end
end)
if cleanup then
cleanup:Add(keyClickConn)
cleanup:Add(inputBeganConn)
self._inputBeganConn = inputBeganConn
cleanup:Add(container)
end
return self
end
function Keybind:GetValue()
return self._key
end
function Keybind:SetValue(keyCode, fireCallback)
if typeof(keyCode) == "EnumItem" and keyCode.EnumType == Enum.KeyCode then
self._key = keyCode
self._keyButton.Text = keyCode.Name
if fireCallback ~= false then
task.spawn(self._callback, self._key)
end
end
end
function Keybind:SetText(text)
self._label.Text = tostring(text)
end
function Keybind:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._label then
self._label.TextColor3 = newTheme.TextPrimary
end
if self._keyButton then
self._keyButton.BackgroundColor3 = newTheme.Card
self._keyButton.TextColor3 = newTheme.TextPrimary
local st = self._keyButton:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
end
function Keybind:Destroy()
if self._keyClickConn then
pcall(function() self._keyClickConn:Disconnect() end)
self._keyClickConn = nil
end
if self._inputBeganConn then
pcall(function() self._inputBeganConn:Disconnect() end)
self._inputBeganConn = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Keybind
end
_modules["src/components/ColorPicker"] = function()
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ColorPicker = {}
ColorPicker.__index = ColorPicker
local PRESET_COLORS = {
Color3.fromRGB(255, 255, 255),
Color3.fromRGB(255, 60, 60),
Color3.fromRGB(255, 140, 0),
Color3.fromRGB(255, 220, 0),
Color3.fromRGB(40, 220, 100),
Color3.fromRGB(0, 190, 255),
Color3.fromRGB(60, 110, 255),
Color3.fromRGB(180, 80, 255),
}
function ColorPicker.new(parent, options, theme, cleanup)
options = options or {}
local name = options.Name or options.Title or options.Text or "Color"
local currentColor = options.Default or Color3.fromRGB(255, 255, 255)
local callback = options.Callback or function() end
local container = Instance.new("Frame")
container.Name = "ColorPicker_" .. name
container.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 34)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.ClipsDescendants = true
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local headerBtn = Instance.new("TextButton")
headerBtn.Name = "HeaderButton"
headerBtn.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 34)
headerBtn.BackgroundTransparency = 1
headerBtn.AutoButtonColor = false
headerBtn.Text = ""
headerBtn.Active = true
headerBtn.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = name
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontBold
titleLabel.TextSize = 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = headerBtn
local colorChip = Instance.new("Frame")
colorChip.Name = "ColorChip"
colorChip.Size = UDim2.new(0, 26, 0, 16)
colorChip.Position = UDim2.new(1, -36, 0.5, -8)
colorChip.BackgroundColor3 = currentColor
colorChip.BorderSizePixel = 0
colorChip.Active = false
colorChip.Parent = headerBtn
local chipCorner = Instance.new("UICorner")
chipCorner.CornerRadius = UDim.new(0, 4)
chipCorner.Parent = colorChip
local chipStroke = Instance.new("UIStroke")
chipStroke.Color = Color3.fromRGB(255, 255, 255)
chipStroke.Transparency = 0.7
chipStroke.Thickness = 1
chipStroke.Parent = colorChip
local tray = Instance.new("Frame")
tray.Name = "PaletteTray"
tray.Size = UDim2.new(1, -16, 0, 96)
tray.Position = UDim2.new(0, 8, 0, (theme.SmallElementHeight or 34) + 4)
tray.BackgroundTransparency = 1
tray.Visible = false
tray.Parent = container
local presetsRow = Instance.new("Frame")
presetsRow.Name = "Presets"
presetsRow.Size = UDim2.new(1, 0, 0, 20)
presetsRow.BackgroundTransparency = 1
presetsRow.Parent = tray
local pLayout = Instance.new("UIListLayout")
pLayout.FillDirection = Enum.FillDirection.Horizontal
pLayout.SortOrder = Enum.SortOrder.LayoutOrder
pLayout.Padding = UDim.new(0, 5)
pLayout.Parent = presetsRow
local self = setmetatable({
_container = container,
_titleLabel = titleLabel,
_chip = colorChip,
_tray = tray,
_color = currentColor,
_theme = theme,
_callback = callback,
_isOpen = false,
_conns = {},
_sliderConns = {},
}, ColorPicker)
for _, pCol in ipairs(PRESET_COLORS) do
local pBtn = Instance.new("TextButton")
pBtn.Name = "Preset"
pBtn.Size = UDim2.new(0, 20, 0, 20)
pBtn.BackgroundColor3 = pCol
pBtn.AutoButtonColor = false
pBtn.Text = ""
pBtn.BorderSizePixel = 0
pBtn.Parent = presetsRow
local pCorn = Instance.new("UICorner")
pCorn.CornerRadius = UDim.new(0, 4)
pCorn.Parent = pBtn
local pStroke = Instance.new("UIStroke")
pStroke.Color = Color3.fromRGB(255, 255, 255)
pStroke.Transparency = 0.75
pStroke.Thickness = 1
pStroke.Parent = pBtn
local c = pBtn.Activated:Connect(function()
self:SetValue(pCol, true)
end)
table.insert(self._conns, c)
end
local slidersFrame = Instance.new("Frame")
slidersFrame.Name = "RGBChannels"
slidersFrame.Size = UDim2.new(1, 0, 0, 68)
slidersFrame.Position = UDim2.new(0, 0, 0, 26)
slidersFrame.BackgroundTransparency = 1
slidersFrame.Parent = tray
local sLayout = Instance.new("UIListLayout")
sLayout.FillDirection = Enum.FillDirection.Vertical
sLayout.SortOrder = Enum.SortOrder.LayoutOrder
sLayout.Padding = UDim.new(0, 4)
sLayout.Parent = slidersFrame
local channels = {
{ Name = "R", Color = Color3.fromRGB(255, 80, 80), Getter = function() return math.floor(self._color.R * 255) end, Setter = function(v) self._color = Color3.fromRGB(v, math.floor(self._color.G * 255), math.floor(self._color.B * 255)) end },
{ Name = "G", Color = Color3.fromRGB(80, 255, 120), Getter = function() return math.floor(self._color.G * 255) end, Setter = function(v) self._color = Color3.fromRGB(math.floor(self._color.R * 255), v, math.floor(self._color.B * 255)) end },
{ Name = "B", Color = Color3.fromRGB(80, 140, 255), Getter = function() return math.floor(self._color.B * 255) end, Setter = function(v) self._color = Color3.fromRGB(math.floor(self._color.R * 255), math.floor(self._color.G * 255), v) end },
}
local channelWidgets = {}
for _, ch in ipairs(channels) do
local row = Instance.new("Frame")
row.Name = "Channel_" .. ch.Name
row.Size = UDim2.new(1, 0, 0, 18)
row.BackgroundTransparency = 1
row.Parent = slidersFrame
local tag = Instance.new("TextLabel")
tag.Size = UDim2.new(0, 14, 1, 0)
tag.BackgroundTransparency = 1
tag.Text = ch.Name
tag.TextColor3 = ch.Color
tag.Font = theme.FontBold
tag.TextSize = 10
tag.Parent = row
local track = Instance.new("TextButton")
track.Name = "Track"
track.Size = UDim2.new(1, -54, 0, 6)
track.Position = UDim2.new(0, 18, 0.5, -3)
track.BackgroundColor3 = theme.SliderTrack
track.AutoButtonColor = false
track.Text = ""
track.BorderSizePixel = 0
track.Parent = row
local tCorn = Instance.new("UICorner")
tCorn.CornerRadius = UDim.new(1, 0)
tCorn.Parent = track
local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.new(ch.Getter() / 255, 0, 1, 0)
fill.BackgroundColor3 = ch.Color
fill.BorderSizePixel = 0
fill.Parent = track
local fCorn = Instance.new("UICorner")
fCorn.CornerRadius = UDim.new(1, 0)
fCorn.Parent = fill
local valLbl = Instance.new("TextLabel")
valLbl.Size = UDim2.new(0, 30, 1, 0)
valLbl.Position = UDim2.new(1, -30, 0, 0)
valLbl.BackgroundTransparency = 1
valLbl.Text = tostring(ch.Getter())
valLbl.TextColor3 = theme.TextMuted
valLbl.Font = theme.FontRegular
valLbl.TextSize = 10
valLbl.TextXAlignment = Enum.TextXAlignment.Right
valLbl.Parent = row
channelWidgets[ch.Name] = { Fill = fill, ValLbl = valLbl, Channel = ch }
local dragging = false
local function updateFromInput(inputObj)
local trackW = track.AbsoluteSize.X
if trackW <= 0 then return end
local relX = math.clamp(inputObj.Position.X - track.AbsolutePosition.X, 0, trackW)
local ratio = relX / trackW
local val = math.clamp(math.floor(ratio * 255 + 0.5), 0, 255)
ch.Setter(val)
fill.Size = UDim2.new(val / 255, 0, 1, 0)
valLbl.Text = tostring(val)
colorChip.BackgroundColor3 = self._color
task.spawn(self._callback, self._color)
end
local tDown = track.InputBegan:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
dragging = true
updateFromInput(inp)
end
end)
local tMove = UserInputService.InputChanged:Connect(function(inp)
if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
updateFromInput(inp)
end
end)
local tEnd = UserInputService.InputEnded:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end)
table.insert(self._sliderConns, tDown)
table.insert(self._sliderConns, tMove)
table.insert(self._sliderConns, tEnd)
end
self._channelWidgets = channelWidgets
local function toggleTray()
self._isOpen = not self._isOpen
tray.Visible = self._isOpen
local targetH = self._isOpen and ((theme.SmallElementHeight or 34) + 104) or (theme.SmallElementHeight or 34)
TweenService:Create(container, TweenInfo.new(theme.AnimationFast or 0.15), {
Size = UDim2.new(1, 0, 0, targetH)
}):Play()
end
local hClick = headerBtn.Activated:Connect(toggleTray)
table.insert(self._conns, hClick)
if cleanup then
cleanup:Add(hClick)
for _, c in ipairs(self._sliderConns) do cleanup:Add(c) end
cleanup:Add(container)
end
return self
end
function ColorPicker:SetValue(color, fireCallback)
if typeof(color) ~= "Color3" then return end
self._color = color
self._chip.BackgroundColor3 = color
if self._channelWidgets then
local r = math.floor(color.R * 255)
local g = math.floor(color.G * 255)
local b = math.floor(color.B * 255)
if self._channelWidgets.R then
self._channelWidgets.R.Fill.Size = UDim2.new(r / 255, 0, 1, 0)
self._channelWidgets.R.ValLbl.Text = tostring(r)
end
if self._channelWidgets.G then
self._channelWidgets.G.Fill.Size = UDim2.new(g / 255, 0, 1, 0)
self._channelWidgets.G.ValLbl.Text = tostring(g)
end
if self._channelWidgets.B then
self._channelWidgets.B.Fill.Size = UDim2.new(b / 255, 0, 1, 0)
self._channelWidgets.B.ValLbl.Text = tostring(b)
end
end
if fireCallback ~= false then
task.spawn(self._callback, self._color)
end
end
function ColorPicker:GetValue()
return self._color
end
function ColorPicker:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._titleLabel then
self._titleLabel.TextColor3 = newTheme.TextPrimary
end
if self._channelWidgets then
for _, cw in pairs(self._channelWidgets) do
if cw.ValLbl then
cw.ValLbl.TextColor3 = newTheme.TextMuted
end
local track = cw.Fill and cw.Fill.Parent
if track and track:IsA("GuiObject") then
track.BackgroundColor3 = newTheme.SliderTrack or Color3.fromRGB(34, 34, 42)
end
end
end
end
function ColorPicker:Destroy()
for _, c in ipairs(self._conns) do
if c and c.Connected then c:Disconnect() end
end
for _, c in ipairs(self._sliderConns) do
if c and c.Connected then c:Disconnect() end
end
self._conns = {}
self._sliderConns = {}
if self._container then
self._container:Destroy()
self._container = nil
end
end
return ColorPicker
end
_modules["src/components/Paragraph"] = function()
local Paragraph = {}
Paragraph.__index = Paragraph
function Paragraph.new(parent, options, theme, cleanup)
options = options or {}
local titleText = options.Title or options.Name or "Information"
local contentText = options.Content or options.Text or ""
local container = Instance.new("Frame")
container.Name = "Paragraph_" .. titleText
container.Size = UDim2.new(1, 0, 0, 0)
container.AutomaticSize = Enum.AutomaticSize.Y
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 4)
list.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 18)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontBold
titleLabel.TextSize = theme.FontSizeRegular
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.LayoutOrder = 1
titleLabel.Parent = container
local contentLabel = Instance.new("TextLabel")
contentLabel.Name = "Content"
contentLabel.Size = UDim2.new(1, 0, 0, 0)
contentLabel.AutomaticSize = Enum.AutomaticSize.Y
contentLabel.BackgroundTransparency = 1
contentLabel.Text = contentText
contentLabel.TextColor3 = theme.TextSecondary
contentLabel.Font = theme.FontRegular
contentLabel.TextSize = theme.FontSizeSmall
contentLabel.TextXAlignment = Enum.TextXAlignment.Left
contentLabel.TextWrapped = true
contentLabel.LayoutOrder = 2
contentLabel.Parent = container
local self = setmetatable({
_container = container,
_titleLabel = titleLabel,
_contentLabel = contentLabel,
_theme = theme,
}, Paragraph)
if cleanup then
cleanup:Add(container)
end
return self
end
function Paragraph:SetTitle(title)
self._titleLabel.Text = tostring(title)
end
function Paragraph:SetContent(content)
self._contentLabel.Text = tostring(content)
end
function Paragraph:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChildOfClass("UIStroke")
if st then st.Color = newTheme.Border end
end
if self._titleLabel then
self._titleLabel.TextColor3 = newTheme.TextPrimary
end
if self._contentLabel then
self._contentLabel.TextColor3 = newTheme.TextSecondary
end
end
function Paragraph:Destroy()
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Paragraph
end
_modules["src/components/Panel"] = function()
local Panel = {}
Panel.__index = Panel
local function createRow(self, keyText, valText, order)
local theme = self._theme
local row = Instance.new("Frame")
row.Name = "Row_" .. tostring(keyText)
row.Size = UDim2.new(1, 0, 0, 26)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.LayoutOrder = order
row.Parent = self._rowsHolder
local div = Instance.new("Frame")
div.Name = "Divider"
div.Size = UDim2.new(1, 0, 0, 1)
div.Position = UDim2.new(0, 0, 0, 0)
div.BackgroundColor3 = theme.BorderSubtle or theme.Border
div.BorderSizePixel = 0
div.Parent = row
local keyLbl = Instance.new("TextLabel")
keyLbl.Name = "Key"
keyLbl.Size = UDim2.new(0.46, -6, 1, -2)
keyLbl.Position = UDim2.new(0, 0, 0, 2)
keyLbl.BackgroundTransparency = 1
keyLbl.Text = tostring(keyText)
keyLbl.TextColor3 = theme.TextSecondary
keyLbl.Font = theme.FontRegular
keyLbl.TextSize = theme.FontSizeSmall or 11
keyLbl.TextXAlignment = Enum.TextXAlignment.Left
keyLbl.TextTruncate = Enum.TextTruncate.AtEnd
keyLbl.Parent = row
local valLbl = Instance.new("TextLabel")
valLbl.Name = "Value"
valLbl.Size = UDim2.new(0.54, -6, 1, -2)
valLbl.Position = UDim2.new(0.46, 6, 0, 2)
valLbl.BackgroundTransparency = 1
valLbl.Text = tostring(valText ~= nil and valText or "-")
valLbl.TextColor3 = theme.TextPrimary
valLbl.Font = theme.FontBold
valLbl.TextSize = theme.FontSizeSmall or 11
valLbl.TextXAlignment = Enum.TextXAlignment.Right
valLbl.TextTruncate = Enum.TextTruncate.AtEnd
valLbl.Parent = row
local entry = { frame = row, divider = div, keyLabel = keyLbl, valueLabel = valLbl, value = valText }
self._rows[tostring(keyText)] = entry
return entry
end
function Panel.new(parent, options, theme, cleanup)
options = options or {}
local titleText = options.Title or options.Name or "Panel"
local container = Instance.new("Frame")
container.Name = "Panel_" .. titleText
container.Size = UDim2.new(1, 0, 0, 0)
container.AutomaticSize = Enum.AutomaticSize.Y
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius or UDim.new(0, 7)
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 4)
list.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 20)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontBold
titleLabel.TextSize = theme.FontSizeRegular or 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.LayoutOrder = 1
titleLabel.Parent = container
local rowsHolder = Instance.new("Frame")
rowsHolder.Name = "Rows"
rowsHolder.Size = UDim2.new(1, 0, 0, 0)
rowsHolder.AutomaticSize = Enum.AutomaticSize.Y
rowsHolder.BackgroundTransparency = 1
rowsHolder.LayoutOrder = 2
rowsHolder.Parent = container
local rowsLayout = Instance.new("UIListLayout")
rowsLayout.SortOrder = Enum.SortOrder.LayoutOrder
rowsLayout.Padding = UDim.new(0, 0)
rowsLayout.Parent = rowsHolder
local self = setmetatable({
_container = container,
_titleLabel = titleLabel,
_rowsHolder = rowsHolder,
_rows = {},
_order = 0,
_theme = theme,
}, Panel)
if type(options.Rows) == "table" then
self:SetRows(options.Rows)
end
if cleanup then
cleanup:Add(container)
end
return self
end
function Panel:SetTitle(title)
if self._titleLabel then
self._titleLabel.Text = tostring(title or "")
end
end
function Panel:Clear()
for _, entry in pairs(self._rows) do
if entry.frame then entry.frame:Destroy() end
end
self._rows = {}
self._order = 0
end
function Panel:SetRows(rows)
self:Clear()
if type(rows) ~= "table" then return end
for k, v in ipairs(rows) do
if type(v) == "table" then
local rk = v.Key or v.Name or v[1]
local rv = v.Value ~= nil and v.Value or v[2]
if rk ~= nil then
self._order = self._order + 1
createRow(self, rk, rv, self._order)
end
end
end
for k, v in pairs(rows) do
if type(k) == "string" then
self._order = self._order + 1
createRow(self, k, v, self._order)
end
end
end
function Panel:Set(key, value)
local k = tostring(key)
local entry = self._rows[k]
if not entry then
self._order = self._order + 1
entry = createRow(self, k, value, self._order)
else
entry.value = value
if entry.valueLabel then
entry.valueLabel.Text = tostring(value ~= nil and value or "-")
end
end
end
function Panel:Add(key, delta)
local k = tostring(key)
local entry = self._rows[k]
local cur = entry and tonumber(entry.value) or 0
self:Set(k, cur + (tonumber(delta) or 1))
end
function Panel:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
local st = self._container:FindFirstChildOfClass("UIStroke")
if st then st.Color = newTheme.Border end
end
if self._titleLabel then
self._titleLabel.TextColor3 = newTheme.TextPrimary
end
for _, entry in pairs(self._rows) do
if entry.divider then entry.divider.BackgroundColor3 = newTheme.BorderSubtle or newTheme.Border end
if entry.keyLabel then entry.keyLabel.TextColor3 = newTheme.TextSecondary end
if entry.valueLabel then entry.valueLabel.TextColor3 = newTheme.TextPrimary end
end
end
function Panel:Destroy()
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Panel
end
_modules["src/components/Progress"] = function()
local Progress = {}
Progress.__index = Progress
local TweenService = game:GetService("TweenService")
local function isLight(theme)
return theme and (theme.IsLight == true or theme.Name == "Pure White")
end
local function fillGradient(theme)
if isLight(theme) then
return ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 48)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 94, 108)),
})
end
local base = theme.SliderFill or theme.Accent or Color3.fromRGB(0, 170, 255)
local h, s, v = base:ToHSV()
return ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromHSV(h, s, v * 0.85)),
ColorSequenceKeypoint.new(1, Color3.fromHSV(h, math.max(0, s * 0.55), math.min(1, v * 1.1))),
})
end
local function formatNumber(n)
if math.floor(n) == n then
return tostring(n)
end
return string.format("%.1f", n)
end
local StepProgress = {}
StepProgress.__index = StepProgress
local CHECK_SHEET = "rbxassetid://136111683851629"
local CHECK_SIZE = Vector2.new(24, 24)
local CHECK_OFFSET = Vector2.new(175, 450)
local DOT = 20
local function stepName(step)
if type(step) == "table" then
return tostring(step.Title or step.Name or step.Text or "")
end
return tostring(step or "")
end
local function stepColors(theme)
return {
accent = theme.AccentStep or theme.Accent or Color3.fromRGB(0, 170, 255),
idle = theme.AccentStepInactive or theme.SliderTrack or Color3.fromRGB(34, 36, 44),
idleBorder = theme.Border or Color3.fromRGB(54, 57, 68),
done = theme.Success or Color3.fromRGB(46, 204, 113),
card = theme.Element,
text = theme.TextPrimary,
muted = theme.TextMuted or theme.TextSecondary,
second = theme.TextSecondary,
}
end
function StepProgress.new(parent, options, theme, cleanup)
local titleText = tostring(options.Title or options.Name or options.Text or "Progress")
local descText = options.Desc or options.Description
local hasDesc = descText ~= nil and descText ~= ""
local top = hasDesc and 38 or 26
local container = Instance.new("Frame")
container.Name = "Progress_" .. titleText
container.Size = UDim2.new(1, 0, 0, top + DOT + 26)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
local stroke = nil
if theme.UseStrokes then
stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(0.55, -10, 0, 16)
titleLbl.Position = UDim2.new(0, 10, 0, 6)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = titleText
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.Font = theme.FontBold
titleLbl.TextSize = (theme.FontSizeSmall or 10) + 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
titleLbl.Parent = container
local valueLbl = Instance.new("TextLabel")
valueLbl.Name = "Value"
valueLbl.Size = UDim2.new(0.45, -10, 0, 16)
valueLbl.Position = UDim2.new(0.55, 0, 0, 6)
valueLbl.BackgroundTransparency = 1
valueLbl.Text = ""
valueLbl.TextColor3 = theme.TextSecondary
valueLbl.Font = theme.FontBold
valueLbl.TextSize = theme.FontSizeSmall or 10
valueLbl.TextXAlignment = Enum.TextXAlignment.Right
valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
valueLbl.Parent = container
local descLbl = nil
if hasDesc then
descLbl = Instance.new("TextLabel")
descLbl.Name = "Desc"
descLbl.Size = UDim2.new(1, -20, 0, 12)
descLbl.Position = UDim2.new(0, 10, 0, 22)
descLbl.BackgroundTransparency = 1
descLbl.Text = tostring(descText)
descLbl.TextColor3 = theme.TextMuted
descLbl.Font = theme.FontRegular
descLbl.TextSize = 10
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextTruncate = Enum.TextTruncate.AtEnd
descLbl.Parent = container
end
local area = Instance.new("Frame")
area.Name = "Steps"
area.Size = UDim2.new(1, -56, 0, DOT + 18)
area.Position = UDim2.new(0, 28, 0, top + 2)
area.BackgroundTransparency = 1
area.Parent = container
local line = Instance.new("Frame")
line.Name = "Line"
line.Size = UDim2.new(1, 0, 0, 3)
line.AnchorPoint = Vector2.new(0, 0.5)
line.Position = UDim2.new(0, 0, 0, DOT / 2)
line.BorderSizePixel = 0
line.Parent = area
local lineCorner = Instance.new("UICorner")
lineCorner.CornerRadius = UDim.new(1, 0)
lineCorner.Parent = line
local lineFill = Instance.new("Frame")
lineFill.Name = "Fill"
lineFill.Size = UDim2.new(0, 0, 1, 0)
lineFill.BorderSizePixel = 0
lineFill.ZIndex = 2
lineFill.Parent = line
local lineFillCorner = Instance.new("UICorner")
lineFillCorner.CornerRadius = UDim.new(1, 0)
lineFillCorner.Parent = lineFill
local self = setmetatable({
_mode = "steps",
_container = container,
_stroke = stroke,
_title = titleLbl,
_valueLbl = valueLbl,
_desc = descLbl,
_area = area,
_line = line,
_lineFill = lineFill,
_theme = theme,
_steps = {},
_nodes = {},
_current = 1,
_complete = false,
_status = nil,
_showCount = options.ShowCount ~= false,
_onComplete = options.OnComplete,
_onStep = options.OnStep or options.Callback,
_pulse = nil,
}, StepProgress)
if cleanup then
cleanup:Add(container)
end
self:SetSteps(options.Steps or { "Step 1", "Step 2", "Step 3" }, tonumber(options.Current or options.Default) or 1, true)
if options.Complete == true then
self:Complete(true)
end
return self
end
function StepProgress:_buildNodes()
for _, node in ipairs(self._nodes) do
node.frame:Destroy()
node.label:Destroy()
end
self._nodes = {}
local count = #self._steps
for index, step in ipairs(self._steps) do
local x = count > 1 and (index - 1) / (count - 1) or 0.5
local frame = Instance.new("Frame")
frame.Name = "Step" .. index
frame.Size = UDim2.fromOffset(DOT, DOT)
frame.AnchorPoint = Vector2.new(0.5, 0)
frame.Position = UDim2.new(x, 0, 0, 0)
frame.BorderSizePixel = 0
frame.ZIndex = 3
frame.Parent = self._area
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = frame
local ring = Instance.new("UIStroke")
ring.Thickness = 2
ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ring.Parent = frame
local number = Instance.new("TextLabel")
number.Name = "Number"
number.Size = UDim2.fromScale(1, 1)
number.BackgroundTransparency = 1
number.Text = tostring(index)
number.Font = self._theme.FontBold
number.TextSize = 10
number.ZIndex = 4
number.Parent = frame
local check = Instance.new("ImageLabel")
check.Name = "Check"
check.Size = UDim2.fromOffset(12, 12)
check.AnchorPoint = Vector2.new(0.5, 0.5)
check.Position = UDim2.fromScale(0.5, 0.5)
check.BackgroundTransparency = 1
check.Image = CHECK_SHEET
check.ImageRectSize = CHECK_SIZE
check.ImageRectOffset = CHECK_OFFSET
check.ImageColor3 = Color3.new(1, 1, 1)
check.ScaleType = Enum.ScaleType.Fit
check.ZIndex = 4
check.Parent = frame
local label = Instance.new("TextLabel")
label.Name = "StepLabel" .. index
label.Size = UDim2.fromOffset(76, 14)
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(x, 0, 0, DOT + 4)
label.BackgroundTransparency = 1
label.Text = stepName(step)
label.Font = self._theme.FontRegular
label.TextSize = 10
label.TextTruncate = Enum.TextTruncate.AtEnd
label.ZIndex = 3
label.Parent = self._area
table.insert(self._nodes, { frame = frame, ring = ring, number = number, check = check, label = label })
end
end
function StepProgress:_text()
if self._status then
return self._status
end
local count = #self._steps
if count == 0 then
return ""
end
if self._complete then
return "Done"
end
local name = stepName(self._steps[self._current])
if self._showCount then
return name .. "  (" .. tostring(self._current) .. "/" .. tostring(count) .. ")"
end
return name
end
function StepProgress:_paint(instant)
local c = stepColors(self._theme)
local count = #self._steps
local info = TweenInfo.new(instant and 0 or (self._theme.AnimationMedium or 0.25), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
self._line.BackgroundColor3 = c.idle
self._lineFill.BackgroundColor3 = self._complete and c.done or c.accent
local reached = self._complete and 1 or (count > 1 and (self._current - 1) / (count - 1) or 0)
TweenService:Create(self._lineFill, info, { Size = UDim2.new(reached, 0, 1, 0) }):Play()
if self._pulse then
self._pulse:Cancel()
self._pulse = nil
end
for index, node in ipairs(self._nodes) do
local done = self._complete or index < self._current
local active = not self._complete and index == self._current
local fillColor = done and (self._complete and c.done or c.accent) or (active and c.card or c.idle)
TweenService:Create(node.frame, info, { BackgroundColor3 = fillColor }):Play()
node.ring.Color = done and (self._complete and c.done or c.accent) or (active and c.accent or c.idleBorder)
node.ring.Transparency = 0
node.check.Visible = done
node.number.Visible = not done
node.number.TextColor3 = active and c.accent or c.muted
node.label.TextColor3 = active and c.text or (done and c.second or c.muted)
node.label.Font = active and self._theme.FontBold or self._theme.FontRegular
if count > 1 then
node.label.TextXAlignment = (index == 1 and Enum.TextXAlignment.Left) or (index == count and Enum.TextXAlignment.Right) or Enum.TextXAlignment.Center
node.label.AnchorPoint = Vector2.new((index == 1 and 0.13) or (index == count and 0.87) or 0.5, 0)
end
if active then
self._pulse = TweenService:Create(node.ring, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.65 })
self._pulse:Play()
end
end
self._valueLbl.Text = self:_text()
end
function StepProgress:SetSteps(steps, current, instant)
self._steps = type(steps) == "table" and steps or {}
self:_buildNodes()
self._complete = false
self._current = math.clamp(tonumber(current) or self._current or 1, 1, math.max(1, #self._steps))
self:_paint(instant)
end
function StepProgress:SetStep(index, instant)
local count = #self._steps
index = tonumber(index) or 1
if index > count then
self:Complete()
return
end
local before = self._current
self._complete = false
self._current = math.clamp(math.floor(index), 1, math.max(1, count))
self:_paint(instant)
if before ~= self._current and type(self._onStep) == "function" then
task.spawn(self._onStep, self._current, self._steps[self._current])
end
end
StepProgress.SetValue = StepProgress.SetStep
StepProgress.Set = StepProgress.SetStep
function StepProgress:GetStep()
return self._current
end
StepProgress.GetValue = StepProgress.GetStep
function StepProgress:Next()
self:SetStep(self._current + 1)
end
function StepProgress:Previous()
self:SetStep(self._current - 1)
end
function StepProgress:Reset()
self:SetStep(1, true)
end
function StepProgress:Complete(instant)
local was = self._complete
self._complete = true
self._current = math.max(1, #self._steps)
self:_paint(instant)
if not was and type(self._onComplete) == "function" then
task.spawn(self._onComplete)
end
end
function StepProgress:IsComplete()
return self._complete
end
function StepProgress:SetTitle(text)
self._title.Text = tostring(text or "")
end
StepProgress.SetText = StepProgress.SetTitle
function StepProgress:SetDesc(text)
if self._desc then
self._desc.Text = tostring(text or "")
end
end
function StepProgress:SetStatus(text)
if text == nil or text == "" then
self._status = nil
else
self._status = tostring(text)
end
self._valueLbl.Text = self:_text()
end
function StepProgress:SetTheme(newTheme)
self._theme = newTheme
if not self._container then
return
end
self._container.BackgroundColor3 = newTheme.Element
if self._stroke then
self._stroke.Color = newTheme.Border
end
self._title.TextColor3 = newTheme.TextPrimary
self._valueLbl.TextColor3 = newTheme.TextSecondary
if self._desc then
self._desc.TextColor3 = newTheme.TextMuted
end
self:_paint(true)
end
function StepProgress:Destroy()
if self._pulse then
self._pulse:Cancel()
self._pulse = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
Progress.Steps = StepProgress
function Progress.new(parent, options, theme, cleanup)
options = type(options) == "table" and options or {}
local mode = string.lower(tostring(options.Mode or options.Type or (type(options.Steps) == "table" and "steps") or "bar"))
if mode == "steps" or mode == "step" or mode == "2" then
return StepProgress.new(parent, options, theme, cleanup)
end
local titleText = tostring(options.Title or options.Name or options.Text or "Progress")
local descText = options.Desc or options.Description
local hasDesc = descText ~= nil and descText ~= ""
local barHeight = tonumber(options.BarHeight) or 6
local cardHeight = (hasDesc and 52 or 40) + math.max(0, barHeight - 6)
local container = Instance.new("Frame")
container.Name = "Progress_" .. titleText
container.Size = UDim2.new(1, 0, 0, cardHeight)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
local stroke = nil
if theme.UseStrokes then
stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(0.62, -10, 0, 16)
titleLbl.Position = UDim2.new(0, 10, 0, 6)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = titleText
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.Font = theme.FontBold
titleLbl.TextSize = (theme.FontSizeSmall or 10) + 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
titleLbl.Parent = container
local valueLbl = Instance.new("TextLabel")
valueLbl.Name = "Value"
valueLbl.Size = UDim2.new(0.38, -10, 0, 16)
valueLbl.Position = UDim2.new(0.62, 0, 0, 6)
valueLbl.BackgroundTransparency = 1
valueLbl.Text = ""
valueLbl.TextColor3 = theme.TextSecondary
valueLbl.Font = theme.FontBold
valueLbl.TextSize = theme.FontSizeSmall or 10
valueLbl.TextXAlignment = Enum.TextXAlignment.Right
valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
valueLbl.Parent = container
local descLbl = nil
if hasDesc then
descLbl = Instance.new("TextLabel")
descLbl.Name = "Desc"
descLbl.Size = UDim2.new(1, -20, 0, 12)
descLbl.Position = UDim2.new(0, 10, 0, 22)
descLbl.BackgroundTransparency = 1
descLbl.Text = tostring(descText)
descLbl.TextColor3 = theme.TextMuted
descLbl.Font = theme.FontRegular
descLbl.TextSize = 10
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextTruncate = Enum.TextTruncate.AtEnd
descLbl.Parent = container
end
local track = Instance.new("Frame")
track.Name = "Track"
track.Size = UDim2.new(1, -20, 0, barHeight)
track.Position = UDim2.new(0, 10, 1, -(barHeight + 9))
track.BackgroundColor3 = theme.SliderTrack or Color3.fromRGB(36, 38, 46)
track.BorderSizePixel = 0
track.ClipsDescendants = true
track.Parent = container
local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = track
local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.new(0, 0, 1, 0)
fill.BackgroundColor3 = Color3.new(1, 1, 1)
fill.BorderSizePixel = 0
fill.ClipsDescendants = true
fill.Parent = track
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = fill
local fillGrad = Instance.new("UIGradient")
fillGrad.Name = "FillGradient"
fillGrad.Color = options.Gradient or fillGradient(theme)
fillGrad.Parent = fill
local shine = nil
local shineTween = nil
if options.Shimmer ~= false then
shine = Instance.new("Frame")
shine.Name = "Shine"
shine.Size = UDim2.new(1, 0, 1, 0)
shine.BackgroundColor3 = Color3.new(1, 1, 1)
shine.BackgroundTransparency = 0
shine.BorderSizePixel = 0
shine.Parent = fill
local shineGrad = Instance.new("UIGradient")
shineGrad.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.4, 1),
NumberSequenceKeypoint.new(0.5, 0.72),
NumberSequenceKeypoint.new(0.6, 1),
NumberSequenceKeypoint.new(1, 1),
})
shineGrad.Offset = Vector2.new(-1, 0)
shineGrad.Parent = shine
shineTween = TweenService:Create(shineGrad, TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false, 0.6), {
Offset = Vector2.new(1, 0)
})
shineTween:Play()
end
local self = setmetatable({
_container = container,
_stroke = stroke,
_title = titleLbl,
_valueLbl = valueLbl,
_desc = descLbl,
_track = track,
_fill = fill,
_fillGrad = fillGrad,
_shine = shine,
_shineTween = shineTween,
_theme = theme,
_min = tonumber(options.Min) or 0,
_max = tonumber(options.Max) or 100,
_value = 0,
_format = options.Format or "percent",
_suffix = options.Suffix or "",
_formatter = options.Formatter,
_color = options.Color,
_doneColor = options.DoneColor,
_customGradient = options.Gradient,
_onComplete = options.OnComplete or options.Callback,
_completed = false,
_status = nil,
_tween = nil,
}, Progress)
if cleanup then
cleanup:Add(container)
end
self:_applyFillColor()
self:SetValue(tonumber(options.Default or options.Value) or self._min, true)
return self
end
function Progress:_percent()
local range = self._max - self._min
if range == 0 then
return 0
end
return math.clamp((self._value - self._min) / range, 0, 1)
end
function Progress:_text()
if self._status then
return self._status
end
local pct = self:_percent()
if type(self._formatter) == "function" then
local ok, text = pcall(self._formatter, self._value, self._max, pct * 100)
if ok and text ~= nil then
return tostring(text)
end
end
local pctText = tostring(math.floor(pct * 100 + 0.5)) .. "%"
if self._format == "value" then
return formatNumber(self._value) .. " / " .. formatNumber(self._max) .. self._suffix
elseif self._format == "both" then
return formatNumber(self._value) .. " / " .. formatNumber(self._max) .. self._suffix .. "  (" .. pctText .. ")"
elseif self._format == "none" then
return ""
end
return pctText
end
function Progress:_applyFillColor()
local done = self:_percent() >= 1
local solid = (done and (self._doneColor or self._theme.Success)) or self._color
if solid and (done or not self._customGradient) then
self._fillGrad.Enabled = false
self._fill.BackgroundColor3 = solid
else
self._fillGrad.Enabled = true
self._fillGrad.Color = self._customGradient or fillGradient(self._theme)
self._fill.BackgroundColor3 = Color3.new(1, 1, 1)
end
end
function Progress:SetValue(value, instant)
value = tonumber(value)
if not value or not self._container then
return
end
self._value = math.clamp(value, math.min(self._min, self._max), math.max(self._min, self._max))
local pct = self:_percent()
local target = UDim2.new(pct, 0, 1, 0)
if self._tween then
self._tween:Cancel()
self._tween = nil
end
if instant then
self._fill.Size = target
else
self._tween = TweenService:Create(self._fill, TweenInfo.new(self._theme.AnimationMedium or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = target
})
self._tween:Play()
end
self._fill.Visible = pct > 0
self._valueLbl.Text = self:_text()
self:_applyFillColor()
if pct >= 1 then
if not self._completed then
self._completed = true
if type(self._onComplete) == "function" then
task.spawn(self._onComplete, self._value)
end
end
else
self._completed = false
end
end
Progress.Set = Progress.SetValue
function Progress:GetValue()
return self._value
end
function Progress:GetPercent()
return self:_percent() * 100
end
function Progress:Add(delta)
self:SetValue(self._value + (tonumber(delta) or 1))
end
Progress.Increment = Progress.Add
function Progress:Reset()
self:SetValue(self._min, true)
end
function Progress:SetMax(max)
self._max = tonumber(max) or self._max
self:SetValue(self._value, true)
end
function Progress:SetMin(min)
self._min = tonumber(min) or self._min
self:SetValue(self._value, true)
end
function Progress:SetRange(min, max)
self._min = tonumber(min) or self._min
self._max = tonumber(max) or self._max
self:SetValue(self._value, true)
end
function Progress:SetTitle(text)
self._title.Text = tostring(text or "")
end
Progress.SetText = Progress.SetTitle
function Progress:SetDesc(text)
if self._desc then
self._desc.Text = tostring(text or "")
end
end
function Progress:SetStatus(text)
if text == nil or text == "" then
self._status = nil
else
self._status = tostring(text)
end
self._valueLbl.Text = self:_text()
end
function Progress:SetColor(color)
self._color = color
self:_applyFillColor()
end
function Progress:SetTheme(newTheme)
self._theme = newTheme
if not self._container then
return
end
self._container.BackgroundColor3 = newTheme.Element
if self._stroke then
self._stroke.Color = newTheme.Border
end
self._title.TextColor3 = newTheme.TextPrimary
self._valueLbl.TextColor3 = newTheme.TextSecondary
if self._desc then
self._desc.TextColor3 = newTheme.TextMuted
end
self._track.BackgroundColor3 = newTheme.SliderTrack or Color3.fromRGB(36, 38, 46)
self:_applyFillColor()
end
function Progress:Destroy()
if self._shineTween then
self._shineTween:Cancel()
self._shineTween = nil
end
if self._tween then
self._tween:Cancel()
self._tween = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Progress
end
_modules["src/components/Popup"] = function()
local TweenService = game:GetService("TweenService")
local Popup = {}
Popup.__index = Popup
local CustomColors = {
lightblue = "rgb(120, 200, 255)",
blue = "rgb(75, 165, 255)",
green = "rgb(115, 220, 150)",
red = "rgb(235, 110, 110)",
yellow = "rgb(245, 200, 105)",
orange = "rgb(255, 160, 80)",
gray = "rgb(150, 156, 170)",
grey = "rgb(150, 156, 170)",
}
-- Makes script text safe for RichText: custom color tags become <font>, stray & and < are escaped.
local function rich(text)
local s = tostring(text or "")
for name, color in pairs(CustomColors) do
s = s:gsub("<" .. name .. ">", '<font color="' .. color .. '">'):gsub("</" .. name .. ">", "</font>")
end
s = s:gsub("&([%w#]*;?)", function(rest)
if rest:match("^%a+;$") or rest:match("^#%d+;$") then
return "&" .. rest
end
return "&amp;" .. rest
end)
s = s:gsub("<([^%a/])", "&lt;%1")
s = s:gsub("<$", "&lt;")
return s
end
local function plainText(text)
return (tostring(text or ""):gsub("<[^>]->", ""))
end
local function colorToRich(c)
return string.format("rgb(%d, %d, %d)", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
end
local function label(parent, props)
local l = Instance.new("TextLabel")
l.BackgroundTransparency = 1
l.BorderSizePixel = 0
l.RichText = props.Rich ~= false
l.TextWrapped = true
l.TextXAlignment = props.AlignX or Enum.TextXAlignment.Left
l.TextYAlignment = Enum.TextYAlignment.Top
l.Font = props.Font
l.TextSize = props.Size or 11
l.TextColor3 = props.Color
l.Size = props.FrameSize or UDim2.new(1, 0, 0, 0)
l.AutomaticSize = props.Auto or Enum.AutomaticSize.Y
l.Text = props.Rich == false and tostring(props.Text or "") or rich(props.Text)
l.LayoutOrder = props.Order or 0
l.ZIndex = props.Z or 62
l.Name = props.Name or "Text"
l.Parent = parent
return l
end
function Popup.new(parent, options, theme, cleanup, window)
options = type(options) == "table" and options or {}
local self = setmetatable({
_window = window,
_theme = theme,
_payload = {},
_open = false,
_overlay = nil,
_query = "",
_buttonText = tostring(options.ButtonText or "Open"),
_onOpen = options.OnOpen,
_onClose = options.OnClose,
}, Popup)
local container = Instance.new("Frame")
container.Name = "Popup_" .. plainText(options.Title or "Details")
container.Size = UDim2.new(1, 0, 0, 42)
container.BackgroundColor3 = theme.Element
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
self._stroke = stroke
end
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -40, 0, 16)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.RichText = true
title.Font = theme.FontBold
title.TextSize = (theme.FontSizeSmall or 10) + 1
title.TextColor3 = theme.TextPrimary
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextTruncate = Enum.TextTruncate.AtEnd
title.Parent = container
local sub = Instance.new("TextLabel")
sub.Name = "Summary"
sub.Size = UDim2.new(1, -40, 0, 14)
sub.Position = UDim2.new(0, 10, 0, 22)
sub.BackgroundTransparency = 1
sub.RichText = true
sub.Font = theme.FontRegular
sub.TextSize = 10
sub.TextColor3 = theme.TextMuted
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextTruncate = Enum.TextTruncate.AtEnd
sub.Parent = container
local button = Instance.new("TextButton")
button.Name = "OpenButton"
button.Size = UDim2.fromScale(1, 1)
button.BackgroundTransparency = 1
button.AutoButtonColor = false
button.Text = ""
button.ZIndex = 3
button.Parent = container
local chevron = Instance.new("Frame")
chevron.Name = "Chevron"
chevron.Size = UDim2.fromOffset(10, 14)
chevron.AnchorPoint = Vector2.new(1, 0.5)
chevron.Position = UDim2.new(1, -14, 0.5, 0)
chevron.BackgroundTransparency = 1
chevron.ZIndex = 2
chevron.Parent = container
local chevronBars = {}
for index, rot in ipairs({ 45, -45 }) do
local bar = Instance.new("Frame")
bar.Name = "Bar" .. index
bar.Size = UDim2.fromOffset(9, 2)
bar.AnchorPoint = Vector2.new(0.5, 0.5)
bar.Position = UDim2.new(0.5, 0, 0.5, index == 1 and -3 or 3)
bar.Rotation = rot
bar.BackgroundColor3 = theme.TextSecondary
bar.BorderSizePixel = 0
bar.ZIndex = 2
bar.Parent = chevron
local bc = Instance.new("UICorner")
bc.CornerRadius = UDim.new(1, 0)
bc.Parent = bar
chevronBars[index] = bar
end
self._container = container
self._titleLbl = title
self._subLbl = sub
self._button = button
self._chevron = chevron
self._chevronBars = chevronBars
local clickConn = button.Activated:Connect(function()
self:Toggle()
end)
local hoverInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local hoverIn = button.MouseEnter:Connect(function()
TweenService:Create(container, hoverInfo, { BackgroundColor3 = self._theme.ElementHover or self._theme.Element }):Play()
TweenService:Create(chevron, hoverInfo, { Position = UDim2.new(1, -10, 0.5, 0) }):Play()
for _, bar in ipairs(chevronBars) do
TweenService:Create(bar, hoverInfo, { BackgroundColor3 = self._theme.TextPrimary }):Play()
end
end)
local hoverOut = button.MouseLeave:Connect(function()
TweenService:Create(container, hoverInfo, { BackgroundColor3 = self._theme.Element }):Play()
TweenService:Create(chevron, hoverInfo, { Position = UDim2.new(1, -14, 0.5, 0) }):Play()
for _, bar in ipairs(chevronBars) do
TweenService:Create(bar, hoverInfo, { BackgroundColor3 = self._theme.TextSecondary }):Play()
end
end)
if cleanup then
cleanup:Add(clickConn)
cleanup:Add(hoverIn)
cleanup:Add(hoverOut)
cleanup:Add(container)
end
self:Set({
Title = options.Title or "Details",
SubTitle = options.SubTitle or options.Desc,
Content = options.Content,
Items = options.Items,
Footer = options.Footer,
LeftHeader = options.LeftHeader,
RightHeader = options.RightHeader,
MissingLabel = options.MissingLabel,
})
return self
end
function Popup:_summary()
local p = self._payload
if p.Summary and p.Summary ~= "" then
return p.Summary
end
if p.SubTitle and p.SubTitle ~= "" then
return p.SubTitle
end
if type(p.Items) == "table" and #p.Items > 0 then
return tostring(#p.Items) .. " entries"
end
return plainText(p.Content or "")
end
function Popup:Set(payload)
payload = type(payload) == "table" and payload or {}
local merged = {}
for k, v in pairs(self._payload or {}) do
merged[k] = v
end
for k, v in pairs(payload) do
merged[k] = v
end
self._payload = merged
self._titleLbl.Text = rich(merged.Title or "Details")
self._subLbl.Text = rich(self:_summary())
if self._open and not self._renderQueued then
self._renderQueued = true
task.defer(function()
self._renderQueued = false
if self._open then
self:_render()
end
end)
end
return true
end
function Popup:SetTitle(text)
self:Set({ Title = text })
end
function Popup:SetContent(text)
self:Set({ Content = text })
end
function Popup:SetItems(items)
self:Set({ Items = items })
end
function Popup:_mainFrame()
local w = self._window
return w and w._mainFrame
end
function Popup:_buildOverlay()
local host = self:_mainFrame()
if not host then
return nil
end
local theme = self._theme
local overlay = Instance.new("TextButton")
overlay.Name = "LiyPopupOverlay"
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.new(0, 0, 0)
overlay.BackgroundTransparency = 1
overlay.AutoButtonColor = false
overlay.Text = ""
overlay.ZIndex = 60
overlay.Parent = host
local panel = Instance.new("TextButton")
panel.Name = "Panel"
panel.AutoButtonColor = false
panel.Text = ""
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.53)
panel.Size = UDim2.new(0.86, 0, 0.84, 0)
panel.BackgroundColor3 = theme.Card or theme.Background
panel.BorderSizePixel = 0
panel.ZIndex = 61
panel.Parent = overlay
local pc = Instance.new("UICorner")
pc.CornerRadius = theme.CornerRadius or UDim.new(0, 8)
pc.Parent = panel
local ps = Instance.new("UIStroke")
ps.Color = theme.BorderWindow or theme.Border
ps.Thickness = 1
ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ps.Parent = panel
local scale = Instance.new("UIScale")
scale.Scale = 0.94
scale.Parent = panel
local head = Instance.new("Frame")
head.Name = "Header"
head.Size = UDim2.new(1, -24, 0, 40)
head.Position = UDim2.fromOffset(12, 10)
head.BackgroundTransparency = 1
head.ZIndex = 62
head.Parent = panel
local hTitle = label(head, { Name = "Title", Font = theme.FontBold, Size = 14, Color = theme.TextPrimary, FrameSize = UDim2.new(1, -40, 0, 18), Auto = Enum.AutomaticSize.None })
hTitle.TextTruncate = Enum.TextTruncate.AtEnd
hTitle.TextWrapped = false
local hSub = label(head, { Name = "SubTitle", Font = theme.FontRegular, Size = 11, Color = theme.TextSecondary, FrameSize = UDim2.new(1, -40, 0, 14), Auto = Enum.AutomaticSize.None })
hSub.Position = UDim2.fromOffset(0, 21)
hSub.TextTruncate = Enum.TextTruncate.AtEnd
hSub.TextWrapped = false
local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.fromOffset(28, 28)
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, 0, 0, 2)
close.BackgroundColor3 = theme.Element
close.AutoButtonColor = false
close.Text = ""
close.ZIndex = 63
close.Parent = head
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 7)
cc.Parent = close
for _, rot in ipairs({ 45, -45 }) do
local bar = Instance.new("Frame")
bar.Size = UDim2.fromOffset(13, 2)
bar.AnchorPoint = Vector2.new(0.5, 0.5)
bar.Position = UDim2.fromScale(0.5, 0.5)
bar.Rotation = rot
bar.BackgroundColor3 = theme.TextSecondary
bar.BorderSizePixel = 0
bar.ZIndex = 64
bar.Parent = close
local bc = Instance.new("UICorner")
bc.CornerRadius = UDim.new(1, 0)
bc.Parent = bar
end
local search = Instance.new("TextBox")
search.Name = "Search"
search.Size = UDim2.new(1, -24, 0, 26)
search.Position = UDim2.fromOffset(12, 54)
search.BackgroundColor3 = theme.Element
search.BorderSizePixel = 0
search.ClearTextOnFocus = false
search.PlaceholderText = "Search..."
search.PlaceholderColor3 = theme.TextMuted
search.Text = ""
search.Font = theme.FontRegular
search.TextSize = 11
search.TextColor3 = theme.TextPrimary
search.TextXAlignment = Enum.TextXAlignment.Left
search.ZIndex = 62
search.Parent = panel
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 6)
sc.Parent = search
local sp = Instance.new("UIPadding")
sp.PaddingLeft = UDim.new(0, 10)
sp.Parent = search
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Body"
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = theme.Scrollbar or theme.Border
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.ZIndex = 62
scroll.Parent = panel
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 8)
list.Parent = scroll
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 12)
pad.Parent = scroll
_liyFitCanvas(scroll, list)
self._overlay = overlay
self._panel = panel
self._panelScale = scale
self._headTitle = hTitle
self._headSub = hSub
self._search = search
self._scroll = scroll
close.Activated:Connect(function()
self:Close()
end)
overlay.Activated:Connect(function()
self:Close()
end)
search:GetPropertyChangedSignal("Text"):Connect(function()
self._query = string.lower(search.Text or "")
self:_applyFilter()
end)
return overlay
end
function Popup:_render()
if not self._overlay then
return
end
local theme = self._theme
local p = self._payload
local scroll = self._scroll
for _, child in ipairs(scroll:GetChildren()) do
if child:IsA("GuiObject") then
child:Destroy()
end
end
self._cards = {}
self._headTitle.Text = rich(p.Title or "Details")
self._headSub.Text = rich(p.SubTitle or "")
local items = type(p.Items) == "table" and p.Items or {}
local showSearch = #items > 5
self._search.Visible = showSearch
local top = showSearch and 88 or 56
scroll.Position = UDim2.fromOffset(0, top)
scroll.Size = UDim2.new(1, 0, 1, -(top + 6))
local order = 0
local function nextOrder()
order = order + 1
return order
end
if p.Content and p.Content ~= "" then
local note = Instance.new("Frame")
note.Name = "Note"
note.Size = UDim2.new(1, 0, 0, 0)
note.AutomaticSize = Enum.AutomaticSize.Y
note.BackgroundColor3 = theme.Element
note.BorderSizePixel = 0
note.LayoutOrder = nextOrder()
note.ZIndex = 62
note.Parent = scroll
local nc = Instance.new("UICorner")
nc.CornerRadius = UDim.new(0, 6)
nc.Parent = note
local np = Instance.new("UIPadding")
np.PaddingTop = UDim.new(0, 8)
np.PaddingBottom = UDim.new(0, 8)
np.PaddingLeft = UDim.new(0, 10)
np.PaddingRight = UDim.new(0, 10)
np.Parent = note
label(note, { Text = p.Content, Font = theme.FontRegular, Size = 11, Color = theme.TextSecondary })
end
if #items > 0 and (p.LeftHeader or p.RightHeader) then
local headRow = Instance.new("Frame")
headRow.Name = "Columns"
headRow.Size = UDim2.new(1, 0, 0, 14)
headRow.BackgroundTransparency = 1
headRow.LayoutOrder = nextOrder()
headRow.ZIndex = 62
headRow.Parent = scroll
local l = label(headRow, { Text = string.upper(plainText(p.LeftHeader or "")), Rich = false, Font = theme.FontBold, Size = 10, Color = theme.TextMuted, FrameSize = UDim2.new(0.6, 0, 1, 0), Auto = Enum.AutomaticSize.None })
l.Position = UDim2.fromOffset(10, 0)
local r = label(headRow, { Text = string.upper(plainText(p.RightHeader or "")), Rich = false, Font = theme.FontBold, Size = 10, Color = theme.TextMuted, FrameSize = UDim2.new(0.4, -10, 1, 0), Auto = Enum.AutomaticSize.None, AlignX = Enum.TextXAlignment.Right })
r.Position = UDim2.new(0.6, 0, 0, 0)
end
for _, item in ipairs(items) do
local card = Instance.new("Frame")
card.Name = "Item"
card.Size = UDim2.new(1, 0, 0, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = theme.Element
card.BorderSizePixel = 0
card.LayoutOrder = nextOrder()
card.ZIndex = 62
card.Parent = scroll
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 6)
cc.Parent = card
local cs = Instance.new("UIStroke")
cs.Color = theme.BorderSubtle or theme.Border
cs.Thickness = 1
cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
cs.Parent = card
local cp = Instance.new("UIPadding")
cp.PaddingTop = UDim.new(0, 8)
cp.PaddingBottom = UDim.new(0, 9)
cp.PaddingLeft = UDim.new(0, 10)
cp.PaddingRight = UDim.new(0, 10)
cp.Parent = card
local cl = Instance.new("UIListLayout")
cl.SortOrder = Enum.SortOrder.LayoutOrder
cl.Padding = UDim.new(0, 4)
cl.Parent = card
local top = Instance.new("Frame")
top.Name = "Top"
top.Size = UDim2.new(1, 0, 0, 18)
top.BackgroundTransparency = 1
top.LayoutOrder = 1
top.ZIndex = 62
top.Parent = card
local t = label(top, { Text = item.Title or item.Name or "", Font = theme.FontBold, Size = 12, Color = theme.TextPrimary, FrameSize = UDim2.new(1, -130, 1, 0), Auto = Enum.AutomaticSize.None })
t.TextTruncate = Enum.TextTruncate.AtEnd
t.TextWrapped = false
t.TextYAlignment = Enum.TextYAlignment.Center
if item.Status and item.Status ~= "" then
local statusColor = typeof(item.StatusColor) == "Color3" and item.StatusColor or (theme.Accent or Color3.fromRGB(0, 170, 255))
local pill = Instance.new("TextLabel")
pill.Name = "Status"
pill.AutomaticSize = Enum.AutomaticSize.X
pill.Size = UDim2.new(0, 0, 0, 18)
pill.AnchorPoint = Vector2.new(1, 0)
pill.Position = UDim2.new(1, 0, 0, 0)
pill.BackgroundColor3 = statusColor
pill.BackgroundTransparency = 0.82
pill.BorderSizePixel = 0
pill.Font = theme.FontBold
pill.TextSize = 10
pill.TextColor3 = statusColor
pill.Text = plainText(item.Status)
pill.ZIndex = 63
pill.Parent = top
local pcorner = Instance.new("UICorner")
pcorner.CornerRadius = UDim.new(1, 0)
pcorner.Parent = pill
local ppad = Instance.new("UIPadding")
ppad.PaddingLeft = UDim.new(0, 8)
ppad.PaddingRight = UDim.new(0, 8)
ppad.Parent = pill
end
if item.Description and item.Description ~= "" then
label(card, { Text = item.Description, Font = theme.FontRegular, Size = 11, Color = theme.TextSecondary, Order = 2 })
end
local missing = item.Missing
if type(missing) == "string" and missing ~= "" then
missing = { missing }
end
if type(missing) == "table" and #missing > 0 then
if p.MissingLabel then
label(card, { Text = plainText(p.MissingLabel), Rich = false, Font = theme.FontBold, Size = 10, Color = theme.TextMuted, Order = 3 })
end
for index, entry in ipairs(missing) do
local text, done = entry, nil
if type(entry) == "table" then
text = entry.Text or entry.Title or entry.Name or ""
done = entry.Done
end
local mark
if done == true then
mark = '<font color="' .. colorToRich(theme.Success or Color3.fromRGB(46, 204, 113)) .. '">✓</font>  '
elseif done == false then
mark = '<font color="' .. colorToRich(theme.Warning or Color3.fromRGB(241, 196, 15)) .. '">•</font>  '
else
mark = "•  "
end
label(card, { Text = mark .. tostring(text), Rich = true, Font = theme.FontRegular, Size = 11, Color = done == true and theme.TextMuted or theme.TextPrimary, Order = 3 + index })
end
end
table.insert(self._cards, { frame = card, key = string.lower(plainText((item.Title or "") .. " " .. (item.Status or "") .. " " .. (item.Description or ""))) })
end
if p.Footer and p.Footer ~= "" then
label(scroll, { Text = p.Footer, Font = theme.FontRegular, Size = 10, Color = theme.TextMuted, Order = nextOrder() })
end
self:_applyFilter()
end
function Popup:_applyFilter()
local q = self._query or ""
for _, card in ipairs(self._cards or {}) do
card.frame.Visible = q == "" or string.find(card.key, q, 1, true) ~= nil
end
end
function Popup:Open()
if self._open then
return
end
if not self._overlay or not self._overlay.Parent then
if not self:_buildOverlay() then
return
end
end
self._open = true
self._overlay.Visible = true
self._query = ""
self._search.Text = ""
self:_render()
self._scroll.CanvasPosition = Vector2.new(0, 0)
local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
self._overlay.BackgroundTransparency = 1
self._panelScale.Scale = 0.94
TweenService:Create(self._overlay, info, { BackgroundTransparency = 0.45 }):Play()
TweenService:Create(self._panelScale, info, { Scale = 1 }):Play()
if type(self._onOpen) == "function" then
task.spawn(self._onOpen)
end
end
function Popup:Close()
if not self._open then
return
end
self._open = false
local overlay = self._overlay
if overlay then
local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
TweenService:Create(overlay, info, { BackgroundTransparency = 1 }):Play()
local t = TweenService:Create(self._panelScale, info, { Scale = 0.94 })
t:Play()
t.Completed:Connect(function()
if not self._open and overlay.Parent then
overlay.Visible = false
for _, child in ipairs(self._scroll:GetChildren()) do
if child:IsA("GuiObject") then
child:Destroy()
end
end
self._cards = {}
end
end)
end
if type(self._onClose) == "function" then
task.spawn(self._onClose)
end
end
function Popup:Toggle()
if self._open then
self:Close()
else
self:Open()
end
end
function Popup:IsOpen()
return self._open
end
function Popup:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.Element
if self._stroke then
self._stroke.Color = newTheme.Border
end
self._titleLbl.TextColor3 = newTheme.TextPrimary
self._subLbl.TextColor3 = newTheme.TextMuted
for _, bar in ipairs(self._chevronBars or {}) do
bar.BackgroundColor3 = newTheme.TextSecondary
end
end
if self._overlay then
self._overlay:Destroy()
self._overlay = nil
if self._open then
self._open = false
self:Open()
end
end
end
function Popup:Destroy()
if self._overlay then
self._overlay:Destroy()
self._overlay = nil
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Popup
end
_modules["src/components/Divider"] = function()
local Divider = {}
Divider.__index = Divider
function Divider.new(parent, options, theme, cleanup)
local container = Instance.new("Frame")
container.Name = "Divider"
container.Size = UDim2.new(1, 0, 0, 1)
container.BackgroundColor3 = theme.SidebarItem
container.BorderSizePixel = 0
container.Parent = parent
local self = setmetatable({
_container = container,
_theme = theme,
}, Divider)
if cleanup then
cleanup:Add(container)
end
return self
end
function Divider:SetTheme(newTheme)
self._theme = newTheme
if self._container then
self._container.BackgroundColor3 = newTheme.SidebarItem or newTheme.Border
end
end
function Divider:Destroy()
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Divider
end
_modules["src/components/Banner"] = function()
local TweenService = game:GetService("TweenService")
local Banner = {}
Banner.__index = Banner
local function resolveAsset(asset)
if not asset or asset == "" then
return "rbxassetid://108339444679489"
end
if typeof(asset) == "number" or tonumber(asset) then
return "rbxassetid://" .. tostring(asset)
end
if string.find(asset, "rbxassetid://") or string.find(asset, "rbxasset://") or string.find(asset, "http://") or string.find(asset, "https://") then
return asset
end
local okG, getAsset = pcall(function() return getcustomasset or getsynasset end)
if okG and typeof(getAsset) == "function" then
local pOk, res = pcall(getAsset, asset)
if pOk and res then return res end
end
return asset
end
function Banner.new(parent, options, theme, cleanup)
options = options or {}
local title = options.Title or options.Name
local showHeader = options.ShowHeader ~= false and (title ~= nil and title ~= "")
local titleText = title or "LiyHub Announcement"
local text = options.Content or options.Text or options.Description or "Welcome to LiyHub v2.2 Pure B&W!"
local image = options.Image or options.AssetId or theme.DefaultBanner or "rbxassetid://108339444679489"
local isCollapsible = options.Collapsible ~= false
local defaultCollapsed = options.Collapsed == true or (options.Default == false and isCollapsible)
local buttons = options.Buttons
local container = Instance.new("Frame")
container.Name = "Banner"
container.Size = UDim2.new(1, 0, 0, 0)
container.AutomaticSize = Enum.AutomaticSize.Y
container.BackgroundColor3 = theme.Card
container.BorderSizePixel = 0
container.ClipsDescendants = false
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
if theme.UseStrokes then
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = theme.StrokeThickness or 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
end
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 0)
list.Parent = container
local header = nil
local titleLabel = nil
local arrow = nil
if showHeader then
header = Instance.new("TextButton")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 28)
header.BackgroundTransparency = 1
header.AutoButtonColor = false
header.Text = ""
header.Active = isCollapsible
header.Parent = container
local hPad = Instance.new("UIPadding")
hPad.PaddingLeft = UDim.new(0, 10)
hPad.PaddingRight = UDim.new(0, 10)
hPad.PaddingTop = UDim.new(0, 6)
hPad.Parent = header
titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -24, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = theme.Accent or theme.TextPrimary
titleLabel.Font = theme.FontBold
titleLabel.TextSize = theme.FontSizeSection or 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = header
if isCollapsible then
arrow = Instance.new("ImageLabel")
arrow.Name = "Arrow"
arrow.Size = UDim2.fromOffset(12, 12)
arrow.Position = UDim2.new(1, -20, 0.5, -6)
arrow.BackgroundTransparency = 1
arrow.Image = "rbxassetid://10709790948"
arrow.ImageColor3 = theme.TextMuted
arrow.Rotation = defaultCollapsed and 0 or 180
arrow.Active = false
arrow.Parent = header
end
end
local contentBox = Instance.new("Frame")
contentBox.Name = "ContentBox"
contentBox.Size = UDim2.new(1, 0, 0, 0)
contentBox.AutomaticSize = Enum.AutomaticSize.Y
contentBox.BackgroundTransparency = 1
contentBox.Visible = not defaultCollapsed
contentBox.Parent = container
local cbList = Instance.new("UIListLayout")
cbList.SortOrder = Enum.SortOrder.LayoutOrder
cbList.Padding = UDim.new(0, 6)
cbList.Parent = contentBox
local imageFrame = Instance.new("Frame")
imageFrame.Name = "ImageFrame"
imageFrame.Size = UDim2.new(1, 0, 0, 140)
imageFrame.BackgroundColor3 = theme.Header
imageFrame.BorderSizePixel = 0
imageFrame.ClipsDescendants = true
imageFrame.Parent = contentBox
local imgFrameCorner = Instance.new("UICorner")
imgFrameCorner.CornerRadius = showHeader and theme.SmallCornerRadius or theme.CornerRadius
imgFrameCorner.Parent = imageFrame
local imageLabel = Instance.new("ImageLabel")
imageLabel.Name = "BannerImage"
imageLabel.Size = UDim2.new(1, 0, 1, 0)
imageLabel.BackgroundTransparency = 1
imageLabel.Image = resolveAsset(image)
imageLabel.ScaleType = Enum.ScaleType.Fit
imageLabel.BorderSizePixel = 0
imageLabel.Parent = imageFrame
local function updateBannerHeight()
local width = imageFrame.AbsoluteSize.X
if width > 40 then
local targetH = math.clamp(math.floor(width / (643 / 253)), 60, 320)
if math.abs(imageFrame.Size.Y.Offset - targetH) > 1 then
imageFrame.Size = UDim2.new(1, 0, 0, targetH)
end
end
end
local absConn = imageFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBannerHeight)
task.defer(updateBannerHeight)
local textContainer = Instance.new("Frame")
textContainer.Name = "TextContainer"
textContainer.Size = UDim2.new(1, 0, 0, 0)
textContainer.AutomaticSize = Enum.AutomaticSize.Y
textContainer.BackgroundTransparency = 1
textContainer.Parent = contentBox
local tPad = Instance.new("UIPadding")
tPad.PaddingLeft = UDim.new(0, 10)
tPad.PaddingRight = UDim.new(0, 10)
tPad.PaddingTop = UDim.new(0, 2)
tPad.PaddingBottom = UDim.new(0, (buttons and #buttons > 0) and 2 or 8)
tPad.Parent = textContainer
local descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, 0, 0, 0)
descLabel.AutomaticSize = Enum.AutomaticSize.Y
descLabel.BackgroundTransparency = 1
descLabel.Text = text
descLabel.TextColor3 = theme.TextSecondary
descLabel.Font = theme.FontRegular
descLabel.TextSize = theme.FontSizeSmall
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextWrapped = true
descLabel.Active = false
descLabel.Parent = textContainer
local btnConns = {}
if buttons and type(buttons) == "table" and #buttons > 0 then
local btnRow = Instance.new("Frame")
btnRow.Name = "ButtonRow"
btnRow.Size = UDim2.new(1, -20, 0, 28)
btnRow.Position = UDim2.new(0, 10, 0, 0)
btnRow.BackgroundTransparency = 1
btnRow.Parent = contentBox
local bPad = Instance.new("UIPadding")
bPad.PaddingBottom = UDim.new(0, 8)
bPad.Parent = btnRow
local bList = Instance.new("UIListLayout")
bList.FillDirection = Enum.FillDirection.Horizontal
bList.SortOrder = Enum.SortOrder.LayoutOrder
bList.Padding = UDim.new(0, 8)
bList.Parent = btnRow
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local count = #buttons
local gapTotal = (count - 1) * 8
local widthScale = 1 / count
for _, bData in ipairs(buttons) do
local bTitle = bData.Title or bData.Text or bData.Name or "Action"
local bCallback = bData.Callback or function() end
local isAccent = bData.Accent == true
local bAction = Instance.new("TextButton")
bAction.Name = "Btn_" .. bTitle
bAction.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 1, 0)
bAction.BackgroundColor3 = isAccent and (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)) or (isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243))
bAction.TextColor3 = isAccent and (isDark and Color3.fromRGB(18, 20, 24) or Color3.fromRGB(255, 255, 255)) or (isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24))
bAction.Font = theme.FontBold
bAction.Text = bTitle
bAction.TextSize = theme.FontSizeSmall
bAction.AutoButtonColor = false
bAction.Parent = btnRow
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 4)
bCorner.Parent = bAction
local bStroke = Instance.new("UIStroke")
bStroke.Name = "ButtonStroke"
bStroke.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
bStroke.Thickness = 1
bStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
bStroke.Parent = bAction
local bConn = bAction.Activated:Connect(function()
task.spawn(bCallback)
end)
table.insert(btnConns, bConn)
if cleanup then cleanup:Add(bConn) end
end
end
local self = setmetatable({
_container = container,
_header = header,
_titleLabel = titleLabel,
_arrow = arrow,
_contentBox = contentBox,
_imageLabel = imageLabel,
_descLabel = descLabel,
_theme = theme,
_collapsed = defaultCollapsed,
_toggleConn = nil,
_absConn = absConn,
_btnConns = btnConns,
}, Banner)
if header and isCollapsible then
local lastToggle = 0
local function doToggle()
local now = os.clock()
if now - lastToggle < 0.15 then return end
lastToggle = now
self:Toggle()
end
local toggleConn = header.Activated:Connect(doToggle)
self._toggleConn = toggleConn
if cleanup then
cleanup:Add(toggleConn)
end
end
if cleanup then
cleanup:Add(absConn)
cleanup:Add(container)
end
return self
end
function Banner:Toggle()
self._collapsed = not self._collapsed
self._contentBox.Visible = not self._collapsed
if self._arrow then
TweenService:Create(self._arrow, TweenInfo.new(self._theme.AnimationFast or 0.15), {
Rotation = self._collapsed and 0 or 180
}):Play()
end
end
function Banner:SetImage(assetId)
self._imageLabel.Image = resolveAsset(assetId)
end
function Banner:SetText(text)
self._descLabel.Text = text
end
function Banner:SetTheme(newTheme, isDark)
self._theme = newTheme
if isDark == nil then
isDark = (newTheme.IsLight ~= true and newTheme.Name ~= "Pure White")
end
if self._container then
self._container.BackgroundColor3 = newTheme.Card
local stroke = self._container:FindFirstChildOfClass("UIStroke")
if stroke then stroke.Color = newTheme.Border end
end
if self._titleLabel then
self._titleLabel.TextColor3 = newTheme.TextPrimary
end
if self._arrow then
self._arrow.ImageColor3 = newTheme.TextMuted
end
if self._contentBox then
local imgFrame = self._contentBox:FindFirstChild("ImageFrame")
if imgFrame then
imgFrame.BackgroundColor3 = newTheme.Header
end
local textContainer = self._contentBox:FindFirstChild("TextContainer")
if textContainer then
local desc = textContainer:FindFirstChild("Description")
if desc then
desc.TextColor3 = newTheme.TextSecondary
end
end
local btnRow = self._contentBox:FindFirstChild("ButtonRow")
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
function Banner:Destroy()
if self._toggleConn and self._toggleConn.Connected then
self._toggleConn:Disconnect()
self._toggleConn = nil
end
if self._absConn and self._absConn.Connected then
self._absConn:Disconnect()
self._absConn = nil
end
if self._btnConns then
for _, c in ipairs(self._btnConns) do
if c and c.Connected then c:Disconnect() end
end
self._btnConns = {}
end
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Banner
end
_modules["src/components/Progression"] = function()
local TweenService = game:GetService("TweenService")
local IconService = nil
pcall(function()
IconService = _require("src/services/IconService")
end)
if not IconService then
pcall(function()
IconService = require(script.Parent.Parent.services.IconService)
end)
end
local Progression = {}
Progression.__index = Progression
function Progression.new(parent, options, theme, cleanup, componentRegistry)
options = options or {}
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local titleText = options.Title or options.Name or "Progression"
local subtitleText = options.Subtitle or options.SubTitle or "Step workflow progression"
local steps = options.Steps or {
{ Name = "Accept", Icon = "check" },
{ Name = "Teleport", Icon = "teleport" },
{ Name = "Farm", Icon = "swords" },
{ Name = "Boss", Icon = "shield" },
{ Name = "Reward", Icon = "zap" },
}
local initialStep = math.clamp(options.CurrentStep or options.Default or 1, 1, #steps)
local onStepChanged = options.Callback or options.OnStepChanged or function() end
local accentColor = options.AccentColor or theme.AccentStep or Color3.fromRGB(0, 162, 255)
local hasControls = options.Controls == true
local nextText = options.NextText or "Next"
local prevText = options.PrevText or "Previous"
local container = Instance.new("Frame")
container.Name = "Progression_" .. titleText
container.Size = UDim2.new(1, 0, 0, 0)
container.AutomaticSize = Enum.AutomaticSize.Y
container.BackgroundColor3 = isDark and (theme.Card or Color3.fromRGB(18, 18, 22)) or Color3.fromRGB(255, 255, 255)
container.BorderSizePixel = 0
container.ClipsDescendants = false
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius or UDim.new(0, 7)
corner.Parent = container
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = isDark and (theme.Border or Color3.fromRGB(34, 34, 40)) or Color3.fromRGB(218, 222, 230)
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, 10)
list.Parent = container
local headerFrame = Instance.new("Frame")
headerFrame.Name = "Header"
headerFrame.Size = UDim2.new(1, 0, 0, 32)
headerFrame.BackgroundTransparency = 1
headerFrame.LayoutOrder = 1
headerFrame.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 16)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = isDark and (theme.TextPrimary or Color3.fromRGB(255, 255, 255)) or Color3.fromRGB(18, 20, 24)
titleLabel.Font = theme.FontBold or Enum.Font.GothamBold
titleLabel.TextSize = theme.FontSizeRegular or 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = headerFrame
local subLabel = Instance.new("TextLabel")
subLabel.Name = "Subtitle"
subLabel.Size = UDim2.new(1, 0, 0, 14)
subLabel.Position = UDim2.new(0, 0, 0, 17)
subLabel.BackgroundTransparency = 1
subLabel.Text = subtitleText
subLabel.TextColor3 = isDark and (theme.TextMuted or Color3.fromRGB(110, 110, 122)) or Color3.fromRGB(130, 136, 148)
subLabel.Font = theme.FontRegular or Enum.Font.GothamMedium
subLabel.TextSize = theme.FontSizeSmall or 10
subLabel.TextXAlignment = Enum.TextXAlignment.Left
subLabel.Active = false
subLabel.Parent = headerFrame
local stepperFrame = Instance.new("Frame")
stepperFrame.Name = "Stepper"
stepperFrame.Size = UDim2.new(1, 0, 0, 48)
stepperFrame.BackgroundTransparency = 1
stepperFrame.LayoutOrder = 2
stepperFrame.Parent = container
local numSteps = math.max(1, #steps)
local lineBg = Instance.new("Frame")
lineBg.Name = "LineBg"
lineBg.AnchorPoint = Vector2.new(0, 0.5)
lineBg.Size = UDim2.new((numSteps - 1) / numSteps, 0, 0, 2)
lineBg.Position = UDim2.new(0.5 / numSteps, 0, 0, 13)
lineBg.BackgroundColor3 = isDark and (theme.SliderTrack or Color3.fromRGB(34, 34, 42)) or Color3.fromRGB(220, 224, 232)
lineBg.BorderSizePixel = 0
lineBg.ZIndex = 1
lineBg.Parent = stepperFrame
local initRel = numSteps > 1 and ((initialStep - 1) / (numSteps - 1)) or 0
local lineFill = Instance.new("Frame")
lineFill.Name = "LineFill"
lineFill.AnchorPoint = Vector2.new(0, 0.5)
lineFill.Position = UDim2.new(0.5 / numSteps, 0, 0, 13)
lineFill.Size = UDim2.new(initRel * ((numSteps - 1) / numSteps), 0, 0, 2)
lineFill.BackgroundColor3 = accentColor
lineFill.BorderSizePixel = 0
lineFill.ZIndex = 1
lineFill.Parent = stepperFrame
local stepNodes = {}
for i, stepData in ipairs(steps) do
local nodeBtn = Instance.new("TextButton")
nodeBtn.Name = "Node_" .. tostring(i)
nodeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
nodeBtn.Size = UDim2.new(0, 26, 0, 26)
nodeBtn.Position = UDim2.new((i - 0.5) / numSteps, 0, 0, 13)
nodeBtn.BackgroundColor3 = (i == initialStep) and accentColor or ((i < initialStep) and (isDark and Color3.fromRGB(35, 75, 125) or Color3.fromRGB(180, 210, 245)) or (isDark and Color3.fromRGB(34, 34, 42) or Color3.fromRGB(220, 224, 232)))
nodeBtn.AutoButtonColor = false
nodeBtn.Text = ""
nodeBtn.BorderSizePixel = 0
nodeBtn.ZIndex = 2
nodeBtn.Parent = stepperFrame
local nbCorner = Instance.new("UICorner")
nbCorner.CornerRadius = UDim.new(1, 0)
nbCorner.Parent = nodeBtn
local icon = Instance.new("ImageLabel")
icon.Name = "Icon"
icon.Size = UDim2.new(0, 14, 0, 14)
icon.Position = UDim2.new(0.5, -7, 0.5, -7)
icon.BackgroundTransparency = 1
icon.ScaleType = Enum.ScaleType.Fit
icon.Active = false
icon.ZIndex = 3
icon.Parent = nodeBtn
local rawIcon = stepData.Icon or stepData.icon or "check"
local initColor = (i <= initialStep) and Color3.fromRGB(255, 255, 255) or (isDark and Color3.fromRGB(110, 110, 122) or Color3.fromRGB(130, 136, 148))
if IconService and IconService.Apply then
IconService.Apply(icon, rawIcon, initColor)
else
icon.Image = tostring(rawIcon)
icon.ImageColor3 = initColor
end
local stepLbl = Instance.new("TextButton")
stepLbl.Name = "Label"
stepLbl.AnchorPoint = Vector2.new(0.5, 0)
stepLbl.Size = UDim2.new(1 / numSteps, -4, 0, 16)
stepLbl.Position = UDim2.new((i - 0.5) / numSteps, 0, 0, 29)
stepLbl.BackgroundTransparency = 1
stepLbl.AutoButtonColor = false
stepLbl.Text = stepData.Name or stepData.Label or ("Step " .. tostring(i))
stepLbl.TextColor3 = (i == initialStep) and accentColor or (isDark and Color3.fromRGB(110, 110, 122) or Color3.fromRGB(130, 136, 148))
stepLbl.Font = (i == initialStep) and (theme.FontBold or Enum.Font.GothamBold) or (theme.FontRegular or Enum.Font.GothamMedium)
stepLbl.TextSize = 10
stepLbl.TextXAlignment = Enum.TextXAlignment.Center
stepLbl.TextTruncate = Enum.TextTruncate.None
stepLbl.Active = true
stepLbl.ZIndex = 5
stepLbl.Parent = stepperFrame
stepNodes[i] = {
Button = nodeBtn,
Icon = icon,
IconName = rawIcon,
Label = stepLbl,
Data = stepData,
}
end
local controlsFrame = nil
if hasControls then
controlsFrame = Instance.new("Frame")
controlsFrame.Name = "Controls"
controlsFrame.Size = UDim2.new(1, 0, 0, 28)
controlsFrame.BackgroundTransparency = 1
controlsFrame.LayoutOrder = 3
controlsFrame.Parent = container
local cLayout = Instance.new("UIListLayout")
cLayout.FillDirection = Enum.FillDirection.Horizontal
cLayout.SortOrder = Enum.SortOrder.LayoutOrder
cLayout.Padding = UDim.new(0, 8)
cLayout.Parent = controlsFrame
local prevBtn = Instance.new("TextButton")
prevBtn.Name = "PrevButton"
prevBtn.Size = UDim2.new(0.5, -4, 1, 0)
prevBtn.BackgroundColor3 = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
prevBtn.Text = prevText
prevBtn.TextColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
prevBtn.Font = theme.FontBold or Enum.Font.GothamBold
prevBtn.TextSize = theme.FontSizeSmall or 10
prevBtn.AutoButtonColor = false
prevBtn.Parent = controlsFrame
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 4)
pCorner.Parent = prevBtn
local pStroke = Instance.new("UIStroke")
pStroke.Name = "ButtonStroke"
pStroke.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
pStroke.Thickness = 1
pStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
pStroke.Parent = prevBtn
local nextBtn = Instance.new("TextButton")
nextBtn.Name = "NextButton"
nextBtn.Size = UDim2.new(0.5, -4, 1, 0)
nextBtn.BackgroundColor3 = isDark and Color3.fromRGB(22, 22, 27) or Color3.fromRGB(236, 238, 243)
nextBtn.Text = nextText
nextBtn.TextColor3 = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
nextBtn.Font = theme.FontBold or Enum.Font.GothamBold
nextBtn.TextSize = theme.FontSizeSmall or 10
nextBtn.AutoButtonColor = false
nextBtn.Parent = controlsFrame
local nCorner = Instance.new("UICorner")
nCorner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 4)
nCorner.Parent = nextBtn
local nStroke = Instance.new("UIStroke")
nStroke.Name = "ButtonStroke"
nStroke.Color = isDark and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(18, 20, 24)
nStroke.Thickness = 1
nStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
nStroke.Parent = nextBtn
end
local nestedContainer = Instance.new("Frame")
nestedContainer.Name = "NestedContent"
nestedContainer.Size = UDim2.new(1, 0, 0, 0)
nestedContainer.AutomaticSize = Enum.AutomaticSize.Y
nestedContainer.BackgroundTransparency = 1
nestedContainer.LayoutOrder = 4
nestedContainer.Parent = container
local nestedList = Instance.new("UIListLayout")
nestedList.SortOrder = Enum.SortOrder.LayoutOrder
nestedList.Padding = UDim.new(0, 6)
nestedList.Parent = nestedContainer
local self = setmetatable({
_container = container,
_nestedContainer = nestedContainer,
_stepNodes = stepNodes,
_currentStep = initialStep,
_steps = steps,
_theme = theme,
_accentColor = accentColor,
_lineFill = lineFill,
_numSteps = numSteps,
_callback = onStepChanged,
_components = componentRegistry or {},
_nestedComponents = {},
_cleanup = cleanup,
_conns = {},
}, Progression)
local lastStep = 0
for i, node in ipairs(stepNodes) do
local function clickStep()
local now = os.clock()
if now - lastStep < 0.1 then return end
lastStep = now
self:SetStep(i)
end
local connBtn = node.Button.Activated:Connect(clickStep)
local connLbl = node.Label.Activated:Connect(clickStep)
table.insert(self._conns, connBtn)
table.insert(self._conns, connLbl)
if cleanup then
cleanup:Add(connBtn)
cleanup:Add(connLbl)
end
end
if controlsFrame then
local prevBtn = controlsFrame:FindFirstChild("PrevButton")
local nextBtn = controlsFrame:FindFirstChild("NextButton")
if prevBtn then
local prevConn = prevBtn.Activated:Connect(function()
self:Previous()
end)
table.insert(self._conns, prevConn)
if cleanup then cleanup:Add(prevConn) end
end
if nextBtn then
local nextConn = nextBtn.Activated:Connect(function()
self:Next()
end)
table.insert(self._conns, nextConn)
if cleanup then cleanup:Add(nextConn) end
end
end
if cleanup then cleanup:Add(container) end
return self
end
function Progression:SetStep(stepIndex)
self._currentStep = math.clamp(stepIndex, 1, #self._steps)
local numSteps = self._numSteps
local progressRel = numSteps > 1 and ((self._currentStep - 1) / (numSteps - 1)) or 0
if self._lineFill then
TweenService:Create(self._lineFill, TweenInfo.new((self._theme and self._theme.AnimationFast) or 0.15), {
Size = UDim2.new(progressRel * ((numSteps - 1) / numSteps), 0, 0, 2)
}):Play()
end
local isDark = (self._theme.IsLight ~= true and self._theme.Name ~= "Pure White")
for i, node in ipairs(self._stepNodes) do
local isActive = (i == self._currentStep)
local isCompleted = (i < self._currentStep)
local targetColor = isActive and self._accentColor or (isCompleted and (isDark and Color3.fromRGB(35, 75, 125) or Color3.fromRGB(180, 210, 245)) or (self._theme.SliderTrack or Color3.fromRGB(220, 224, 232)))
local targetIconColor = (isActive or isCompleted) and Color3.fromRGB(255, 255, 255) or (self._theme.TextMuted or Color3.fromRGB(130, 136, 148))
local targetLabelColor = isActive and self._accentColor or (isCompleted and (isDark and Color3.fromRGB(180, 205, 235) or Color3.fromRGB(60, 100, 160)) or (self._theme.TextMuted or Color3.fromRGB(130, 136, 148)))
TweenService:Create(node.Button, TweenInfo.new((self._theme and self._theme.AnimationFast) or 0.15), {
BackgroundColor3 = targetColor
}):Play()
if IconService and IconService.Apply then
IconService.Apply(node.Icon, node.IconName or "check", targetIconColor)
else
node.Icon.ImageColor3 = targetIconColor
end
node.Label.TextColor3 = targetLabelColor
node.Label.Font = isActive and (self._theme.FontBold or Enum.Font.GothamBold) or (self._theme.FontRegular or Enum.Font.GothamMedium)
end
task.spawn(self._callback, self._currentStep, self._steps[self._currentStep])
end
function Progression:Next()
if self._currentStep < #self._steps then
self:SetStep(self._currentStep + 1)
end
end
function Progression:Previous()
if self._currentStep > 1 then
self:SetStep(self._currentStep - 1)
end
end
function Progression:GetStep()
return self._currentStep
end
function Progression:CreateToggle(options)
local toggleCtor = self._components.Toggle
if not toggleCtor then
pcall(function() toggleCtor = _require("src/components/Toggle") end)
end
if toggleCtor then
local t = toggleCtor.new(self._nestedContainer, options, self._theme, self._cleanup)
table.insert(self._nestedComponents, t)
return t
end
return nil
end
function Progression:CreateDropdown(options)
local dropdownCtor = self._components.Dropdown
if not dropdownCtor then
pcall(function() dropdownCtor = _require("src/components/Dropdown") end)
end
if dropdownCtor then
local d = dropdownCtor.new(self._nestedContainer, options, self._theme, self._cleanup)
table.insert(self._nestedComponents, d)
return d
end
return nil
end
function Progression:CreateSlider(options)
local sliderCtor = self._components.Slider
if not sliderCtor then
pcall(function() sliderCtor = _require("src/components/Slider") end)
end
if sliderCtor then
local s = sliderCtor.new(self._nestedContainer, options, self._theme, self._cleanup)
table.insert(self._nestedComponents, s)
return s
end
return nil
end
function Progression:CreateButton(options)
local buttonCtor = self._components.Button
if not buttonCtor then
pcall(function() buttonCtor = _require("src/components/Button") end)
end
if buttonCtor then
local b = buttonCtor.new(self._nestedContainer, options, self._theme, self._cleanup)
table.insert(self._nestedComponents, b)
return b
end
return nil
end
function Progression:CreateInput(options)
local inputCtor = self._components.Input
if not inputCtor then
pcall(function() inputCtor = _require("src/components/Input") end)
end
if inputCtor then
local inp = inputCtor.new(self._nestedContainer, options, self._theme, self._cleanup)
table.insert(self._nestedComponents, inp)
return inp
end
return nil
end
return Progression
end
_modules["src/components/Priority"] = function()
local Priority = {}
Priority.__index = Priority
local ROW = 30
local GAP = 3
local function toList(value)
local out = {}
if type(value) == "string" then
out[1] = value
elseif type(value) == "table" then
for _, item in ipairs(value) do
table.insert(out, item)
end
end
return out
end
local function corner(parent, theme)
local c = Instance.new("UICorner")
c.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
c.Parent = parent
end
function Priority.new(parent, options, theme, cleanup)
options = options or {}
local text = options.Title or options.Name or options.Text or "Priority"
local desc = options.Desc or options.Description
local container = Instance.new("Frame")
container.Name = "Priority_" .. text
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
local list = Instance.new("UIListLayout")
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, GAP)
list.Parent = container
local function header(content, height, font, color, order)
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 0, height)
label.BackgroundTransparency = 1
label.Text = content
label.TextColor3 = color
label.Font = font
label.TextSize = theme.FontSizeSmall or 11
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.LayoutOrder = order
label.Parent = container
return label
end
local self = setmetatable({
_container = container,
_theme = theme,
_options = toList(options.Options or options.Values),
_order = {},
_rows = {},
_callback = options.Callback or options.OnChange,
}, Priority)
self._title = header(text, 16, theme.FontBold, theme.TextPrimary, 1)
if desc then
self._desc = header(desc, 14, theme.FontRegular, theme.TextMuted, 2)
end
self:_assign(options.Default == nil and self._options or options.Default)
self:_render()
if cleanup then
cleanup:Add(container)
end
return self
end
function Priority:_assign(value)
local known = {}
for _, option in ipairs(self._options) do
known[option] = true
end
local order = {}
for _, item in ipairs(toList(value)) do
if known[item] then
known[item] = nil
table.insert(order, item)
end
end
self._order = order
end
function Priority:_fire()
if self._callback then
task.spawn(self._callback, self:GetValue())
end
end
function Priority:_move(index, step)
local target = index + step
if target < 1 or target > #self._order then
return
end
self._order[index], self._order[target] = self._order[target], self._order[index]
self:_render()
self:_fire()
end
function Priority:_toggle(option)
local index = table.find(self._order, option)
if index then
table.remove(self._order, index)
else
table.insert(self._order, option)
end
self:_render()
self:_fire()
end
function Priority:_button(parent, content, size, position, color, onClick)
local theme = self._theme
local button = Instance.new("TextButton")
button.Size = size
button.Position = position
button.BackgroundColor3 = theme.ElementHover or theme.Element
button.BorderSizePixel = 0
button.AutoButtonColor = true
button.Text = content
button.TextColor3 = color
button.Font = theme.FontBold
button.TextSize = 11
button.Parent = parent
corner(button, theme)
button.MouseButton1Click:Connect(onClick)
return button
end
function Priority:_row(option, index, layoutOrder)
local theme = self._theme
local row = Instance.new("Frame")
row.Name = "Item_" .. tostring(option)
row.Size = UDim2.new(1, 0, 0, ROW)
row.BackgroundColor3 = theme.Element
row.BorderSizePixel = 0
row.LayoutOrder = layoutOrder
row.Parent = self._container
corner(row, theme)
local badge = self:_button(row, index and tostring(index) or "+", UDim2.new(0, 22, 0, 22), UDim2.new(0, 4, 0, 4), index and Color3.new(1, 1, 1) or theme.TextMuted, function()
self:_toggle(option)
end)
if index then
badge.BackgroundColor3 = theme.Accent or theme.ToggleActive
end
local name = self:_button(row, tostring(option), UDim2.new(1, index and -86 or -36, 1, 0), UDim2.new(0, 32, 0, 0), index and theme.TextPrimary or theme.TextMuted, function()
self:_toggle(option)
end)
name.BackgroundTransparency = 1
name.TextXAlignment = Enum.TextXAlignment.Left
name.TextTruncate = Enum.TextTruncate.AtEnd
if index then
local first = index == 1
local last = index == #self._order
self:_button(row, "▲", UDim2.new(0, 24, 0, 22), UDim2.new(1, -52, 0, 4), first and theme.TextMuted or theme.TextPrimary, function()
self:_move(index, -1)
end)
self:_button(row, "▼", UDim2.new(0, 24, 0, 22), UDim2.new(1, -26, 0, 4), last and theme.TextMuted or theme.TextPrimary, function()
self:_move(index, 1)
end)
end
table.insert(self._rows, row)
end
function Priority:_render()
if not self._container then
return
end
for _, row in ipairs(self._rows) do
row:Destroy()
end
self._rows = {}
local shown = 0
for index, option in ipairs(self._order) do
shown = shown + 1
self:_row(option, index, 10 + shown)
end
for _, option in ipairs(self._options) do
if not table.find(self._order, option) then
shown = shown + 1
self:_row(option, nil, 10 + shown)
end
end
local head = 16 + (self._desc and 14 + GAP or 0)
self._container.Size = UDim2.new(1, 0, 0, head + shown * (ROW + GAP))
local section = self._section
if section and section._updateBodyHeight then
task.defer(function()
section:_updateBodyHeight()
end)
end
end
function Priority:GetValue()
return table.clone(self._order)
end
function Priority:SetValue(value)
self:_assign(value)
self:_render()
self:_fire()
end
function Priority:SetOptions(newOptions)
self._options = toList(newOptions)
self:_assign(self._order)
self:_render()
self:_fire()
end
function Priority:SetTheme(newTheme)
self._theme = newTheme
if self._title then
self._title.TextColor3 = newTheme.TextPrimary
end
if self._desc then
self._desc.TextColor3 = newTheme.TextMuted
end
self:_render()
end
function Priority:Destroy()
if self._container then
self._container:Destroy()
self._container = nil
end
end
return Priority
end
_modules["src/services/ConfigService"] = function()
local HttpService = game:GetService("HttpService")
local ConfigService = {}
ConfigService.__index = ConfigService
function ConfigService.new(options)
options = options or {}
local folderName = options.FolderName or "LiyHubUI"
local fileName = options.FileName or "default_config.json"
local self = setmetatable({
_folderName = folderName,
_fileName = fileName,
_cache = {},
_hasFileSystem = (typeof(writefile) == "function" and typeof(readfile) == "function"),
}, ConfigService)
return self
end
function ConfigService:Set(key, value)
assert(type(key) == "string", "Config key must be a string")
self._cache[key] = value
end
function ConfigService:Get(key, defaultValue)
if self._cache[key] ~= nil then
return self._cache[key]
end
return defaultValue
end
function ConfigService:GetAll()
return table.clone(self._cache)
end
function ConfigService:SetAll(data)
assert(type(data) == "table", "Config data must be a table")
self._cache = table.clone(data)
end
function ConfigService:ExportJSON()
local success, json = pcall(function()
return HttpService:JSONEncode(self._cache)
end)
if success then
return json
end
return "{}"
end
function ConfigService:ImportJSON(jsonString)
if type(jsonString) ~= "string" or #jsonString == 0 then
return false, "Invalid JSON string"
end
local success, decoded = pcall(function()
return HttpService:JSONDecode(jsonString)
end)
if success and type(decoded) == "table" then
self._cache = decoded
return true
end
return false, "Failed to parse JSON"
end
function ConfigService:Save()
local json = self:ExportJSON()
if self._hasFileSystem then
local pcallOk, err = pcall(function()
if typeof(makefolder) == "function" and typeof(isfolder) == "function" then
if not isfolder(self._folderName) then
makefolder(self._folderName)
end
end
writefile(self._folderName .. "/" .. self._fileName, json)
end)
if pcallOk then
return true
else
return false, tostring(err)
end
end
return true
end
function ConfigService:Load()
if self._hasFileSystem then
local filePath = self._folderName .. "/" .. self._fileName
local pcallOk, content = pcall(function()
if typeof(isfile) == "function" and not isfile(filePath) then
return nil
end
return readfile(filePath)
end)
if pcallOk and content and #content > 0 then
return self:ImportJSON(content)
end
end
return true
end
return ConfigService
end
_modules["src/services/IconService"] = function()
local ContentProvider = game:GetService("ContentProvider")
local IconService = {}
local Sheet1 = "136111683851629"
local Sheet2 = "135883070486325"
local DefaultSize = Vector2.new(24, 24)
local Icons = {
focus = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(650, 275) },
target = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(225, 0) },
crosshair = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(725, 75) },
combat = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(125, 25) },
binoculars = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(375, 75) },
palette = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(425, 825) },
globe = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(425, 550) },
user = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(375, 75) },
zap = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(400, 150) },
shield = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(750, 775) },
settings = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(825, 675) },
swords = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(125, 25) },
sword = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(150, 0) },
eye = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(175, 675) },
home = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(650, 275) },
pin = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(325, 800) },
map = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(325, 800) },
skull = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(875, 700) },
star = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(950, 925) },
flame = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(850, 75) },
gem = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(175, 775) },
diamond = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(175, 775) },
package = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(550, 700) },
gamepad = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(300, 650) },
scroll = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(800, 675) },
cart = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(975, 575) },
wrench = { sheet = Sheet2, size = DefaultSize, offset = Vector2.new(50, 475) },
search = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(650, 825) },
info = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(150, 875) },
bell = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(100, 325) },
lock = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(300, 800) },
check = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(175, 450) },
chevron = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(625, 25) },
sliders = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(875, 475) },
moon = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(650, 275) },
sun = { sheet = Sheet1, size = DefaultSize, offset = Vector2.new(425, 825) },
}
local Aliases = {
aim = "focus",
theme = "palette",
visuals = "palette",
spectate = "binoculars",
world = "globe",
universal = "globe",
network = "globe",
server = "globe",
player = "user",
profile = "user",
speed = "zap",
lightning = "zap",
defense = "shield",
parry = "shield",
gear = "settings",
config = "settings",
esp = "eye",
main = "home",
teleport = "pin",
["map-pin"] = "pin",
fire = "flame",
["shopping-cart"] = "cart",
tools = "wrench",
tool = "wrench",
information = "info",
["chevron-down"] = "chevron",
arrow = "chevron",
arrowright = "chevron",
["arrow-right"] = "chevron",
right = "chevron",
book = "scroll",
folder = "package",
list = "sliders",
sword = "swords",
quest = "scroll",
battle = "swords",
loot = "gem",
reward = "gem",
boss = "skull",
farm = "swords",
accept = "check",
layers = "focus",
dark = "moon",
light = "sun",
}
local IconsProxy = setmetatable({}, {
__index = function(_, key)
local s = string.lower(tostring(key))
if Aliases[s] then
return Aliases[s]
end
return tostring(key)
end
})
IconService.UniversalEmotes = IconsProxy
IconService.Emotes = IconsProxy
IconService.Icons = IconsProxy
IconService.RawIcons = Icons
IconService.Aliases = Aliases
IconService.Sheet1 = Sheet1
IconService.Sheet2 = Sheet2
function IconService.Preload()
task.spawn(function()
pcall(function()
ContentProvider:PreloadAsync({
"rbxassetid://" .. Sheet1,
"rbxassetid://" .. Sheet2,
})
end)
end)
end
function IconService.Get(name)
if not name or name == "" then return nil end
local s = string.lower(tostring(name))
if Aliases[s] and Icons[Aliases[s]] then
return Icons[Aliases[s]]
end
if Icons[s] then
return Icons[s]
end
for k, v in pairs(Icons) do
if string.find(s, k) or string.find(k, s) then
return v
end
end
return Icons.focus
end
function IconService.Apply(imageInstance, name, color)
if not imageInstance or not (imageInstance:IsA("ImageLabel") or imageInstance:IsA("ImageButton")) then
return
end
if not name or name == "" then
return
end
local num = tonumber(name)
if num then
imageInstance.Image = "rbxassetid://" .. tostring(num)
imageInstance.ImageRectSize = Vector2.new(0, 0)
imageInstance.ImageRectOffset = Vector2.new(0, 0)
if color then
imageInstance.ImageColor3 = color
end
return
end
local str = tostring(name)
if string.find(str, "rbxasset") or string.find(str, "http") then
imageInstance.Image = str
imageInstance.ImageRectSize = Vector2.new(0, 0)
imageInstance.ImageRectOffset = Vector2.new(0, 0)
if color then
imageInstance.ImageColor3 = color
end
return
end
local data = IconService.Get(str)
if data then
imageInstance.Image = "rbxassetid://" .. data.sheet
imageInstance.ImageRectSize = data.size
imageInstance.ImageRectOffset = data.offset
imageInstance.ScaleType = Enum.ScaleType.Fit
if color then
imageInstance.ImageColor3 = color
end
end
end
function IconService.Resolve(input)
if not input or input == "" then return nil end
local data = IconService.Get(input)
if data then
return "rbxassetid://" .. data.sheet
end
if tonumber(input) then
return "rbxassetid://" .. tostring(input)
end
return input
end
return IconService
end
_modules["src/services/ProfileService"] = function()
local ProfileService = {}
ProfileService.__index = ProfileService
function ProfileService.new(configService)
local self = setmetatable({
_configService = configService,
_profiles = {
["Default"] = {},
},
_activeProfile = "Default",
}, ProfileService)
return self
end
function ProfileService:GetProfiles()
local list = {}
for name, _ in pairs(self._profiles) do
table.insert(list, name)
end
table.sort(list)
return list
end
function ProfileService:GetActiveProfile()
return self._activeProfile
end
function ProfileService:CreateProfile(name)
assert(type(name) == "string" and #name > 0, "Profile name must be a non-empty string")
if not self._profiles[name] then
self._profiles[name] = {}
end
return true
end
function ProfileService:DeleteProfile(name)
if name == "Default" then
return false, "Cannot delete Default profile"
end
if self._profiles[name] then
self._profiles[name] = nil
if self._activeProfile == name then
self:SwitchProfile("Default")
end
return true
end
return false, "Profile does not exist"
end
function ProfileService:SwitchProfile(name)
if not self._profiles[name] then
return false, "Profile does not exist"
end
if self._configService then
self._profiles[self._activeProfile] = self._configService:GetAll()
self._configService:SetAll(self._profiles[name])
end
self._activeProfile = name
return true
end
function ProfileService:SaveActiveProfile()
if self._configService then
self._profiles[self._activeProfile] = self._configService:GetAll()
return self._configService:Save()
end
return true
end
return ProfileService
end
_modules["src/core/Window"] = function()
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
local Panel = deps.Panel
local Progress = deps.Progress
local Popup = deps.Popup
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
local titleText = options.Title or "LiyHub"
local subtitleText = options.Subtitle or "v2.2 Black & White Edition"
local defaultSize = options.Size
if not defaultSize then
defaultSize = sizePreset.DefaultSize
elseif options.Device == nil and detectedDevice ~= "PC" then
if defaultSize == UDim2.fromOffset(740, 490) or defaultSize == UDim2.new(0, 740, 0, 490) or defaultSize == UDim2.new(0, 680, 0, 460) then
defaultSize = sizePreset.DefaultSize
end
end
local toggleKey = options.ToggleKey or Enum.KeyCode.RightControl
local enableMobilePin = options.MobilePin ~= false
local logoAsset = options.Logo or "rbxassetid://6031075936"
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
screenGui.Name = "LiyHubUI_" .. titleText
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
controlsFrame.Size = UDim2.new(0, 138, 0, 30)
controlsFrame.Position = UDim2.new(1, -148, 0, 9)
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
local layoutBtn = Instance.new("TextButton")
layoutBtn.Name = "LayoutToggle"
layoutBtn.Size = UDim2.new(0, 30, 0, 30)
layoutBtn.BackgroundColor3 = controlBtnBg
layoutBtn.AutoButtonColor = false
layoutBtn.Text = ""
layoutBtn.BorderSizePixel = 0
layoutBtn.Active = true
layoutBtn.LayoutOrder = 0
layoutBtn.ZIndex = 21
layoutBtn.Parent = controlsFrame
local layoutCorner = Instance.new("UICorner")
layoutCorner.CornerRadius = UDim.new(0, 8)
layoutCorner.Parent = layoutBtn
local layoutIcon = Instance.new("Frame")
layoutIcon.Name = "LayoutIcon"
layoutIcon.Size = UDim2.fromOffset(16, 14)
layoutIcon.AnchorPoint = Vector2.new(0.5, 0.5)
layoutIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
layoutIcon.BackgroundTransparency = 1
layoutIcon.Active = false
layoutIcon.ZIndex = 22
layoutIcon.Parent = layoutBtn
local function renderLayoutIcon(twoColumns)
layoutIcon:ClearAllChildren()
local color = (self and self._controlIconColor) or controlIconColor
local function block(name, size, pos)
local f = Instance.new("Frame")
f.Name = name
f.Size = size
f.Position = pos
f.BackgroundColor3 = color
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 22
f.Parent = layoutIcon
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, 2)
c.Parent = f
end
if twoColumns then
block("Left", UDim2.fromOffset(7, 14), UDim2.fromOffset(0, 0))
block("Right", UDim2.fromOffset(7, 14), UDim2.fromOffset(9, 0))
else
block("Row1", UDim2.fromOffset(16, 4), UDim2.fromOffset(0, 0))
block("Row2", UDim2.fromOffset(16, 4), UDim2.fromOffset(0, 5))
block("Row3", UDim2.fromOffset(16, 4), UDim2.fromOffset(0, 10))
end
end
renderLayoutIcon(not (tonumber(options.Mode) == 1 or options.TwoColumns == false))
local layoutHovIn = layoutBtn.MouseEnter:Connect(function()
TweenService:Create(layoutBtn, TweenInfo.new(0.12), { BackgroundColor3 = (self and self._controlBtnHover) or controlBtnHover }):Play()
end)
local layoutHovOut = layoutBtn.MouseLeave:Connect(function()
TweenService:Create(layoutBtn, TweenInfo.new(0.12), { BackgroundColor3 = (self and self._controlBtnBg) or controlBtnBg }):Play()
end)
if cleanup then
cleanup:Add(layoutHovIn)
cleanup:Add(layoutHovOut)
end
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
tabGroupsScroll.Size = UDim2.new(1, 0, 1, -8)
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
_liyFitCanvas(tabGroupsScroll, tabGroupsList)
local profileCard = Instance.new("TextButton")
profileCard.Name = "ProfileCard"
profileCard.Size = UDim2.new(1, -16, 0, 46)
profileCard.Position = UDim2.new(0, 8, 1, -52)
profileCard.BackgroundColor3 = theme.SidebarItem
profileCard.AutoButtonColor = false
profileCard.Text = ""
profileCard.BorderSizePixel = 0
profileCard.Active = false
profileCard.Visible = false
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
Panel = Panel,
Progress = Progress,
Popup = Popup,
Divider = Divider,
Banner = Banner,
Progression = Progression,
MobilePin = MobilePin,
ColorPicker = ColorPicker,
},
_tabGroups = {},
_sidebarCollapsed = false,
_forceTwoColumns = (function()
    if tonumber(options.Mode) == 1 then return false end
    if tonumber(options.Mode) == 2 then return true end
    if options.TwoColumns ~= nil then return options.TwoColumns == true end
    return nil
end)(),
_windowMode = tonumber(options.Mode) or ((options.TwoColumns == false) and 1 or 2),
_allTabs = {},
_activeTab = nil,
_toggleKey = toggleKey,
_minimized = false,
_originalSize = defaultSize,
_destroyed = false,
_themeBtn = themeBtn,
_layoutBtn = layoutBtn,
_renderLayoutIcon = renderLayoutIcon,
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
_buildBudget = (tonumber(options.BuildBudget) or (options.BuildBudget == false and 0) or nil),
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
local lastLayout = 0
local layoutClick = layoutBtn.Activated:Connect(function()
local now = os.clock()
if now - lastLayout < 0.25 then return end
lastLayout = now
local toTwo = self._windowMode == 1
self:SetTwoColumnsMode(toTwo)
self:Notify({
Title = "Layout Mode",
Content = toTwo and "Mode 2: two columns (left / right)" or "Mode 1: one column (top to bottom)",
Duration = 2,
})
end)
if cleanup then
cleanup:Add(layoutClick)
end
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
self._mobilePin:SetVisible(true)
self._mobilePin:SetOpenState(true)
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
-- Reads a file without breaking on executors where isfile is missing or throws
local function readConfigFile(path)
if typeof(readfile) ~= "function" then return nil end
if typeof(isfile) == "function" then
local ok, exists = pcall(isfile, path)
if ok and not exists then return nil end
end
local ok, raw = pcall(readfile, path)
if ok and type(raw) == "string" and raw ~= "" then return raw end
return nil
end
-- Writes a file and reads it back, so a failed write is never reported as saved
local function writeConfigFile(folder, fileName, content)
if typeof(writefile) ~= "function" then return false end
if typeof(makefolder) == "function" then
local cur = ""
for part in folder:gmatch("[^/\\]+") do
cur = (cur == "") and part or (cur .. "/" .. part)
local okCheck, exists = false, false
if typeof(isfolder) == "function" then okCheck, exists = pcall(isfolder, cur) end
if not (okCheck and exists) then pcall(makefolder, cur) end
end
end
local path = folder .. "/" .. fileName
if not pcall(writefile, path, content) then return false end
return typeof(readfile) ~= "function" or readConfigFile(path) == content
end
local function cleanProfileName(name)
name = tostring(name or "Default"):gsub("[^%w_%-%s]", "")
if name:gsub("%s", "") == "" then name = "Default" end
return name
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
local written = writeConfigFile(folder, profileName .. ".json", json)
self._inMemoryConfigs = self._inMemoryConfigs or {}
self._inMemoryConfigs[profileName] = json
self._loadedConfigData = serialized
local count = 0
for _ in pairs(serialized) do count = count + 1 end
self:Notify({
Title = written and "Config Saved" or "Config Not Saved",
Content = written and string.format("Profile '%s' saved (%d settings).", profileName, count)
or "Your executor could not write the file. These settings are lost when you leave.",
Duration = written and 2.5 or 5
})
return written, count
end
function Window:LoadConfig(profileName, silent, onlyUnrestored)
profileName = tostring(profileName or "Default"):gsub("[^%w_%-%s]", "")
if profileName == "" then profileName = "Default" end
local folder = self._configFolder or "Liyhub/Configs"
local HttpService = game:GetService("HttpService")
local rawJson = nil
rawJson = readConfigFile(folder .. "/" .. profileName .. ".json")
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
local curAuto, curAutoProf = self:GetAutoLoadConfig()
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
function Window:HasConfig(profileName)
profileName = cleanProfileName(profileName)
if self._inMemoryConfigs and self._inMemoryConfigs[profileName] then return true end
return readConfigFile((self._configFolder or "Liyhub/Configs") .. "/" .. profileName .. ".json") ~= nil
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
local written = writeConfigFile(folder, "_autoload.json", payload)
self._autoloadData = payload
return written
end
function Window:GetAutoLoadConfig()
local folder = self._configFolder or "Liyhub/Configs"
local raw = readConfigFile(folder .. "/_autoload.json")
if not raw then raw = self._autoloadData end
if raw then
local HttpService = game:GetService("HttpService")
local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
if ok and type(data) == "table" then
local profile = data.profile or "Default"
-- Older versions could store "Default" although only a named config was saved: use that one
if data.enabled == true and not self:HasConfig(profile) then
local only = nil
for _, name in ipairs(self:GetConfigList()) do
if self:HasConfig(name) then
if only then only = nil break end
only = name
end
end
if only then profile = only end
end
return data.enabled == true, profile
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
raw = readConfigFile(folder .. "/" .. prof .. ".json")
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
self._mobilePin:SetUserText("Liyhub")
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
self._mobilePin:SetVisible(true)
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
self._profileCard.Visible = false
self._profileCard.Active = false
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
self._forceTwoColumns = enabled
self._windowMode = enabled and 2 or 1
for _, tab in ipairs(self._allTabs or {}) do
if tab._layoutEngine and tab._layoutEngine.SetTwoColumns then
tab._layoutEngine:SetTwoColumns(enabled)
end
end
if self._layoutModeDropdown then
self._layoutModeDropdown:SetValue(enabled and "2 Columns (Split View)" or "1 Column (Single Flow)")
end
if self._renderLayoutIcon then
self._renderLayoutIcon(enabled)
end
end
function Window:SetMode(mode)
local m = tonumber(mode) == 1 and 1 or 2
self:SetTwoColumnsMode(m == 2)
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
self._layoutModeDropdown:SetValue(isTwoCols and "2 Columns (Split View)" or "1 Column (Single Flow)")
end
if self._scaleSlider and self._scaleSlider.SetValue then
local targetVal = math.floor((preset.Scale * 100) + 0.5)
self._scaleSlider:SetValue(targetVal)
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
self._scaleSlider:SetValue(targetVal)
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
local serverUrl = options.ServerUrl or options.AuthUrl or genv.LiyHubServerUrl or _G.LiyHubServerUrl or "http://localhost:3000"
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
Title = "Hidden User (@hidden)",
Content = string.format("User ID: Hidden\nAccount Age: %s\nRoblox Status: %s", accountAgeStr, accountStatusStr),
})
accountSec:CreateButton({
Name = "Copy User ID",
Desc = "Roblox Account Identifier: Hidden",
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
Content = string.format("License Key: %s\nValid Time: %s\nTotal Executions: %s", tostring(drmDisplayKey or "No Key Detected"), tostring(drmRemaining), tostring(executionsCount) .. " executions"),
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
-- The profile in use: the auto loaded one first, then whatever was typed, picked or saved last
local currentProfileName = autoEnabled and cleanProfileName(autoProf) or "Default"
local profileInput, savedConfigDropdown
local function selectProfile(name)
currentProfileName = cleanProfileName(name)
savedConfigDropdown:SetOptions(self:GetConfigList())
if self:HasConfig(currentProfileName) or currentProfileName == "Default" then
savedConfigDropdown:SetValue(currentProfileName, false)
end
profileInput:SetValue(currentProfileName, false)
-- Auto Load always restores the selected config
if self._autoLoadToggle and self._autoLoadToggle:GetValue() and self:HasConfig(currentProfileName) then
self:SetAutoLoadConfig(true, currentProfileName)
end
end
profileInput = cfgSec:CreateInput({
IgnoreConfig = true,
Name = "Profile Name",
Placeholder = "Enter config name...",
Default = currentProfileName,
Callback = function(text)
if type(text) == "string" and #text > 0 then
currentProfileName = cleanProfileName(text)
end
end
})
savedConfigDropdown = cfgSec:CreateDropdown({
IgnoreConfig = true,
Name = "Select Saved Config",
Options = self:GetConfigList(),
Default = currentProfileName,
Callback = function(val)
if type(val) == "string" and #val > 0 then
selectProfile(val)
end
end
})
cfgSec:CreateButtonGroup({
Buttons = {
{
Name = "Save Config",
Callback = function()
self:SaveConfig(currentProfileName)
selectProfile(currentProfileName)
end
},
{
Name = "Load Config",
Callback = function()
if self:LoadConfig(currentProfileName) then
selectProfile(currentProfileName)
end
end
},
{
Name = "Delete",
Callback = function()
if self:DeleteConfig(savedConfigDropdown:GetValue() or currentProfileName) then
selectProfile("Default")
end
end
}
}
})
self._autoLoadToggle = cfgSec:CreateToggle({
IgnoreConfig = true,
Name = "Auto Load Config",
Desc = "Automatically restore the selected config on script startup.",
Default = autoEnabled,
Callback = function(state)
-- Nothing saved under this name yet: save the current settings, or there would be nothing to load
if state and not self:HasConfig(currentProfileName) then
self:SaveConfig(currentProfileName)
end
local pName = currentProfileName
local written = self:SetAutoLoadConfig(state, pName)
if state then selectProfile(pName) end
self:Notify({
Title = "Auto Load",
Content = not written and "Your executor could not write the file, so Auto Load will not work."
or state and string.format("Auto-load enabled for profile '%s'.", pName) or "Auto-load disabled.",
Duration = written and 2 or 5
})
end
})
local devSec = settingsTab:CreateSection("Device Layout Presets")
local initialTwo = (self._forceTwoColumns ~= nil) and self._forceTwoColumns or (self._currentDevice ~= "Android")
local layoutModeDropdown = devSec:CreateDropdown({
IgnoreConfig = true,
Name = "Layout Structure Mode",
Options = { "2 Columns (Split View)", "1 Column (Single Flow)" },
Default = initialTwo and "2 Columns (Split View)" or "1 Column (Single Flow)",
Callback = function(choice)
local isTwo = string.find(choice, "2") ~= nil
self:SetTwoColumnsMode(isTwo)
self:Notify({
Title = "Layout Mode",
Content = isTwo and "Layout structure switched to 2 Columns (Split View)" or "Layout structure switched to 1 Column (Single Flow)",
Duration = 2,
})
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
IgnoreConfig = true,
Name = "UI Scale Multiplier",
Min = 70,
Max = 140,
Default = 100,
Unit = "%",
Callback = function(val)
self:SetScale(val / 100, true)
end
})
self._scaleSlider = scaleSlider
local ifSec = settingsTab:CreateSection("Interface Management")
ifSec:CreateKeybind({
IgnoreConfig = true,
Name = "Menu Toggle Keybind",
Default = Enum.KeyCode.RightControl,
Callback = function(key)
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
_tabsList = tList,
}, TabGroup)
local function updateTabsHeight()
local count = #tabGroupObj._tabs
local calculatedH = count > 0 and (count * 32 + (count - 1) * 3) or 0
local h = math.max(tList.AbsoluteContentSize.Y / _liyScale(tList), calculatedH)
tabsFrame.Size = UDim2.new(1, 0, 0, h)
if not tabGroupObj._collapsed then
groupContainer.Size = UDim2.new(1, 0, 0, 22 + (h > 0 and (3 + h) or 0))
else
groupContainer.Size = UDim2.new(1, 0, 0, 22)
end
end
tabGroupObj._updateTabsHeight = updateTabsHeight
function tabGroupObj:UpdateHeight()
updateTabsHeight()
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
if self._layoutBtn then
self._layoutBtn.BackgroundColor3 = btnBg
if self._renderLayoutIcon then
self._renderLayoutIcon(self._windowMode ~= 1)
end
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
if comp._label then
comp._label.TextColor3 = targetTheme.TextPrimary
end
comp._selectBox.BackgroundColor3 = targetTheme.Element
local sbStroke = comp._selectBox:FindFirstChildOfClass("UIStroke")
if sbStroke then
sbStroke.Color = targetTheme.Border
end
if comp._selectionLabel then
comp._selectionLabel.TextColor3 = targetTheme.TextSecondary
end
if comp._chevron then
comp._chevron.ImageColor3 = targetTheme.TextMuted
end
if comp._listContainer then
comp._listContainer.BackgroundColor3 = targetTheme.Card
local lcStroke = comp._listContainer:FindFirstChildOfClass("UIStroke")
if lcStroke then
lcStroke.Color = targetTheme.Border
end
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
if self._window._forceTwoColumns ~= nil then
twoColumns = self._window._forceTwoColumns
elseif type(options) == "table" and options.TwoColumns ~= nil then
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
activeBar.BackgroundColor3 = isDarkTab and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(0, 130, 220)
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
if self._updateTabsHeight then
self:_updateTabsHeight()
end
task.defer(function()
if self and self._updateTabsHeight then
self:_updateTabsHeight()
end
end)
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
_bodyList = bList,
_collapsed = false,
_components = {},
_itemCount = 0,
_name = sectionName,
}, Section)
local function updateBodyHeight()
local h = bList.AbsoluteContentSize.Y / _liyScale(sBody)
if h == 0 and sBody then
local calcH = 0
for _, child in ipairs(sBody:GetChildren()) do
if child:IsA("GuiObject") and child.Visible then
calcH = calcH + child.Size.Y.Offset + bList.Padding.Offset
end
end
if calcH > 0 then calcH = calcH - bList.Padding.Offset end
h = calcH
end
sBody.Size = UDim2.new(1, 0, 0, h)
if not sectionObj._collapsed then
sectionCard.Size = UDim2.new(1, 0, 0, 22 + (h > 0 and (8 + h) or 0) + 18)
else
sectionCard.Size = UDim2.new(1, 0, 0, 40)
end
end
sectionObj._updateBodyHeight = updateBodyHeight
function sectionObj:UpdateHeight()
updateBodyHeight()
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
rowFrame.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 34)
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
target.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 1, 0)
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
local BuildPacer = { mark = os.clock(), budget = 1 / 120 }
local function paceBuild(window)
local budget = window and window._buildBudget
if budget == nil then
budget = BuildPacer.budget
end
if budget <= 0 then
return
end
if os.clock() - BuildPacer.mark < budget then
return
end
if coroutine.isyieldable() then
task.wait()
end
BuildPacer.mark = os.clock()
end
function Section:_registerItem(comp)
self._itemCount = (self._itemCount or 0) + 1
if comp and comp._container then
comp._container.LayoutOrder = self._itemCount
comp._section = self
end
table.insert(self._components, comp)
if self._updateBodyHeight and not self._heightQueued then
self._heightQueued = true
task.defer(function()
self._heightQueued = false
if self._updateBodyHeight then
self:_updateBodyHeight()
end
end)
end
paceBuild(self._window)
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
function Section:CreatePriority(options)
local pri = _require("src/components/Priority").new(
self._body,
options,
self._window._theme,
self._window._cleanup
)
self:_registerItem(pri)
if self._window and self._window.RegisterComponent then
self._window:RegisterComponent(pri, options, self._name, "Priority")
end
return pri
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
function Section:CreatePanel(options)
local pnl = self._window._components.Panel.new(
self._body,
options,
self._window._theme,
self._window._cleanup
)
return self:_registerItem(pnl)
end
Section.AddPanel = Section.CreatePanel
function Section:CreateProgress(options)
local prg = self._window._components.Progress.new(
self._body,
options,
self._window._theme,
self._window._cleanup
)
return self:_registerItem(prg)
end
Section.AddProgress = Section.CreateProgress
Section.CreateProgressBar = Section.CreateProgress
Section.AddProgressBar = Section.CreateProgress
function Section:CreatePopup(options)
local pop = self._window._components.Popup.new(
self._body,
options,
self._window._theme,
self._window._cleanup,
self._window
)
return self:_registerItem(pop)
end
Section.AddPopup = Section.CreatePopup
Section.CreatePopupPanel = Section.CreatePopup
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
self._window._components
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
TabGroup.AddTab = TabGroup.CreateTab
Tab.AddSection = Tab.CreateSection
Tab.AddBanner = Tab.CreateBanner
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
Section.AddPriority = Section.CreatePriority
Section.AddKeybind = Section.CreateKeybind
Section.AddParagraph = Section.CreateParagraph
Section.AddDivider = Section.CreateDivider
Section.AddBanner = Section.CreateBanner
Section.AddProgression = Section.CreateProgression
Section.AddColorPicker = Section.CreateColorPicker
Section.AddRow = Section.CreateRow
Section.AddLabel = Section.CreateLabel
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
function Section:CreateSubSection(title)
self:CreateDivider()
return self:CreateLabel({ Name = tostring(title or "") })
end
Tab.Activate = Tab._activate
Tab.Select = Tab._activate
Section.AddSubSection = Section.CreateSubSection
Section.AddSeparator = Section.CreateDivider
Section.CreateSeparator = Section.CreateDivider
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
end
local PureBlackWhite = _require("src/themes/PureBlackWhite")
local PureWhite = _require("src/themes/PureWhite")
local ThemeManager = _require("src/themes/ThemeManager")
local Cleanup = _require("src/core/Cleanup")
local Signals = _require("src/core/Signals")
local TweenUtil = _require("src/core/Tween")
local Layout = _require("src/core/Layout")
local Window = _require("src/core/Window")
local ConfigService = _require("src/services/ConfigService")
local IconService = _require("src/services/IconService")
local ProfileService = _require("src/services/ProfileService")
local Button = _require("src/components/Button")
local ButtonGroup = _require("src/components/ButtonGroup")
local Toggle = _require("src/components/Toggle")
local ToggleGroup = _require("src/components/ToggleGroup")
local Slider = _require("src/components/Slider")
local SliderGroup = _require("src/components/SliderGroup")
local InputComp = _require("src/components/Input")
local InputGroup = _require("src/components/InputGroup")
local Dropdown = _require("src/components/Dropdown")
local DropdownGroup = _require("src/components/DropdownGroup")
local Keybind = _require("src/components/Keybind")
local ColorPicker = _require("src/components/ColorPicker")
local Paragraph = _require("src/components/Paragraph")
local Panel = _require("src/components/Panel")
local Progress = _require("src/components/Progress")
local Popup = _require("src/components/Popup")
local Divider = _require("src/components/Divider")
local Banner = _require("src/components/Banner")
local Progression = _require("src/components/Progression")
local Modal = _require("src/components/Modal")
local MobilePin = _require("src/components/MobilePin")
local PC = _require("src/size/PC")
local Android = _require("src/size/Android")
local Tablet = _require("src/size/Tablet")
local SizeManager = _require("src/size/SizeManager")
local LiyHubUI = {
Version = "2.2.0",
Name = "LiyHub UI",
_activeWindows = {},
_themeManager = ThemeManager,
_sizeManager = SizeManager,
Icons = IconService and (IconService.UniversalEmotes or IconService.Icons),
Emotes = IconService and (IconService.UniversalEmotes or IconService.Emotes or IconService.Icons),
IconService = IconService,
ResolveIcon = IconService and IconService.Resolve,
Sizes = {
PC = PC,
Android = Android,
Tablet = Tablet,
},
_require = _require,
}
function LiyHubUI:CreateWindow(options)
local hub = (type(self) == "table" and self._activeWindows and self) or LiyHubUI
if type(self) == "table" and not self._activeWindows and options == nil then
options = self
end
options = options or {}
local cleanup = Cleanup and Cleanup.new()
local theme = options.Theme or (ThemeManager and ThemeManager:GetTheme())
local deps = {
Theme = theme,
ThemeManager = ThemeManager,
Cleanup = cleanup,
Layout = Layout,
Modal = Modal,
MobilePin = MobilePin,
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
ColorPicker = ColorPicker,
Paragraph = Paragraph,
Panel = Panel,
Progress = Progress,
Popup = Popup,
Divider = Divider,
Banner = Banner,
Progression = Progression,
SizeManager = SizeManager,
IconService = IconService,
}
local win = Window.new(options, deps)
table.insert(hub._activeWindows, win)
return win
end
function LiyHubUI:GetThemeManager()
return self._themeManager or ThemeManager
end
function LiyHubUI:CreateConfigService(options)
if ConfigService then
return ConfigService.new(options)
end
return nil
end
function LiyHubUI:CreateProfileService(configService)
if ProfileService then
return ProfileService.new(configService)
end
return nil
end
function LiyHubUI:Notify(options)
if Modal then
local hub = LiyHubUI
local parentGui = nil
if hub._activeWindows and #hub._activeWindows > 0 and hub._activeWindows[1]._screenGui then
parentGui = hub._activeWindows[1]._screenGui
else
local okHui, hui = pcall(function() return gethui and gethui() end)
if okHui and hui then
parentGui = hui
else
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local pgui = player and player:FindFirstChildOfClass("PlayerGui")
parentGui = pgui or game:GetService("CoreGui")
end
end
if parentGui then
local theme = ThemeManager and ThemeManager:GetTheme()
Modal.Notify(parentGui, options, theme)
end
end
end
function LiyHubUI:CreateNotification()
return {
new = function(opt)
return self:Notify(opt)
end,
Notify = function(opt)
return self:Notify(opt)
end,
}
end
LiyHubUI.Create = LiyHubUI.CreateWindow
LiyHubUI.Notification = LiyHubUI.CreateNotification
LiyHubUI.CreateNotifier = LiyHubUI.CreateNotification
pcall(function()
if getgenv then
getgenv().__LIYHUB_UI_V2_LIB = LiyHubUI
end
end)
return LiyHubUI
