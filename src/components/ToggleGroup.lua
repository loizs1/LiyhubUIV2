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