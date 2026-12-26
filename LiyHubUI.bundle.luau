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
local _liyScaleMemo = nil
local function _liyScale(gui)
local memo = _liyScaleMemo
local above = memo and gui.Parent and gui.Parent.Parent
if above then
local known = memo[above]
if not known then
_liyScaleMemo = nil
known = _liyScale(above)
_liyScaleMemo = memo
memo[above] = known
end
return known
end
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
local _liyGood = { on = true, active = true, ready = true, running = true, enabled = true, done = true }
local _liyQuiet = { off = true, idle = true, none = true, ["-"] = true, disabled = true }
-- on/ready reads green, off/idle/empty fades back, everything else stays bright
local function _liyStatPaint(label, theme)
local word = string.lower(label.Text)
local good = (theme.IsLight == true or theme.Name == "Pure White") and theme.Success:Lerp(Color3.new(0, 0, 0), 0.4) or theme.Success
label.TextColor3 = _liyGood[word] and good or _liyQuiet[word] and theme.TextMuted or theme.TextPrimary
end
local function _liyShade(theme)
local light = theme.IsLight == true or theme.Name == "Pure White"
return ColorSequence.new(Color3.new(1, 1, 1), light and Color3.fromRGB(228, 230, 236) or Color3.fromRGB(212, 214, 220))
end
local _liySetIdentity = setthreadidentity or setidentity or set_thread_identity
local function _liyExecutorName()
local okEnv, env = pcall(function() return getgenv() end)
env = okEnv and type(env) == "table" and env or _G
if type(env.Liyhub_ForceExecutor) == "string" and env.Liyhub_ForceExecutor ~= "" then
return env.Liyhub_ForceExecutor
end
for _, reader in ipairs({ identifyexecutor or false, getexecutorname or false, identify_executor or false, get_executor_name or false }) do
if type(reader) == "function" then
local ok, name = pcall(reader)
if ok and type(name) == "string" and name ~= "" then
return name
end
end
end
for _, name in ipairs({ "Xeno", "Solara" }) do
if rawget(env, name) ~= nil or rawget(_G, name) ~= nil then
return name
end
end
return ""
end
local _liyExecutor = string.lower(_liyExecutorName())
local _liyLowIdentity = string.find(_liyExecutor, "solara", 1, true) ~= nil or string.find(_liyExecutor, "xeno", 1, true) ~= nil
-- UI work runs on thread identity 8, on Solara and Xeno on 2 (executors without the function just skip it)
local function _liyIdentity()
if type(_liySetIdentity) == "function" then
pcall(_liySetIdentity, _liyLowIdentity and 2 or 8)
end
end
_liyIdentity()
-- True when this thread may really build UI inside that place
local function _liyCanHold(place)
if typeof(place) ~= "Instance" then
return false
end
local test = Instance.new("Folder")
local ok = pcall(function()
test.Parent = place
local inner = Instance.new("Frame")
inner.Parent = test
inner.Name = "Check"
assert(test.Parent == place and test:FindFirstChild("Check") == inner)
end)
pcall(test.Destroy, test)
return ok
end
-- Hands the frame back to the game once a long job has used up its share of it
local function _liyBreath(mark, budget)
if os.clock() - mark >= budget and coroutine.isyieldable() then
task.wait()
return os.clock()
end
return mark
end
-- Small layout jobs (text fitting) share one queue, so opening a huge tab never runs them all at once
local _liyJobs, _liyBusy = {}, false
local function _liyLater(job)
table.insert(_liyJobs, job)
if _liyBusy then
return
end
_liyBusy = true
task.defer(function()
_liyIdentity()
local mark, index = os.clock(), 1
local memo = {}
while _liyJobs[index] do
_liyScaleMemo = memo
local ok, problem = pcall(_liyJobs[index])
_liyScaleMemo = nil
if not ok then
warn("[Liyhub UI] " .. tostring(problem))
end
index = index + 1
local before = mark
mark = _liyBreath(mark, 0.004)
if mark ~= before then
memo = {}
end
end
table.clear(_liyJobs)
_liyBusy = false
end)
end
-- Room the menu has, in the units its position uses (a phone notch is already left out)
local function _liyScreen(gui)
local size = gui and gui.AbsoluteSize
if size and size.X > 1 and size.Y > 1 then
return size
end
local camera = workspace.CurrentCamera
size = camera and camera.ViewportSize
if size and size.X > 1 and size.Y > 1 then
return size
end
return Vector2.new(1280, 720)
end
local function _liyLum(c)
return c.R * 0.299 + c.G * 0.587 + c.B * 0.114
end
-- Readable text colour on top of a filled shape
local function _liyOn(c)
if _liyLum(c) > 0.55 then
return c:Lerp(Color3.fromRGB(2, 12, 20), 0.84)
end
return Color3.fromRGB(246, 250, 254)
end
-- Accent coloured text, or the normal text colour when the accent is too close to the panel
local function _liyAccentText(theme)
local accent = theme.Accent or Color3.fromRGB(127, 212, 255)
if math.abs(_liyLum(accent) - _liyLum(theme.Card or theme.Element)) < 0.25 then
return theme.TextPrimary
end
return accent
end
-- Button colours: background, hover, pressed, text
local function _liyButton(theme, primary)
local accent = theme.Accent or Color3.fromRGB(127, 212, 255)
if primary then
return accent, accent:Lerp(Color3.new(1, 1, 1), 0.22), accent:Lerp(Color3.new(0, 0, 0), 0.14), _liyOn(accent)
end
local base = theme.Element or Color3.fromRGB(22, 32, 44)
return base:Lerp(accent, 0.015), base:Lerp(accent, 0.06), base:Lerp(accent, 0.015):Lerp(Color3.new(0, 0, 0), 0.18), theme.TextPrimary or _liyAccentText(theme)
end
-- Long names shrink a little before they are cut off
local _liyTextService = game:GetService("TextService")
local function _liyFitLabel(label, maxSize, minSize)
local lastWidth, lastText = nil, nil
local function fit()
if label.AbsoluteSize.X <= 3 then
return
end
local width = math.floor(label.AbsoluteSize.X / _liyScale(label))
local text = label.Text
if width <= 6 or text == "" or (width == lastWidth and text == lastText) then
return
end
lastWidth, lastText = width, text
local size = maxSize
if #text * maxSize < width then
label.TextSize = size
return
end
while size > minSize and _liyTextService:GetTextSize(text, size, label.Font, Vector2.new(4000, 100)).X > width - 1 do
size = size - 1
end
label.TextSize = size
end
local waiting = false
local function queue()
if waiting then
return
end
waiting = true
_liyLater(function()
waiting = false
fit()
end)
end
label:GetPropertyChangedSignal("AbsoluteSize"):Connect(queue)
label:GetPropertyChangedSignal("Text"):Connect(queue)
queue()
end
-- Fill for fields and buttons that sit directly on the window background
local function _liyHeaderFill(theme)
return theme.Background
end
-- Lets a description use up to three lines and grows its row to match
local function _liyWrapDesc(row, label, rowHeight)
label.TextWrapped = true
label.TextYAlignment = Enum.TextYAlignment.Top
local lastWidth, lastText = nil, nil
local function fit()
if label.AbsoluteSize.X <= 10 then
return
end
local width = math.floor(label.AbsoluteSize.X / _liyScale(label))
if width <= 20 or (width == lastWidth and label.Text == lastText) then
return
end
lastWidth, lastText = width, label.Text
local plain = string.gsub(label.Text, "<[^>]+>", "")
local height = 14
if label.TextSize > 12 or #plain * label.TextSize >= width or string.find(plain, "\n", 1, true) then
height = _liyTextService:GetTextSize(plain, label.TextSize, label.Font, Vector2.new(width - 1, 1000)).Y
end
height = math.clamp(math.ceil(height), 14, math.ceil(label.TextSize * 1.2) * 3)
if row.Size.Y.Scale ~= 0 then
height = math.min(height, 15)
end
local extra = height > 18 and height - 14 or 0
label.Size = UDim2.new(label.Size.X.Scale, label.Size.X.Offset, 0, height + 2)
if row.Size.Y.Scale == 0 then
row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, rowHeight + extra)
end
end
local waiting = false
local function queue()
if waiting then
return
end
waiting = true
_liyLater(function()
waiting = false
fit()
end)
end
label:GetPropertyChangedSignal("AbsoluteSize"):Connect(queue)
label:GetPropertyChangedSignal("Text"):Connect(queue)
queue()
end

-- Bordered box behind a control; it brightens on hover and while the control is on
local function _liyTilePaint(box, theme)
local on = box:GetAttribute("LiyOn") == true
local accent = theme.Accent or theme.TextPrimary
local edge = on and theme.Border:Lerp(accent, 0.24) or theme.Border
box.BackgroundTransparency = 0
box.BackgroundColor3 = theme.Card:Lerp(theme.Element, on and 0.85 or 0.45)
box:SetAttribute("LiyEdge", edge)
box:SetAttribute("LiyEdgeHover", theme.Border:Lerp(accent, on and 0.36 or 0.2))
local stroke = box:FindFirstChild("TileStroke")
if stroke then
stroke.Color = edge
end
end
local function _liyTile(box, theme, pad, corner)
box:SetAttribute("LiyTile", true)
local stroke = Instance.new("UIStroke")
stroke.Name = "TileStroke"
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = box
if corner then
local round = Instance.new("UICorner")
round.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
round.Parent = box
end
if pad then
local inset = Instance.new("UIPadding")
inset.PaddingLeft = UDim.new(0, pad)
inset.PaddingRight = UDim.new(0, pad)
inset.Parent = box
box.MouseEnter:Connect(function()
stroke.Color = box:GetAttribute("LiyEdgeHover")
end)
box.MouseLeave:Connect(function()
stroke.Color = box:GetAttribute("LiyEdge")
end)
end
_liyTilePaint(box, theme)
end
local function _liyFieldStroke(field, theme)
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = theme.Border
stroke.Thickness = 1
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = field
return stroke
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
Background = Color3.fromRGB(21, 22, 27),
Header = Color3.fromRGB(24, 26, 31),
Sidebar = Color3.fromRGB(17, 18, 23),
SidebarItem = Color3.fromRGB(28, 30, 36),
SidebarItemActive = Color3.fromRGB(43, 45, 55),
SectionHeader = Color3.fromRGB(32, 34, 42),
Card = Color3.fromRGB(26, 28, 34),
CardHover = Color3.fromRGB(22, 23, 27),
Element = Color3.fromRGB(40, 42, 51),
ElementHover = Color3.fromRGB(49, 52, 62),
ElementActive = Color3.fromRGB(58, 61, 73),
Scrollbar = Color3.fromRGB(58, 61, 70),
Overlay = Color3.fromRGB(0, 0, 0),
Border = Color3.fromRGB(46, 49, 59),
BorderSubtle = Color3.fromRGB(37, 39, 47),
BorderFocus = Color3.fromRGB(233, 234, 238),
BorderWindow = Color3.fromRGB(59, 62, 74),
TextPrimary = Color3.fromRGB(236, 238, 242),
TextSecondary = Color3.fromRGB(169, 173, 183),
TextMuted = Color3.fromRGB(128, 132, 143),
TextDisabled = Color3.fromRGB(74, 78, 88),
Accent = Color3.fromRGB(240, 241, 244),
AccentStep = Color3.fromRGB(240, 241, 244),
AccentStepInactive = Color3.fromRGB(43, 45, 53),
ToggleActive = Color3.fromRGB(240, 241, 244),
ToggleInactive = Color3.fromRGB(22, 23, 28),
ToggleBorderInactive = Color3.fromRGB(78, 82, 95),
ToggleKnob = Color3.fromRGB(13, 14, 17),
ToggleKnobInactive = Color3.fromRGB(128, 132, 143),
SliderTrack = Color3.fromRGB(53, 56, 67),
SliderFill = Color3.fromRGB(240, 241, 244),
Success = Color3.fromRGB(95, 217, 164),
Warning = Color3.fromRGB(245, 200, 105),
Error = Color3.fromRGB(255, 125, 125),
Info = Color3.fromRGB(169, 199, 255),
WindowCornerRadius = UDim.new(0, 10),
CornerRadius = UDim.new(0, 7),
SmallCornerRadius = UDim.new(0, 6),
PillCornerRadius = UDim.new(0, 6),
CardPadding = 14,
ElementPadding = 10,
ElementHeight = 42,
SmallElementHeight = 36,
FontTitle = Enum.Font.GothamBold,
FontHeader = Enum.Font.GothamBold,
FontRegular = Enum.Font.GothamMedium,
FontBold = Enum.Font.GothamBold,
FontSizeTitle = 15,
FontSizeSubtitle = 12,
FontSizeSection = 13,
FontSizeRegular = 13,
FontSizeSmall = 12,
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
PureWhite.Background = Color3.fromRGB(243, 244, 246)
PureWhite.Header = Color3.fromRGB(255, 255, 255)
PureWhite.Sidebar = Color3.fromRGB(243, 244, 246)
PureWhite.SidebarItem = Color3.fromRGB(233, 235, 238)
PureWhite.SidebarItemActive = Color3.fromRGB(220, 223, 229)
PureWhite.SectionHeader = Color3.fromRGB(248, 249, 250)
PureWhite.Card = Color3.fromRGB(255, 255, 255)
PureWhite.CardHover = Color3.fromRGB(248, 249, 250)
PureWhite.Element = Color3.fromRGB(236, 238, 241)
PureWhite.ElementHover = Color3.fromRGB(227, 229, 234)
PureWhite.ElementActive = Color3.fromRGB(214, 217, 223)
PureWhite.Scrollbar = Color3.fromRGB(181, 185, 194)
PureWhite.Border = Color3.fromRGB(221, 224, 229)
PureWhite.BorderSubtle = Color3.fromRGB(230, 232, 236)
PureWhite.BorderFocus = Color3.fromRGB(23, 25, 30)
PureWhite.BorderWindow = Color3.fromRGB(201, 205, 212)
PureWhite.TextPrimary = Color3.fromRGB(21, 23, 28)
PureWhite.TextSecondary = Color3.fromRGB(74, 79, 90)
PureWhite.TextMuted = Color3.fromRGB(106, 112, 124)
PureWhite.TextDisabled = Color3.fromRGB(169, 174, 184)
PureWhite.Accent = Color3.fromRGB(23, 25, 30)
PureWhite.AccentStep = Color3.fromRGB(23, 25, 30)
PureWhite.AccentStepInactive = Color3.fromRGB(214, 217, 223)
PureWhite.ToggleActive = Color3.fromRGB(23, 25, 30)
PureWhite.ToggleInactive = Color3.fromRGB(255, 255, 255)
PureWhite.ToggleBorderInactive = Color3.fromRGB(191, 196, 205)
PureWhite.SliderTrack = Color3.fromRGB(217, 220, 226)
PureWhite.SliderFill = Color3.fromRGB(23, 25, 30)
PureWhite.Button = Color3.fromRGB(23, 25, 30)
PureWhite.ButtonText = Color3.fromRGB(255, 255, 255)
PureWhite.ButtonHover = Color3.fromRGB(43, 46, 54)
PureWhite.ButtonActive = Color3.fromRGB(0, 0, 0)
PureWhite.ButtonSecondary = Color3.fromRGB(227, 229, 234)
PureWhite.ButtonSecondaryText = Color3.fromRGB(23, 25, 30)
PureWhite.ButtonSecondaryHover = Color3.fromRGB(214, 217, 223)
PureWhite.ToggleKnob = Color3.fromRGB(255, 255, 255)
PureWhite.ToggleKnobInactive = Color3.fromRGB(255, 255, 255)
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
DefaultSize = UDim2.fromOffset(760, 500),
MinSize = Vector2.new(560, 380),
MaxSize = Vector2.new(1280, 840),
SidebarWidth = 192,
HeaderHeight = 46,
ModalWidth = 340,
SmallElementHeight = 38,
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
SidebarWidth = 152,
HeaderHeight = 46,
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
DefaultSize = UDim2.fromOffset(680, 460),
MinSize = Vector2.new(430, 310),
MaxSize = Vector2.new(920, 640),
SidebarWidth = 170,
HeaderHeight = 50,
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
DefaultSize = UDim2.fromOffset(760, 500),
MinSize = Vector2.new(560, 380),
MaxSize = Vector2.new(1280, 840),
SidebarWidth = 192,
HeaderHeight = 46,
ModalWidth = 340,
SmallElementHeight = 38,
NormalElementHeight = 46,
Padding = 10,
CornerRadius = 7,
}
local okTab, resTab = pcall(function() return require(script.Parent.Tablet) end)
Tablet = okTab and resTab or {
Name = "Tablet",
Scale = 1.05,
DefaultSize = UDim2.fromOffset(680, 460),
MinSize = Vector2.new(430, 310),
MaxSize = Vector2.new(920, 640),
SidebarWidth = 170,
HeaderHeight = 50,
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
SidebarWidth = 152,
HeaderHeight = 46,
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
local vp = _liyScreen(nil)
local short = math.min(vp.X, vp.Y)
if not isTouch then
return "PC"
end
if isTouch and not isKeyboard then
if short < 600 then
return "Android"
else
return "Tablet"
end
end
if isTouch and isKeyboard then
if short < 520 then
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
leftCol.Size = UDim2.new(0.5, -1, 1, 0)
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
leftPadding.PaddingTop = UDim.new(0, 1)
leftPadding.PaddingBottom = UDim.new(0, 2)
leftPadding.PaddingLeft = UDim.new(0, 1)
leftPadding.PaddingRight = UDim.new(0, 6)
leftPadding.Parent = leftCol
local rightCol = Instance.new("ScrollingFrame")
rightCol.Name = "RightColumn"
rightCol.BackgroundTransparency = 1
rightCol.BorderSizePixel = 0
rightCol.Size = UDim2.new(0.5, 0, 1, 0)
rightCol.Position = UDim2.new(0.5, 0, 0, 0)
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
rightPadding.PaddingTop = UDim.new(0, 1)
rightPadding.PaddingBottom = UDim.new(0, 2)
rightPadding.PaddingLeft = UDim.new(0, 1)
rightPadding.PaddingRight = UDim.new(0, 6)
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
singlePadding.PaddingTop = UDim.new(0, 1)
singlePadding.PaddingBottom = UDim.new(0, 2)
singlePadding.PaddingLeft = UDim.new(0, 1)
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
dialog.Size = UDim2.new(0.85, 0, 0, 150)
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
dPad.PaddingTop = UDim.new(0, 18)
dPad.PaddingBottom = UDim.new(0, 18)
dPad.PaddingLeft = UDim.new(0, 18)
dPad.PaddingRight = UDim.new(0, 18)
dPad.Parent = dialog
local dList = Instance.new("UIListLayout")
dList.SortOrder = Enum.SortOrder.LayoutOrder
dList.Padding = UDim.new(0, 12)
dList.Parent = dialog
local function fitDialog()
dialog.Size = UDim2.new(0.85, 0, 0, dList.AbsoluteContentSize.Y / _liyScale(dialog) + 36)
end
dList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitDialog)
task.defer(fitDialog)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.WindowCornerRadius or UDim.new(0, 18)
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
btnRow.Size = UDim2.new(1, 0, 0, 38)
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
btn.Size = UDim2.new(0, math.clamp(#bText * 9 + 34, 90, 180), 1, 0)
btn.BackgroundColor3 = (_liyButton(theme, isPrimary))
btn.TextColor3 = select(4, _liyButton(theme, isPrimary))
btn.Font = theme.FontBold or Enum.Font.GothamBold
btn.Text = bText
btn.TextSize = theme.FontSizeSmall + 1
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.ZIndex = 103
btn.Parent = btnRow
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = UDim.new(0, 6)
bCorner.Parent = btn
local bStroke = Instance.new("UIStroke")
bStroke.Name = "ButtonStroke"
bStroke.Color = theme.Border
bStroke.Transparency = 1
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
cancelBtn.Size = UDim2.new(0, math.clamp(#cancelText * 9 + 36, 100, 170), 1, 0)
cancelBtn.BackgroundColor3 = theme.Element
cancelBtn.AutoButtonColor = false
cancelBtn.Text = cancelText
cancelBtn.TextColor3 = theme.TextSecondary
cancelBtn.Font = theme.FontBold or Enum.Font.GothamBold
cancelBtn.TextSize = theme.FontSizeSmall + 1
cancelBtn.BorderSizePixel = 0
cancelBtn.ZIndex = 103
cancelBtn.Parent = btnRow
local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = UDim.new(0, 6)
cCorner.Parent = cancelBtn
local cStroke = Instance.new("UIStroke")
cStroke.Name = "ButtonStroke"
cStroke.Color = theme.Border
cStroke.Transparency = 1
cStroke.Thickness = 1
cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
cStroke.Parent = cancelBtn
local confirmBtn = Instance.new("TextButton")
confirmBtn.Name = "ConfirmButton"
confirmBtn.Size = UDim2.new(0, math.clamp(#confirmText * 9 + 36, 100, 170), 1, 0)
confirmBtn.BackgroundColor3 = (_liyButton(theme, true))
confirmBtn.AutoButtonColor = false
confirmBtn.Text = confirmText
confirmBtn.TextColor3 = _liyOn(theme.Accent)
confirmBtn.Font = theme.FontBold or Enum.Font.GothamBold
confirmBtn.TextSize = theme.FontSizeSmall + 1
confirmBtn.BorderSizePixel = 0
confirmBtn.ZIndex = 103
confirmBtn.Parent = btnRow
local cfCorner = Instance.new("UICorner")
cfCorner.CornerRadius = UDim.new(0, 6)
cfCorner.Parent = confirmBtn
local cfStroke = Instance.new("UIStroke")
cfStroke.Name = "ButtonStroke"
cfStroke.Color = theme.Border
cfStroke.Transparency = 1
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
holder.Size = UDim2.new(0, 310, 1, -24)
holder.AnchorPoint = Vector2.new(1, 1)
holder.Position = UDim2.new(1, -12, 1, -12)
holder.BackgroundTransparency = 1
holder.ZIndex = 90
holder.Parent = parentScreenGui
local hList = Instance.new("UIListLayout")
hList.VerticalAlignment = Enum.VerticalAlignment.Bottom
hList.HorizontalAlignment = Enum.HorizontalAlignment.Right
hList.SortOrder = Enum.SortOrder.LayoutOrder
hList.Padding = UDim.new(0, 8)
hList.Parent = holder
local hScale = Instance.new("UIScale")
hScale.Name = "HolderScale"
hScale.Parent = holder
end
local screenNow = _liyScreen(parentScreenGui)
local holderScale = holder:FindFirstChild("HolderScale")
if holderScale then
holderScale.Scale = math.clamp(math.min(screenNow.X, screenNow.Y) / 480, 0.7, 1)
end
local toast = Instance.new("Frame")
toast.Name = "Toast"
local messageHeight = math.clamp(game:GetService("TextService"):GetTextSize(string.gsub(tostring(message), "<[^>]+>", ""), 13, theme.FontRegular, Vector2.new(270, 1000)).Y, 15, 48)
toast.Size = UDim2.new(1, 0, 0, 42 + messageHeight)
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
bar.Size = UDim2.new(0, 4, 1, -24)
bar.Position = UDim2.new(0, 11, 0, 12)
bar.BackgroundColor3 = theme.Accent
bar.BorderSizePixel = 0
bar.ZIndex = 92
bar.Parent = toast
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = UDim.new(1, 0)
bCorner.Parent = bar
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -40, 0, 18)
titleLabel.Position = UDim2.new(0, 24, 0, 11)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = title
titleLabel.TextColor3 = isDark and (theme.TextPrimary or Color3.fromRGB(255, 255, 255)) or Color3.fromRGB(18, 20, 24)
titleLabel.Font = theme.FontBold or Enum.Font.GothamBold
titleLabel.TextSize = theme.FontSizeSmall + 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.ZIndex = 92
titleLabel.Parent = toast
local msgLabel = Instance.new("TextLabel")
msgLabel.Name = "Message"
msgLabel.Size = UDim2.new(1, -36, 0, messageHeight)
msgLabel.Position = UDim2.new(0, 24, 0, 30)
msgLabel.TextWrapped = true
msgLabel.TextYAlignment = Enum.TextYAlignment.Top
msgLabel.BackgroundTransparency = 1
msgLabel.Text = message
msgLabel.TextColor3 = isDark and (theme.TextSecondary or Color3.fromRGB(160, 160, 172)) or Color3.fromRGB(80, 85, 96)
msgLabel.Font = theme.FontRegular or Enum.Font.GothamMedium
msgLabel.TextSize = 13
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
local TextService = game:GetService("TextService")
local SIZE = 44
-- Small screens shrink the whole window; the button stays big enough for a thumb
local MIN_SCALE = 0.85
local function palette(isDark, theme)
theme = theme or {}
if isDark then
return {
bg = theme.Background or Color3.fromRGB(21, 22, 27),
bgHover = theme.Element or Color3.fromRGB(40, 42, 51),
ring = Color3.fromRGB(255, 255, 255),
text = theme.TextPrimary or Color3.fromRGB(240, 241, 245),
sub = theme.TextSecondary or Color3.fromRGB(170, 174, 186),
dotOn = Color3.fromRGB(61, 214, 130),
dotOff = Color3.fromRGB(120, 125, 138),
dotBorder = theme.Background or Color3.fromRGB(21, 22, 27),
}
end
return {
bg = Color3.fromRGB(255, 255, 255),
bgHover = Color3.fromRGB(236, 238, 243),
ring = Color3.fromRGB(120, 126, 140),
text = theme.TextPrimary or Color3.fromRGB(23, 25, 30),
sub = theme.TextSecondary or Color3.fromRGB(90, 96, 110),
dotOn = Color3.fromRGB(39, 174, 96),
dotOff = Color3.fromRGB(150, 156, 168),
dotBorder = Color3.fromRGB(255, 255, 255),
}
end
function MobilePin.new(screenGui, window, options, theme, cleanup)
options = options or {}
local logoAsset = options.Logo or options.Icon or theme.DefaultLogo or "rbxassetid://126257104774952"
local isDark = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local colors = palette(isDark, theme)
local boldFont = theme.FontBold or Enum.Font.GothamBold
local plainFont = theme.FontRegular or Enum.Font.GothamMedium
-- "Liyhub | Game name" becomes two lines
local caption = tostring(options.Title or "Liyhub")
local detail = tostring(options.Subtitle or "")
local before, after = string.match(caption, "^%s*([^|]-)%s*|%s*(.-)%s*$")
if before then
caption = before
if detail == "" then
detail = after
end
end
if caption == "" then
caption = "Liyhub"
end
if detail == "" then
detail = "Menu"
end
local function textWidth(text, size, font)
return math.ceil(TextService:GetTextSize(text, size, font, Vector2.new(1000, 100)).X) + 2
end
local captionWidth = math.clamp(math.max(textWidth(caption, 14, boldFont), textWidth(detail, 11, plainFont)), 44, 104)
local width = 46 + captionWidth + 42
local initialPos = options.Position or UDim2.new(0.5, -math.floor(width / 2), 0, 12)
local container = Instance.new("TextButton")
container.Name = "LiyHub_MobilePin"
container.Size = UDim2.fromOffset(width, SIZE)
container.Position = initialPos
container.BackgroundColor3 = colors.bg
container.BackgroundTransparency = 0.25
container.AutoButtonColor = false
container.Text = ""
container.BorderSizePixel = 0
container.ZIndex = 999999
container.Active = true
container.Modal = false
container.Parent = screenGui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = container
local pinScale = Instance.new("UIScale")
pinScale.Name = "PinScale"
pinScale.Scale = 1.0
pinScale.Parent = container
local shade = Instance.new("UIGradient")
shade.Name = "Shade"
shade.Rotation = 90
shade.Color = _liyShade(theme)
shade.Parent = container
-- Glass edge: brighter at the top, almost gone at the bottom
local stroke = Instance.new("UIStroke")
stroke.Name = "BorderStroke"
stroke.Color = colors.ring
stroke.Thickness = 1.2
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = container
local edge = Instance.new("UIGradient")
edge.Rotation = 90
edge.Transparency = NumberSequence.new(0.55, 0.86)
edge.Parent = stroke
local function make(className, name, size, position, parent)
local item = Instance.new(className)
item.Name = name
item.Size = size
item.Position = position
item.BorderSizePixel = 0
item.Active = false
item.ZIndex = 1000001
item.Parent = parent
return item
end
local function round(item)
local itemCorner = Instance.new("UICorner")
itemCorner.CornerRadius = UDim.new(1, 0)
itemCorner.Parent = item
end
local logo = make("ImageLabel", "Logo", UDim2.fromOffset(34, 34), UDim2.new(0, 5, 0.5, -17), container)
logo.BackgroundColor3 = Color3.fromRGB(8, 9, 13)
logo.Image = logoAsset
logo.ScaleType = Enum.ScaleType.Crop
round(logo)
local logoStroke = Instance.new("UIStroke")
logoStroke.Color = Color3.fromRGB(255, 255, 255)
logoStroke.Transparency = 0.72
logoStroke.Thickness = 1
logoStroke.Parent = logo
local dot = make("Frame", "StatusDot", UDim2.fromOffset(9, 9), UDim2.new(0, 30, 0.5, 8), container)
dot.BackgroundColor3 = colors.dotOn
dot.ZIndex = 1000002
round(dot)
local dotStroke = Instance.new("UIStroke")
dotStroke.Color = colors.dotBorder
dotStroke.Thickness = 2
dotStroke.Parent = dot
local function makeText(name, text, size, font, color, y, height)
local item = make("TextLabel", name, UDim2.fromOffset(captionWidth, height), UDim2.new(0, 47, 0.5, y), container)
item.BackgroundTransparency = 1
item.Text = text
item.TextColor3 = color
item.Font = font
item.TextSize = size
item.TextXAlignment = Enum.TextXAlignment.Left
item.TextTruncate = Enum.TextTruncate.AtEnd
return item
end
local label = makeText("Caption", caption, 14, boldFont, colors.text, -16, 17)
local under = makeText("Detail", detail, 11, plainFont, colors.sub, 1, 14)
local divider = make("Frame", "Divider", UDim2.new(0, 1, 0, 18), UDim2.new(1, -36, 0.5, -9), container)
divider.BackgroundColor3 = colors.text
divider.BackgroundTransparency = 0.82
-- Three menu lines; they turn into an X while the window is open
local lines = {}
for index = 1, 3 do
local line = make("Frame", "Line" .. index, UDim2.fromOffset(13, 2), UDim2.new(1, -19, 0.5, (index - 2) * 5), container)
line.AnchorPoint = Vector2.new(0.5, 0.5)
line.BackgroundColor3 = colors.text
round(line)
lines[index] = line
end
local self = setmetatable({
_container = container,
_window = window,
_stroke = stroke,
_dot = dot,
_dotStroke = dotStroke,
_lines = lines,
_caption = label,
_detail = under,
_divider = divider,
_shade = shade,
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
local w = math.max(absSize.X, SIZE)
local h = math.max(absSize.Y, SIZE)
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
self._shade.Color = _liyShade(self._theme)
self._caption.TextColor3 = c.text
self._detail.TextColor3 = c.sub
self._divider.BackgroundColor3 = c.text
self._dotStroke.Color = c.dotBorder
local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
TweenService:Create(self._dot, info, { BackgroundColor3 = self._open and c.dotOn or c.dotOff }):Play()
for index, line in ipairs(self._lines) do
line.BackgroundColor3 = c.text
TweenService:Create(line, info, {
Rotation = self._open and (index - 2) * -45 or 0,
Position = UDim2.new(1, -19, 0.5, self._open and 0 or (index - 2) * 5),
BackgroundTransparency = self._open and index == 2 and 1 or 0,
}):Play()
end
end
-- Follows the see-through setting of the window, a little lighter because it sits on the game itself
function MobilePin:SetGlass(value)
if self._container then
self._container.BackgroundTransparency = math.clamp((tonumber(value) or 0) + 0.13, 0, 0.9)
end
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
local s = math.clamp(tonumber(scaleFactor) or 1.0, MIN_SCALE, 1.5)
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
local TextService = game:GetService("TextService")
local Button = {}
Button.__index = Button
function Button.new(parent, options, theme, cleanup)
options = options or {}
local isActionRow = (options.ButtonText ~= nil) or (options.Description ~= nil and options.Title ~= nil)
local callback = options.Callback or options.OnClick or function() end
local primary = options.Primary == true or options.Accent == true or options.Style == "Primary"
local self = setmetatable({
_theme = theme,
_callback = callback,
_disabled = false,
_isPrimary = primary,
_conns = {},
}, Button)
local container, target
if isActionRow then
local titleText = options.Title or options.Name or "Action"
local descText = options.Description or options.Desc or ""
local btnText = options.ButtonText or options.Text or "Click"
local btnWidth = math.clamp(TextService:GetTextSize(btnText, theme.FontSizeSmall + 1, theme.FontBold, Vector2.new(1000, 100)).X + 28, 76, 140)
container = Instance.new("Frame")
container.Name = "ActionRow_" .. titleText
container.Size = UDim2.new(1, 0, 0, descText ~= "" and 54 or 42)
container.BackgroundColor3 = theme.Element
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
_liyTile(container, theme, 10, true)
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -(btnWidth + 14), 0, 18)
titleLabel.Position = UDim2.new(0, 2, 0, descText ~= "" and 8 or 12)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontRegular
titleLabel.TextSize = theme.FontSizeRegular
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = container
_liyFitLabel(titleLabel, theme.FontSizeRegular, 11)
if descText ~= "" then
local descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, -(btnWidth + 14), 0, 16)
descLabel.Position = UDim2.new(0, 2, 0, 28)
descLabel.BackgroundTransparency = 1
descLabel.Text = descText
descLabel.TextColor3 = theme.TextMuted
descLabel.Font = theme.FontRegular
descLabel.TextSize = theme.FontSizeSmall
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextTruncate = Enum.TextTruncate.AtEnd
descLabel.Active = false
descLabel.Parent = container
_liyWrapDesc(container, descLabel, 54)
end
target = Instance.new("TextButton")
target.Name = "ActionButton"
target.Size = UDim2.new(0, btnWidth, 0, 28)
target.Position = UDim2.new(1, -btnWidth, 0.5, -14)
target.Text = btnText
target.Font = theme.FontBold
target.TextSize = theme.FontSizeSmall + 1
target.ZIndex = 5
target.Parent = container
self._actionBtn = target
self._titleLabel = titleLabel
else
local text = options.Text or options.Name or options.Title or "Button"
container = Instance.new("TextButton")
container.Name = "Button_" .. text
container.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 38)
container.Text = ""
container.Parent = parent
target = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(1, -12, 1, 0)
label.Position = UDim2.new(0, 6, 0, 0)
label.BackgroundTransparency = 1
label.Text = text
label.Font = theme.FontBold
label.TextSize = options.TextSize or theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Center
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Active = false
label.Parent = container
_liyFitLabel(label, options.TextSize or theme.FontSizeRegular, 10)
self._label = label
local arrow = Instance.new("ImageLabel")
arrow.Name = "Arrow"
arrow.Size = UDim2.fromOffset(14, 14)
arrow.Position = UDim2.new(1, -24, 0.5, -7)
arrow.BackgroundTransparency = 1
arrow.Image = "rbxassetid://136111683851629"
arrow.ImageRectSize = Vector2.new(24, 24)
arrow.ImageRectOffset = Vector2.new(625, 25)
arrow.ImageColor3 = theme.TextMuted
arrow.Rotation = -90
arrow.Visible = false
arrow.Active = false
arrow.Parent = container
self._arrow = arrow
local function fitArrow()
arrow.Visible = container.AbsoluteSize.X / _liyScale(container) >= 215
end
container:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitArrow)
fitArrow()
end
target.AutoButtonColor = false
target.BorderSizePixel = 0
target.Active = true
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.PillCornerRadius or UDim.new(1, 0)
corner.Parent = target
local shade = Instance.new("UIGradient")
shade.Name = "Shade"
shade.Rotation = 90
shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(212, 214, 220))
shade.Parent = target
-- Kept for scripts that colour the outline themselves; hidden in the default look
local stroke = Instance.new("UIStroke")
stroke.Name = "ButtonStroke"
stroke.Thickness = 1
stroke.Transparency = 0
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = target
local shine = Instance.new("UIGradient")
shine.Rotation = 90
shine.Transparency = NumberSequence.new(0.84, 0.92)
shine.Parent = stroke
if self._actionBtn then self._actionStroke = stroke else self._stroke = stroke end
self._container = container
self._target = target
self:_paint()
local function tint(pick)
if self._disabled then return end
local palette = self._theme
local bg, hover, active = _liyButton(palette, self._isPrimary)
local info = TweenInfo.new(palette.AnimationFast or 0.15)
if self._arrow then
TweenService:Create(self._arrow, info, { ImageColor3 = pick > 1 and palette.TextSecondary or palette.TextMuted }):Play()
end
TweenService:Create(target, info, { BackgroundColor3 = pick == 1 and bg or pick == 2 and hover or active }):Play()
end
local last = 0
self._conns = {
target.MouseEnter:Connect(function() tint(2) end),
target.MouseLeave:Connect(function() tint(1) end),
target.MouseButton1Down:Connect(function() tint(3) end),
target.MouseButton1Up:Connect(function() tint(2) end),
target.Activated:Connect(function()
local now = os.clock()
if now - last < 0.12 then return end
last = now
if self._disabled then return end
task.spawn(self._callback)
if game:GetService("UserInputService"):GetLastInputType() == Enum.UserInputType.Touch then
task.delay(0.2, tint, 1)
end
end),
}
if cleanup then
for _, conn in ipairs(self._conns) do
cleanup:Add(conn)
end
cleanup:Add(container)
end
return self
end
function Button:_paint()
if self._arrow then self._arrow.ImageColor3 = self._theme.TextMuted end
local bg, _, _, text = _liyButton(self._theme, self._isPrimary)
self._target:SetAttribute("LiyPrimary", self._isPrimary == true)
self._target.BackgroundColor3 = bg
self._target.BackgroundTransparency = self._disabled and 0.5 or 0
local color = self._disabled and self._theme.TextDisabled or text
if self._label then self._label.TextColor3 = color end
if self._actionBtn then self._actionBtn.TextColor3 = color end
local stroke = self._actionStroke or self._stroke
if stroke then stroke.Color = text end
local shade = self._target:FindFirstChild("Shade")
if shade then shade.Color = _liyShade(self._theme) end
end
function Button:SetPrimary(state)
self._isPrimary = state == true
self:_paint()
end
function Button:SetText(text)
if self._label then self._label.Text = text end
if self._actionBtn then self._actionBtn.Text = text end
end
function Button:SetDisabled(state)
self._disabled = state == true
self:_paint()
end
function Button:SetTheme(newTheme)
self._theme = newTheme
if self._actionBtn and self._container then
_liyTilePaint(self._container, newTheme)
if self._titleLabel then self._titleLabel.TextColor3 = newTheme.TextPrimary end
local desc = self._container:FindFirstChild("Description")
if desc then desc.TextColor3 = newTheme.TextMuted end
end
self:_paint()
end
function Button:Destroy()
for _, c in ipairs(self._conns or {}) do
if c and c.Connected then c:Disconnect() end
end
self._conns = {}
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
layout.Padding = UDim.new(0, 8)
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
local gapTotal = (count - 1) * 8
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
local TickSheet = "rbxassetid://136111683851629"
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
container.Size = UDim2.new(1, 0, 0, desc and 54 or 36)
container.BackgroundColor3 = theme.Element
container.BackgroundTransparency = 1
container.AutoButtonColor = false
container.Text = ""
container.BorderSizePixel = 0
container.Active = true
container.Parent = parent
container:SetAttribute("LiyOn", defaultState == true)
_liyTile(container, theme, 10, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
corner.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = desc and UDim2.new(1, -30, 0, 18) or UDim2.new(1, -30, 1, 0)
label.Position = UDim2.new(0, 28, 0, desc and 8 or 0)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontRegular
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Active = false
label.Parent = container
_liyFitLabel(label, theme.FontSizeRegular, 11)
local descLabel = nil
if desc then
descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, -30, 0, 16)
descLabel.Position = UDim2.new(0, 28, 0, 28)
descLabel.BackgroundTransparency = 1
descLabel.Text = desc
descLabel.TextColor3 = theme.TextMuted
descLabel.Font = theme.FontRegular
descLabel.TextSize = theme.FontSizeSmall
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextTruncate = Enum.TextTruncate.AtEnd
descLabel.Active = false
descLabel.Parent = container
_liyWrapDesc(container, descLabel, 54)
end
local switch = Instance.new("Frame")
switch.Name = "Switch"
switch.Size = UDim2.new(0, 18, 0, 18)
switch.Position = desc and UDim2.new(0, 1, 0, 8) or UDim2.new(0, 1, 0.5, -9)
switch.BackgroundColor3 = defaultState and theme.ToggleActive or theme.ToggleInactive
switch.BorderSizePixel = 0
switch.Active = false
switch.Parent = container
local switchCorner = Instance.new("UICorner")
switchCorner.CornerRadius = UDim.new(0, 5)
switchCorner.Parent = switch
local switchStroke = Instance.new("UIStroke")
switchStroke.Name = "SwitchStroke"
switchStroke.Color = defaultState and theme.ToggleActive or theme.ToggleBorderInactive
switchStroke.Thickness = 1
switchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
switchStroke.Parent = switch
local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.Size = UDim2.new(0, 0, 0, 0)
knob.BackgroundTransparency = 1
knob.Position = defaultState and UDim2.new(1, 0, 0.5, 0) or UDim2.new(0, 0, 0.5, 0)
knob.BackgroundColor3 = defaultState and theme.ToggleKnob or theme.ToggleKnobInactive
knob.BorderSizePixel = 0
knob.Active = false
knob.Parent = switch
local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = knob
local tick = Instance.new("ImageLabel")
tick.Name = "Tick"
tick.Size = UDim2.fromOffset(14, 14)
tick.Position = UDim2.new(0.5, -7, 0.5, -7)
tick.BackgroundTransparency = 1
tick.Image = TickSheet
tick.ImageRectSize = Vector2.new(24, 24)
tick.ImageRectOffset = Vector2.new(175, 450)
tick.ImageColor3 = _liyOn(theme.ToggleActive)
tick.ImageTransparency = defaultState and 0 or 1
tick.Parent = switch
local self = setmetatable({
_container = container,
_label = label,
_descLabel = descLabel,
_switch = switch,
_switchStroke = switchStroke,
_knob = knob,
_tick = tick,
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
self._container:SetAttribute("LiyOn", self._state)
_liyTilePaint(self._container, self._theme)
self._tick.ImageColor3 = _liyOn(self._theme.ToggleActive)
self._tick.ImageTransparency = self._state and 0 or 1
local targetKnobColor = self._state and self._theme.ToggleKnob or self._theme.ToggleKnobInactive
local targetKnobPos = self._state and UDim2.new(1, 0, 0.5, 0) or UDim2.new(0, 0, 0.5, 0)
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
self._container:SetAttribute("LiyOn", self._state)
_liyTilePaint(self._container, self._theme)
self._tick.ImageColor3 = _liyOn(self._theme.ToggleActive)
self._tick.ImageTransparency = self._state and 0 or 1
local targetKnobColor = self._state and self._theme.ToggleKnob or self._theme.ToggleKnobInactive
local targetKnobPos = self._state and UDim2.new(1, 0, 0.5, 0) or UDim2.new(0, 0, 0.5, 0)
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
_liyTilePaint(self._container, newTheme)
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
local h = theme.SmallElementHeight or 38
local row = Instance.new("Frame")
row.Name = "ToggleGroup"
row.Size = UDim2.new(1, 0, 0, h)
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.Parent = parent
local layout = Instance.new("UIListLayout")
layout.FillDirection = isDown and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, isDown and 6 or 8)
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
local defaultH = self._theme.SmallElementHeight or 38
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
if t._descLabel then itemH = math.max(itemH, 54) end
if itemH > maxH then maxH = itemH end
end
self._container.Size = UDim2.new(1, 0, 0, maxH)
local gapTotal = (count - 1) * 8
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
if self._isDown and t._descLabel then
t._container:GetPropertyChangedSignal("Size"):Connect(function()
self:_rebalanceSizes()
end)
end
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
container.Size = UDim2.new(1, 0, 0, 52)
container.BackgroundColor3 = theme.Element
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.ClipsDescendants = false
container.Parent = parent
_liyTile(container, theme, 10, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(1, -56, 0, 20)
label.Position = UDim2.new(0, 2, 0, 6)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontRegular
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Parent = container
_liyFitLabel(label, theme.FontSizeRegular, 11)
local track = Instance.new("TextButton")
track.Name = "Track"
track.Size = UDim2.new(1, -4, 0, 22)
track.Position = UDim2.new(0, 2, 0, 27)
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
trackStroke.Transparency = 1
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
knob.BackgroundColor3 = theme.SliderFill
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
knobStroke.Thickness = 0
knobStroke.Parent = knob
local isLightInit = (theme and (theme.IsLight == true or theme.Name == "Pure White"))
local defaultGradient = ColorSequence.new(Color3.fromRGB(118, 123, 136), Color3.new(1, 1, 1))
local fillGrad = Instance.new("UIGradient")
fillGrad.Name = "FillGradient"
fillGrad.Color = customGradient or defaultGradient
fillGrad.Parent = fill
local initRel = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
local valueLabel = Instance.new("TextLabel")
valueLabel.Name = "ValueLabel"
valueLabel.Size = UDim2.new(0, 0, 0, 20)
valueLabel.AutomaticSize = Enum.AutomaticSize.X
valueLabel.Position = UDim2.new(1, 1, 0, 6)
valueLabel.AnchorPoint = Vector2.new(1, 0)
valueLabel.BackgroundColor3 = theme.Element
valueLabel.BorderSizePixel = 0
valueLabel:SetAttribute("LiyChip", true)
local chipCorner = Instance.new("UICorner")
chipCorner.CornerRadius = UDim.new(0, 5)
chipCorner.Parent = valueLabel
local chipPad = Instance.new("UIPadding")
chipPad.PaddingLeft = UDim.new(0, 7)
chipPad.PaddingRight = UDim.new(0, 7)
chipPad.Parent = valueLabel
valueLabel.Text = formatValue(defaultVal, stepVal, suffix, decimals)
local isLightInit = (theme and (theme.IsLight == true or theme.Name == "Pure White"))
valueLabel.TextColor3 = _liyAccentText(theme)
valueLabel.Font = theme.FontBold
valueLabel.TextSize = theme.FontSizeRegular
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
_sliderKnob = knob,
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
valueLabel.TextColor3 = _liyAccentText(self._theme)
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
self._valueLabel.TextColor3 = _liyAccentText(self._theme)
task.spawn(self._callback, val)
end
function Slider:GetValue()
return self._value
end
function Slider:SetTheme(newTheme)
self._theme = newTheme
if self._container then
_liyTilePaint(self._container, newTheme)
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
if self._sliderKnob then
self._sliderKnob.BackgroundColor3 = newTheme.SliderFill
end
if self._knobStroke then
self._knobStroke.Color = newTheme.SliderFill or Color3.fromRGB(0, 170, 255)
end
if self._fillGrad and not self._customGradient then
local isLight = (newTheme and (newTheme.IsLight == true or newTheme.Name == "Pure White"))
self._fillGrad.Color = ColorSequence.new(Color3.new(1, 1, 1))
end
if self._valueLabel then
local rel = (self._value - self._min) / (self._max - self._min)
local isLight = self._theme and (self._theme.IsLight == true or self._theme.Name == "Pure White")
self._valueLabel.TextColor3 = _liyAccentText(self._theme)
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
container.Size = UDim2.new(1, 0, 0, 52)
container.BackgroundColor3 = theme.Card
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 0)
padding.PaddingBottom = UDim.new(0, 0)
padding.PaddingLeft = UDim.new(0, 0)
padding.PaddingRight = UDim.new(0, 0)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.FillDirection = isDown and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, isDown and 6 or 8)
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
local totalH = count * 52 + (count - 1) * 6
self._container.Size = UDim2.new(1, 0, 0, totalH)
for idx, s in ipairs(self._sliders) do
s._container.LayoutOrder = idx
s._container.Size = UDim2.new(1, 0, 0, 52)
end
else
self._container.Size = UDim2.new(1, 0, 0, 52)
local gapTotal = (count - 1) * 8
local widthScale = 1 / count
for idx, s in ipairs(self._sliders) do
s._container.LayoutOrder = idx
s._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 0, 52)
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
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
_liyTile(container, theme, 10, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(0.45, -6, 1, 0)
label.Position = UDim2.new(0, 2, 0, 0)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontRegular
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Parent = container
_liyFitLabel(label, theme.FontSizeRegular, 11)
local boxBg = Instance.new("Frame")
boxBg.Name = "BoxBackground"
boxBg.Size = UDim2.new(0.55, 0, 0, 30)
boxBg.Position = UDim2.new(0.45, 0, 0.5, -15)
boxBg.BackgroundColor3 = theme.Element
boxBg.BorderSizePixel = 0
boxBg.Parent = container
local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = theme.PillCornerRadius or UDim.new(1, 0)
boxCorner.Parent = boxBg
local boxStroke = _liyFieldStroke(boxBg, theme)
local textBox = Instance.new("TextBox")
textBox.Name = "TextBox"
textBox.Size = UDim2.new(1, -20, 1, 0)
textBox.Position = UDim2.new(0, 10, 0, 0)
textBox.BackgroundTransparency = 1
textBox.Text = defaultText
textBox.PlaceholderText = placeholder
textBox.PlaceholderColor3 = theme.TextMuted
textBox.TextColor3 = theme.TextPrimary
textBox.Font = theme.FontRegular
textBox.TextSize = theme.FontSizeSmall + 1
textBox.ClipsDescendants = true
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
boxStroke.Color = self._theme.Accent
TweenService:Create(boxBg, TweenInfo.new(self._theme.AnimationFast or 0.15), {
BackgroundColor3 = self._theme.ElementActive
}):Play()
end)
local focusLostConn = textBox.FocusLost:Connect(function(enterPressed)
boxStroke.Color = self._theme.Border
if self._disabled then return end
TweenService:Create(boxBg, TweenInfo.new(self._theme.AnimationFast or 0.15), {
BackgroundColor3 = self._theme.Element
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
_liyTilePaint(self._container, newTheme)
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._label then
self._label.TextColor3 = newTheme.TextPrimary
end
if self._boxBg then
self._boxBg.BackgroundColor3 = newTheme.Element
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
local h = theme.ElementHeight or 42
local container = Instance.new("Frame")
container.Name = "InputGroup"
container.Size = UDim2.new(1, 0, 0, h)
container.BackgroundColor3 = theme.Card
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 0)
padding.PaddingBottom = UDim.new(0, 0)
padding.PaddingLeft = UDim.new(0, 0)
padding.PaddingRight = UDim.new(0, 0)
padding.Parent = container
local list = Instance.new("UIListLayout")
list.FillDirection = isDown and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0, isDown and 6 or 8)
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
local h = self._theme.ElementHeight or 42
if self._isDown then
local totalH = count * h + (count - 1) * 6
self._container.Size = UDim2.new(1, 0, 0, totalH)
for idx, inp in ipairs(self._inputs) do
inp._container.LayoutOrder = idx
inp._container.Size = UDim2.new(1, 0, 0, h)
end
else
self._container.Size = UDim2.new(1, 0, 0, h)
local gapTotal = (count - 1) * 8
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
local closedH = (hasTitle and 24 + 16 or 0) + (theme.SmallElementHeight or 38)
local container = Instance.new("Frame")
container.Name = "Dropdown_" .. text
container.Size = UDim2.new(1, 0, 0, closedH)
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.ClipsDescendants = false
container.Parent = parent
if hasTitle then
_liyTile(container, theme, 10, true)
local inset = container:FindFirstChildOfClass("UIPadding")
inset.PaddingTop = UDim.new(0, 7)
inset.PaddingBottom = UDim.new(0, 9)
end
local cList = Instance.new("UIListLayout")
cList.SortOrder = Enum.SortOrder.LayoutOrder
cList.Padding = UDim.new(0, 6)
cList.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 18)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = text
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontRegular
titleLabel.TextSize = theme.FontSizeRegular
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Visible = hasTitle
titleLabel.LayoutOrder = 1
titleLabel.Parent = container
_liyFitLabel(titleLabel, theme.FontSizeRegular, 11)
local titlePad = Instance.new("UIPadding")
titlePad.PaddingLeft = UDim.new(0, 2)
titlePad.Parent = titleLabel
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
sbCorner.CornerRadius = theme.PillCornerRadius or UDim.new(1, 0)
sbCorner.Parent = selectBox
_liyFieldStroke(selectBox, theme)
local selectionLabel = Instance.new("TextLabel")
selectionLabel.Name = "SelectionLabel"
selectionLabel.Size = UDim2.new(1, -48, 1, 0)
selectionLabel.Position = UDim2.new(0, 10, 0, 0)
selectionLabel.BackgroundTransparency = 1
selectionLabel.Text = "Select..."
selectionLabel.TextColor3 = theme.TextSecondary
selectionLabel.Font = theme.FontRegular
selectionLabel.TextSize = theme.FontSizeSmall + 1
selectionLabel.TextXAlignment = Enum.TextXAlignment.Left
selectionLabel.TextTruncate = Enum.TextTruncate.AtEnd
selectionLabel.Active = false
selectionLabel.ZIndex = 6
selectionLabel.Parent = selectBox
local chevron = Instance.new("ImageLabel")
chevron.Name = "Chevron"
chevron.Size = UDim2.fromOffset(16, 16)
chevron.Position = UDim2.new(1, -25, 0.5, -8)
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
listContainer.BackgroundColor3 = theme.Background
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
lcList.Padding = UDim.new(0, 6)
lcList.Parent = listContainer
local lcPad = Instance.new("UIPadding")
lcPad.PaddingTop = UDim.new(0, 6)
lcPad.PaddingBottom = UDim.new(0, 6)
lcPad.PaddingLeft = UDim.new(0, 6)
lcPad.PaddingRight = UDim.new(0, 6)
lcPad.Parent = listContainer
local actionsBar = nil
if isMulti and #rawOptions >= 3 then
actionsBar = Instance.new("Frame")
actionsBar.Name = "ActionsBar"
actionsBar.Size = UDim2.new(1, 0, 0, 30)
actionsBar.BackgroundTransparency = 1
actionsBar.LayoutOrder = 1
actionsBar.ZIndex = 26
actionsBar.Parent = listContainer
local abLayout = Instance.new("UIListLayout")
abLayout.FillDirection = Enum.FillDirection.Horizontal
abLayout.SortOrder = Enum.SortOrder.LayoutOrder
abLayout.Padding = UDim.new(0, 6)
abLayout.Parent = actionsBar
local countLabel = Instance.new("TextLabel")
countLabel.Name = "Count"
countLabel.Size = UDim2.new(1, -150, 1, 0)
countLabel.BackgroundTransparency = 1
countLabel.Font = theme.FontRegular
countLabel.TextSize = 12
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.TextTruncate = Enum.TextTruncate.AtEnd
countLabel.ZIndex = 27
countLabel.LayoutOrder = 0
countLabel.Parent = actionsBar
local countPad = Instance.new("UIPadding")
countPad.PaddingLeft = UDim.new(0, 5)
countPad.Parent = countLabel
local selectAllBtn = Instance.new("TextButton")
selectAllBtn.Name = "SelectAll"
selectAllBtn.Size = UDim2.new(0.5, -3, 1, 0)
selectAllBtn.BackgroundColor3 = theme.Element
selectAllBtn.AutoButtonColor = false
selectAllBtn.Text = "Select All"
selectAllBtn.TextColor3 = theme.TextPrimary
selectAllBtn.Font = theme.FontBold
selectAllBtn.TextSize = 12
selectAllBtn.BorderSizePixel = 0
selectAllBtn.ZIndex = 27
selectAllBtn.LayoutOrder = 1
selectAllBtn.Parent = actionsBar
_liyFieldStroke(selectAllBtn, theme)
local saCorner = Instance.new("UICorner")
saCorner.CornerRadius = UDim.new(0, 6)
saCorner.Parent = selectAllBtn
local clearBtn = Instance.new("TextButton")
clearBtn.Name = "Clear"
clearBtn.Size = UDim2.new(0.5, -3, 1, 0)
clearBtn.BackgroundColor3 = theme.Element
clearBtn.AutoButtonColor = false
clearBtn.Text = "Clear"
clearBtn.TextColor3 = theme.TextMuted
clearBtn.Font = theme.FontBold
clearBtn.TextSize = 12
clearBtn.BorderSizePixel = 0
clearBtn.ZIndex = 27
clearBtn.LayoutOrder = 2
clearBtn.Parent = actionsBar
_liyFieldStroke(clearBtn, theme)
local function fitActions()
local wide = actionsBar.AbsoluteSize.X / _liyScale(actionsBar) >= 235
countLabel.Visible = wide
selectAllBtn.Size = wide and UDim2.new(0, 80, 1, 0) or UDim2.new(0.5, -3, 1, 0)
clearBtn.Size = wide and UDim2.new(0, 58, 1, 0) or UDim2.new(0.5, -3, 1, 0)
end
actionsBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitActions)
local clCorner = Instance.new("UICorner")
clCorner.CornerRadius = UDim.new(0, 6)
clCorner.Parent = clearBtn
end
local searchBar = Instance.new("Frame")
searchBar.Name = "SearchBar"
searchBar.Size = UDim2.new(1, 0, 0, 32)
searchBar.BackgroundColor3 = theme.Element
searchBar.BorderSizePixel = 0
searchBar.LayoutOrder = 2
searchBar.ZIndex = 26
searchBar.Visible = (#rawOptions >= 3)
searchBar.Parent = listContainer
local sbBarCorner = Instance.new("UICorner")
sbBarCorner.CornerRadius = UDim.new(0, 6)
sbBarCorner.Parent = searchBar
local sbBarStroke = Instance.new("UIStroke")
sbBarStroke.Name = "BorderStroke"
sbBarStroke.Color = theme.Border
sbBarStroke.Thickness = 1
sbBarStroke.Transparency = 0
sbBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
sbBarStroke.Parent = searchBar
local searchIcon = Instance.new("ImageLabel")
searchIcon.Name = "SearchIcon"
searchIcon.Size = UDim2.fromOffset(14, 14)
searchIcon.Position = UDim2.new(0, 11, 0.5, -7)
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
searchBox.Size = UDim2.new(1, -42, 1, 0)
searchBox.Position = UDim2.new(0, 32, 0, 0)
searchBox.BackgroundTransparency = 1
searchBox.Text = ""
searchBox.PlaceholderText = "Search..."
searchBox.TextColor3 = theme.TextPrimary
searchBox.PlaceholderColor3 = theme.TextMuted
searchBox.Font = theme.FontRegular
searchBox.TextSize = 13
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
_countLabel = actionsBar and actionsBar:FindFirstChild("Count"),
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
optData.button.BackgroundColor3 = self._theme.ElementHover
optData.button.BackgroundTransparency = isChecked and 0 or 1
optData.button:SetAttribute("LiyOpt", isChecked)
optData.label.TextColor3 = isChecked and self._theme.TextPrimary or self._theme.TextSecondary
optData.label.Font = isChecked and self._theme.FontBold or self._theme.FontRegular
optData.check.ImageColor3 = self._isMulti and _liyOn(self._theme.ToggleActive) or _liyAccentText(self._theme)
optData.check.Visible = isChecked
if self._isMulti then
optData.mark.BackgroundColor3 = isChecked and self._theme.ToggleActive or self._theme.ToggleInactive
optData.mark:FindFirstChild("BoxStroke").Color = isChecked and self._theme.ToggleActive or self._theme.ToggleBorderInactive
else
optData.mark.BackgroundColor3 = self._theme.Accent
optData.mark.Visible = isChecked
end
end
if self._countLabel then
local picked = 0
for _, option in ipairs(self._options) do
if self._selected[option] then
picked = picked + 1
end
end
self._countLabel.Text = picked .. " / " .. #self._options .. " selected"
self._countLabel.TextColor3 = self._theme.TextMuted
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
local none = self._scrollFrame:FindFirstChild("Empty")
if visibleCount == 0 and not none then
none = Instance.new("TextLabel")
none.Name = "Empty"
none.Size = UDim2.new(1, -6, 0, 32)
none.BackgroundTransparency = 1
none.Font = self._theme.FontRegular
none.TextSize = self._theme.FontSizeSmall
none.ZIndex = 28
none.Parent = self._scrollFrame
end
if none then
none.Text = #self._options == 0 and "Nothing here yet" or "No results"
none.TextColor3 = self._theme.TextMuted
none.Visible = visibleCount == 0
end
if self._open then
local scrollHeight = math.clamp(visibleCount * 32 + math.max(0, visibleCount - 1) * 2, 32, 202)
self._scrollFrame.Size = UDim2.new(1, 0, 0, scrollHeight)
local extraH = 12 + ((self._actionsBar and self._actionsBar.Visible) and 36 or 0) + ((self._searchBar and self._searchBar.Visible) and 38 or 0)
local totalHeight = scrollHeight + extraH
self._listContainer.Size = UDim2.new(1, 0, 0, totalHeight)
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight + 6 + totalHeight)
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
optBtn.Size = UDim2.new(1, -6, 0, 32)
optBtn.BackgroundColor3 = self._theme.ElementHover
optBtn.BackgroundTransparency = isChecked and 0 or 1
optBtn:SetAttribute("LiyOpt", isChecked)
optBtn.AutoButtonColor = false
optBtn.Text = ""
optBtn.BorderSizePixel = 0
optBtn.Active = true
optBtn.LayoutOrder = idx
optBtn.ZIndex = 27
optBtn.Parent = self._scrollFrame
local obCorner = Instance.new("UICorner")
obCorner.CornerRadius = UDim.new(0, 5)
obCorner.Parent = optBtn
local optLabel = Instance.new("TextLabel")
optLabel.Name = "Label"
optLabel.Size = UDim2.new(1, self._isMulti and -40 or -44, 1, 0)
optLabel.Position = UDim2.new(0, self._isMulti and 34 or 13, 0, 0)
optLabel.BackgroundTransparency = 1
optLabel.Text = optStr
optLabel.TextColor3 = isChecked and self._theme.TextPrimary or self._theme.TextSecondary
optLabel.Font = isChecked and self._theme.FontBold or self._theme.FontRegular
optLabel.TextSize = self._theme.FontSizeSmall + 1
optLabel.TextXAlignment = Enum.TextXAlignment.Left
optLabel.TextTruncate = Enum.TextTruncate.AtEnd
optLabel.Active = false
optLabel.ZIndex = 28
optLabel.Parent = optBtn
local checkIcon = Instance.new("ImageLabel")
checkIcon.Name = "Checkmark"
checkIcon.Size = UDim2.fromOffset(16, 16)
checkIcon.Position = UDim2.new(1, -26, 0.5, -8)
checkIcon.BackgroundTransparency = 1
checkIcon.Image = LucideSheet
checkIcon.ImageRectSize = CheckRectSize
checkIcon.ImageRectOffset = CheckRectOffset
checkIcon.ImageColor3 = _liyAccentText(self._theme)
checkIcon.ScaleType = Enum.ScaleType.Fit
checkIcon.Visible = isChecked
checkIcon.Active = false
checkIcon.ZIndex = 28
checkIcon.Parent = optBtn
local mark = Instance.new("Frame")
mark.BorderSizePixel = 0
mark.Active = false
mark.ZIndex = 28
local markCorner = Instance.new("UICorner")
markCorner.Parent = mark
if self._isMulti then
mark.Name = "Box"
mark.Size = UDim2.fromOffset(16, 16)
mark.Position = UDim2.new(0, 9, 0.5, -8)
markCorner.CornerRadius = UDim.new(0, 4)
local boxStroke = _liyFieldStroke(mark, self._theme)
boxStroke.Name = "BoxStroke"
checkIcon.Size = UDim2.fromOffset(12, 12)
checkIcon.Position = UDim2.new(0.5, -6, 0.5, -6)
checkIcon.ZIndex = 29
checkIcon.Parent = mark
else
mark.Name = "Marker"
mark.Size = UDim2.fromOffset(3, 14)
mark.Position = UDim2.new(0, 4, 0.5, -7)
markCorner.CornerRadius = UDim.new(1, 0)
end
mark.Parent = optBtn
table.insert(self._optionConns, optBtn.MouseEnter:Connect(function()
if not optBtn:GetAttribute("LiyOpt") then
optBtn.BackgroundTransparency = 0.55
optLabel.TextColor3 = self._theme.TextPrimary
end
end))
table.insert(self._optionConns, optBtn.MouseLeave:Connect(function()
if not optBtn:GetAttribute("LiyOpt") then
optBtn.BackgroundTransparency = 1
optLabel.TextColor3 = self._theme.TextSecondary
end
end))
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
mark = mark,
value = opt,
})
end
self:_syncVisuals()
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
selectBox.MouseEnter:Connect(function()
selectBox.BackgroundColor3 = self._theme.ElementHover
end)
selectBox.MouseLeave:Connect(function()
selectBox.BackgroundColor3 = self._theme.Element
end)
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
TweenService:Create(self._chevron, TweenInfo.new(0.15), { Rotation = 180, ImageColor3 = self._theme.TextPrimary }):Play()
self._selectBox:FindFirstChild("BorderStroke").Color = self._theme.Border:Lerp(self._theme.Accent, 0.55)
self._listContainer.Visible = true
if self._searchBox then
self._searchBox.Text = ""
end
self:_filterOptions("")
local itemCount = #self._options
local scrollHeight = math.clamp(itemCount * 32 + math.max(0, itemCount - 1) * 2, 32, 202)
self._scrollFrame.Size = UDim2.new(1, 0, 0, scrollHeight)
local extraH = 12 + ((self._actionsBar and self._actionsBar.Visible) and 36 or 0) + ((self._searchBar and self._searchBar.Visible) and 38 or 0)
local totalHeight = scrollHeight + extraH
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight + 6 + totalHeight)
if self._section and self._section.UpdateHeight then
pcall(function() self._section:UpdateHeight() end)
end
TweenService:Create(self._listContainer, TweenInfo.new(self._theme.AnimationFast), {
Size = UDim2.new(1, 0, 0, totalHeight)
}):Play()
end
function Dropdown:Close()
self._open = false
TweenService:Create(self._chevron, TweenInfo.new(0.15), { Rotation = 0, ImageColor3 = self._theme.TextMuted }):Play()
self._selectBox:FindFirstChild("BorderStroke").Color = self._theme.Border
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
local scrollHeight = math.clamp(itemCount * 32 + math.max(0, itemCount - 1) * 2, 32, 202)
self._scrollFrame.Size = UDim2.new(1, 0, 0, scrollHeight)
local extraH = 12 + ((self._actionsBar and self._actionsBar.Visible) and 36 or 0) + ((self._searchBar and self._searchBar.Visible) and 38 or 0)
local totalHeight = scrollHeight + extraH
self._listContainer.Size = UDim2.new(1, 0, 0, totalHeight)
self._container.Size = UDim2.new(1, 0, 0, self._closedHeight + 6 + totalHeight)
end
end
function Dropdown:SetTheme(newTheme)
self._theme = newTheme
if self._container and self._container:GetAttribute("LiyTile") then
_liyTilePaint(self._container, newTheme)
end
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
self._listContainer.BackgroundColor3 = newTheme.Background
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
sa:FindFirstChild("BorderStroke").Color = newTheme.Border
sa.TextColor3 = newTheme.TextPrimary
end
local cl = self._actionsBar:FindFirstChild("Clear")
if cl then
cl.BackgroundColor3 = newTheme.Element
cl:FindFirstChild("BorderStroke").Color = newTheme.Border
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
row.Size = UDim2.new(1, 0, 0, 24 + (theme.SmallElementHeight or 38))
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
d._container.Size = UDim2.new(widthScale, -math.floor(gapTotal / count), 0, d._container.Size.Y.Offset > 0 and d._container.Size.Y.Offset or d._closedHeight)
end
end
function DropdownGroup:AddDropdown(options)
local d = self._dropdownCtor.new(self._container, options, self._theme, self._cleanup)
table.insert(self._dropdowns, d)
self:_rebalanceSizes()
local busy = false
local function fitRow()
if busy or not d._container then return end
busy = true
local count = #self._dropdowns
local height = 0
for _, item in ipairs(self._dropdowns) do
if item._container then
local h = item._container.Size.Y.Offset
height = math.max(height, h)
item._container.Size = UDim2.new(1 / count, -math.floor((count - 1) * 8 / count), 0, h)
end
end
self._container.Size = UDim2.new(1, 0, 0, height)
busy = false
end
d._container:GetPropertyChangedSignal("Size"):Connect(fitRow)
fitRow()
return d
end
function DropdownGroup:GetDropdowns()
return self._dropdowns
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
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
_liyTile(container, theme, 10, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius
corner.Parent = container
local label = Instance.new("TextLabel")
label.Name = "Label"
label.Size = UDim2.new(0.6, -6, 1, 0)
label.Position = UDim2.new(0, 2, 0, 0)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = theme.TextPrimary
label.Font = theme.FontRegular
label.TextSize = theme.FontSizeRegular
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.Parent = container
_liyFitLabel(label, theme.FontSizeRegular, 11)
local keyButton = Instance.new("TextButton")
keyButton.Name = "KeyButton"
keyButton.Size = UDim2.new(0.4, 0, 0, 28)
keyButton.Position = UDim2.new(0.6, 0, 0.5, -14)
keyButton.BackgroundColor3 = theme.Element
keyButton.AutoButtonColor = false
keyButton.Text = defaultKey.Name
keyButton.TextColor3 = theme.TextPrimary
keyButton.Font = theme.FontBold
keyButton.TextSize = theme.FontSizeSmall
keyButton.BorderSizePixel = 0
keyButton.TextTruncate = Enum.TextTruncate.AtEnd
keyButton.Parent = container
local keyCorner = Instance.new("UICorner")
keyCorner.CornerRadius = theme.PillCornerRadius or UDim.new(1, 0)
keyCorner.Parent = keyButton
_liyFieldStroke(keyButton, theme)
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
BackgroundColor3 = self._theme.Element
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
_liyTilePaint(self._container, newTheme)
local st = self._container:FindFirstChild("BorderStroke")
if st then st.Color = newTheme.Border end
end
if self._label then
self._label.TextColor3 = newTheme.TextPrimary
end
if self._keyButton then
self._keyButton.BackgroundColor3 = newTheme.Element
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
container.Size = UDim2.new(1, 0, 0, 40)
container.BackgroundColor3 = theme.Element
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.ClipsDescendants = true
container.Parent = parent
_liyTile(container, theme, 10, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
corner.Parent = container
local headerBtn = Instance.new("TextButton")
headerBtn.Name = "HeaderButton"
headerBtn.Size = UDim2.new(1, 0, 0, 40)
headerBtn.BackgroundTransparency = 1
headerBtn.AutoButtonColor = false
headerBtn.Text = ""
headerBtn.Active = true
headerBtn.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.new(0, 2, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = name
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontRegular
titleLabel.TextSize = theme.FontSizeRegular
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = headerBtn
local colorChip = Instance.new("Frame")
colorChip.Name = "ColorChip"
colorChip.Size = UDim2.new(0, 30, 0, 18)
colorChip.Position = UDim2.new(1, -31, 0.5, -9)
colorChip.BackgroundColor3 = currentColor
colorChip.BorderSizePixel = 0
colorChip.Active = false
colorChip.Parent = headerBtn
local chipCorner = Instance.new("UICorner")
chipCorner.CornerRadius = UDim.new(0, 6)
chipCorner.Parent = colorChip
local chipStroke = Instance.new("UIStroke")
chipStroke.Color = Color3.fromRGB(255, 255, 255)
chipStroke.Transparency = 0.7
chipStroke.Thickness = 1
chipStroke.Parent = colorChip
local tray = Instance.new("Frame")
tray.Name = "PaletteTray"
tray.Size = UDim2.new(1, -4, 0, 96)
tray.Position = UDim2.new(0, 2, 0, 40 + 4)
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
tag.TextSize = 12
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
valLbl.TextSize = 12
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
local targetH = self._isOpen and (40 + 104) or 40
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
_liyTilePaint(self._container, newTheme)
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
_liyTile(container, theme, nil, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius
corner.Parent = container
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 11)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 14)
padding.PaddingRight = UDim.new(0, 14)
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
titleLabel.TextWrapped = true
titleLabel.AutomaticSize = Enum.AutomaticSize.Y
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
contentLabel.TextSize = theme.FontSizeSmall + 1
contentLabel.LineHeight = 1.12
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
_liyTilePaint(self._container, newTheme)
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
local function paintRow(entry, theme)
entry.frame.BackgroundColor3 = theme.Element
entry.frame.BackgroundTransparency = entry.frame.LayoutOrder % 2 == 1 and 0.1 or 1
entry.keyLabel.TextColor3 = theme.TextSecondary
_liyStatPaint(entry.valueLabel, theme)
end
local function rowText(label)
label.AutomaticSize = Enum.AutomaticSize.Y
label.TextWrapped = true
local inset = Instance.new("UIPadding")
inset.PaddingTop = UDim.new(0, 5)
inset.PaddingBottom = UDim.new(0, 5)
inset.Parent = label
end
local function createRow(self, keyText, valText, order)
local theme = self._theme
local row = Instance.new("Frame")
row.Name = "Row_" .. tostring(keyText)
row.Size = UDim2.new(1, 0, 0, 27)
row.AutomaticSize = Enum.AutomaticSize.Y
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.LayoutOrder = order
row.Parent = self._rowsHolder
row:SetAttribute("LiyRow", true)
local rowCorner = Instance.new("UICorner")
rowCorner.CornerRadius = UDim.new(0, 5)
rowCorner.Parent = row
local div = Instance.new("Frame")
div.Name = "Divider"
div.Size = UDim2.new(1, 0, 0, 1)
div.Position = UDim2.new(0, 0, 0, 0)
div.BackgroundColor3 = theme.ElementActive
div.BorderSizePixel = 0
div.Visible = false
div.Parent = row
local keyLbl = Instance.new("TextLabel")
keyLbl.Name = "Key"
keyLbl.Size = UDim2.new(0.5, -12, 0, 27)
keyLbl.Position = UDim2.new(0, 8, 0, 0)
keyLbl.BackgroundTransparency = 1
keyLbl.Text = tostring(keyText)
keyLbl.TextColor3 = theme.TextSecondary
keyLbl.Font = theme.FontRegular
keyLbl.TextSize = theme.FontSizeSmall + 1
keyLbl.TextXAlignment = Enum.TextXAlignment.Left
rowText(keyLbl)
keyLbl.Parent = row
local valLbl = Instance.new("TextLabel")
valLbl.Name = "Value"
valLbl.Size = UDim2.new(0.5, -12, 0, 27)
valLbl.Position = UDim2.new(0.5, 4, 0, 0)
valLbl.BackgroundTransparency = 1
valLbl.Text = tostring(valText ~= nil and valText or "-")
valLbl.TextColor3 = theme.TextPrimary
valLbl.Font = theme.FontBold
valLbl.TextSize = theme.FontSizeSmall + 1
valLbl.TextXAlignment = Enum.TextXAlignment.Right
rowText(valLbl)
valLbl.Parent = row
local entry = { frame = row, divider = div, keyLabel = keyLbl, valueLabel = valLbl, value = valText }
paintRow(entry, theme)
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
_liyTile(container, theme, nil, false)
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.CornerRadius or UDim.new(0, 7)
corner.Parent = container
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 7)
padding.PaddingLeft = UDim.new(0, 7)
padding.PaddingRight = UDim.new(0, 7)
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
local titleInset = Instance.new("UIPadding")
titleInset.PaddingLeft = UDim.new(0, 8)
titleInset.PaddingRight = UDim.new(0, 8)
titleInset.Parent = titleLabel
local rowsHolder = Instance.new("Frame")
rowsHolder.Name = "Rows"
rowsHolder.Size = UDim2.new(1, 0, 0, 0)
rowsHolder.AutomaticSize = Enum.AutomaticSize.Y
rowsHolder.BackgroundTransparency = 1
rowsHolder.LayoutOrder = 2
rowsHolder.Parent = container
local rowsLayout = Instance.new("UIListLayout")
rowsLayout.SortOrder = Enum.SortOrder.LayoutOrder
rowsLayout.Padding = UDim.new(0, 1)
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
_liyStatPaint(entry.valueLabel, self._theme)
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
_liyTilePaint(self._container, newTheme)
local st = self._container:FindFirstChildOfClass("UIStroke")
if st then st.Color = newTheme.Border end
end
if self._titleLabel then
self._titleLabel.TextColor3 = newTheme.TextPrimary
end
for _, entry in pairs(self._rows) do
paintRow(entry, newTheme)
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
return ColorSequence.new(theme.SliderFill or theme.Accent)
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
local top = hasDesc and 50 or 36
local container = Instance.new("Frame")
container.Name = "Progress_" .. titleText
container.Size = UDim2.new(1, 0, 0, top + DOT + 30)
container.BorderSizePixel = 0
_liyTile(container, theme, nil, false)
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
local stroke = nil
local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(0.55, -14, 0, 18)
titleLbl.Position = UDim2.new(0, 14, 0, 8)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = titleText
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.Font = theme.FontBold
titleLbl.TextSize = theme.FontSizeSmall + 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
titleLbl.Parent = container
local valueLbl = Instance.new("TextLabel")
valueLbl.Name = "Value"
valueLbl.Size = UDim2.new(0.45, -14, 0, 18)
valueLbl.Position = UDim2.new(0.55, 0, 0, 8)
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
descLbl.Size = UDim2.new(1, -28, 0, 14)
descLbl.Position = UDim2.new(0, 14, 0, 27)
descLbl.BackgroundTransparency = 1
descLbl.Text = tostring(descText)
descLbl.TextColor3 = theme.TextMuted
descLbl.Font = theme.FontRegular
descLbl.TextSize = 11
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
_stroke = container:FindFirstChild("TileStroke"),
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
number.TextSize = 11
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
label.TextSize = 11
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
_liyTilePaint(self._container, newTheme)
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
local cardHeight = (hasDesc and 66 or 50) + math.max(0, barHeight - 6)
local container = Instance.new("Frame")
container.Name = "Progress_" .. titleText
container.Size = UDim2.new(1, 0, 0, cardHeight)
container.BorderSizePixel = 0
_liyTile(container, theme, nil, false)
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
local stroke = nil
local titleLbl = Instance.new("TextLabel")
titleLbl.Name = "Title"
titleLbl.Size = UDim2.new(0.62, -14, 0, 18)
titleLbl.Position = UDim2.new(0, 14, 0, 8)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = titleText
titleLbl.TextColor3 = theme.TextPrimary
titleLbl.Font = theme.FontBold
titleLbl.TextSize = theme.FontSizeSmall + 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
titleLbl.Parent = container
local valueLbl = Instance.new("TextLabel")
valueLbl.Name = "Value"
valueLbl.Size = UDim2.new(0.38, -14, 0, 18)
valueLbl.Position = UDim2.new(0.62, 0, 0, 8)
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
descLbl.Size = UDim2.new(1, -28, 0, 14)
descLbl.Position = UDim2.new(0, 14, 0, 27)
descLbl.BackgroundTransparency = 1
descLbl.Text = tostring(descText)
descLbl.TextColor3 = theme.TextMuted
descLbl.Font = theme.FontRegular
descLbl.TextSize = 11
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextTruncate = Enum.TextTruncate.AtEnd
descLbl.Parent = container
end
local track = Instance.new("Frame")
track.Name = "Track"
track.Size = UDim2.new(1, -28, 0, barHeight)
track.Position = UDim2.new(0, 14, 1, -(barHeight + 13))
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
_stroke = container:FindFirstChild("TileStroke"),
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
_liyTilePaint(self._container, newTheme)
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
local GOOD = { "done", "ready", "owned", "complete", "unlocked", "claimed", "finished", "met" }
local NEED = { "missing", "locked", "need", "not ", "incomplete", "required" }
-- true: finished, false: still needed, nil: the status says neither
local function statusState(text)
local s = string.lower(plainText(text or ""))
if string.find(s, "unlocked", 1, true) then
return true
end
for _, word in ipairs(NEED) do
if string.find(s, word, 1, true) then return false end
end
for _, word in ipairs(GOOD) do
if string.find(s, word, 1, true) then return true end
end
return nil
end
local function badge(parent, theme, size, position, icon, z)
local box = Instance.new("Frame")
box.Name = "Badge"
box.Size = UDim2.fromOffset(size, size)
box.Position = position
box.BackgroundColor3 = theme.Element
box.BorderSizePixel = 0
box.ZIndex = z
box.Parent = parent
local round = Instance.new("UICorner")
round.CornerRadius = UDim.new(0, 7)
round.Parent = box
_liyFieldStroke(box, theme)
local image = Instance.new("ImageLabel")
image.Name = "BadgeIcon"
image.Size = UDim2.fromOffset(16, 16)
image.Position = UDim2.new(0.5, -8, 0.5, -8)
image.BackgroundTransparency = 1
image.Image = "rbxassetid://136111683851629"
image.ImageRectSize = Vector2.new(24, 24)
image.ImageRectOffset = Vector2.new(800, 675)
image.ImageColor3 = theme.TextPrimary
image.ZIndex = z + 1
image.Parent = box
if icon then
pcall(function()
_require("src/services/IconService").Apply(image, icon, theme.TextPrimary)
end)
end
return box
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
_iconName = options.Icon,
_onOpen = options.OnOpen,
_onClose = options.OnClose,
}, Popup)
local container = Instance.new("Frame")
container.Name = "Popup_" .. plainText(options.Title or "Details")
container.Size = UDim2.new(1, 0, 0, 54)
container.BorderSizePixel = 0
_liyTile(container, theme, nil, false)
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 6)
corner.Parent = container
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -86, 0, 18)
title.Position = UDim2.new(0, 51, 0, 9)
title.BackgroundTransparency = 1
title.RichText = true
title.Font = theme.FontBold
title.TextSize = theme.FontSizeRegular
title.TextColor3 = theme.TextPrimary
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextTruncate = Enum.TextTruncate.AtEnd
title.Parent = container
local sub = Instance.new("TextLabel")
sub.Name = "Summary"
sub.Size = UDim2.new(1, -86, 0, 15)
sub.Position = UDim2.new(0, 51, 0, 29)
sub.BackgroundTransparency = 1
sub.RichText = true
sub.Font = theme.FontRegular
sub.TextSize = theme.FontSizeSmall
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
self._badge = badge(container, theme, 32, UDim2.new(0, 10, 0.5, -16), options.Icon, 2)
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
self._stroke = container:FindFirstChild("TileStroke")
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
self._stroke.Color = container:GetAttribute("LiyEdgeHover")
TweenService:Create(chevron, hoverInfo, { Position = UDim2.new(1, -10, 0.5, 0) }):Play()
for _, bar in ipairs(chevronBars) do
TweenService:Create(bar, hoverInfo, { BackgroundColor3 = self._theme.TextPrimary }):Play()
end
end)
local hoverOut = button.MouseLeave:Connect(function()
self._stroke.Color = container:GetAttribute("LiyEdge")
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
local overlayCorner = Instance.new("UICorner")
overlayCorner.CornerRadius = theme.WindowCornerRadius or UDim.new(0, 18)
overlayCorner.Parent = overlay
local panel = Instance.new("TextButton")
panel.Name = "Panel"
panel.AutoButtonColor = false
panel.Text = ""
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.new(0.86, 0, 0.88, 0)
panel.BackgroundColor3 = theme.Background
panel.BorderSizePixel = 0
panel.ZIndex = 61
panel.Parent = overlay
local pc = Instance.new("UICorner")
pc.CornerRadius = UDim.new(0, 10)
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
head.Size = UDim2.new(1, -28, 0, 36)
head.Position = UDim2.fromOffset(14, 12)
head.BackgroundTransparency = 1
head.ZIndex = 62
head.Parent = panel
badge(head, theme, 36, UDim2.fromOffset(0, 0), self._iconName, 62)
local rule = Instance.new("Frame")
rule.Name = "Rule"
rule.Size = UDim2.new(1, 0, 0, 1)
rule.Position = UDim2.fromOffset(0, 60)
rule.BackgroundColor3 = theme.Border
rule.BorderSizePixel = 0
rule.ZIndex = 62
rule.Parent = panel
local ruleFill = Instance.new("Frame")
ruleFill.Name = "RuleFill"
ruleFill.Size = UDim2.new(0, 0, 0, 2)
ruleFill.BackgroundColor3 = theme.Success or theme.Accent
ruleFill.BorderSizePixel = 0
ruleFill.ZIndex = 63
ruleFill.Parent = rule
self._ruleFill = ruleFill
local hTitle = label(head, { Name = "Title", Font = theme.FontBold, Size = 15, Color = theme.TextPrimary, FrameSize = UDim2.new(1, -86, 0, 19), Auto = Enum.AutomaticSize.None })
hTitle.Position = UDim2.fromOffset(47, 0)
hTitle.TextTruncate = Enum.TextTruncate.AtEnd
hTitle.TextWrapped = false
local hSub = label(head, { Name = "SubTitle", Font = theme.FontRegular, Size = 12, Color = theme.TextMuted, FrameSize = UDim2.new(1, -86, 0, 16), Auto = Enum.AutomaticSize.None })
hSub.Position = UDim2.fromOffset(47, 20)
hSub.TextTruncate = Enum.TextTruncate.AtEnd
hSub.TextWrapped = false
local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.fromOffset(28, 28)
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, 0, 0, 4)
close.BackgroundColor3 = theme.Element
close.AutoButtonColor = false
close.Text = ""
close.ZIndex = 63
close.Parent = head
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 6)
cc.Parent = close
_liyFieldStroke(close, theme)
close.MouseEnter:Connect(function()
close.BackgroundColor3 = theme.Error or theme.ElementActive
end)
close.MouseLeave:Connect(function()
close.BackgroundColor3 = theme.Element
end)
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
search.Size = UDim2.new(1, -28, 0, 32)
search.Position = UDim2.fromOffset(14, 72)
search.BackgroundColor3 = theme.Element
search.BorderSizePixel = 0
search.ClearTextOnFocus = false
search.PlaceholderText = "Search..."
search.PlaceholderColor3 = theme.TextMuted
search.Text = ""
search.Font = theme.FontRegular
search.TextSize = 13
search.TextColor3 = theme.TextPrimary
search.TextXAlignment = Enum.TextXAlignment.Left
search.ZIndex = 62
search.Parent = panel
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 6)
sc.Parent = search
_liyFieldStroke(search, theme)
local sp = Instance.new("UIPadding")
sp.PaddingLeft = UDim.new(0, 12)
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
pad.PaddingTop = UDim.new(0, 2)
pad.PaddingLeft = UDim.new(0, 14)
pad.PaddingRight = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 12)
pad.Parent = scroll
_liyFitCanvas(scroll, list)
-- the window is only as tall as what is inside it
local function fitPanel()
if self._query ~= "" then
return
end
local hostWidth = host.AbsoluteSize.X / _liyScale(host)
local hostHeight = host.AbsoluteSize.Y / _liyScale(host)
local content = list.AbsoluteContentSize.Y / _liyScale(scroll)
local wanted = scroll.Position.Y.Offset + content + 22
panel.Size = UDim2.fromOffset(math.min(hostWidth * 0.9, 520), math.clamp(wanted, 130, math.max(130, hostHeight * 0.9)))
end
self._fitPanel = fitPanel
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitPanel)
overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPanel)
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
local items = type(p.Items) == "table" and p.Items or {}
local finished, known = 0, 0
for _, item in ipairs(items) do
local state = statusState(item.Status)
if state ~= nil then
known = known + 1
finished = finished + (state and 1 or 0)
end
end
local counted = #items > 0 and known == #items
local progress = counted and (finished .. " of " .. #items .. " done") or ""
local under = rich(p.SubTitle or "")
self._headSub.Text = under == "" and progress or progress == "" and under or under .. "  |  " .. progress
self._ruleFill.Size = UDim2.new(counted and finished / #items or 0, 0, 0, 2)
local showSearch = #items > 5
self._search.Visible = showSearch
local top = showSearch and 112 or 70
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
note.BackgroundColor3 = theme.Card
note.BorderSizePixel = 0
note.LayoutOrder = nextOrder()
note.ZIndex = 62
note.Parent = scroll
local nc = Instance.new("UICorner")
nc.CornerRadius = theme.SmallCornerRadius
nc.Parent = note
local np = Instance.new("UIPadding")
np.PaddingTop = UDim.new(0, 8)
np.PaddingBottom = UDim.new(0, 8)
np.PaddingLeft = UDim.new(0, 10)
np.PaddingRight = UDim.new(0, 10)
np.Parent = note
label(note, { Text = p.Content, Font = theme.FontRegular, Size = 13, Color = theme.TextSecondary })
end
if #items > 0 and (p.LeftHeader or p.RightHeader) then
local headRow = Instance.new("Frame")
headRow.Name = "Columns"
headRow.Size = UDim2.new(1, 0, 0, 14)
headRow.BackgroundTransparency = 1
headRow.LayoutOrder = nextOrder()
headRow.ZIndex = 62
headRow.Parent = scroll
local l = label(headRow, { Text = string.upper(plainText(p.LeftHeader or "")), Rich = false, Font = theme.FontBold, Size = 11, Color = theme.TextMuted, FrameSize = UDim2.new(0.6, 0, 1, 0), Auto = Enum.AutomaticSize.None })
l.Position = UDim2.fromOffset(10, 0)
local r = label(headRow, { Text = string.upper(plainText(p.RightHeader or "")), Rich = false, Font = theme.FontBold, Size = 11, Color = theme.TextMuted, FrameSize = UDim2.new(0.4, -10, 1, 0), Auto = Enum.AutomaticSize.None, AlignX = Enum.TextXAlignment.Right })
r.Position = UDim2.new(0.6, 0, 0, 0)
end
for _, item in ipairs(items) do
local card = Instance.new("Frame")
card.Name = "Item"
card.Size = UDim2.new(1, 0, 0, 0)
card.AutomaticSize = Enum.AutomaticSize.Y
card.BackgroundColor3 = theme.Card:Lerp(theme.Element, 0.45)
card.BorderSizePixel = 0
card.LayoutOrder = nextOrder()
card.ZIndex = 62
card.Parent = scroll
local cc = Instance.new("UICorner")
cc.CornerRadius = theme.SmallCornerRadius
cc.Parent = card
local state = statusState(item.Status)
local statusColor = typeof(item.StatusColor) == "Color3" and item.StatusColor or state == true and theme.Success or state == false and theme.Warning or theme.Accent or Color3.fromRGB(0, 170, 255)
if theme.IsLight == true or theme.Name == "Pure White" then
statusColor = statusColor:Lerp(Color3.new(0, 0, 0), _liyLum(statusColor) > 0.45 and 0.5 or 0)
end
local hasStatus = item.Status and item.Status ~= ""
local cs = Instance.new("UIStroke")
cs.Color = hasStatus and theme.Border:Lerp(statusColor, 0.3) or theme.Border
cs.Thickness = 1
cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
cs.Parent = card
local cp = Instance.new("UIPadding")
cp.PaddingTop = UDim.new(0, 10)
cp.PaddingBottom = UDim.new(0, 11)
cp.PaddingLeft = UDim.new(0, 12)
cp.PaddingRight = UDim.new(0, 11)
cp.Parent = card
local cl = Instance.new("UIListLayout")
cl.SortOrder = Enum.SortOrder.LayoutOrder
cl.Padding = UDim.new(0, 7)
cl.Parent = card
local top = Instance.new("Frame")
top.Name = "Top"
top.Size = UDim2.new(1, 0, 0, 20)
top.BackgroundTransparency = 1
top.LayoutOrder = 1
top.ZIndex = 62
top.Parent = card
local t = label(top, { Text = item.Title or item.Name or "", Font = theme.FontBold, Size = 14, Color = theme.TextPrimary, FrameSize = UDim2.new(1, -130, 1, 0), Auto = Enum.AutomaticSize.None })
t.TextTruncate = Enum.TextTruncate.AtEnd
t.TextWrapped = false
t.TextYAlignment = Enum.TextYAlignment.Center
if item.Status and item.Status ~= "" then
local pill = Instance.new("TextLabel")
pill.Name = "Status"
pill.AutomaticSize = Enum.AutomaticSize.X
pill.Size = UDim2.new(0, 0, 0, 20)
pill.AnchorPoint = Vector2.new(1, 0)
pill.Position = UDim2.new(1, 0, 0, 0)
pill.BackgroundColor3 = statusColor
pill.BackgroundTransparency = 0.86
pill.BorderSizePixel = 0
pill.Font = theme.FontBold
pill.TextSize = 11
pill.TextColor3 = statusColor
pill.Text = plainText(item.Status)
pill.ZIndex = 63
pill.Parent = top
local pcorner = Instance.new("UICorner")
pcorner.CornerRadius = UDim.new(1, 0)
pcorner.Parent = pill
local pillEdge = Instance.new("UIStroke")
pillEdge.Color = statusColor
pillEdge.Transparency = 0.65
pillEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
pillEdge.Parent = pill
local ppad = Instance.new("UIPadding")
ppad.PaddingLeft = UDim.new(0, 8)
ppad.PaddingRight = UDim.new(0, 8)
ppad.Parent = pill
end
if item.Description and item.Description ~= "" then
label(card, { Text = item.Description, Font = theme.FontRegular, Size = 13, Color = theme.TextSecondary, Order = 2 })
end
local missing = item.Missing
if type(missing) == "string" and missing ~= "" then
missing = { missing }
end
if type(missing) == "table" and #missing > 0 then
local needs = Instance.new("Frame")
needs.Name = "Needs"
needs.Size = UDim2.new(1, 0, 0, 0)
needs.AutomaticSize = Enum.AutomaticSize.Y
needs.BackgroundColor3 = theme.Background
needs.BorderSizePixel = 0
needs.LayoutOrder = 3
needs.ZIndex = 62
needs.Parent = card
local needsCorner = Instance.new("UICorner")
needsCorner.CornerRadius = UDim.new(0, 6)
needsCorner.Parent = needs
local needsPad = Instance.new("UIPadding")
needsPad.PaddingTop = UDim.new(0, 7)
needsPad.PaddingBottom = UDim.new(0, 8)
needsPad.PaddingLeft = UDim.new(0, 10)
needsPad.PaddingRight = UDim.new(0, 10)
needsPad.Parent = needs
local needsList = Instance.new("UIListLayout")
needsList.SortOrder = Enum.SortOrder.LayoutOrder
needsList.Padding = UDim.new(0, 4)
needsList.Parent = needs
if p.MissingLabel then
label(needs, { Text = plainText(p.MissingLabel), Rich = false, Font = theme.FontBold, Size = 11, Color = theme.TextMuted, Order = 3 })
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
mark = '<font color="' .. colorToRich(statusColor) .. '">•</font>  '
end
label(needs, { Text = mark .. tostring(text), Rich = true, Font = theme.FontRegular, Size = 13, Color = done == true and theme.TextMuted or theme.TextPrimary, Order = 3 + index })
end
end
table.insert(self._cards, { frame = card, key = string.lower(plainText((item.Title or "") .. " " .. (item.Status or "") .. " " .. (item.Description or ""))) })
end
if p.Footer and p.Footer ~= "" then
label(scroll, { Text = p.Footer, Font = theme.FontRegular, Size = 11, Color = theme.TextMuted, Order = nextOrder() })
end
self:_applyFilter()
self._fitPanel()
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
_liyTilePaint(self._container, newTheme)
self._badge.BackgroundColor3 = newTheme.Element
self._badge:FindFirstChild("BorderStroke").Color = newTheme.Border
self._badge:FindFirstChild("BadgeIcon").ImageColor3 = newTheme.TextPrimary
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
container.BackgroundColor3 = theme.Border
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
self._container.BackgroundColor3 = newTheme.Border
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
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = theme.SectionHeader or theme.Card
header.BackgroundTransparency = 0
header.BorderSizePixel = 0
header.AutoButtonColor = false
header.Text = ""
header.Active = isCollapsible
header.Parent = container
local hPad = Instance.new("UIPadding")
hPad.PaddingLeft = UDim.new(0, 12)
hPad.PaddingRight = UDim.new(0, 12)
hPad.PaddingTop = UDim.new(0, 0)
hPad.Parent = header
local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = theme.CornerRadius
headerCorner.Parent = header
local flat = Instance.new("Frame")
flat.Name = "FlatBottom"
flat.Size = UDim2.new(1, 24, 0, 10)
flat.Position = UDim2.new(0, -12, 1, -10)
flat.BackgroundColor3 = header.BackgroundColor3
flat.BorderSizePixel = 0
flat.Visible = not defaultCollapsed
flat.Parent = header
local line = Instance.new("Frame")
line.Name = "Line"
line.Size = UDim2.new(1, 24, 0, 1)
line.Position = UDim2.new(0, -12, 1, -1)
line.BackgroundColor3 = theme.Border
line.BorderSizePixel = 0
line.Visible = not defaultCollapsed
line.Parent = header
titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -24, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = titleText
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontRegular
titleLabel.TextSize = theme.FontSizeSection or 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = false
titleLabel.Parent = header
if isCollapsible then
arrow = Instance.new("ImageLabel")
arrow.Name = "Arrow"
arrow.Size = UDim2.fromOffset(12, 12)
arrow.Position = UDim2.new(1, -12, 0.5, -6)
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
tPad.PaddingLeft = UDim.new(0, 12)
tPad.PaddingRight = UDim.new(0, 12)
tPad.PaddingTop = UDim.new(0, 8)
tPad.PaddingBottom = UDim.new(0, (buttons and #buttons > 0) and 6 or 12)
tPad.Parent = textContainer
local descLabel = Instance.new("TextLabel")
descLabel.Name = "Description"
descLabel.Size = UDim2.new(1, 0, 0, 0)
descLabel.AutomaticSize = Enum.AutomaticSize.Y
descLabel.BackgroundTransparency = 1
descLabel.Text = text
descLabel.TextColor3 = theme.TextSecondary
descLabel.Font = theme.FontRegular
descLabel.TextSize = theme.FontSizeSmall + 1
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextWrapped = true
descLabel.Active = false
descLabel.Parent = textContainer
local btnConns = {}
if buttons and type(buttons) == "table" and #buttons > 0 then
local btnRow = Instance.new("Frame")
btnRow.Name = "ButtonRow"
btnRow.Size = UDim2.new(1, -24, 0, 40)
btnRow.Position = UDim2.new(0, 12, 0, 0)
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
bAction.BackgroundColor3 = (_liyButton(theme, isAccent))
bAction:SetAttribute("LiyPrimary", isAccent)
bAction.TextColor3 = select(4, _liyButton(theme, isAccent))
bAction.Font = theme.FontBold
bAction.Text = bTitle
bAction.TextSize = theme.FontSizeSmall + 1
bAction.AutoButtonColor = false
bAction.Parent = btnRow
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = UDim.new(0, 6)
bCorner.Parent = bAction
local bStroke = Instance.new("UIStroke")
bStroke.Name = "ButtonStroke"
bStroke.Color = _liyAccentText(theme)
bStroke.Thickness = 1
bStroke.Transparency = 1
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
if self._header then
self._header:FindFirstChild("FlatBottom").Visible = not self._collapsed
self._header:FindFirstChild("Line").Visible = not self._collapsed
end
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
if self._header then
local strip = newTheme.SectionHeader or newTheme.Card
self._header.BackgroundColor3 = strip
self._header:FindFirstChild("FlatBottom").BackgroundColor3 = strip
self._header:FindFirstChild("Line").BackgroundColor3 = newTheme.Border
end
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
local btnBg = (_liyButton(newTheme, false))
local btnTextCol = _liyAccentText(newTheme)
local btnStrokeCol = _liyAccentText(newTheme)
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
headerFrame.Size = UDim2.new(1, 0, 0, 38)
headerFrame.BackgroundTransparency = 1
headerFrame.LayoutOrder = 1
headerFrame.Parent = container
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 18)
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
subLabel.Size = UDim2.new(1, 0, 0, 15)
subLabel.Position = UDim2.new(0, 0, 0, 21)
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
nodeBtn.BackgroundColor3 = (i == initialStep) and accentColor or ((i < initialStep) and (accentColor:Lerp(theme.Card, 0.55)) or (theme.SliderTrack))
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
local initColor = (i <= initialStep) and (i == initialStep and _liyOn(accentColor) or theme.TextPrimary) or (theme.TextMuted)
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
stepLbl.TextColor3 = (i == initialStep) and accentColor or (theme.TextMuted)
stepLbl.Font = (i == initialStep) and (theme.FontBold or Enum.Font.GothamBold) or (theme.FontRegular or Enum.Font.GothamMedium)
stepLbl.TextSize = 11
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
controlsFrame.Size = UDim2.new(1, 0, 0, 36)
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
prevBtn.BackgroundColor3 = (_liyButton(theme, false))
prevBtn.Text = prevText
prevBtn.TextColor3 = _liyAccentText(theme)
prevBtn.Font = theme.FontBold or Enum.Font.GothamBold
prevBtn.TextSize = theme.FontSizeSmall or 10
prevBtn.AutoButtonColor = false
prevBtn.Parent = controlsFrame
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = UDim.new(0, 6)
pCorner.Parent = prevBtn
local pStroke = Instance.new("UIStroke")
pStroke.Name = "ButtonStroke"
pStroke.Color = theme.Border
pStroke.Transparency = 1
pStroke.Thickness = 1
pStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
pStroke.Parent = prevBtn
local nextBtn = Instance.new("TextButton")
nextBtn.Name = "NextButton"
nextBtn.Size = UDim2.new(0.5, -4, 1, 0)
nextBtn.BackgroundColor3 = (_liyButton(theme, false))
nextBtn.Text = nextText
nextBtn.TextColor3 = _liyAccentText(theme)
nextBtn.Font = theme.FontBold or Enum.Font.GothamBold
nextBtn.TextSize = theme.FontSizeSmall or 10
nextBtn.AutoButtonColor = false
nextBtn.Parent = controlsFrame
local nCorner = Instance.new("UICorner")
nCorner.CornerRadius = UDim.new(0, 6)
nCorner.Parent = nextBtn
local nStroke = Instance.new("UIStroke")
nStroke.Name = "ButtonStroke"
nStroke.Color = theme.Border
nStroke.Transparency = 1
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
local targetColor = isActive and self._accentColor or (isCompleted and (self._accentColor:Lerp(self._theme.Card, 0.55)) or (self._theme.SliderTrack or Color3.fromRGB(220, 224, 232)))
local targetIconColor = (isActive or isCompleted) and (isActive and _liyOn(self._accentColor) or self._theme.TextPrimary) or (self._theme.TextMuted or Color3.fromRGB(130, 136, 148))
local targetLabelColor = isActive and self._accentColor or (isCompleted and (self._theme.TextSecondary) or (self._theme.TextMuted or Color3.fromRGB(130, 136, 148)))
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
local ROW = 38
local GAP = 5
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
label.TextSize = height > 16 and theme.FontSizeRegular or theme.FontSizeSmall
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
self._title = header(text, 18, theme.FontRegular, theme.TextPrimary, 1)
if desc then
self._desc = header(desc, 15, theme.FontRegular, theme.TextMuted, 2)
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
button.TextSize = 13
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
_liyTile(row, theme, nil, false)
local badge = self:_button(row, index and tostring(index) or "+", UDim2.new(0, 28, 0, 28), UDim2.new(0, 5, 0, 5), index and _liyOn(theme.Accent or theme.ToggleActive) or theme.TextMuted, function()
self:_toggle(option)
end)
if index then
badge.BackgroundColor3 = theme.Accent or theme.ToggleActive
end
local name = self:_button(row, tostring(option), UDim2.new(1, index and -112 or -46, 1, 0), UDim2.new(0, 42, 0, 0), index and theme.TextPrimary or theme.TextMuted, function()
self:_toggle(option)
end)
name.BackgroundTransparency = 1
name.TextXAlignment = Enum.TextXAlignment.Left
name.TextTruncate = Enum.TextTruncate.AtEnd
if index then
local first = index == 1
local last = index == #self._order
self:_button(row, "▲", UDim2.new(0, 30, 0, 28), UDim2.new(1, -69, 0, 5), first and theme.TextMuted or theme.TextPrimary, function()
self:_move(index, -1)
end)
self:_button(row, "▼", UDim2.new(0, 30, 0, 28), UDim2.new(1, -35, 0, 5), last and theme.TextMuted or theme.TextPrimary, function()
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
local head = 18 + (self._desc and 15 + GAP or 0)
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
-- " name=sheet.column.row " for every icon on the two sheets
local IconData = [[
 a-arrow-down=1.0.0 a-arrow-up=1.1.0 a-large-small=1.0.1 accessibility=1.2.0 activity=1.1.1 ad=1.0.2 air-vent=1.3.0 airplay=1.2.1 alarm-clock=1.2.2 
 alarm-clock-check=1.1.2 alarm-clock-minus=1.0.3 alarm-clock-off=1.4.0 alarm-clock-plus=1.3.1 alarm-smoke=1.1.3 align-center-horizontal=1.0.4 
 align-center-vertical=1.5.0 align-end-horizontal=1.4.1 align-end-vertical=1.3.2 align-horizontal-distribute-center=1.2.3 
 align-horizontal-distribute-end=1.1.4 align-horizontal-distribute-start=1.0.5 align-horizontal-justify-center=1.6.0 align-horizontal-justify-end=1.5.1 
 align-horizontal-justify-start=1.4.2 align-horizontal-space-around=1.3.3 align-horizontal-space-between=1.2.4 align-start-horizontal=1.1.5 
 align-start-vertical=1.0.6 align-vertical-distribute-center=1.7.0 align-vertical-distribute-end=1.6.1 align-vertical-distribute-start=1.5.2 
 align-vertical-justify-center=1.4.3 align-vertical-justify-end=1.3.4 align-vertical-justify-start=1.2.5 align-vertical-space-around=1.1.6 
 align-vertical-space-between=1.0.7 ambulance=1.8.0 ampersand=1.7.1 ampersands=1.6.2 amphora=1.5.3 anchor=1.4.4 angle=1.3.5 antenna=1.2.6 anvil=1.1.7 
 aperture=1.0.8 app-window=1.8.1 app-window-mac=1.9.0 apple=1.7.2 archive=1.4.5 archive-restore=1.6.3 archive-x=1.5.4 armchair=1.3.6 
 armenian-dram=1.2.7 arrow-big-down=1.0.9 arrow-big-down-dash=1.1.8 arrow-big-left=1.9.1 arrow-big-left-dash=1.10.0 arrow-big-right=1.7.3 
 arrow-big-right-dash=1.8.2 arrow-big-up=1.5.5 arrow-big-up-dash=1.6.4 arrow-down=1.4.7 arrow-down-0-1=1.4.6 arrow-down-1-0=1.3.7 arrow-down-a-z=1.2.8 
 arrow-down-from-line=1.1.9 arrow-down-left=1.0.10 arrow-down-narrow-wide=1.11.0 arrow-down-right=1.10.1 arrow-down-to-dot=1.9.2 
 arrow-down-to-line=1.8.3 arrow-down-up=1.7.4 arrow-down-wide-narrow=1.6.5 arrow-down-z-a=1.5.6 arrow-left=1.0.11 arrow-left-from-line=1.3.8 
 arrow-left-right=1.2.9 arrow-left-to-line=1.1.10 arrow-right=1.9.3 arrow-right-from-line=1.12.0 arrow-right-left=1.11.1 arrow-right-to-line=1.10.2 
 arrow-up=1.10.3 arrow-up-0-1=1.8.4 arrow-up-1-0=1.7.5 arrow-up-a-z=1.6.6 arrow-up-down=1.5.7 arrow-up-from-dot=1.4.8 arrow-up-from-line=1.3.9 
 arrow-up-left=1.2.10 arrow-up-narrow-wide=1.1.11 arrow-up-right=1.0.12 arrow-up-to-line=1.13.0 arrow-up-wide-narrow=1.12.1 arrow-up-z-a=1.11.2 
 arrows-up-from-line=1.9.4 asterisk=1.8.5 astroid=1.7.6 at-sign=1.6.7 atom=1.5.8 audio-lines=1.2.11 audio-lines-off=1.4.9 audio-lines-x=1.3.10 
 audio-waveform=1.1.12 award=1.0.13 axe=1.14.0 axis-3d=1.13.1 baby=1.12.2 backpack=1.11.3 badge=1.9.6 badge-alert=1.10.4 badge-cent=1.9.5 
 badge-check=1.8.6 badge-dollar-sign=1.7.7 badge-euro=1.6.8 badge-indian-rupee=1.5.9 badge-info=1.4.10 badge-japanese-yen=1.3.11 badge-minus=1.2.12 
 badge-percent=1.1.13 badge-plus=1.0.14 badge-pound-sterling=1.15.0 badge-question-mark=1.14.1 badge-russian-ruble=1.13.2 badge-swiss-franc=1.12.3 
 badge-turkish-lira=1.11.4 badge-x=1.10.5 baggage-claim=1.8.7 balloon=1.7.8 ban=1.6.9 banana=1.5.10 bandage=1.4.11 bangladeshi-taka=1.3.12 
 banknote=1.15.1 banknote-arrow-down=1.2.13 banknote-arrow-up=1.1.14 banknote-check=1.0.15 banknote-x=1.16.0 barcode=1.14.2 barrel=1.13.3 
 baseline=1.12.4 bath=1.11.5 battery=1.4.12 battery-charging=1.10.6 battery-full=1.9.7 battery-low=1.8.8 battery-medium=1.7.9 battery-plus=1.6.10 
 battery-warning=1.5.11 beaker=1.3.13 bean=1.1.15 bean-off=1.2.14 bed=1.16.1 bed-double=1.0.16 bed-single=1.17.0 beef=1.14.3 beef-off=1.15.2 
 beer=1.12.5 beer-off=1.13.4 bell=1.4.13 bell-check=1.11.6 bell-dot=1.10.7 bell-electric=1.9.8 bell-minus=1.8.9 bell-off=1.7.10 bell-plus=1.6.11 
 bell-ring=1.5.12 between-horizontal-end=1.3.14 between-horizontal-start=1.2.15 between-vertical-end=1.1.16 between-vertical-start=1.0.17 
 biceps-flexed=1.18.0 bike=1.17.1 binary=1.16.2 binoculars=1.15.3 biohazard=1.14.4 bird=1.13.5 birdhouse=1.12.6 bitcoin=1.11.7 blend=1.10.8 
 blender=1.9.9 blinds=1.8.10 blocks=1.7.11 bluetooth=1.3.15 bluetooth-connected=1.6.12 bluetooth-off=1.5.13 bluetooth-searching=1.4.14 bold=1.2.16 
 bolt=1.1.17 bomb=1.0.18 bone=1.18.1 bone-fracture=1.19.0 book=1.13.7 book-a=1.17.2 book-alert=1.16.3 book-audio=1.15.4 book-bookmark=1.14.5 
 book-check=1.13.6 book-copy=1.12.7 book-dashed=1.11.8 book-down=1.10.9 book-headphones=1.9.10 book-heart=1.8.11 book-image=1.7.12 book-key=1.6.13 
 book-lock=1.5.14 book-minus=1.4.15 book-open=1.1.18 book-open-check=1.3.16 book-open-text=1.2.17 book-plus=1.0.19 book-search=1.20.0 book-text=1.19.1 
 book-type=1.18.2 book-up=1.16.4 book-up-2=1.17.3 book-user=1.15.5 book-x=1.14.6 bookmark=1.7.13 bookmark-check=1.12.8 bookmark-minus=1.11.9 
 bookmark-off=1.10.10 bookmark-plus=1.9.11 bookmark-x=1.8.12 boom-box=1.6.14 bot=1.3.17 bot-message-square=1.5.15 bot-off=1.4.16 bottle-wine=1.2.18 
 bow-arrow=1.1.19 box=1.0.20 boxes=1.21.0 braces=1.20.1 brackets=1.19.2 brain=1.16.5 brain-circuit=1.18.3 brain-cog=1.17.4 brick-wall=1.13.8 
 brick-wall-fire=1.15.6 brick-wall-shield=1.14.7 bridge=1.12.9 briefcase=1.7.14 briefcase-business=1.11.10 briefcase-conveyor-belt=1.10.11 
 briefcase-medical=1.9.12 briefcase-plus=1.8.13 bring-to-front=1.6.15 broccoli=1.5.16 broom=1.3.18 broom-sparkles=1.4.17 brush=1.1.20 
 brush-cleaning=1.2.19 bubbles=1.0.21 bug=1.20.2 bug-off=1.22.0 bug-play=1.21.1 building=1.17.5 building-complex=1.18.4 building-complex-plus=1.19.3 
 bus=1.15.7 bus-front=1.16.6 cable=1.13.9 cable-car=1.14.8 cake=1.11.11 cake-slice=1.12.10 calculator=1.10.12 calendar=1.12.11 calendar-1=1.9.13 
 calendar-arrow-down=1.8.14 calendar-arrow-up=1.7.15 calendar-check=1.5.17 calendar-check-2=1.6.16 calendar-chevrons-right=1.4.18 calendar-clock=1.3.19 
 calendar-cog=1.2.20 calendar-days=1.1.21 calendar-fold=1.0.22 calendar-heart=1.23.0 calendar-minus=1.21.2 calendar-minus-2=1.22.1 calendar-off=1.20.3 
 calendar-plus=1.18.5 calendar-plus-2=1.19.4 calendar-range=1.17.6 calendar-search=1.16.7 calendar-sync=1.15.8 calendar-x=1.13.10 calendar-x-2=1.14.9 
 calendars=1.11.12 camera=1.9.14 camera-off=1.10.13 can=1.7.16 can-soda=1.8.15 candy=1.4.19 candy-cane=1.6.17 candy-off=1.5.18 cannabis=1.2.21 
 cannabis-off=1.3.20 captions=1.0.23 captions-off=1.1.22 car=1.21.3 car-battery=1.24.0 car-front=1.23.1 car-taxi-front=1.22.2 caravan=1.20.4 
 card-sim=1.19.5 carrot=1.18.6 carton=1.16.8 carton-off=1.17.7 case-lower=1.15.9 case-sensitive=1.14.10 case-upper=1.13.11 cassette-tape=1.12.12 
 cast=1.11.13 castle=1.10.14 cat=1.9.15 cctv=1.7.17 cctv-off=1.8.16 chart-area=1.6.18 chart-bar=1.1.23 chart-bar-big=1.5.19 chart-bar-decreasing=1.4.20 
 chart-bar-increasing=1.3.21 chart-bar-stacked=1.2.22 chart-candlestick=1.0.24 chart-column=1.21.4 chart-column-big=1.25.0 
 chart-column-decreasing=1.24.1 chart-column-increasing=1.23.2 chart-column-stacked=1.22.3 chart-gantt=1.20.5 chart-line=1.19.6 chart-network=1.18.7 
 chart-no-axes-column=1.15.10 chart-no-axes-column-decreasing=1.17.8 chart-no-axes-column-increasing=1.16.9 chart-no-axes-combined=1.14.11 
 chart-no-axes-gantt=1.13.12 chart-pie=1.12.13 chart-scatter=1.11.14 chart-spline=1.10.15 check=1.7.18 check-check=1.9.16 check-line=1.8.17 
 chef-hat=1.6.19 cherry=1.5.20 chess-bishop=1.4.21 chess-king=1.3.22 chess-knight=1.2.23 chess-pawn=1.1.24 chess-queen=1.0.25 chess-rook=1.26.0 
 chevron-down=1.25.1 chevron-first=1.24.2 chevron-last=1.23.3 chevron-left=1.22.4 chevron-right=1.21.5 chevron-up=1.20.6 chevrons-down=1.18.8 
 chevrons-down-up=1.19.7 chevrons-left=1.15.11 chevrons-left-right=1.16.10 chevrons-left-right-ellipsis=1.17.9 chevrons-right=1.13.13 
 chevrons-right-left=1.14.12 chevrons-up=1.11.15 chevrons-up-down=1.12.14 church=1.10.16 cigarette=1.8.18 cigarette-off=1.9.17 circle=1.17.11 
 circle-alert=1.7.19 circle-arrow-down=1.6.20 circle-arrow-left=1.5.21 circle-arrow-out-down-left=1.4.22 circle-arrow-out-down-right=1.3.23 
 circle-arrow-out-up-left=1.2.24 circle-arrow-out-up-right=1.1.25 circle-arrow-right=1.0.26 circle-arrow-up=1.27.0 circle-check=1.25.2 
 circle-check-big=1.26.1 circle-chevron-down=1.24.3 circle-chevron-left=1.23.4 circle-chevron-right=1.22.5 circle-chevron-up=1.21.6 
 circle-dashed=1.19.8 circle-dashed-check=1.20.7 circle-divide=1.18.9 circle-dollar-sign=1.17.10 circle-dot=1.15.12 circle-dot-dashed=1.16.11 
 circle-ellipsis=1.14.13 circle-equal=1.13.14 circle-euro=1.12.15 circle-fading-arrow-up=1.11.16 circle-fading-plus=1.10.17 circle-gauge=1.9.18 
 circle-minus=1.8.19 circle-off=1.7.20 circle-parking=1.5.22 circle-parking-off=1.6.21 circle-pause=1.4.23 circle-percent=1.3.24 circle-pile=1.2.25 
 circle-play=1.1.26 circle-plus=1.0.27 circle-pound-sterling=1.28.0 circle-power=1.27.1 circle-question-mark=1.26.2 circle-slash=1.24.4 
 circle-slash-2=1.25.3 circle-small=1.23.5 circle-star=1.22.6 circle-stop=1.21.7 circle-user=1.19.9 circle-user-round=1.20.8 circle-x=1.18.10 
 circuit-board=1.16.12 citrus=1.15.13 clapperboard=1.14.14 clef-alto=1.13.15 clef-bass=1.12.16 clef-treble=1.11.17 clipboard=1.29.0 
 clipboard-check=1.10.18 clipboard-clock=1.9.19 clipboard-copy=1.8.20 clipboard-list=1.7.21 clipboard-minus=1.6.22 clipboard-paste=1.5.23 
 clipboard-pen=1.3.25 clipboard-pen-line=1.4.24 clipboard-plus=1.2.26 clipboard-type=1.1.27 clipboard-x=1.0.28 clock-1=1.28.1 clock-10=1.27.2 
 clock-11=1.26.3 clock-12=1.25.4 clock-2=1.24.5 clock-3=1.23.6 clock-4=1.22.7 clock-5=1.21.8 clock-6=1.20.9 clock-7=1.19.10 clock-8=1.18.11 
 clock-9=1.17.12 clock-alert=1.16.13 clock-arrow-down=1.15.14 clock-arrow-left=1.14.15 clock-arrow-right=1.13.16 clock-arrow-up=1.12.17 
 clock-check=1.11.18 clock-fading=1.10.19 clock-plus=1.9.20 closed-caption=1.7.22 cloud=1.18.12 cloud-alert=1.6.23 cloud-backup=1.5.24 
 cloud-check=1.4.25 cloud-cog=1.3.26 cloud-download=1.2.27 cloud-drizzle=1.1.28 cloud-fog=1.0.29 cloud-hail=1.30.0 cloud-lightning=1.29.1 
 cloud-moon=1.27.3 cloud-moon-rain=1.28.2 cloud-off=1.26.4 cloud-rain=1.24.6 cloud-rain-wind=1.25.5 cloud-snow=1.23.7 cloud-sun=1.21.9 
 cloud-sun-rain=1.22.8 cloud-sync=1.20.10 cloud-upload=1.19.11 cloudy=1.17.13 clover=1.16.14 club=1.15.15 code=1.13.17 code-xml=1.14.16 coffee=1.12.18 
 cog=1.11.19 coins=1.10.20 columns-2=1.9.21 columns-3=1.7.23 columns-3-cog=1.8.22 columns-4=1.6.24 combine=1.5.25 command=1.4.26 compass=1.3.27 
 component=1.2.28 computer=1.1.29 concierge-bell=1.0.30 cone=1.31.0 construction=1.30.1 contact=1.28.3 contact-round=1.29.2 container=1.27.4 
 contrast=1.26.5 cookie=1.25.6 cooking-pot=1.24.7 copy=1.18.13 copy-check=1.23.8 copy-minus=1.22.9 copy-plus=1.21.10 copy-slash=1.20.11 copy-x=1.19.12 
 copyleft=1.17.14 copyright=1.16.15 corner-down-left=1.15.16 corner-down-right=1.14.17 corner-left-down=1.13.18 corner-left-up=1.12.19 
 corner-right-down=1.11.20 corner-right-up=1.10.21 corner-up-left=1.9.22 corner-up-right=1.8.23 cpu=1.7.24 creative-commons=1.6.25 credit-card=1.0.31 
 credit-card-check=1.5.26 credit-card-minus=1.4.27 credit-card-plus=1.3.28 credit-card-reader=1.2.29 credit-card-x=1.1.30 croissant=1.32.0 crop=1.31.1 
 cross=1.30.2 crosshair=1.29.3 crown=1.28.4 cuboid=1.27.5 cup-soda=1.26.6 cupcake=1.25.7 currency=1.24.8 cylinder=1.23.9 dam=1.22.10 database=1.12.20 
 database-arrow-down=1.21.11 database-arrow-up=1.20.12 database-backup=1.19.13 database-check=1.18.14 database-minus=1.17.15 database-plus=1.16.16 
 database-search=1.15.17 database-x=1.14.18 database-zap=1.13.19 decimals-arrow-left=1.11.21 decimals-arrow-right=1.10.22 delete=1.9.23 dessert=1.8.24 
 diameter=1.7.25 diamond=1.3.29 diamond-minus=1.6.26 diamond-percent=1.5.27 diamond-plus=1.4.28 dice-1=1.2.30 dice-2=1.1.31 dice-3=1.0.32 dice-4=1.33.0 
 dice-5=1.32.1 dice-6=1.31.2 dices=1.30.3 diff=1.29.4 disc=1.25.8 disc-2=1.28.5 disc-3=1.27.6 disc-album=1.26.7 divide=1.24.9 dna=1.22.11 
 dna-off=1.23.10 dock=1.21.12 dog=1.20.13 dollar-sign=1.19.14 dome=1.18.15 donut=1.17.16 door-closed=1.13.20 door-closed-cog=1.16.17 
 door-closed-locked=1.15.18 door-closed-package=1.14.19 door-open=1.12.21 door-stairwell=1.11.22 dot=1.10.23 download=1.9.24 drafting-compass=1.8.25 
 drama=1.7.26 drill=1.6.27 drone=1.5.28 droplet=1.3.30 droplet-off=1.4.29 droplets=1.2.31 drum=1.1.32 drumstick=1.0.33 dumbbell=1.34.0 ear=1.32.2 
 ear-off=1.33.1 earth=1.30.4 earth-lock=1.31.3 eclipse=1.29.5 egg=1.26.8 egg-fried=1.28.6 egg-off=1.27.7 eject=1.25.9 ellipse=1.24.10 ellipsis=1.22.12 
 ellipsis-vertical=1.23.11 engine=1.21.13 equal=1.17.17 equal-approximately=1.19.15 equal-approximately-not=1.20.14 equal-not=1.18.16 eraser=1.16.18 
 ethernet-port=1.15.19 euro=1.14.20 ev-charger=1.13.21 expand=1.12.22 external-link=1.11.23 eye=1.7.27 eye-closed=1.10.24 eye-dashed=1.9.25 
 eye-off=1.8.26 face-angry=1.6.28 face-expressionless=1.5.29 face-grinning=1.4.30 face-neutral=1.3.31 face-slightly-frowning=1.2.32 
 face-slightly-smiling=1.0.34 face-slightly-smiling-plus=1.1.33 factory=1.35.0 fan=1.34.1 fast-forward=1.33.2 faucet=1.32.3 feather=1.31.4 fence=1.30.5 
 ferris-wheel=1.29.6 file=1.11.25 file-archive=1.28.7 file-axis-3d=1.27.8 file-badge=1.26.9 file-box=1.25.10 file-braces=1.23.12 
 file-braces-corner=1.24.11 file-chart-column=1.21.14 file-chart-column-increasing=1.22.13 file-chart-line=1.20.15 file-chart-pie=1.19.16 
 file-check=1.17.18 file-check-corner=1.18.17 file-clock=1.16.19 file-code=1.14.21 file-code-corner=1.15.20 file-cog=1.13.22 file-diff=1.12.23 
 file-digit=1.11.24 file-down=1.10.25 file-exclamation-point=1.9.26 file-headphone=1.8.27 file-heart=1.7.28 file-image=1.6.29 file-input=1.5.30 
 file-key=1.4.31 file-lock=1.3.32 file-minus=1.1.34 file-minus-corner=1.2.33 file-music=1.0.35 file-output=1.36.0 file-pen=1.34.2 file-pen-line=1.35.1 
 file-play=1.33.3 file-plus=1.31.5 file-plus-corner=1.32.4 file-question-mark=1.30.6 file-scan=1.29.7 file-search=1.27.9 file-search-corner=1.28.8 
 file-signal=1.26.10 file-sliders=1.25.11 file-spreadsheet=1.24.12 file-stack=1.23.13 file-symlink=1.22.14 file-terminal=1.21.15 file-text=1.20.16 
 file-type=1.18.18 file-type-corner=1.19.17 file-up=1.17.19 file-user=1.16.20 file-video-camera=1.15.21 file-volume=1.14.22 file-x=1.12.24 
 file-x-corner=1.13.23 files=1.10.26 film=1.9.27 fingerprint-pattern=1.8.28 fire-extinguisher=1.7.29 fish=1.4.32 fish-off=1.6.30 fish-symbol=1.5.31 
 fishing-hook=1.3.33 fishing-rod=1.2.34 flag=1.36.1 flag-off=1.1.35 flag-triangle-left=1.0.36 flag-triangle-right=1.37.0 flame=1.34.3 
 flame-kindling=1.35.2 flashlight=1.32.5 flashlight-off=1.33.4 flask-conical=1.30.7 flask-conical-off=1.31.6 flask-round=1.29.8 flower=1.27.10 
 flower-2=1.28.9 focus=1.26.11 fold-horizontal=1.25.12 fold-vertical=1.24.13 folder=1.32.6 folder-archive=1.23.14 folder-bookmark=1.22.15 
 folder-check=1.21.16 folder-clock=1.20.17 folder-closed=1.19.18 folder-code=1.18.19 folder-cog=1.17.20 folder-dot=1.16.21 folder-down=1.15.22 
 folder-git=1.13.24 folder-git-2=1.14.23 folder-heart=1.12.25 folder-input=1.11.26 folder-kanban=1.10.27 folder-key=1.9.28 folder-lock=1.8.29 
 folder-minus=1.7.30 folder-open=1.5.32 folder-open-dot=1.6.31 folder-output=1.4.33 folder-pen=1.3.34 folder-plus=1.2.35 folder-root=1.1.36 
 folder-search=1.38.0 folder-search-2=1.0.37 folder-symlink=1.37.1 folder-sync=1.36.2 folder-tree=1.35.3 folder-up=1.34.4 folder-x=1.33.5 
 folders=1.31.7 footprints=1.30.8 forklift=1.29.9 form=1.28.10 forward=1.27.11 frame=1.26.12 fuel=1.25.13 fullscreen=1.24.14 funnel=1.21.17 
 funnel-plus=1.23.15 funnel-x=1.22.16 galaxy=1.20.18 gallery-horizontal=1.18.20 gallery-horizontal-end=1.19.19 gallery-thumbnails=1.17.21 
 gallery-vertical=1.15.23 gallery-vertical-end=1.16.22 gamepad=1.12.26 gamepad-2=1.14.24 gamepad-directional=1.13.25 gap-horizontal=1.11.27 
 gap-vertical=1.10.28 gauge=1.9.29 gavel=1.8.30 gem=1.7.31 georgian-lari=1.6.32 germ=1.4.34 germ-off=1.5.33 ghost=1.3.35 gift=1.2.36 git-branch=1.39.0 
 git-branch-minus=1.1.37 git-branch-plus=1.0.38 git-commit-horizontal=1.38.1 git-commit-vertical=1.37.2 git-compare=1.35.4 git-compare-arrows=1.36.3 
 git-fork=1.34.5 git-graph=1.33.6 git-merge=1.31.8 git-merge-conflict=1.32.7 git-pull-request=1.25.14 git-pull-request-arrow=1.30.9 
 git-pull-request-closed=1.29.10 git-pull-request-create=1.27.12 git-pull-request-create-arrow=1.28.11 git-pull-request-draft=1.26.13 
 glass-water=1.24.15 glasses=1.23.16 globe=1.17.22 globe-check=1.22.17 globe-code=1.21.18 globe-lock=1.20.19 globe-off=1.19.20 globe-x=1.18.21 
 goal=1.16.23 gpu=1.15.24 graduation-cap=1.14.25 grape=1.13.26 grid-2x2=1.9.30 grid-2x2-check=1.12.27 grid-2x2-plus=1.11.28 grid-2x2-x=1.10.29 
 grid-3x2=1.8.31 grid-3x3=1.7.32 grip=1.4.35 grip-horizontal=1.6.33 grip-vertical=1.5.34 group=1.3.36 guitar=1.2.37 ham=1.1.38 hamburger=1.0.39 
 hammer=1.39.1 hand=1.31.9 hand-coins=1.38.2 hand-fist=1.37.3 hand-grab=1.36.4 hand-heart=1.35.5 hand-helping=1.34.6 hand-metal=1.33.7 
 hand-platter=1.32.8 handbag=1.30.10 handshake=1.29.11 hard-drive=1.26.14 hard-drive-download=1.28.12 hard-drive-upload=1.27.13 hard-hat=1.25.15 
 hash=1.24.16 hat-glasses=1.23.17 haze=1.22.18 hd=1.21.19 hdmi-port=1.20.20 heading=1.13.27 heading-1=1.19.21 heading-2=1.18.22 heading-3=1.17.23 
 heading-4=1.16.24 heading-5=1.15.25 heading-6=1.14.26 headphone-off=1.12.28 headphones=1.11.29 headset=1.10.30 heart=1.2.38 heart-crack=1.9.31 
 heart-handshake=1.8.32 heart-minus=1.7.33 heart-off=1.6.34 heart-plus=1.5.35 heart-pulse=1.4.36 heart-x=1.3.37 heater=1.1.39 helicopter=1.39.2 
 hexagon=1.38.3 highlighter=1.37.4 hop=1.35.6 hop-off=1.36.5 hospital=1.34.7 hotel=1.33.8 hourglass=1.31.10 hourglass-cog=1.32.9 house=1.25.16 
 house-cog=1.30.11 house-heart=1.29.12 house-plug=1.28.13 house-plus=1.27.14 house-wifi=1.26.15 houses=1.24.17 ice-cream-bowl=1.23.18 
 ice-cream-cone=1.22.19 id-card=1.20.21 id-card-lanyard=1.21.20 image=1.12.29 image-down=1.19.22 image-minus=1.18.23 image-off=1.17.24 
 image-play=1.16.25 image-plus=1.15.26 image-up=1.14.27 image-upscale=1.13.28 images=1.11.30 import=1.10.31 inbox=1.9.32 indian-rupee=1.8.33 
 infinity=1.7.34 info=1.6.35 inspection-panel=1.5.36 italic=1.4.37 iteration-ccw=1.3.38 iteration-cw=1.2.39 iv-bag=1.39.3 japanese-yen=1.38.4 
 joystick=1.37.5 kanban=1.36.6 kayak=1.35.7 kazakh-tenge=1.34.8 key=1.31.11 key-round=1.33.9 key-square=1.32.10 keyboard=1.28.14 keyboard-music=1.30.12 
 keyboard-off=1.29.13 lambda=1.27.15 lamp=1.21.21 lamp-ceiling=1.26.16 lamp-desk=1.25.17 lamp-floor=1.24.18 lamp-wall-down=1.23.19 lamp-wall-up=1.22.20 
 land-plot=1.20.22 landmark=1.19.23 languages=1.18.24 laptop=1.15.27 laptop-minimal=1.16.26 laptop-minimal-check=1.17.25 lasso=1.13.29 
 lasso-select=1.14.28 layer-arrow-down=1.12.30 layer-arrow-up=1.11.31 layers=1.5.37 layers-2=1.10.32 layers-arrow-down=1.9.33 layers-arrow-up=1.8.34 
 layers-minus=1.7.35 layers-plus=1.6.36 layout-arrow-down=1.4.38 layout-arrow-right=1.3.39 layout-dashboard=1.39.4 layout-freeform=1.38.5 
 layout-grid=1.36.7 layout-grid-circles=1.37.6 layout-list=1.35.8 layout-panel-left=1.34.9 layout-panel-top=1.33.10 layout-template=1.32.11 
 leaf=1.31.12 leafy-green=1.30.13 lectern=1.29.14 lens-concave=1.28.15 lens-convex=1.27.16 letters=1.26.17 library=1.24.19 library-big=1.25.18 
 life-buoy=1.23.20 ligature=1.22.21 lightbulb=1.20.23 lightbulb-off=1.21.22 lighthouse=1.19.24 line-dot-bottom-vertical=1.18.25 
 line-dot-left-horizontal=1.17.26 line-dot-right-horizontal=1.16.27 line-dot-top-vertical=1.15.28 line-squiggle=1.14.29 line-style=1.13.30 link=1.10.33 
 link-2=1.11.32 link-2-off=1.12.31 list=1.22.22 list-check=1.9.34 list-checks=1.8.35 list-chevrons-down-up=1.7.36 list-chevrons-up-down=1.6.37 
 list-clock=1.5.38 list-collapse=1.4.39 list-end=1.39.5 list-filter=1.37.7 list-filter-plus=1.38.6 list-indent-decrease=1.36.8 
 list-indent-increase=1.35.9 list-minus=1.34.10 list-music=1.33.11 list-ordered=1.32.12 list-plus=1.31.13 list-restart=1.30.14 
 list-sort-ascending=1.29.15 list-sort-descending=1.28.16 list-start=1.27.17 list-todo=1.26.18 list-tree=1.25.19 list-video=1.24.20 list-x=1.23.21 
 loader=1.19.25 loader-circle=1.21.23 loader-pinwheel=1.20.24 locate=1.16.28 locate-fixed=1.18.26 locate-off=1.17.27 lock=1.12.32 lock-keyhole=1.14.30 
 lock-keyhole-open=1.15.29 lock-open=1.13.31 log-in=1.11.33 log-out=1.10.34 logs=1.9.35 lollipop=1.8.36 luggage=1.7.37 magnet=1.6.38 mail=1.29.16 
 mail-badge=1.5.39 mail-check=1.39.6 mail-clock=1.38.7 mail-minus=1.37.8 mail-open=1.36.9 mail-pen=1.35.10 mail-plus=1.34.11 mail-question-mark=1.33.12 
 mail-search=1.32.13 mail-warning=1.31.14 mail-x=1.30.15 mailbox=1.28.17 mails=1.27.18 map=1.10.35 map-minus=1.26.19 map-pin=1.13.32 
 map-pin-check=1.24.21 map-pin-check-inside=1.25.20 map-pin-house=1.23.22 map-pin-minus=1.21.24 map-pin-minus-inside=1.22.23 map-pin-off=1.20.25 
 map-pin-pen=1.19.26 map-pin-plus=1.17.28 map-pin-plus-inside=1.18.27 map-pin-search=1.16.29 map-pin-x=1.14.31 map-pin-x-inside=1.15.30 
 map-pinned=1.12.33 map-plus=1.11.34 mars=1.8.37 mars-stroke=1.9.36 martini=1.7.38 maximize=1.39.7 maximize-2=1.6.39 medal=1.38.8 megaphone=1.36.10 
 megaphone-off=1.37.9 memory-stick=1.35.11 menu=1.34.12 merge=1.33.13 message-circle=1.20.26 message-circle-check=1.32.14 message-circle-code=1.31.15 
 message-circle-dashed=1.29.17 message-circle-dashed-check=1.30.16 message-circle-heart=1.28.18 message-circle-more=1.27.19 message-circle-off=1.26.20 
 message-circle-plus=1.25.21 message-circle-question-mark=1.24.22 message-circle-reply=1.23.23 message-circle-warning=1.22.24 message-circle-x=1.21.25 
 message-square=1.36.11 message-square-check=1.19.27 message-square-code=1.18.28 message-square-dashed=1.17.29 message-square-diff=1.16.30 
 message-square-dot=1.15.31 message-square-heart=1.14.32 message-square-lock=1.13.33 message-square-more=1.12.34 message-square-off=1.11.35 
 message-square-plus=1.10.36 message-square-quote=1.9.37 message-square-reply=1.8.38 message-square-share=1.7.39 message-square-text=1.39.8 
 message-square-warning=1.38.9 message-square-x=1.37.10 messages-circle=1.35.12 messages-square=1.34.13 metronome=1.33.14 mic=1.28.19 
 mic-audio-lines=1.32.15 mic-off=1.31.16 mic-signal=1.30.17 mic-vocal=1.29.18 microchip=1.27.20 microscope=1.26.21 microwave=1.25.22 midi-port=1.24.23 
 milestone=1.23.24 milk=1.21.26 milk-off=1.22.25 minimize=1.19.28 minimize-2=1.20.27 minus=1.18.29 mirror-rectangular=1.17.30 mirror-round=1.16.31 
 monitor=1.33.15 monitor-check=1.15.32 monitor-cloud=1.14.33 monitor-cog=1.13.34 monitor-dot=1.12.35 monitor-down=1.11.36 monitor-off=1.10.37 
 monitor-pause=1.9.38 monitor-pc=1.8.39 monitor-play=1.39.9 monitor-smartphone=1.38.10 monitor-speaker=1.37.11 monitor-stop=1.36.12 monitor-up=1.35.13 
 monitor-x=1.34.14 moon=1.31.17 moon-star=1.32.16 mop=1.29.19 mop-sparkles=1.30.18 mosque=1.28.20 motorbike=1.27.21 mountain=1.25.23 
 mountain-snow=1.26.22 mouse=1.16.32 mouse-left=1.24.24 mouse-off=1.23.25 mouse-pointer=1.18.30 mouse-pointer-2=1.21.27 mouse-pointer-2-off=1.22.26 
 mouse-pointer-ban=1.20.28 mouse-pointer-click=1.19.29 mouse-right=1.17.31 mouth=1.14.34 mouth-off=1.15.33 move=1.31.18 move-3d=1.13.35 
 move-diagonal=1.11.37 move-diagonal-2=1.12.36 move-down=1.39.10 move-down-left=1.10.38 move-down-right=1.9.39 move-horizontal=1.38.11 
 move-left=1.37.12 move-right=1.36.13 move-up=1.33.16 move-up-left=1.35.14 move-up-right=1.34.15 move-vertical=1.32.17 music=1.27.22 music-2=1.30.19 
 music-3=1.29.20 music-4=1.28.21 navigation=1.23.26 navigation-2=1.25.24 navigation-2-off=1.26.23 navigation-off=1.24.25 nepali-rupee=1.22.27 
 network=1.21.28 newspaper=1.20.29 nfc=1.19.30 non-binary=1.18.31 notebook=1.13.36 notebook-dot=1.17.32 notebook-pen=1.16.33 notebook-tabs=1.15.34 
 notebook-text=1.14.35 notepad-text=1.11.38 notepad-text-dashed=1.12.37 nut=1.39.11 nut-off=1.10.39 octagon=1.34.16 octagon-alert=1.38.12 
 octagon-minus=1.37.13 octagon-pause=1.36.14 octagon-x=1.35.15 omega=1.33.17 option=1.32.18 orbit=1.31.19 origami=1.30.20 package=1.22.28 
 package-2=1.29.21 package-check=1.28.22 package-minus=1.27.23 package-open=1.26.24 package-plus=1.25.25 package-search=1.24.26 package-x=1.23.27 
 paint-bucket=1.21.29 paint-roller=1.20.30 paintbrush=1.18.32 paintbrush-vertical=1.19.31 palette=1.17.33 panda=1.16.34 panel-bottom=1.12.38 
 panel-bottom-close=1.15.35 panel-bottom-dashed=1.14.36 panel-bottom-open=1.13.37 panel-left=1.36.15 panel-left-close=1.11.39 panel-left-dashed=1.39.12 
 panel-left-open=1.38.13 panel-left-right-dashed=1.37.14 panel-right=1.32.19 panel-right-close=1.35.16 panel-right-dashed=1.34.17 
 panel-right-open=1.33.18 panel-top=1.27.24 panel-top-bottom-dashed=1.31.20 panel-top-close=1.30.21 panel-top-dashed=1.29.22 panel-top-open=1.28.23 
 panels-left-bottom=1.26.25 panels-right-bottom=1.25.26 panels-top-left=1.24.27 paper-bag=1.23.28 paperclip=1.22.29 parasol=1.21.30 parentheses=1.20.31 
 park=1.19.32 parking-meter=1.18.33 party-popper=1.17.34 pause=1.16.35 paw-print=1.15.36 pc-case=1.14.37 pen=1.38.14 pen-line=1.13.38 pen-off=1.12.39 
 pen-tool=1.39.13 pencil=1.33.19 pencil-line=1.37.15 pencil-off=1.36.16 pencil-ruler=1.35.17 pencil-sparkles=1.34.18 pentagon=1.32.20 percent=1.31.21 
 person-standing=1.30.22 phi=1.29.23 philippine-peso=1.28.24 phone=1.21.31 phone-call=1.27.25 phone-forwarded=1.26.26 phone-incoming=1.25.27 
 phone-missed=1.24.28 phone-off=1.23.29 phone-outgoing=1.22.30 pi=1.20.32 piano=1.19.33 pickaxe=1.18.34 picture-in-picture=1.16.36 
 picture-in-picture-2=1.17.35 piggy-bank=1.15.37 pilcrow=1.39.14 pilcrow-left=1.14.38 pilcrow-right=1.13.39 pill=1.37.16 pill-bottle=1.38.15 
 pin=1.35.18 pin-off=1.36.17 pipette=1.34.19 pizza=1.33.20 plane=1.30.23 plane-landing=1.32.21 plane-takeoff=1.31.22 plant-pot=1.29.24 play=1.27.26 
 play-off=1.28.25 playing-card=1.26.27 playing-cards=1.24.29 playing-cards-fan=1.25.28 plug=1.21.32 plug-2=1.23.30 plug-zap=1.22.31 plus=1.20.33 
 pocket-knife=1.19.34 podium=1.18.35 pointer=1.16.37 pointer-off=1.17.36 popcorn=1.15.38 popsicle=1.14.39 pound-sterling=1.39.15 power=1.37.17 
 power-off=1.38.16 presentation=1.36.18 printer=1.32.22 printer-3d=1.35.19 printer-check=1.34.20 printer-x=1.33.21 projector=1.31.23 
 proportions=1.30.24 puzzle=1.29.25 pyramid=1.28.26 qr-code=1.27.27 quote=1.26.28 rabbit=1.25.29 radar=1.24.30 radiation=1.23.31 radical=1.22.32 
 radio=1.18.36 radio-off=1.21.33 radio-receiver=1.20.34 radio-tower=1.19.35 radius=1.17.37 rainbow=1.16.38 rat=1.15.39 ratio=1.39.16 receipt=1.29.26 
 receipt-cent=1.38.17 receipt-euro=1.37.18 receipt-indian-rupee=1.36.19 receipt-japanese-yen=1.35.20 receipt-pound-sterling=1.34.21 
 receipt-russian-ruble=1.33.22 receipt-swiss-franc=1.32.23 receipt-text=1.31.24 receipt-turkish-lira=1.30.25 rectangle-circle=1.28.27 
 rectangle-ellipsis=1.27.28 rectangle-goggles=1.26.29 rectangle-horizontal=1.25.30 rectangle-vertical=1.24.31 recycle=1.23.32 redo=1.20.35 
 redo-2=1.22.33 redo-dot=1.21.34 refresh-ccw=1.18.37 refresh-ccw-dot=1.19.36 refresh-cw=1.16.39 refresh-cw-off=1.17.38 refrigerator=1.39.17 
 regex=1.38.18 remove-formatting=1.37.19 repeat=1.33.23 repeat-1=1.36.20 repeat-2=1.35.21 repeat-off=1.34.22 replace=1.31.25 replace-all=1.32.24 
 reply=1.29.27 reply-all=1.30.26 rewind=1.28.28 ribbon=1.27.29 road=1.26.30 robot-arm=1.25.31 robot-vacuum=1.24.32 rocket=1.23.33 rocking-chair=1.22.34 
 roller-coaster=1.21.35 rose=1.20.36 rotate-3d=1.19.37 rotate-ccw=1.38.19 rotate-ccw-clock=1.18.38 rotate-ccw-key=1.17.39 rotate-ccw-square=1.39.18 
 rotate-cw=1.34.23 rotate-cw-clock=1.37.20 rotate-cw-fading-clock=1.36.21 rotate-cw-square=1.35.22 route=1.32.25 route-off=1.33.24 router=1.31.26 
 rows-2=1.30.27 rows-3=1.29.28 rows-4=1.28.29 rss=1.27.30 rugby-ball=1.26.31 ruler=1.24.33 ruler-dimension-line=1.25.32 russian-ruble=1.23.34 
 sailboat=1.22.35 salad=1.21.36 sandwich=1.20.37 satellite=1.18.39 satellite-dish=1.19.38 saudi-riyal=1.39.19 save=1.33.25 save-all=1.38.20 
 save-check=1.37.21 save-off=1.36.22 save-pen=1.35.23 save-plus=1.34.24 scale=1.31.27 scale-3d=1.32.26 scaling=1.30.28 scan=1.19.39 
 scan-barcode=1.29.29 scan-box=1.28.30 scan-eye=1.27.31 scan-face=1.26.32 scan-heart=1.25.33 scan-line=1.24.34 scan-qr-code=1.23.35 scan-search=1.22.36 
 scan-square=1.21.37 scan-text=1.20.38 school=1.39.20 scissors=1.37.22 scissors-line-dashed=1.38.21 scooter=1.36.23 screen-share=1.34.25 
 screen-share-off=1.35.24 scroll=1.32.27 scroll-text=1.33.26 search=1.26.33 search-alert=1.31.28 search-check=1.30.29 search-code=1.29.30 
 search-slash=1.28.31 search-x=1.27.32 section=1.25.34 send=1.22.37 send-horizontal=1.24.35 send-to-back=1.23.36 separator-horizontal=1.21.38 
 separator-vertical=1.20.39 server=1.35.25 server-cog=1.39.21 server-crash=1.38.22 server-off=1.37.23 server-plus=1.36.24 settings=1.33.27 
 settings-2=1.34.26 shapes=1.32.28 share=1.30.30 share-2=1.31.29 sheet=1.29.31 shell=1.28.32 shelving-unit=1.27.33 shield=1.30.31 shield-alert=1.26.34 
 shield-ban=1.25.35 shield-check=1.24.36 shield-cog=1.22.38 shield-cog-corner=1.23.37 shield-ellipsis=1.21.39 shield-half=1.39.22 
 shield-keyhole=1.38.23 shield-lock=1.37.24 shield-minus=1.36.25 shield-off=1.35.26 shield-plus=1.34.27 shield-question-mark=1.33.28 
 shield-user=1.32.29 shield-x=1.31.30 ship=1.27.34 ship-cargo=1.29.32 ship-wheel=1.28.33 shirt=1.26.35 shopping-bag=1.25.36 shopping-basket=1.24.37 
 shopping-cart=1.39.23 shopping-cart-minus=1.23.38 shopping-cart-plus=1.22.39 shovel=1.38.24 shower-head=1.37.25 shredder=1.36.26 shrimp=1.34.28 
 shrimp-off=1.35.27 shrink=1.33.29 shrub=1.32.30 shuffle=1.31.31 sigma=1.30.32 signal=1.25.37 signal-high=1.29.33 signal-low=1.28.34 
 signal-medium=1.27.35 signal-zero=1.26.36 signature=1.24.38 signpost=1.39.24 signpost-big=1.23.39 siren=1.38.25 skip-back=1.37.26 skip-forward=1.36.27 
 skull=1.35.28 slash=1.34.29 slice=1.33.30 sliders-horizontal=1.32.31 sliders-vertical=1.31.32 smartphone=1.28.35 smartphone-charging=1.30.33 
 smartphone-nfc=1.29.34 snail=1.27.36 snowflake=1.26.37 soap-dispenser-droplet=1.25.38 sofa=1.24.39 solar-panel=1.39.25 soup=1.38.26 space=1.37.27 
 spade=1.36.28 sparkle=1.35.29 sparkles=1.34.30 speaker=1.33.31 speech=1.32.32 spell-check=1.30.34 spell-check-2=1.31.33 spline=1.28.36 
 spline-pointer=1.29.35 split=1.27.37 spool=1.26.38 sport-shoe=1.25.39 spotlight=1.39.26 spray-can=1.38.27 sprout=1.37.28 square=1.35.37 
 square-activity=1.36.29 square-arrow-down=1.33.32 square-arrow-down-left=1.35.30 square-arrow-down-right=1.34.31 square-arrow-left=1.32.33 
 square-arrow-out-down-left=1.31.34 square-arrow-out-down-right=1.30.35 square-arrow-out-up-left=1.29.36 square-arrow-out-up-right=1.28.37 
 square-arrow-right=1.39.27 square-arrow-right-enter=1.27.38 square-arrow-right-exit=1.26.39 square-arrow-up=1.36.30 square-arrow-up-left=1.38.28 
 square-arrow-up-right=1.37.29 square-asterisk=1.35.31 square-bookmark=1.34.32 square-bottom-dashed-scissors=1.33.33 
 square-centerline-dashed-horizontal=1.32.34 square-centerline-dashed-vertical=1.31.35 square-chart-gantt=1.30.36 square-check=1.28.38 
 square-check-big=1.29.37 square-chevron-down=1.27.39 square-chevron-left=1.39.28 square-chevron-right=1.38.29 square-chevron-up=1.37.30 
 square-code=1.36.31 square-dashed=1.38.30 square-dashed-bottom=1.34.33 square-dashed-bottom-code=1.35.32 square-dashed-kanban=1.33.34 
 square-dashed-mouse-pointer=1.32.35 square-dashed-plus=1.31.36 square-dashed-text=1.30.37 square-dashed-top-solid=1.29.38 square-dashed-x=1.39.29 
 square-dashed-x-corner=1.28.39 square-dimensions=1.37.31 square-divide=1.36.32 square-dot=1.35.33 square-equal=1.34.34 
 square-exclamation-point=1.33.35 square-function=1.32.36 square-kanban=1.31.37 square-library=1.30.38 square-m=1.29.39 square-menu=1.39.30 
 square-minus=1.38.31 square-mouse-pointer=1.37.32 square-off=1.36.33 square-parking=1.34.35 square-parking-off=1.35.34 square-pause=1.33.36 
 square-pen=1.32.37 square-percent=1.31.38 square-pi=1.30.39 square-pilcrow=1.39.31 square-play=1.38.32 square-plus=1.37.33 square-power=1.36.34 
 square-radical=1.35.35 square-round-corner=1.34.36 square-scissors=1.33.37 square-sigma=1.32.38 square-slash=1.31.39 square-sparkles=1.39.32 
 square-split-horizontal=1.38.33 square-split-vertical=1.37.34 square-square=1.36.35 square-stack=1.35.36 square-star=1.34.37 square-stop=1.33.38 
 square-terminal=1.32.39 square-text=1.39.33 square-user=1.37.35 square-user-round=1.38.34 square-x=1.36.36 squares-exclude=1.34.38 
 squares-intersect=1.33.39 squares-subtract=1.39.34 squares-unite=1.38.35 squircle=1.36.37 squircle-dashed=1.37.36 squirrel=1.35.38 stamp=1.34.39 
 star=1.38.37 star-check=1.39.35 star-half=1.38.36 star-minus=1.37.37 star-off=1.36.38 star-plus=1.35.39 star-x=1.39.36 step-back=1.37.38 
 step-forward=1.36.39 stethoscope=1.39.37 sticker=1.38.38 sticky-note=2.1.0 sticky-note-check=1.37.39 sticky-note-minus=1.39.38 sticky-note-off=1.38.39 
 sticky-note-plus=1.39.39 sticky-note-x=2.0.0 sticky-notes=2.0.1 stone=2.2.0 store=2.1.1 stretch-horizontal=2.0.2 stretch-vertical=2.3.0 
 strikethrough=2.2.1 subscript=2.1.2 summary=2.0.3 sun=2.0.4 sun-dim=2.4.0 sun-medium=2.3.1 sun-moon=2.2.2 sun-snow=2.1.3 sunrise=2.5.0 sunset=2.4.1 
 superscript=2.3.2 swatch-book=2.2.3 swiss-franc=2.1.4 switch-camera=2.0.5 sword=2.6.0 swords=2.5.1 syringe=2.4.2 table=2.4.3 table-2=2.3.3 
 table-cells-merge=2.2.4 table-cells-split=2.1.5 table-columns-split=2.0.6 table-of-contents=2.7.0 table-properties=2.6.1 table-rows-split=2.5.2 
 tablet=2.2.5 tablet-smartphone=2.3.4 tablets=2.1.6 tag=2.7.1 tag-plus=2.0.7 tag-x=2.8.0 tags=2.6.2 tally-1=2.5.3 tally-2=2.4.4 tally-3=2.3.5 
 tally-4=2.2.6 tally-5=2.1.7 tangent=2.0.8 target=2.9.0 telescope=2.8.1 tent=2.6.3 tent-tree=2.7.2 terminal=2.5.4 test-tube=2.3.6 
 test-tube-diagonal=2.4.5 test-tubes=2.2.7 text-align-center=2.1.8 text-align-end=2.0.9 text-align-justify=2.7.3 text-align-justify-center=2.10.0 
 text-align-justify-end=2.9.1 text-align-justify-start=2.8.2 text-align-start=2.6.4 text-cursor=2.4.6 text-cursor-input=2.5.5 text-initial=2.3.7 
 text-quote=2.2.8 text-search=2.1.9 text-wrap=2.0.10 theater=2.11.0 thermometer=2.8.3 thermometer-snowflake=2.10.1 thermometer-sun=2.9.2 
 thumbs-down=2.7.4 thumbs-up=2.6.5 tic-tac-toe=2.5.6 ticket=2.11.1 ticket-check=2.4.7 ticket-minus=2.3.8 ticket-percent=2.2.9 ticket-plus=2.1.10 
 ticket-slash=2.0.11 ticket-x=2.12.0 tickets=2.9.3 tickets-plane=2.10.2 timeline=2.8.4 timer=2.5.7 timer-off=2.7.5 timer-reset=2.6.6 toggle-left=2.4.8 
 toggle-right=2.3.9 toilet=2.2.10 tool-case=2.1.11 toolbox=2.0.12 toothbrush=2.12.1 toothbrush-sparkles=2.13.0 tornado=2.11.2 torus=2.10.3 
 touchpad=2.8.5 touchpad-off=2.9.4 towel-rack=2.7.6 tower-control=2.6.7 toy-brick=2.5.8 tractor=2.4.9 traffic-cone=2.3.10 trailer=2.2.11 
 train-front=2.0.13 train-front-tunnel=2.1.12 train-track=2.14.0 tram-front=2.13.1 transgender=2.12.2 trash=2.10.4 trash-off=2.11.3 
 tree-deciduous=2.9.5 tree-palm=2.8.6 tree-pine=2.7.7 trees=2.6.8 trending-down=2.5.9 trending-up=2.3.11 trending-up-down=2.4.10 triangle=2.15.0 
 triangle-alert=2.2.12 triangle-dashed=2.1.13 triangle-right=2.0.14 triangles-centerline-dashed-horizontal=2.14.1 
 triangles-centerline-dashed-vertical=2.13.2 trophy=2.12.3 truck=2.10.5 truck-electric=2.11.4 tube-lotion=2.9.6 turkish-lira=2.8.7 turntable=2.7.8 
 turtle=2.6.9 tv=2.3.12 tv-minimal=2.4.11 tv-minimal-play=2.5.10 type=2.1.14 type-outline=2.2.13 umbrella=2.16.0 umbrella-off=2.0.15 underline=2.15.1 
 undo=2.12.4 undo-2=2.14.2 undo-dot=2.13.3 unfold-horizontal=2.11.5 unfold-vertical=2.10.6 ungroup=2.9.7 university=2.8.8 unlink=2.6.10 unlink-2=2.7.9 
 unplug=2.5.11 upload=2.4.12 usb=2.2.14 usb-c-port=2.3.13 user=2.15.3 user-check=2.1.15 user-cog=2.0.16 user-group=2.17.0 user-key=2.16.1 
 user-lock=2.15.2 user-minus=2.14.3 user-pen=2.13.4 user-plus=2.12.5 user-round=2.1.16 user-round-arrow-left=2.11.6 user-round-check=2.10.7 
 user-round-cog=2.9.8 user-round-group=2.8.9 user-round-key=2.7.10 user-round-minus=2.6.11 user-round-pen=2.5.12 user-round-plus=2.4.13 
 user-round-search=2.3.14 user-round-x=2.2.15 user-search=2.0.17 user-shield=2.18.0 user-star=2.17.1 user-x=2.16.2 users=2.13.5 users-round=2.14.4 
 utensils=2.11.7 utensils-crossed=2.12.6 utility-pole=2.10.8 van=2.9.9 variable=2.8.10 vault=2.7.11 vector-polygon=2.6.12 vector-square=2.5.13 
 vegan=2.4.14 venetian-mask=2.3.15 venus=2.1.17 venus-and-mars=2.2.16 vibrate=2.19.0 vibrate-off=2.0.18 video=2.17.2 video-off=2.18.1 videotape=2.16.3 
 view=2.15.4 virus=2.13.6 virus-off=2.14.5 voicemail=2.12.7 volleyball=2.11.8 volume=2.6.13 volume-1=2.10.9 volume-2=2.9.10 volume-off=2.8.11 
 volume-x=2.7.12 vote=2.5.14 wallet=2.2.17 wallet-cards=2.4.15 wallet-minimal=2.3.16 wallpaper=2.1.18 wand=2.19.1 wand-sparkles=2.0.19 warehouse=2.18.2 
 washing-machine=2.17.3 watch=2.16.4 waves-arrow-down=2.15.5 waves-arrow-up=2.14.6 waves-horizontal=2.13.7 waves-ladder=2.12.8 waves-vertical=2.11.9 
 waypoints=2.10.10 webcam=2.8.12 webcam-off=2.9.11 webhook=2.6.14 webhook-off=2.7.13 weight=2.4.16 weight-tilde=2.5.15 wheat=2.2.18 wheat-off=2.3.17 
 whistle=2.1.19 whole-word=2.19.2 wifi=2.11.10 wifi-cog=2.18.3 wifi-high=2.17.4 wifi-low=2.16.5 wifi-off=2.15.6 wifi-pen=2.14.7 wifi-sync=2.13.8 
 wifi-zero=2.12.9 wind=2.8.13 wind-arrow-down=2.10.11 wind-arrow-up=2.9.12 wine=2.6.15 wine-off=2.7.14 workflow=2.5.16 worm=2.4.17 wrench=2.2.19 
 wrench-off=2.3.18 x=2.18.4 x-line-top=2.19.3 zap=2.16.6 zap-off=2.17.5 zodiac-aquarius=2.15.7 zodiac-aries=2.14.8 zodiac-cancer=2.13.9 
 zodiac-capricorn=2.12.10 zodiac-gemini=2.11.11 zodiac-leo=2.10.12 zodiac-libra=2.9.13 zodiac-ophiuchus=2.8.14 zodiac-pisces=2.7.15 
 zodiac-sagittarius=2.6.16 zodiac-scorpio=2.5.17 zodiac-taurus=2.4.18 zodiac-virgo=2.3.19 zoom-in=2.19.4 zoom-out=2.18.5 
]]
local Aliases, Squeezed
-- Position of an icon on its sheet, looked up once per name
local Icons = setmetatable({}, {
__index = function(icons, name)
if type(name) ~= "string" then return nil end
local real = Aliases and Aliases[name] or name
local at = string.find(IconData, " " .. real .. "=", 1, true)
if not at then return nil end
local sheet, column, row = string.match(IconData, "^(%d)%.(%d+)%.(%d+)", at + #real + 2)
local icon = { sheet = sheet == "2" and Sheet2 or Sheet1, size = DefaultSize, offset = Vector2.new(column * 25, row * 25) }
rawset(icons, name, icon)
return icon
end
})
Aliases = {
["aim"] = "focus",
["theme"] = "palette",
["visuals"] = "palette",
["spectate"] = "binoculars",
["world"] = "globe",
["universal"] = "globe",
["network"] = "globe",
["player"] = "user",
["profile"] = "user",
["speed"] = "zap",
["lightning"] = "zap",
["defense"] = "shield",
["parry"] = "shield",
["gear"] = "settings",
["config"] = "settings",
["esp"] = "eye",
["main"] = "house",
["home"] = "house",
["teleport"] = "map-pin",
["pin"] = "map-pin",
["fire"] = "flame",
["cart"] = "shopping-cart",
["tools"] = "wrench",
["tool"] = "wrench",
["information"] = "info",
["chevron"] = "chevron-down",
["arrow"] = "chevron-down",
["arrowright"] = "chevron-right",
["right"] = "chevron-right",
["diamond"] = "gem",
["combat"] = "swords",
["battle"] = "swords",
["quest"] = "scroll-text",
["loot"] = "gem",
["reward"] = "gift",
["boss"] = "skull",
["farm"] = "tractor",
["accept"] = "check",
["dark"] = "moon",
["light"] = "sun",
["sliders"] = "sliders-horizontal",
["coin"] = "coins",
["pet"] = "paw-print",
["pets"] = "paw-print",
["airplane"] = "plane",
["waves"] = "waves-horizontal",
["edit"] = "square-pen",
["filter"] = "funnel",
["unlock"] = "lock-open",
["bar-chart"] = "chart-no-axes-column-increasing",
["bar-chart-2"] = "chart-no-axes-column",
["bar-chart-3"] = "chart-column",
["line-chart"] = "chart-line",
["pie-chart"] = "chart-pie",
["trash-2"] = "trash",
["check-circle"] = "circle-check-big",
["check-circle-2"] = "circle-check",
["x-circle"] = "circle-x",
["alert-triangle"] = "triangle-alert",
["alert-circle"] = "circle-alert",
["more-horizontal"] = "ellipsis",
["more-vertical"] = "ellipsis-vertical",
["help-circle"] = "circle-question-mark",
["circle-help"] = "circle-question-mark",
["wand-2"] = "wand-sparkles",
["grab"] = "hand-grab",
["grid"] = "grid-3x3",
["stop-circle"] = "circle-stop",
["play-circle"] = "circle-play",
["user-circle"] = "circle-user",
["loader-2"] = "loader-circle",
["sort-asc"] = "arrow-up-narrow-wide",
["tree"] = "tree-pine",
["edit-2"] = "pen",
["edit-3"] = "pen-line",
["pen-square"] = "square-pen",
["user-2"] = "user-round",
["users-2"] = "users-round",
["user-circle-2"] = "circle-user-round",
["verified"] = "badge-check",
["stars"] = "sparkles",
["train"] = "tram-front",
["palmtree"] = "tree-palm",
["check-square"] = "square-check-big",
["x-square"] = "square-x",
["plus-square"] = "square-plus",
["minus-square"] = "square-minus",
["plus-circle"] = "circle-plus",
["minus-circle"] = "circle-minus",
["pause-circle"] = "circle-pause",
["dollar-circle"] = "circle-dollar-sign",
["x-octagon"] = "octagon-x",
["alert-octagon"] = "octagon-alert",
["arrow-up-circle"] = "circle-arrow-up",
["arrow-down-circle"] = "circle-arrow-down",
["arrow-left-circle"] = "circle-arrow-left",
["arrow-right-circle"] = "circle-arrow-right",
["download-cloud"] = "cloud-download",
["upload-cloud"] = "cloud-upload",
["layout"] = "panels-top-left",
["sidebar"] = "panel-left",
["columns"] = "columns-2",
["rows"] = "rows-2",
["gauge-circle"] = "circle-gauge",
["unlock-keyhole"] = "lock-keyhole-open",
["mic-2"] = "mic-vocal",
["fork-knife"] = "utensils",
["ice-cream"] = "ice-cream-cone",
["laptop-2"] = "laptop-minimal",
["globe-2"] = "earth",
["wallet-2"] = "wallet-minimal",
["test-tube-2"] = "test-tube-diagonal",
["code-2"] = "code-xml",
["terminal-square"] = "square-terminal",
["activity-square"] = "square-activity",
["shield-close"] = "shield-x",
["area-chart"] = "chart-area",
["bar-chart-4"] = "chart-column-increasing",
["bar-chart-horizontal"] = "chart-bar",
["scatter-chart"] = "chart-scatter",
["badge-help"] = "badge-question-mark",
["shield-question"] = "shield-question-mark",
["file-question"] = "file-question-mark",
["align-left"] = "text-align-start",
["align-center"] = "text-align-center",
["align-right"] = "text-align-end",
["text"] = "text-align-start",
["settings-gear"] = "settings",
}
for _, name in ipairs({ "focus", "target", "crosshair", "combat", "binoculars", "palette", "globe", "user", "zap", "shield", "settings", "swords", "sword", "eye", "home", "pin", "map", "skull", "star", "flame", "gem", "diamond", "package", "gamepad", "scroll", "cart", "wrench", "search", "info", "bell", "lock", "check", "chevron", "sliders", "moon", "sun" }) do
local _ = Icons[name]
end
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
s = string.gsub(string.gsub(s, "^lucide[%-:_]", ""), "[%s_]+", "-")
local dashed = string.lower((string.gsub(tostring(name), "(%l)(%u)", "%1-%2")))
if dashed ~= s and Icons[dashed] then return Icons[dashed] end
if Icons[s] then
return Icons[s]
end
-- Same name written another way: PawPrint, paw_print, pawprint
if not Squeezed then
Squeezed = {}
for name in string.gmatch(IconData, " ([%w%-]+)=") do Squeezed[(string.gsub(name, "%-", ""))] = name end
for name in pairs(Aliases) do
local plain = string.gsub(name, "%-", "")
Squeezed[plain] = Squeezed[plain] or name
end
end
local same = Squeezed[(string.gsub(string.gsub(s, "^lucide", ""), "[^%w]", ""))] or Squeezed[(string.gsub(s, "[^%w]", ""))]
if same then
Icons[s] = Icons[same]
return Icons[s]
end
-- Not an icon name: try its words, longest first ("crystal-sword" finds "sword")
local words = {}
for word in string.gmatch(s, "%a+") do
if #word > 2 then table.insert(words, word) end
end
table.sort(words, function(a, b) return #a > #b end)
for _, word in ipairs(words) do
if Icons[word] then return Icons[word] end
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
DefaultSize = UDim2.fromOffset(760, 500),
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
elseif detectedDevice == "Android" and defaultSize.X.Scale == 0 and defaultSize.Y.Scale == 0 then
defaultSize = UDim2.fromOffset(math.min(defaultSize.X.Offset, sizePreset.DefaultSize.X.Offset), math.min(defaultSize.Y.Offset, sizePreset.DefaultSize.Y.Offset))
end
end
local toggleKey = options.ToggleKey or Enum.KeyCode.RightControl
local enableMobilePin = options.MobilePin ~= false
local logoAsset = options.Logo or "rbxassetid://6031075936"
local function resolveParentGui(customParent)
if customParent then return customParent end
local okH, h = pcall(function() return gethui and gethui() end)
if okH and h and (not _liyLowIdentity or _liyCanHold(h)) then return h end
if not RunService:IsStudio() then
local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
if okCg and cg and (not _liyLowIdentity or _liyCanHold(cg)) then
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
mainFrame.BackgroundTransparency = 0.12
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = false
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
header.Size = UDim2.new(1, 0, 0, 46)
header.ZIndex = 5
header.BackgroundTransparency = 1
header.Active = true
header.BackgroundColor3 = theme.Header
header.BorderSizePixel = 0
header.Parent = mainFrame
local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = theme.WindowCornerRadius or theme.CornerRadius
headerCorner.Parent = header
local headerStroke = Instance.new("UIStroke")
headerStroke.Name = "HeaderStroke"
headerStroke.Color = theme.Border
headerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
headerStroke.Enabled = false
headerStroke.Parent = header
local headerFlatBottom = Instance.new("Frame")
headerFlatBottom.Name = "FlatBottom"
headerFlatBottom.Size = UDim2.new(1, 0, 0, 10)
headerFlatBottom.Position = UDim2.new(0, 0, 1, -10)
headerFlatBottom.BackgroundColor3 = theme.Header
headerFlatBottom.BorderSizePixel = 0
headerFlatBottom.Visible = false
headerFlatBottom.Parent = header
local brand = Instance.new("Frame")
brand.Name = "Brand"
brand.Size = UDim2.new(1, 0, 0, 52)
brand.BackgroundTransparency = 1
brand.Active = true
brand.ZIndex = 3
local logoBtn = Instance.new("TextButton")
logoBtn.Name = "LogoButton"
logoBtn.Size = UDim2.new(0, 34, 0, 34)
logoBtn.Position = UDim2.new(0, 10, 0, 9)
logoBtn.BackgroundTransparency = 1
logoBtn.AutoButtonColor = false
logoBtn.Text = ""
logoBtn.Active = true
logoBtn.Parent = brand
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
logoCorner.CornerRadius = UDim.new(0, 10)
logoCorner.Parent = logoImg
local isDarkInit = (theme.IsLight ~= true and theme.Name ~= "Pure White")
local logoStroke = Instance.new("UIStroke")
logoStroke.Name = "LogoStroke"
logoStroke.Color = theme.BorderWindow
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
headerDivider.Visible = false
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
titleLabel.RichText = true
titleLabel.Position = UDim2.new(0, 11, 0.5, 0)
titleLabel.Size = UDim2.new(1, -240, 0, 24)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = ""
titleLabel.TextColor3 = theme.TextPrimary
titleLabel.Font = theme.FontRegular
titleLabel.TextSize = theme.FontSizeRegular + 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Parent = header
local brandText, brandDetail = options.Title or "Liyhub", options.Subtitle or ""
local barAt = string.find(brandText, "|", 1, true)
if barAt then
brandDetail = string.match(string.sub(brandText, barAt + 1), "^%s*(.-)%s*$")
brandText = string.match(string.sub(brandText, 1, barAt - 1), "^%s*(.-)%s*$")
end
local brandLabels = {}
for index, text in ipairs({ brandText, brandDetail }) do
local item = Instance.new("TextLabel")
item.Name = index == 1 and "BrandTitle" or "BrandGame"
item.Position = UDim2.new(0, 53, 0, brandDetail == "" and 17 or index == 1 and 9 or 27)
item.Size = UDim2.new(1, -68, 0, index == 1 and 18 or 15)
item.BackgroundTransparency = 1
item.Text = text
item.TextColor3 = index == 1 and theme.TextPrimary or theme.TextMuted
item.Font = index == 1 and theme.FontBold or theme.FontRegular
item.TextSize = index == 1 and theme.FontSizeSection or theme.FontSizeSmall
item.TextXAlignment = Enum.TextXAlignment.Left
item.TextTruncate = Enum.TextTruncate.AtEnd
item.ZIndex = 3
item.Parent = brand
_liyFitLabel(item, index == 1 and theme.FontSizeSection or theme.FontSizeSmall, index == 1 and 12 or 10)
brandLabels[index] = item
end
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
controlsFrame.Size = UDim2.new(0, 0, 0, 28)
controlsFrame.AutomaticSize = Enum.AutomaticSize.X
controlsFrame.AnchorPoint = Vector2.new(1, 0)
controlsFrame.Position = UDim2.new(1, -17, 0, 11)
controlsFrame.BackgroundTransparency = 1
controlsFrame.ZIndex = 20
controlsFrame.Parent = mainFrame
local controlsLayout = Instance.new("UIListLayout")
controlsLayout.FillDirection = Enum.FillDirection.Horizontal
controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
controlsLayout.Padding = UDim.new(0, 2)
controlsLayout.Parent = controlsFrame
local controlBtnBg = _liyHeaderFill(theme)
local controlBtnHover = theme.ElementActive
local controlIconColor = theme.TextSecondary
local themeBtn = Instance.new("TextButton")
themeBtn.Name = "ThemeToggle"
themeBtn.Size = UDim2.new(0, 28, 0, 28)
themeBtn.BackgroundColor3 = controlBtnBg
themeBtn.AutoButtonColor = false
themeBtn.Text = ""
themeBtn.BorderSizePixel = 0
themeBtn.Active = true
themeBtn.LayoutOrder = 1
themeBtn.ZIndex = 21
themeBtn.Parent = controlsFrame
local themeCorner = Instance.new("UICorner")
themeCorner.CornerRadius = UDim.new(0, 6)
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
layoutBtn.Size = UDim2.new(0, 28, 0, 28)
layoutBtn.BackgroundColor3 = controlBtnBg
layoutBtn.AutoButtonColor = false
layoutBtn.Text = ""
layoutBtn.BorderSizePixel = 0
layoutBtn.Active = true
layoutBtn.LayoutOrder = 0
layoutBtn.ZIndex = 21
layoutBtn.Parent = controlsFrame
local layoutCorner = Instance.new("UICorner")
layoutCorner.CornerRadius = UDim.new(0, 6)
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
local searchBtn = Instance.new("TextButton")
searchBtn.Name = "SearchToggle"
searchBtn.Size = UDim2.new(0, 28, 0, 28)
searchBtn.BackgroundColor3 = controlBtnBg
searchBtn.AutoButtonColor = false
searchBtn.Text = ""
searchBtn.BorderSizePixel = 0
searchBtn.LayoutOrder = -1
searchBtn.ZIndex = 21
searchBtn.Parent = controlsFrame
local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 6)
searchCorner.Parent = searchBtn
local searchIcon = Instance.new("ImageLabel")
searchIcon.Name = "Icon"
searchIcon.Size = UDim2.fromOffset(16, 16)
searchIcon.Position = UDim2.new(0.5, -8, 0.5, -8)
searchIcon.BackgroundTransparency = 1
searchIcon.Image = "rbxassetid://136111683851629"
searchIcon.ImageRectSize = Vector2.new(24, 24)
searchIcon.ImageRectOffset = Vector2.new(650, 825)
searchIcon.ImageColor3 = controlIconColor
searchIcon.ZIndex = 22
searchIcon.Parent = searchBtn
local searchConns = {
searchBtn.MouseEnter:Connect(function()
TweenService:Create(searchBtn, TweenInfo.new(0.12), { BackgroundColor3 = (self and self._controlBtnHover) or controlBtnHover }):Play()
end),
searchBtn.MouseLeave:Connect(function()
TweenService:Create(searchBtn, TweenInfo.new(0.12), { BackgroundColor3 = (self and self._controlBtnBg) or controlBtnBg }):Play()
end),
searchBtn.Activated:Connect(function()
self:ToggleSearch()
end),
-- A script that brings its own header search replaces the built-in one
header.ChildAdded:Connect(function(child)
if child.Name == "FeatureSearch" then
searchBtn.Visible = false
end
end),
}
if cleanup then
for _, conn in ipairs(searchConns) do
cleanup:Add(conn)
end
end
local minBtn = Instance.new("TextButton")
minBtn.Name = "Minimize"
minBtn.LayoutOrder = 2
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.BackgroundColor3 = controlBtnBg
minBtn.AutoButtonColor = false
minBtn.Text = ""
minBtn.BorderSizePixel = 0
minBtn.Active = true
minBtn.ZIndex = 21
minBtn.Parent = controlsFrame
local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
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
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.LayoutOrder = 3
closeBtn.BackgroundColor3 = controlBtnBg
closeBtn.AutoButtonColor = false
closeBtn.Text = ""
closeBtn.BorderSizePixel = 0
closeBtn.Active = true
closeBtn.ZIndex = 21
closeBtn.Parent = controlsFrame
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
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
for _, icon in ipairs({ themeBtn, layoutBtn, searchBtn, minBtn, closeBtn }) do
icon.BackgroundTransparency = 1
icon.MouseEnter:Connect(function()
TweenService:Create(icon, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
end)
icon.MouseLeave:Connect(function()
TweenService:Create(icon, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
end)
end
local closeHovIn = closeBtn.MouseEnter:Connect(function()
TweenService:Create(closeBtn, TweenInfo.new(0.12), { BackgroundColor3 = ((self and self._theme) or theme).Error }):Play()
closeBar1.BackgroundColor3 = _liyOn(((self and self._theme) or theme).Error)
closeBar2.BackgroundColor3 = _liyOn(((self and self._theme) or theme).Error)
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
body.Size = UDim2.new(1, 0, 1, 0)
body.BackgroundTransparency = 1
body.Parent = mainFrame
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 192, 1, 0)
sidebar.BackgroundColor3 = theme.Sidebar
sidebar.BorderSizePixel = 0
sidebar.Active = true
sidebar.Parent = body
brand.Parent = sidebar
local sidebarStroke = Instance.new("UIStroke")
sidebarStroke.Name = "SidebarStroke"
sidebarStroke.Color = theme.Border
sidebarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
sidebarStroke.Enabled = false
sidebarStroke.Parent = sidebar
local sidebarDivider = Instance.new("Frame")
sidebarDivider.Name = "SidebarDivider"
sidebarDivider.Size = UDim2.new(0, 1, 1, 0)
sidebarDivider.Position = UDim2.new(1, -1, 0, 0)
sidebarDivider.BackgroundColor3 = theme.Border
sidebarDivider.BorderSizePixel = 0
sidebarDivider.ZIndex = 2
sidebarDivider.Parent = sidebar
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
sidebarFlatTop.Visible = false
sidebarFlatTop.Parent = sidebar
local sidebarFlatRight = Instance.new("Frame")
sidebarFlatRight.Name = "FlatRight"
sidebarFlatRight.Size = UDim2.new(0, 18, 1, 0)
sidebarFlatRight.Position = UDim2.new(1, -18, 0, 0)
sidebarFlatRight.BackgroundColor3 = theme.Sidebar
sidebarFlatRight.BorderSizePixel = 0
sidebarFlatRight.ZIndex = 1
sidebarFlatRight.Parent = sidebar
local tabGroupsScroll = Instance.new("ScrollingFrame")
tabGroupsScroll.Name = "TabGroupsScroll"
tabGroupsScroll.Position = UDim2.fromOffset(0, 52)
tabGroupsScroll.Size = UDim2.new(1, -1, 1, -60)
tabGroupsScroll.BackgroundTransparency = 1
tabGroupsScroll.BorderSizePixel = 0
tabGroupsScroll.ScrollBarThickness = 2
tabGroupsScroll.ScrollBarImageColor3 = theme.Scrollbar
tabGroupsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabGroupsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
tabGroupsScroll.Parent = sidebar
local tabGroupsList = Instance.new("UIListLayout")
tabGroupsList.SortOrder = Enum.SortOrder.LayoutOrder
tabGroupsList.Padding = UDim.new(0, 10)
tabGroupsList.Parent = tabGroupsScroll
local tabGroupsPadding = Instance.new("UIPadding")
tabGroupsPadding.PaddingTop = UDim.new(0, 2)
tabGroupsPadding.PaddingBottom = UDim.new(0, 8)
tabGroupsPadding.PaddingLeft = UDim.new(0, 9)
tabGroupsPadding.PaddingRight = UDim.new(0, 9)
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
contentArea.Size = UDim2.new(1, -192, 1, 0)
contentArea.Position = UDim2.new(0, 192, 0, 0)
contentArea.BackgroundTransparency = 1
contentArea.BorderSizePixel = 0
contentArea.ClipsDescendants = true
contentArea.Parent = body
local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 0)
contentPadding.PaddingBottom = UDim.new(0, 0)
contentPadding.PaddingLeft = UDim.new(0, 0)
contentPadding.PaddingRight = UDim.new(0, 0)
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
gripIcon.ImageColor3 = Color3.fromRGB(125, 141, 160)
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
_headerStroke = headerStroke,
_headerHeight = sizePreset.HeaderHeight or 46,
_brand = brand,
_brandText = brandText,
_brandLabels = brandLabels,
_logoBtn = logoBtn,
_controlsFrame = controlsFrame,
_searchBtn = searchBtn,
_searchIcon = searchIcon,
_sidebarStroke = sidebarStroke,
_sidebarDivider = sidebarDivider,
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
_sidebarCollapsed = options.SidebarCollapsed ~= false,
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
self:_layoutPanels(self._sidebarCollapsed and 54 or sizePreset.SidebarWidth or 192)
self:_layoutBrand()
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
local dragTouch, dragStart, startPos
local function onDragBegan(input)
if dragging then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
local mousePos = input.Position
local cPos = controlsFrame.AbsolutePosition
local cSize = controlsFrame.AbsoluteSize
if mousePos.X >= cPos.X and mousePos.X <= cPos.X + cSize.X and mousePos.Y >= cPos.Y and mousePos.Y <= cPos.Y + cSize.Y then
return
end
dragging = true
dragTouch = input.UserInputType == Enum.UserInputType.Touch and input or nil
dragStart = input.Position
startPos = self:_windowSpot()
end
end
local dragBegan = header.InputBegan:Connect(onDragBegan)
if cleanup then
cleanup:Add(brand.InputBegan:Connect(onDragBegan))
end
local dragUpdate = UserInputService.InputChanged:Connect(function(input)
if not dragging then return end
if input == dragTouch or (dragTouch == nil and input.UserInputType == Enum.UserInputType.MouseMovement) then
local delta = input.Position - dragStart
if self._moved or delta.Magnitude > 3 then
self._moved = true
self:_placeWindow(startPos.X + delta.X, startPos.Y + delta.Y)
end
end
end)
local dragEnded = UserInputService.InputEnded:Connect(function(input)
if input == dragTouch or (dragTouch == nil and input.UserInputType == Enum.UserInputType.MouseButton1) then
dragging = false
dragTouch = nil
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
Subtitle = options.Subtitle or options.SubTitle,
Logo = options.Logo,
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
ImageColor3 = Color3.fromRGB(125, 141, 160),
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
local curVp = _liyScreen(screenGui)
local minimum = self._sizePreset and self._sizePreset.MinSize or Vector2.new(440, 300)
local minW = math.min(minimum.X, resizeStartSize.X)
local minH = math.min(minimum.Y, resizeStartSize.Y)
local maxW = math.max(math.floor((curVp.X - 20) / activeScale), minW)
local maxH = math.max(math.floor((curVp.Y - 20) / activeScale), minH)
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
self._moved = true
self:_fitWindow()
TweenService:Create(gripIcon, TweenInfo.new(0.2), {
ImageColor3 = Color3.fromRGB(125, 141, 160),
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
cleanup:Add(dragUpdate)
cleanup:Add(dragEnded)
cleanup:Add(themeClick)
cleanup:Add(minClick)
cleanup:Add(closeClick)
cleanup:Add(keyToggleConn)
cleanup:Add(screenGui)
end
local function updateWindowScale()
if not self._destroyed and screenGui.Parent and mainFrame.Parent then
self:_fitWindow()
end
end
self._moved = options.Position ~= nil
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
-- Top left corner of the window in pixels
function Window:_windowSpot()
local screen = _liyScreen(self._screenGui)
local at = self._mainFrame.Position
return Vector2.new(at.X.Scale * screen.X + at.X.Offset, at.Y.Scale * screen.Y + at.Y.Offset)
end
-- Moves the window; a part of the header that can be dragged always stays on the screen
function Window:_placeWindow(x, y)
local screen = _liyScreen(self._screenGui)
local scale = self._uiScale.Scale
local width = self._mainFrame.Size.X.Offset * scale
local controls = self._controlsFrame and self._controlsFrame.AbsoluteSize.X or 0
local left = math.min(controls + 90 * scale - width, 0)
local right = math.max(screen.X - 134 * scale, left)
local bottom = math.max(screen.Y - (self._headerHeight or 46) * scale, 0)
self._mainFrame.Position = UDim2.fromOffset(math.floor(math.clamp(x, left, right) + 0.5), math.floor(math.clamp(y, 0, bottom) + 0.5))
end
-- Fits the window into the screen. _originalSize stays the size that was asked for, so it comes back when there is room again.
function Window:_fitWindow(keepSpot)
local screen = _liyScreen(self._screenGui)
local asked = self._originalSize
local askedW = asked.X.Scale * screen.X + asked.X.Offset
local askedH = asked.Y.Scale * screen.Y + asked.Y.Offset
if askedW <= 0 or askedH <= 0 then return end
local preset = self._sizePreset or {}
local minimum = preset.MinSize or Vector2.new(440, 300)
local scale = self._baseScale or preset.Scale or 1
local top, maxW, maxH = 0, screen.X - 32, screen.Y - 32
if self._currentDevice == "PC" then
scale = math.min(scale, math.max(0.6, math.min(maxW / askedW, maxH / askedH)))
else
-- the open/close button and the Roblox buttons sit in the strip above
top = 58
maxW = screen.X * (self._currentDevice == "Android" and 0.94 or 0.9)
maxH = math.min(screen.Y * 0.86, screen.Y - top - 10)
local short = math.min(screen.X, screen.Y)
if short < 600 then
scale = scale / 1.1 * math.clamp(short / 430, 0.7, 1)
end
end
-- first fewer rows, then smaller text
local width = math.min(askedW, math.max(minimum.X, maxW / scale))
local height = math.min(askedH, math.max(minimum.Y, maxH / scale))
scale = math.max(0.3, scale * math.min(1, maxW / (width * scale), maxH / (height * scale)))
width, height = math.floor(width), math.floor(height)
self._uiScale.Scale = scale
self._mainFrame.Size = UDim2.fromOffset(width, height)
local narrow = self._currentDevice == "Android" or (width < 600 and width < math.floor(askedW))
if narrow ~= (self._narrow == true) then
self._narrow = narrow
self:_updateColumns()
end
if self._moved or keepSpot then
local spot = self:_windowSpot()
self:_placeWindow(spot.X, spot.Y)
else
self:_placeWindow((screen.X - width * scale) / 2, top + (screen.Y - top - height * scale) / 2)
end
end
-- Two columns or one: the user's pick, then the room there is, then what the script asked for
function Window:_tabColumns(tab)
if self._narrow and not self._columnsPicked then return false end
if self._forceTwoColumns ~= nil then return self._forceTwoColumns end
if tab._wantTwo ~= nil then return tab._wantTwo end
return self._currentDevice ~= "Android"
end
function Window:_updateColumns()
for _, tab in ipairs(self._allTabs or {}) do
if tab._layoutEngine and tab._layoutEngine.SetTwoColumns then
tab._layoutEngine:SetTwoColumns(self:_tabColumns(tab))
end
end
if not self._columnsPicked then
self._wideMode = self._wideMode or self._windowMode
self._windowMode = self._narrow and 1 or self._wideMode
if self._renderLayoutIcon then
self._renderLayoutIcon(self._windowMode == 2)
end
end
end
-- Phones, and windows that had to get narrow, use one column
function Window:_columnDevice()
return self._narrow and "Android" or self._currentDevice
end
local function flagBase(flag)
local slash = flag:find("/", 1, true)
return slash and flag:sub(slash + 1) or flag
end
-- key -> value list by lower-case name and by the part after "Section/"; first match wins
local function flagIndex(source)
local index = { exact = {}, base = {} }
for key, value in pairs(source) do
local name = tostring(key):lower()
if index.exact[name] == nil then
index.exact[name] = value
end
local short = flagBase(name)
if index.base[short] == nil then
index.base[short] = value
end
end
return index
end
local function flagFind(source, index, flag)
if source[flag] ~= nil then
return source[flag]
end
local name = tostring(flag):lower()
if index.exact[name] ~= nil then
return index.exact[name]
end
local short = flagBase(name)
if index.base[short] ~= nil then
return index.base[short]
end
if index.exact[short] ~= nil then
return index.exact[short]
end
return index.base[name]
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
self._flagCounts = self._flagCounts or {}
local idx = self._flagCounts[flag] or 2
while self._componentsByFlag[flag .. "_" .. tostring(idx)] do
idx = idx + 1
end
self._flagCounts[flag] = idx + 1
flag = flag .. "_" .. tostring(idx)
end
comp._flag = flag
comp._compType = compType
self._componentsByFlag[flag] = comp
table.insert(self._registeredComponents, comp)
local targetVal = nil
if self._loadedConfigData then
if self._configIndexOf ~= self._loadedConfigData then
self._configIndexOf = self._loadedConfigData
self._configIndex = flagIndex(self._loadedConfigData)
end
targetVal = flagFind(self._loadedConfigData, self._configIndex, flag)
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
local known = flagIndex(self._componentsByFlag)
local mark = os.clock()
for flag, savedVal in pairs(data) do
if self._destroyed then
break
end
if self._buildBudget ~= 0 then
mark = _liyBreath(mark, 0.008)
end
local comp = flagFind(self._componentsByFlag, known, flag)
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
-- Places the sidebar, the header and the content inside the window
function Window:_layoutPanels(sidebarWidth)
local gap, headerHeight = 10, self._headerHeight or 46
self._sidebarWidth = sidebarWidth
if self._sidebar then
self._sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)
end
if self._header then
self._header.Position = UDim2.fromOffset(sidebarWidth, 0)
self._header.Size = UDim2.new(1, -sidebarWidth, 0, headerHeight)
end
if self._contentArea then
self._contentArea.Position = UDim2.fromOffset(sidebarWidth + gap - 1, headerHeight)
self._contentArea.Size = UDim2.new(1, -(sidebarWidth + gap + 3), 1, -(headerHeight + gap - 2))
end
if self._controlsFrame then
self._controlsFrame.Position = UDim2.new(1, -9, 0, math.floor((headerHeight - 28) / 2))
end
end
function Window:_refreshHeaderTitle()
if self._titleLabel then
local tab = self._activeTab
local function clean(text)
return (string.gsub(string.gsub(string.gsub(text, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
end
local name = tab and tab._titleLabel and tab._titleLabel.Text
local brandName = clean(self._brandText or "Liyhub")
self._titleLabel.Text = name and string.format('<font color="#%s">%s  /  </font>%s', self._theme.TextMuted:ToHex(), brandName, clean(name)) or brandName
end
end
-- Search: finds any control by name and jumps to it
local function componentTitle(comp)
for _, key in ipairs({ "_label", "_titleLabel", "_titleLbl", "_title", "_mainLbl" }) do
local item = comp[key]
if typeof(item) == "Instance" and item:IsA("TextLabel") and item.Text ~= "" then
return item.Text
end
end
return nil
end
function Window:_searchIndex(query)
local results = {}
query = string.lower(query)
local function add(title, tab, section, comp)
table.insert(results, { Title = title, Tab = tab, Section = section, Comp = comp })
end
for _, tab in ipairs(self._allTabs or {}) do
local tabName = tab._titleLabel and tab._titleLabel.Text or "Tab"
if tab._button and tab._button.Visible then
if string.find(string.lower(tabName), query, 1, true) then
add(tabName, tab)
end
for _, section in ipairs(tab._sections or {}) do
if section._container and section._container.Visible then
if string.find(string.lower(section._name or ""), query, 1, true) then
add(section._name, tab, section)
end
local function visit(comp)
local box = comp._container
if typeof(box) ~= "Instance" or not box.Visible then
return
end
local title = componentTitle(comp)
if title and string.find(string.lower(title), query, 1, true) then
add(title, tab, section, comp)
end
for _, key in ipairs({ "_toggles", "_buttons", "_sliders", "_inputs", "_dropdowns", "_items" }) do
if type(comp[key]) == "table" then
for _, child in ipairs(comp[key]) do
if type(child) == "table" then
visit(child)
end
end
end
end
end
for _, comp in ipairs(section._components or {}) do
if type(comp) == "table" then
visit(comp)
end
end
end
end
end
if #results >= 60 then
break
end
end
return results
end
function Window:_jumpTo(result)
self:CloseSearch()
self:_setActiveTab(result.Tab)
local section = result.Section
if not section then
return
end
if section._setCollapsed then
section._setCollapsed(false)
end
local target = (result.Comp and result.Comp._container) or section._container
task.delay(0.08, function()
if self._destroyed or not target or not target.Parent then
return
end
local column = target:FindFirstAncestorOfClass("ScrollingFrame")
if column then
local y = column.CanvasPosition.Y + (target.AbsolutePosition.Y - column.AbsolutePosition.Y) - 60
column.CanvasPosition = Vector2.new(0, math.max(0, y))
end
local flash = Instance.new("UIStroke")
flash.Name = "SearchFlash"
flash.Color = _liyAccentText(self._theme)
flash.Thickness = 2
flash.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
flash.Parent = target
local fade = TweenService:Create(flash, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.9), { Transparency = 1 })
fade.Completed:Connect(function()
flash:Destroy()
end)
fade:Play()
end)
end
function Window:OpenSearch()
if self._searchOpen then
return
end
self._searchOpen = true
local theme = self._theme
local field = Instance.new("Frame")
field.Name = "SearchField"
field.Position = UDim2.new(0, 9, 0.5, -15)
field.Size = UDim2.new(1, -(self._controlsFrame.AbsoluteSize.X / _liyScale(self._controlsFrame) + 26), 0, 30)
field.BackgroundColor3 = theme.Element
field.BorderSizePixel = 0
field.ZIndex = 8
field.Parent = self._header
local fieldCorner = Instance.new("UICorner")
fieldCorner.CornerRadius = UDim.new(0, 6)
fieldCorner.Parent = field
local box = Instance.new("TextBox")
box.Name = "SearchInput"
box.Size = UDim2.new(1, -28, 1, 0)
box.Position = UDim2.fromOffset(14, 0)
box.BackgroundTransparency = 1
box.Text = ""
box.PlaceholderText = "Search tabs and features"
box.PlaceholderColor3 = theme.TextMuted
box.TextColor3 = theme.TextPrimary
box.Font = theme.FontRegular
box.TextSize = theme.FontSizeRegular
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextTruncate = Enum.TextTruncate.AtEnd
box.ClearTextOnFocus = false
box.ZIndex = 9
box.Parent = field
local panel = Instance.new("TextButton")
panel.Name = "SearchPanel"
panel.Text = ""
panel.AutoButtonColor = false
panel.Position = UDim2.fromOffset(1, 1)
panel.Size = UDim2.new(1, -7, 1, -2)
panel.BackgroundColor3 = theme.Card
panel.BorderSizePixel = 0
panel.ZIndex = 40
panel.Visible = false
panel.Parent = self._contentArea
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = theme.WindowCornerRadius or UDim.new(0, 18)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = theme.Border
panelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
panelStroke.Parent = panel
local list = Instance.new("ScrollingFrame")
list.Name = "Results"
list.Position = UDim2.fromOffset(12, 12)
list.Size = UDim2.new(1, -18, 1, -24)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.ScrollBarImageColor3 = theme.Scrollbar
list.CanvasSize = UDim2.new()
list.ZIndex = 41
list.Parent = panel
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 4)
layout.Parent = list
_liyFitCanvas(list, layout)
self._searchField, self._searchBox, self._searchPanel, self._searchList = field, box, panel, list
if self._titleLabel then
self._titleLabel.Visible = false
end
local function refresh()
for _, child in ipairs(list:GetChildren()) do
if child:IsA("GuiObject") then
child:Destroy()
end
end
local query = string.match(box.Text, "^%s*(.-)%s*$")
panel.Visible = #query >= 2
if not panel.Visible then
return
end
list.CanvasPosition = Vector2.new()
local results = self:_searchIndex(query)
if #results == 0 then
local none = Instance.new("TextLabel")
none.Name = "Empty"
none.Size = UDim2.new(1, -8, 0, 40)
none.BackgroundTransparency = 1
none.Text = "Nothing found for \"" .. query .. "\""
none.TextColor3 = theme.TextMuted
none.Font = theme.FontRegular
none.TextSize = theme.FontSizeRegular
none.TextTruncate = Enum.TextTruncate.AtEnd
none.ZIndex = 42
none.Parent = list
end
for index, result in ipairs(results) do
if index > 40 then
break
end
local row = Instance.new("TextButton")
row.Name = "Result"
row.Size = UDim2.new(1, -8, 0, 42)
row.BackgroundColor3 = theme.Element
row.AutoButtonColor = true
row.BorderSizePixel = 0
row.Text = ""
row.LayoutOrder = index
row.ZIndex = 42
row.Parent = list
local rowCorner = Instance.new("UICorner")
rowCorner.CornerRadius = theme.SmallCornerRadius
rowCorner.Parent = row
local path = result.Tab._titleLabel and result.Tab._titleLabel.Text or "Tab"
if result.Section and result.Comp then
path = path .. "  /  " .. tostring(result.Section._name or "")
elseif not result.Section then
path = "Tab"
end
for line, item in ipairs({ { result.Title, theme.TextPrimary, theme.FontSizeRegular, 4, 18 }, { path, theme.TextMuted, theme.FontSizeSmall, 22, 15 } }) do
local text = Instance.new("TextLabel")
text.Name = line == 1 and "Title" or "Path"
text.Position = UDim2.fromOffset(12, item[4])
text.Size = UDim2.new(1, -24, 0, item[5])
text.BackgroundTransparency = 1
text.Text = item[1]
text.TextColor3 = item[2]
text.TextSize = item[3]
text.Font = theme.FontRegular
text.TextXAlignment = Enum.TextXAlignment.Left
text.TextTruncate = Enum.TextTruncate.AtEnd
text.ZIndex = 43
text.Parent = row
end
row.Activated:Connect(function()
self:_jumpTo(result)
end)
end
end
self._searchRefresh = refresh
box:GetPropertyChangedSignal("Text"):Connect(refresh)
box.FocusLost:Connect(function(enterPressed)
if not self._searchOpen or self._searchBox ~= box then
return
end
if enterPressed and #box.Text >= 2 then
local first = self:_searchIndex(string.match(box.Text, "^%s*(.-)%s*$"))[1]
if first then
self:_jumpTo(first)
end
elseif box.Text == "" then
task.delay(0.15, function()
if self._searchBox == box and box.Text == "" and not box:IsFocused() then
self:CloseSearch()
end
end)
end
end)
box:CaptureFocus()
end
function Window:CloseSearch()
if not self._searchOpen then
return
end
self._searchOpen = false
if self._searchField then self._searchField:Destroy() end
if self._searchPanel then self._searchPanel:Destroy() end
self._searchField, self._searchBox, self._searchPanel, self._searchList, self._searchRefresh = nil, nil, nil, nil, nil
if self._titleLabel then
self._titleLabel.Visible = true
end
end
function Window:ToggleSearch()
if self._searchOpen then
self:CloseSearch()
else
self:OpenSearch()
end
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
end
function Window:Open()
self._minimized = false
self._mainFrame.Visible = true
if self._mobilePin then
self._mobilePin:SetVisible(true)
self._mobilePin:SetOpenState(true)
end
self:_updateColumns()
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
local sbW = self._sidebarCollapsed and 54 or (self._sizePreset and self._sizePreset.SidebarWidth or 192)
self:_layoutPanels(sbW)
if self._tabGroupsScroll then
local p = self._tabGroupsScroll:FindFirstChildOfClass("UIPadding")
if p then
p.PaddingLeft = UDim.new(0, self._sidebarCollapsed and 9 or 10)
p.PaddingRight = UDim.new(0, self._sidebarCollapsed and 9 or 10)
end
end
if self._profileCard then
self._profileCard.Visible = false
self._profileCard.Active = false
end
self:_layoutBrand()
for _, tabGroup in ipairs(self._tabGroups or {}) do
if tabGroup._header then
tabGroup._header.Visible = not self._sidebarCollapsed
end
if tabGroup.UpdateHeight then
tabGroup:UpdateHeight()
end
end
for _, tab in ipairs(self._allTabs or {}) do
if tab._button then
if tab._initial then
tab._initial.Visible = self._sidebarCollapsed
end
end
if tab._titleLabel then
tab._titleLabel.Visible = not self._sidebarCollapsed
end
if tab._iconLabel then
tab._iconLabel.Position = self._sidebarCollapsed and UDim2.new(0.5, -9, 0.5, -9) or UDim2.new(0, 9, 0.5, -9)
end
end
end
function Window:_showTabName(tab)
if not self._sidebarCollapsed or not tab._button then
return
end
local theme = self._theme
local tip = self._tabTip
if not tip then
tip = Instance.new("TextLabel")
tip.Name = "TabName"
tip.BorderSizePixel = 0
tip.ZIndex = 60
tip.Active = false
local tipCorner = Instance.new("UICorner")
tipCorner.CornerRadius = UDim.new(0, 6)
tipCorner.Parent = tip
local tipStroke = Instance.new("UIStroke")
tipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tipStroke.Parent = tip
tip.Parent = self._mainFrame
self._tabTip = tip
end
local text = tab._titleLabel and tab._titleLabel.Text or ""
local width = _liyTextService:GetTextSize(text, theme.FontSizeSmall, theme.FontRegular, Vector2.new(1000, 100)).X
local scale = _liyScale(self._mainFrame)
local y = (tab._button.AbsolutePosition.Y - self._mainFrame.AbsolutePosition.Y + tab._button.AbsoluteSize.Y / 2) / scale
tip.Text = text
tip.Font = theme.FontRegular
tip.TextSize = theme.FontSizeSmall
tip.TextColor3 = theme.TextPrimary
tip.BackgroundColor3 = theme.ElementHover
tip:FindFirstChildOfClass("UIStroke").Color = theme.BorderWindow
tip.Size = UDim2.fromOffset(width + 20, 26)
tip.Position = UDim2.fromOffset((self._sidebarWidth or 54) + 4, y - 13)
tip.Visible = true
self._tabTipOwner = tab
if game:GetService("UserInputService").TouchEnabled then
task.delay(1, function()
self:_hideTabName(tab)
end)
end
end
function Window:_hideTabName(tab)
if self._tabTip and (tab == nil or self._tabTipOwner == tab) then
self._tabTip.Visible = false
end
end
function Window:_layoutBrand()
self:_hideTabName()
local collapsed = self._sidebarCollapsed
for _, label in ipairs(self._brandLabels or {}) do
label.Visible = not collapsed
end
end
function Window:ToggleSidebar()
self:SetSidebarCollapsed(not self._sidebarCollapsed)
end
function Window:SetTwoColumnsMode(enabled)
self._forceTwoColumns = enabled
self._columnsPicked = true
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
self._originalSize = preset.DefaultSize
self:_fitWindow()
local sbW = preset.SidebarWidth or 192
self._headerHeight = preset.HeaderHeight or 46
self:_layoutPanels(self._sidebarCollapsed and 54 or sbW)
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
-- stays where it is while the slider moves, goes back to the middle afterwards
self:_fitWindow(true)
local change = (self._scaleChange or 0) + 1
self._scaleChange = change
task.delay(0.5, function()
if self._scaleChange == change and not self._destroyed then
self:_fitWindow()
end
end)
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
local gameInfo = envSec:CreateParagraph({
Title = activeGameName,
Content = string.format("Executor: %s\nPlace ID: %s\nUniverse ID: %s\nJob ID: %s", tostring(executorName), placeIdNum, gameIdNum, serverJobId),
})
task.spawn(function()
local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
if ok and info and info.Name and not self._destroyed then
gameInfo:SetTitle(info.Name)
end
end)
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
local initialTwo = self:_tabColumns({})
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
self._panelTransparency = value
if self._mobilePin then
self._mobilePin:SetGlass(value)
end
self._mainFrame.BackgroundTransparency = value
self._sidebar.BackgroundTransparency = value
self._sidebarFlatRight.BackgroundTransparency = value
for _, tab in ipairs(self._allTabs or {}) do
for _, section in ipairs(tab._sections or {}) do
if section._container then
section._container.BackgroundTransparency = value
if section._header then
section._header.BackgroundTransparency = value
section._header:FindFirstChild("FlatBottom").BackgroundTransparency = value
end
end
end
end
end
function Window:SetGroupTransparency(value)
value = math.clamp(value or 0, 0, 1)
self:SetTransparency(value)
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
groupContainer.Size = UDim2.new(1, 0, 0, 24)
groupContainer.BackgroundTransparency = 1
groupContainer.LayoutOrder = groupOrder
groupContainer.Parent = self._tabGroupsScroll
local gList = Instance.new("UIListLayout")
gList.SortOrder = Enum.SortOrder.LayoutOrder
gList.Padding = UDim.new(0, 3)
gList.Parent = groupContainer
local gLine = Instance.new("Frame")
gLine.Name = "GroupLine"
gLine.Size = UDim2.new(1, 0, 0, 7)
gLine.BackgroundTransparency = 1
gLine.LayoutOrder = 0
gLine.Visible = false
gLine.Parent = groupContainer
local gLineFill = Instance.new("Frame")
gLineFill.Name = "Divider"
gLineFill.Size = UDim2.new(1, -16, 0, 1)
gLineFill.Position = UDim2.new(0, 8, 0, 0)
gLineFill.BackgroundColor3 = self._theme.Border
gLineFill.BorderSizePixel = 0
gLineFill.Parent = gLine
local gHeader = Instance.new("TextButton")
gHeader.Name = "Header"
gHeader.Size = UDim2.new(1, 0, 0, 24)
gHeader.BackgroundTransparency = 1
gHeader.AutoButtonColor = false
gHeader.Text = ""
gHeader.LayoutOrder = 1
gHeader.Visible = not self._sidebarCollapsed
gHeader.Parent = groupContainer
local gTitle = Instance.new("TextLabel")
gTitle.Name = "Title"
gTitle.Size = UDim2.new(1, -34, 1, 0)
gTitle.TextTruncate = Enum.TextTruncate.AtEnd
gTitle.Position = UDim2.new(0, 9, 0, 0)
gTitle.BackgroundTransparency = 1
gTitle.Text = name
gTitle.TextColor3 = self._theme.TextMuted
gTitle.Font = self._theme.FontRegular
gTitle.TextSize = 12
gTitle.TextXAlignment = Enum.TextXAlignment.Left
gTitle.Parent = gHeader
local gArrow = Instance.new("ImageLabel")
gArrow.Name = "Arrow"
gArrow.Size = UDim2.fromOffset(12, 12)
gArrow.Position = UDim2.new(1, -22, 0.5, -6)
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
local h = count > 0 and (count * 35 + (count - 1) * 3) or 0
local above = false
for _, other in ipairs(self._tabGroups) do
if other ~= tabGroupObj and other._container.LayoutOrder < groupContainer.LayoutOrder then
above = true
end
end
gLine.Visible = self._sidebarCollapsed and above and h > 0
gLineFill.BackgroundColor3 = self._theme.Border
tabsFrame.Visible = self._sidebarCollapsed or not tabGroupObj._collapsed
local headerH = self._sidebarCollapsed and (gLine.Visible and 7 or 0) or 24
tabsFrame.Size = UDim2.new(1, 0, 0, h)
if tabsFrame.Visible then
groupContainer.Size = UDim2.new(1, 0, 0, headerH + (h > 0 and ((headerH > 0 and 3 or 0) + h) or 0))
else
groupContainer.Size = UDim2.new(1, 0, 0, headerH)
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
task.defer(function()
for _, other in ipairs(self._tabGroups) do
other:UpdateHeight()
end
end)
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
if self._searchOpen and self._searchBox and self._searchBox.Text == "" then
self:CloseSearch()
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
local btnBg = _liyHeaderFill(targetTheme)
local btnHov = targetTheme.ElementActive
local iconCol = targetTheme.TextSecondary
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
if self._headerStroke then
self._headerStroke.Color = targetTheme.Border
end
if self._sidebarDivider then
self._sidebarDivider.BackgroundColor3 = targetTheme.Border
end
for index, label in ipairs(self._brandLabels or {}) do
label.TextColor3 = index == 1 and targetTheme.TextPrimary or targetTheme.TextMuted
end
if self._searchBtn then
self._searchBtn.BackgroundColor3 = btnBg
self._searchIcon.ImageColor3 = iconCol
end
if self._searchOpen then
self:CloseSearch()
end
if self._headerFlatBottom then
self._headerFlatBottom.BackgroundColor3 = targetTheme.Header
end
if self._headerDivider then
self._headerDivider.BackgroundColor3 = targetTheme.Border
end
if self._titleLabel then
self._titleLabel.TextColor3 = targetTheme.TextPrimary
self:_refreshHeaderTitle()
for _, group in ipairs(self._tabGroups or {}) do
local line = group._container:FindFirstChild("GroupLine")
if line then
line:FindFirstChild("Divider").BackgroundColor3 = targetTheme.Border
end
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
self._gripIcon.ImageColor3 = isDark and Color3.fromRGB(125, 141, 160) or Color3.fromRGB(80, 90, 110)
end
if self._logoStroke then
self._logoStroke.Color = targetTheme.BorderWindow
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
local themeRun = {}
self._themeRun = themeRun
local mark = os.clock()
local tabOrder = { self._activeTab }
for _, tab in ipairs(self._allTabs or {}) do
if tab ~= self._activeTab then
table.insert(tabOrder, tab)
end
end
for _, tab in ipairs(tabOrder) do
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
if self._buildBudget ~= 0 and tab ~= self._activeTab then
mark = _liyBreath(mark, 0.008)
if self._destroyed or self._themeRun ~= themeRun then
return
end
end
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
local btnBg = (_liyButton(targetTheme, false))
local btnTextCol = _liyAccentText(targetTheme)
local strokeCol = _liyAccentText(targetTheme)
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
local targetColor = isActive and prg._accentColor or (isCompleted and (prg._accentColor:Lerp(targetTheme.Card, 0.55)) or targetTheme.SliderTrack)
local targetIconColor = (isActive or isCompleted) and (isActive and _liyOn(prg._accentColor) or targetTheme.TextPrimary) or targetTheme.TextMuted
local targetLabelColor = isActive and prg._accentColor or (isCompleted and (targetTheme.TextSecondary) or targetTheme.TextMuted)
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
local btnBg, _, _, btnTextCol = _liyButton(targetTheme, btn:GetAttribute("LiyPrimary"))
local btnStrokeCol = btnTextCol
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
if section._header then
local strip = targetTheme.SectionHeader or targetTheme.Card
section._header.BackgroundColor3 = strip
section._header:FindFirstChild("FlatBottom").BackgroundColor3 = strip
section._header:FindFirstChild("Line").BackgroundColor3 = targetTheme.Border
local badge = section._header:FindFirstChild("IconBadge")
if badge then
badge.BackgroundColor3 = targetTheme.Element
badge:FindFirstChild("BorderStroke").Color = targetTheme.Border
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
comp._track.BackgroundColor3 = targetTheme.SliderTrack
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
comp._selectionLabel.TextColor3 = comp._selectionLabel.Text == "Select..." and targetTheme.TextMuted or targetTheme.TextPrimary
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
comp._actionBtn.BackgroundColor3 = (_liyButton(targetTheme, false))
comp._actionBtn.TextColor3 = _liyAccentText(targetTheme)
if comp._actionStroke then
comp._actionStroke.Color = _liyAccentText(targetTheme)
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
elseif desc:GetAttribute("LiyPrimary") ~= nil then
if desc:FindFirstChild("Shade") then desc:FindFirstChild("Shade").Color = _liyShade(targetTheme) end
local bg, _, _, text = _liyButton(targetTheme, desc:GetAttribute("LiyPrimary"))
desc.BackgroundColor3 = bg
if desc.Name == "ActionButton" then
desc.TextColor3 = text
end
elseif desc.Name:find("Button_") or desc.Name == "ActionButton" then
desc.BackgroundColor3 = (_liyButton(targetTheme, false))
if desc.Name == "ActionButton" then
desc.TextColor3 = _liyAccentText(targetTheme)
end
local st = desc:FindFirstChildOfClass("UIStroke")
if st then
st.Color = _liyAccentText(targetTheme)
st.Enabled = true
end
elseif desc.Name == "KeyButton" then
desc.BackgroundColor3 = targetTheme.Element
desc.TextColor3 = targetTheme.TextPrimary
local kbStroke = desc:FindFirstChildOfClass("UIStroke")
if kbStroke then kbStroke.Color = targetTheme.Border end
elseif desc.Name == "Track" then
desc.BackgroundColor3 = targetTheme.SliderTrack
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
desc.BackgroundColor3 = targetTheme.Element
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
elseif desc.Name == "Knob" and desc.Parent and desc.Parent.Name == "Fill" then
desc.BackgroundColor3 = targetTheme.SliderFill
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
if desc.Parent and desc.Parent:GetAttribute("LiyPrimary") ~= nil then
desc.TextColor3 = select(4, _liyButton(targetTheme, desc.Parent:GetAttribute("LiyPrimary")))
elseif desc.Name == "ValueLabel" and desc.Parent and desc.Parent.Name:find("^Slider_") then
desc.TextColor3 = _liyAccentText(targetTheme)
elseif desc.Name == "ValueLabel" or desc.Name == "Value" then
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
elseif desc.Name == "SelectionLabel" then
desc.TextColor3 = desc.Text == "Select..." and targetTheme.TextMuted or targetTheme.TextPrimary
elseif desc.Name == "Description" or desc.Name == "Desc" then
desc.TextColor3 = targetTheme.TextMuted
elseif desc.Name == "Content" or desc.Name == "Username" or desc.Name == "Subtitle" then
desc.TextColor3 = targetTheme.TextSecondary
end
elseif desc:IsA("ImageLabel") then
if desc.Name == "Tick" then
desc.ImageColor3 = _liyOn(targetTheme.ToggleActive)
elseif desc.Name == "Arrow" or desc.Name == "Chevron" then
desc.ImageColor3 = targetTheme.TextMuted
end
end
end
end
function Window:Destroy()
if self._destroyed then return end
self._destroyed = true
if self._screenGui then
self._screenGui.Enabled = false
end
if self._buildStage then
self._buildStage:Destroy()
end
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
function TabGroup:CreateTab(options, icon)
if type(options) == "string" and icon ~= nil then
options = { Name = options, Icon = icon }
end
local name = type(options) == "table" and (options.Name or options.Text) or tostring(options)
local iconId = type(options) == "table" and (options.Icon or options.Image) or nil
local devName = string.lower(self._window:_columnDevice() or "pc")
local defaultTwoCols = (devName == "pc" or devName == "tablet")
local twoColumns = defaultTwoCols
if self._window._forceTwoColumns ~= nil then
twoColumns = self._window._forceTwoColumns
elseif type(options) == "table" and options.TwoColumns ~= nil then
twoColumns = options.TwoColumns
end
local wantTwo = nil
if type(options) == "table" then wantTwo = options.TwoColumns end
if self._window._narrow and not self._window._columnsPicked then twoColumns = false end
local tabBtn = Instance.new("TextButton")
tabBtn.Name = "Tab_" .. name
tabBtn.Size = UDim2.new(1, 0, 0, 35)
tabBtn.BackgroundColor3 = self._window._theme.SidebarItemActive
tabBtn.BackgroundTransparency = 1
tabBtn.AutoButtonColor = false
tabBtn.Text = ""
tabBtn.BorderSizePixel = 0
tabBtn.LayoutOrder = #self._tabs + 1
tabBtn.Parent = self._tabsFrame
local corner = Instance.new("UICorner")
corner.CornerRadius = self._window._theme.PillCornerRadius or UDim.new(1, 0)
corner.Parent = tabBtn
local isDarkTab = (self._window._currentThemeMode ~= "Light")
local activeBar = Instance.new("Frame")
activeBar.Name = "ActiveBar"
activeBar.Size = UDim2.new(0, 3, 0, 20)
activeBar.Position = UDim2.new(0, -9, 0.5, -10)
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
iconLabel.Position = self._window._sidebarCollapsed and UDim2.new(0.5, -9, 0.5, -9) or UDim2.new(0, 9, 0.5, -9)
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
labelOffset = 36
end
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -labelOffset - 12, 1, 0)
titleLabel.Position = UDim2.new(0, labelOffset, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = name
titleLabel.TextColor3 = self._window._theme.TextSecondary
titleLabel.Font = self._window._theme.FontRegular
titleLabel.TextSize = self._window._theme.FontSizeRegular
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Visible = not self._window._sidebarCollapsed
titleLabel.Parent = tabBtn
_liyFitLabel(titleLabel, self._window._theme.FontSizeRegular, 11)
local initialLabel = nil
if not iconId then
initialLabel = Instance.new("TextLabel")
initialLabel.Name = "Initial"
initialLabel.Size = UDim2.new(1, 0, 1, 0)
initialLabel.BackgroundTransparency = 1
initialLabel.Text = string.upper(string.sub(name, 1, 1))
initialLabel.TextColor3 = self._window._theme.TextMuted
initialLabel.Font = self._window._theme.FontBold
initialLabel.TextSize = self._window._theme.FontSizeRegular
initialLabel.Visible = self._window._sidebarCollapsed == true
initialLabel.Parent = tabBtn
end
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
_initial = initialLabel,
_iconId = iconId,
_contentContainer = contentContainer,
_layoutEngine = layoutEngine,
_wantTwo = wantTwo,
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
local tabEnter = tabBtn.MouseEnter:Connect(function()
self._window:_showTabName(tabObj)
if self._window._activeTab ~= tabObj then
tabBtn.BackgroundColor3 = self._window._theme.SidebarItem
TweenService:Create(tabBtn, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
end
end)
local tabLeave = tabBtn.MouseLeave:Connect(function()
self._window:_hideTabName(tabObj)
if self._window._activeTab ~= tabObj then
TweenService:Create(tabBtn, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
end
end)
if self._window._cleanup then
self._window._cleanup:Add(tabEnter)
self._window._cleanup:Add(tabLeave)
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
local theme = self._window._theme
local fill = theme.SidebarItemActive
local on = _liyOn(fill)
TweenService:Create(self._button, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
self._button.BackgroundTransparency = 0
self._button.BackgroundColor3 = fill
self._titleLabel.TextColor3 = on
self._titleLabel.Font = theme.FontBold
if self._iconLabel then
self._iconLabel.ImageColor3 = on
end
if self._initial then
self._initial.TextColor3 = on
end
if self._activeBar then
self._activeBar.BackgroundColor3 = theme.Accent
self._activeBar.Visible = true
end
local ring = self._button:FindFirstChild("ActiveStroke")
if ring then
ring.Color = theme.BorderWindow
ring.Enabled = true
end
self._contentContainer.Visible = true
self._window:_refreshHeaderTitle()
end
function Tab:_deactivate()
local theme = self._window._theme
TweenService:Create(self._button, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
self._button.BackgroundTransparency = 1
self._titleLabel.TextColor3 = theme.TextSecondary
self._titleLabel.Font = theme.FontRegular
if self._iconLabel then
self._iconLabel.ImageColor3 = theme.TextSecondary
end
if self._initial then
self._initial.TextColor3 = theme.TextSecondary
end
if self._activeBar then
self._activeBar.Visible = false
end
local ring = self._button:FindFirstChild("ActiveStroke")
if ring then
ring.Enabled = false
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
_liyIdentity()
local sectionName = type(nameOrOptions) == "table" and (nameOrOptions.Title or nameOrOptions.Name or nameOrOptions.Text or "Section") or tostring(nameOrOptions)
local sectionOptions = type(nameOrOptions) == "table" and nameOrOptions or {}
local sectionParent = self._layoutEngine:GetSectionParent(sectionOptions)
local sectionCard = Instance.new("Frame")
sectionCard.Name = "Section_" .. sectionName
sectionCard.Size = UDim2.new(1, 0, 0, 36)
sectionCard.BackgroundColor3 = self._window._theme.Card
sectionCard.BackgroundTransparency = self._window._panelTransparency or 0.4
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
local sidePad = self._window._currentDevice == "Android" and 12 or 16
sidePad = 10
sPadding.Parent = sectionCard
local sList = Instance.new("UIListLayout")
sList.SortOrder = Enum.SortOrder.LayoutOrder
sList.Padding = UDim.new(0, 0)
sList.Parent = sectionCard
local sHeader = Instance.new("TextButton")
sHeader.Name = "Header"
sHeader.Size = UDim2.new(1, 0, 0, 36)
sHeader.BackgroundColor3 = self._window._theme.SectionHeader or self._window._theme.Card
sHeader.BackgroundTransparency = self._window._panelTransparency or 0
sHeader.BorderSizePixel = 0
sHeader.AutoButtonColor = false
sHeader.Text = ""
sHeader.LayoutOrder = 1
sHeader.Parent = sectionCard
local sHeaderCorner = Instance.new("UICorner")
sHeaderCorner.CornerRadius = self._window._theme.CornerRadius
sHeaderCorner.Parent = sHeader
local sFlat = Instance.new("Frame")
sFlat.Name = "FlatBottom"
sFlat.Size = UDim2.new(1, 0, 0, 10)
sFlat.Position = UDim2.new(0, 0, 1, -10)
sFlat.BackgroundColor3 = sHeader.BackgroundColor3
sFlat.BackgroundTransparency = sHeader.BackgroundTransparency
sFlat.BorderSizePixel = 0
sFlat.Visible = false
sFlat.Parent = sHeader
local sLine = Instance.new("Frame")
sLine.Name = "Line"
sLine.Size = UDim2.new(1, 0, 0, 1)
sLine.Position = UDim2.new(0, 0, 1, -1)
sLine.BackgroundColor3 = self._window._theme.Border
sLine.BorderSizePixel = 0
sLine.Visible = false
sLine.Parent = sHeader
local secOffset = 12
local secIcon = sectionOptions.Icon or sectionOptions.Image or self._iconId
local sImg = nil
if secIcon then
local iconService = self._window._iconService
sImg = Instance.new("ImageLabel")
sImg.Name = "SectionIcon"
sImg.Size = UDim2.fromOffset(14, 14)
sImg.Position = UDim2.new(0.5, -7, 0.5, -7)
sImg.BackgroundTransparency = 1
sImg.ScaleType = Enum.ScaleType.Fit
local sBadge = Instance.new("Frame")
sBadge.Name = "IconBadge"
sBadge.Size = UDim2.fromOffset(24, 24)
sBadge.Position = UDim2.new(0, 8, 0.5, -12)
sBadge.BackgroundColor3 = self._window._theme.Element
sBadge.BorderSizePixel = 0
sBadge.Parent = sHeader
local sBadgeCorner = Instance.new("UICorner")
sBadgeCorner.CornerRadius = UDim.new(0, 6)
sBadgeCorner.Parent = sBadge
_liyFieldStroke(sBadge, self._window._theme)
sImg.Parent = sBadge
if iconService and iconService.Apply then
iconService.Apply(sImg, secIcon, self._window._theme.TextPrimary)
else
sImg.Image = tostring(secIcon)
sImg.ImageColor3 = self._window._theme.TextPrimary
end
secOffset = 41
end
local sTitle = Instance.new("TextLabel")
sTitle.Name = "Title"
sTitle.Size = UDim2.new(1, -30 - secOffset, 1, 0)
sTitle.Position = UDim2.new(0, math.max(secOffset, 2), 0, 0)
sTitle.TextTruncate = Enum.TextTruncate.AtEnd
sTitle.BackgroundTransparency = 1
sTitle.Text = sectionName
sTitle.TextColor3 = self._window._theme.TextPrimary
sTitle.Font = self._window._theme.FontBold
sTitle.TextSize = self._window._theme.FontSizeSection
sTitle.TextXAlignment = Enum.TextXAlignment.Left
sTitle.Parent = sHeader
local sArrow = Instance.new("ImageLabel")
sArrow.Name = "Arrow"
sArrow.Size = UDim2.fromOffset(12, 12)
sArrow.Position = UDim2.new(1, -24, 0.5, -6)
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
local bodyPad = Instance.new("UIPadding")
bodyPad.PaddingTop = UDim.new(0, 10)
bodyPad.PaddingBottom = UDim.new(0, 10)
bodyPad.PaddingLeft = UDim.new(0, sidePad)
bodyPad.PaddingRight = UDim.new(0, sidePad)
bodyPad.Parent = sBody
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
sBody.Size = UDim2.new(1, 0, 0, h > 0 and h + 20 or 0)
local open = h > 0 and sBody.Visible
sFlat.Visible = open
sLine.Visible = open
if not sectionObj._collapsed then
sectionCard.Size = UDim2.new(1, 0, 0, 36 + (h > 0 and (h + 20) or 0))
else
sectionCard.Size = UDim2.new(1, 0, 0, 36)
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
sectionObj._setCollapsed(not sectionObj._collapsed)
end
function sectionObj._setCollapsed(state)
if sectionObj._collapsed == state then return end
sectionObj._collapsed = state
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
rowFrame.Size = UDim2.new(1, 0, 0, theme.SmallElementHeight or 38)
rowFrame.BackgroundTransparency = 1
rowFrame.BorderSizePixel = 0
rowFrame.Parent = parent
local rList = Instance.new("UIListLayout")
rList.FillDirection = Enum.FillDirection.Horizontal
rList.SortOrder = Enum.SortOrder.LayoutOrder
rList.Padding = UDim.new(0, 8)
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
local gapTotal = (count - 1) * 8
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
container.Size = UDim2.new(1, 0, 0, desc and 40 or 26)
container.BackgroundColor3 = theme.Element
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = theme.SmallCornerRadius or UDim.new(0, 5)
corner.Parent = container
local mainLbl = Instance.new("TextLabel")
mainLbl.Name = "Text"
mainLbl.Size = UDim2.new(1, -4, 0, desc and 20 or 26)
mainLbl.Position = UDim2.new(0, 2, 0, desc and 1 or 0)
mainLbl.BackgroundTransparency = 1
mainLbl.Text = text
mainLbl.TextColor3 = theme.TextSecondary
mainLbl.Font = theme.FontRegular
mainLbl.TextSize = theme.FontSizeSmall + 1
mainLbl.TextXAlignment = Enum.TextXAlignment.Left
mainLbl.TextTruncate = Enum.TextTruncate.AtEnd
mainLbl.Parent = container
_liyFitLabel(mainLbl, theme.FontSizeSmall + 1, 11)
local descLbl = nil
if desc then
descLbl = Instance.new("TextLabel")
descLbl.Name = "Desc"
descLbl.Size = UDim2.new(1, -4, 0, 16)
descLbl.Position = UDim2.new(0, 2, 0, 21)
descLbl.BackgroundTransparency = 1
descLbl.Text = desc
descLbl.TextColor3 = theme.TextMuted
descLbl.Font = theme.FontRegular
descLbl.TextSize = theme.FontSizeSmall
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
self._mainLbl.TextColor3 = newTheme.TextSecondary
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
function Section:_stage()
local stage = self._window._buildStage
if not stage then
stage = Instance.new("Frame")
stage.Name = "Stage"
self._window._buildStage = stage
end
return stage
end
function Section:_registerItem(comp)
self._itemCount = (self._itemCount or 0) + 1
if comp and comp._container then
comp._container.LayoutOrder = self._itemCount
comp._container.Parent = self._body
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
self:_stage(),
options,
self._window._theme,
self._window._cleanup
)
if not self._hasMainButton and not btn._actionBtn and btn.SetPrimary then
self._hasMainButton = true
if type(options) == "table" and options.Primary == true then
btn:SetPrimary(true)
end
end
return self:_registerItem(btn)
end
function Section:CreateButtonGroup(options)
local grp = self._window._components.ButtonGroup.new(
self:_stage(),
options,
self._window._theme,
self._window._cleanup,
self._window._components.Button
)
return self:_registerItem(grp)
end
function Section:CreateToggle(options)
local tog = self._window._components.Toggle.new(
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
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
self:_stage(),
options,
self._window._theme,
self._window._cleanup
)
return self:_registerItem(par)
end
function Section:CreatePanel(options)
local pnl = self._window._components.Panel.new(
self:_stage(),
options,
self._window._theme,
self._window._cleanup
)
return self:_registerItem(pnl)
end
Section.AddPanel = Section.CreatePanel
function Section:CreateProgress(options)
local prg = self._window._components.Progress.new(
self:_stage(),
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
self:_stage(),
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
self:_stage(),
options,
self._window._theme,
self._window._cleanup
)
return self:_registerItem(div)
end
function Section:CreateBanner(options)
local ban = self._window._components.Banner.new(
self:_stage(),
options,
self._window._theme,
self._window._cleanup
)
return self:_registerItem(ban)
end
function Section:CreateProgression(options)
local prg = self._window._components.Progression.new(
self:_stage(),
options,
self._window._theme,
self._window._cleanup,
self._window._components
)
return self:_registerItem(prg)
end
function Section:CreateColorPicker(options)
local cp = self._window._components.ColorPicker.new(
self:_stage(),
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
local row = Row.new(self:_stage(), self._window._theme, self._window._cleanup, self._window._components, self._window, self._name)
return self:_registerItem(row)
end
function Section:CreateLabel(optionsOrText)
local lbl = Label.new(self:_stage(), optionsOrText, self._window._theme, self._window._cleanup, self)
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
local walkDescendants = Window._walkAndThemeDescendants
function Window:_walkAndThemeDescendants(rootInstance, targetTheme, isDark)
walkDescendants(self, rootInstance, targetTheme, isDark)
if not rootInstance then return end
for _, desc in ipairs(rootInstance:GetDescendants()) do
if desc:GetAttribute("LiyTile") then
_liyTilePaint(desc, targetTheme)
elseif desc.Name == "ListContainer" then
desc.BackgroundColor3 = targetTheme.Background
elseif desc.Name == "Label" and desc.Parent:GetAttribute("LiyOpt") == false then
desc.TextColor3 = targetTheme.TextSecondary
elseif desc:GetAttribute("LiyRow") then
desc.BackgroundColor3 = targetTheme.Element
if desc:FindFirstChild("Value") then _liyStatPaint(desc:FindFirstChild("Value"), targetTheme) end
elseif desc:GetAttribute("LiyChip") then
desc.BackgroundColor3 = targetTheme.Element
end
end
end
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
_liyIdentity()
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
if okHui and hui and (not _liyLowIdentity or _liyCanHold(hui)) then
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
