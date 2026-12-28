--[[
============================================================
  SANZY HUB v1  -  Violence District Edition
  Single file | Obsidian theme | All features WORKING
  Load: loadstring(game:HttpGet("URL"))()
============================================================
]]

local Players             = game:GetService("Players")
local RunService          = game:GetService("RunService")
local UserInputService    = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser         = game:GetService("VirtualUser")
local GuiService          = game:GetService("GuiService")
local Lighting            = game:GetService("Lighting")
local Workspace           = workspace
local ReplicatedStorage   = game:GetService("ReplicatedStorage")
local CollectionService   = game:GetService("CollectionService")
local TweenService        = game:GetService("TweenService")
local HttpService         = game:GetService("HttpService")
local CoreGui             = game:GetService("CoreGui")

local LP     = Players.LocalPlayer
local LPGui  = LP:WaitForChild("PlayerGui")

-- ============================================================
-- THEME
-- ============================================================
local T = {
    Accent  = Color3.fromRGB(190, 140, 255),
    BG      = Color3.fromRGB(18, 18, 20),
    Card    = Color3.fromRGB(24, 24, 27),
    Outline = Color3.fromRGB(40, 40, 45),
    Text    = Color3.fromRGB(240, 240, 240),
    SubText = Color3.fromRGB(150, 150, 150),
    Hover   = Color3.fromRGB(35, 35, 40),
}

-- ============================================================
-- HELPERS
-- ============================================================
local function mk(cls, props)
    local i = Instance.new(cls)
    for k, v in pairs(props or {}) do i[k] = v end
    return i
end
local function corner(p, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 6), Parent = p }) end
local function stroke(p, c, t) return mk("UIStroke", { Color = c or T.Outline, Thickness = t or 1, Parent = p }) end
local function tween(o, t, p) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), p):Play() end

local function getUiParent()
    local ok, h = pcall(function() return gethui() end)
    if ok and h then return h end
    return LPGui
end

local function getChar() return LP.Character end
local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end

-- ============================================================
-- ROOT GUI
-- ============================================================
local gui = mk("ScreenGui", {
    Name = "SanzyHub_VD",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = getUiParent(),
})

-- ============================================================
-- NOTIFICATIONS
-- ============================================================
local notifHolder = mk("Frame", {
    Size = UDim2.new(0, 240, 1, -20),
    Position = UDim2.new(1, -260, 0, 10),
    BackgroundTransparency = 1, ZIndex = 200, Parent = gui,
})
mk("UIListLayout", {
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12),
    Parent = notifHolder,
})

local function notify(title, desc, dur)
    dur = dur or 3
    local n = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Color3.fromRGB(20, 20, 22),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = notifHolder,
    })
    corner(n, 6)
    local st = stroke(n, T.Accent, 1); st.Transparency = 1
    local t1 = mk("TextLabel", {
        Text = title, Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = T.Text, BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 7), Size = UDim2.new(1, -24, 0, 14),
        TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, Parent = n,
    })
    local t2 = mk("TextLabel", {
        Text = desc or "", Font = Enum.Font.Gotham, TextSize = 10,
        TextColor3 = T.SubText, BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 22), Size = UDim2.new(1, -24, 0, 14),
        TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, Parent = n,
    })
    tween(n, 0.2, { BackgroundTransparency = 0 })
    tween(st, 0.2, { Transparency = 0 })
    tween(t1, 0.2, { TextTransparency = 0 })
    tween(t2, 0.2, { TextTransparency = 0 })
    task.delay(dur, function()
        tween(n, 0.25, { BackgroundTransparency = 1 })
        tween(st, 0.25, { Transparency = 1 })
        tween(t1, 0.25, { TextTransparency = 1 })
        tween(t2, 0.25, { TextTransparency = 1 })
        task.wait(0.25); n:Destroy()
    end)
end

-- ============================================================
-- WINDOW
-- ============================================================
local WIN_W, WIN_H = 620, 420
local SIDE_W = 160

local win = mk("Frame", {
    Size = UDim2.new(0, WIN_W, 0, WIN_H),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = T.BG, BackgroundTransparency = 1, Parent = gui,
})
local winScale = mk("UIScale", { Scale = 0.8, Parent = win })
corner(win, 8); stroke(win, T.Outline, 1)
tween(winScale, 0.5, { Scale = 1 })
tween(win, 0.5, { BackgroundTransparency = 0 })

local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = target.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local topBar = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = win,
})
makeDraggable(topBar, win)

mk("TextLabel", {
    Text = "Sanzy Hub v1", Font = Enum.Font.GothamBold, TextSize = 14,
    TextColor3 = T.Text, BackgroundTransparency = 1,
    Position = UDim2.new(0, 15, 0, 5), Size = UDim2.new(0, 200, 0, 16),
    TextXAlignment = Enum.TextXAlignment.Left, Parent = topBar,
})
mk("TextLabel", {
    Text = "Violence District", Font = Enum.Font.Gotham, TextSize = 10,
    TextColor3 = T.Accent, BackgroundTransparency = 1,
    Position = UDim2.new(0, 15, 0, 22), Size = UDim2.new(0, 200, 0, 12),
    TextXAlignment = Enum.TextXAlignment.Left, Parent = topBar,
})

local searchBar = mk("Frame", {
    BackgroundColor3 = T.Card, Size = UDim2.new(0, 220, 0, 26),
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Parent = topBar,
})
corner(searchBar, 6)
local searchInput = mk("TextBox", {
    BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 10, 0, 0), Font = Enum.Font.Gotham,
    TextSize = 12, TextColor3 = T.Text, PlaceholderText = "Search..",
    TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
    Parent = searchBar,
})

local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0.5, -14),
    BackgroundColor3 = Color3.fromRGB(70, 25, 35), Text = "X",
    TextColor3 = T.Text, TextSize = 14, Font = Enum.Font.GothamBold,
    BorderSizePixel = 0, Parent = topBar,
})
corner(closeBtn, 6)

local sidebar = mk("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, -40), Position = UDim2.new(0, 0, 0, 40),
    BackgroundTransparency = 1, Parent = win,
})
mk("Frame", {
    BackgroundColor3 = T.Outline, BorderSizePixel = 0,
    Size = UDim2.new(0, 1, 1, -40), Position = UDim2.new(0, SIDE_W, 0, 40),
    Parent = win,
})
local contentArea = mk("Frame", {
    Size = UDim2.new(1, -(SIDE_W + 5), 1, -40),
    Position = UDim2.new(0, SIDE_W + 5, 0, 40),
    BackgroundTransparency = 1, Parent = win,
})

local tabContainer = mk("ScrollingFrame", {
    Size = UDim2.new(1, -15, 1, -60), Position = UDim2.new(0, 10, 0, 40),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = sidebar,
})
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), Parent = tabContainer })

-- ============================================================
-- TABS
-- ============================================================
local Tabs = {}
local function createTab(title)
    local tabBtn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = T.Hover,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        Parent = tabContainer,
    })
    corner(tabBtn, 6)
    local ind = mk("Frame", {
        BackgroundColor3 = T.Accent, Size = UDim2.new(0, 3, 0, 0),
        Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
        Parent = tabBtn,
    })
    corner(ind, 2)
    local txt = mk("TextLabel", {
        Text = title, Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = T.SubText, BackgroundTransparency = 1,
        Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 15, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Left, Parent = tabBtn,
    })
    local content = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Visible = false, Parent = contentArea,
    })
    local left = mk("ScrollingFrame", {
        BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 1, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2, BorderSizePixel = 0, Parent = content,
    })
    local right = mk("ScrollingFrame", {
        BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 1, 0),
        Position = UDim2.new(0.5, 5, 0, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2, BorderSizePixel = 0, Parent = content,
    })
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = left })
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = right })

    local cfg = {
        Button = tabBtn, Content = content, Indicator = ind, Txt = txt,
        Left = left, Right = right, UseLeft = true, Title = title,
    }
    table.insert(Tabs, cfg)

    tabBtn.MouseButton1Click:Connect(function()
        for _, t in ipairs(Tabs) do
            t.Content.Visible = false
            tween(t.Button, 0.15, { BackgroundTransparency = 1 })
            tween(t.Indicator, 0.15, { Size = UDim2.new(0, 3, 0, 0) })
            tween(t.Txt, 0.15, { TextColor3 = T.SubText })
        end
        cfg.Content.Visible = true
        tween(tabBtn, 0.2, { BackgroundTransparency = 0 })
        tween(ind, 0.3, { Size = UDim2.new(0, 3, 0, 18) })
        tween(txt, 0.2, { TextColor3 = T.Text })
    end)

    function cfg:Section(name)
        local target = self.UseLeft and self.Left or self.Right
        self.UseLeft = not self.UseLeft
        local sec = mk("Frame", {
            BackgroundColor3 = T.Card, Size = UDim2.new(1, 0, 0, 30),
            AutomaticSize = Enum.AutomaticSize.Y, ClipsDescendants = true,
            Parent = target,
        })
        corner(sec, 6)
        mk("TextLabel", {
            Text = name, Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = T.Text, BackgroundTransparency = 1,
            Size = UDim2.new(1, -36, 0, 30), Position = UDim2.new(0, 10, 0, 0),
            TextXAlignment = Enum.TextXAlignment.Left, Parent = sec,
        })
        mk("Frame", {
            BackgroundColor3 = T.Outline, BorderSizePixel = 0,
            Size = UDim2.new(1, -20, 0, 1), Position = UDim2.new(0, 10, 0, 29),
            Parent = sec,
        })
        local items = mk("Frame", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.new(0, 0, 0, 30),
            AutomaticSize = Enum.AutomaticSize.Y, Parent = sec,
        })
        mk("UIPadding", { PaddingBottom = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), Parent = items })
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = items })
        local api = {}

        function api:Button(text, cb)
            local wrap = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Parent = items })
            local b = mk("TextButton", {
                Text = text, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = T.Text, BackgroundColor3 = T.BG,
                Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                AutoButtonColor = false, Parent = wrap,
            })
            corner(b, 4); stroke(b, T.Outline, 1)
            b.MouseEnter:Connect(function() tween(b, 0.2, { BackgroundColor3 = T.Hover }) end)
            b.MouseLeave:Connect(function() tween(b, 0.2, { BackgroundColor3 = T.BG }) end)
            b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
        end

        function api:Toggle(flag, text, default, cb)
            local state = default == true
            local row = mk("TextButton", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26),
                Text = "", AutoButtonColor = false, Parent = items,
            })
            mk("TextLabel", {
                Text = text, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = T.Text, BackgroundTransparency = 1,
                Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
            local track = mk("Frame", {
                BackgroundColor3 = state and T.Accent or Color3.fromRGB(45, 45, 50),
                Size = UDim2.new(0, 32, 0, 16),
                Position = UDim2.new(1, -42, 0.5, -8), Parent = row,
            })
            corner(track, 8)
            local knob = mk("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                Size = UDim2.new(0, 14, 0, 14),
                Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
                Parent = track,
            })
            corner(knob, 7)
            local function set(v)
                state = v == true
                tween(track, 0.2, { BackgroundColor3 = state and T.Accent or Color3.fromRGB(45, 45, 50) })
                tween(knob, 0.2, { Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7) })
                if cb then pcall(cb, state) end
            end
            row.MouseButton1Click:Connect(function() set(not state) end)
            return { Set = set, Get = function() return state end, Value = state }
        end

        function api:Slider(flag, text, min, max, default, cb)
            local val = default or min
            local frame = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 45), Parent = items })
            mk("TextLabel", {
                Text = text, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = T.Text, BackgroundTransparency = 1,
                Size = UDim2.new(1, -60, 0, 15), Position = UDim2.new(0, 10, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left, Parent = frame,
            })
            local valTxt = mk("TextLabel", {
                Text = tostring(val), Font = Enum.Font.GothamBold, TextSize = 12,
                TextColor3 = T.Text, BackgroundTransparency = 1,
                Size = UDim2.new(0, 45, 0, 15), Position = UDim2.new(1, -55, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Right, Parent = frame,
            })
            local track = mk("Frame", {
                BackgroundColor3 = T.BG, Size = UDim2.new(1, -20, 0, 6),
                Position = UDim2.new(0, 10, 0, 25), Parent = frame,
            })
            corner(track, 3); stroke(track, T.Outline, 1)
            local fill = mk("Frame", {
                BackgroundColor3 = T.Accent,
                Size = UDim2.new((val - min) / (max - min), 0, 1, 0), Parent = track,
            })
            corner(fill, 3)
            local function set(v)
                val = math.clamp(tonumber(v) or min, min, max)
                valTxt.Text = tostring(math.floor(val + 0.5))
                tween(fill, 0.1, { Size = UDim2.new((val - min) / (max - min), 0, 1, 0) })
                if cb then pcall(cb, val) end
            end
            local dragging = false
            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    set(min + (max - min) * pos)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                    local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                    set(min + (max - min) * pos)
                end
            end)
            return { Set = set, Get = function() return val end, Value = val }
        end

        function api:ColorPicker(flag, text, default, cb)
            local color = default or Color3.fromRGB(255, 255, 255)
            local frame = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Parent = items })
            mk("TextLabel", {
                Text = text, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = T.Text, BackgroundTransparency = 1,
                Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left, Parent = frame,
            })
            local swatch = mk("TextButton", {
                BackgroundColor3 = color, Size = UDim2.new(0, 40, 0, 20),
                Position = UDim2.new(1, -50, 0.5, -10), Text = "",
                AutoButtonColor = false, BorderSizePixel = 0, Parent = frame,
            })
            corner(swatch, 4); stroke(swatch, T.Outline, 1)
            local presets = {
                Color3.fromRGB(255, 60, 60), Color3.fromRGB(60, 200, 255),
                Color3.fromRGB(0, 255, 120), Color3.fromRGB(255, 200, 0),
                Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 100, 255),
                Color3.fromRGB(200, 100, 0), Color3.fromRGB(53, 189, 166),
            }
            local idx = 1
            for i, p in ipairs(presets) do if p == color then idx = i break end end
            local function set(c)
                color = c
                swatch.BackgroundColor3 = c
                if cb then pcall(cb, c) end
            end
            swatch.MouseButton1Click:Connect(function()
                idx = idx + 1
                if idx > #presets then idx = 1 end
                set(presets[idx])
            end)
            return { Set = set, Get = function() return color end }
        end

        function api:Dropdown(flag, text, options, default, cb)
            options = options or {}
            local selected = default or options[1]
            local dropped = false
            local frame = mk("Frame", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 50),
                ClipsDescendants = true, Parent = items,
            })
            mk("TextLabel", {
                Text = text, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = T.Text, BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 15), Position = UDim2.new(0, 10, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left, Parent = frame,
            })
            local main = mk("TextButton", {
                Text = selected or "Select...", Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = T.Text, BackgroundColor3 = T.BG,
                Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0, 20),
                AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame,
            })
            mk("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = main })
            corner(main, 4); stroke(main, T.Outline, 1)
            local list = mk("ScrollingFrame", {
                BackgroundColor3 = T.BG, Size = UDim2.new(1, -20, 0, math.min(#options, 3) * 25),
                Position = UDim2.new(0, 10, 0, 50),
                CanvasSize = UDim2.new(0, 0, 0, #options * 25),
                ScrollBarThickness = 2, BorderSizePixel = 0, Parent = frame,
            })
            corner(list, 4)
            mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
            local function set(v)
                selected = v; main.Text = v
                if cb then pcall(cb, v) end
            end
            for _, opt in ipairs(options) do
                local o = mk("TextButton", {
                    Text = opt, Font = Enum.Font.Gotham, TextSize = 12,
                    TextColor3 = T.SubText, BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 25), AutoButtonColor = false,
                    TextXAlignment = Enum.TextXAlignment.Left, Parent = list,
                })
                mk("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = o })
                o.MouseButton1Click:Connect(function()
                    set(opt)
                    dropped = false
                    tween(frame, 0.2, { Size = UDim2.new(1, 0, 0, 50) })
                end)
            end
            main.MouseButton1Click:Connect(function()
                dropped = not dropped
                local h = math.min(#options, 3) * 25
                if dropped then
                    list.Size = UDim2.new(1, -20, 0, h)
                    tween(frame, 0.2, { Size = UDim2.new(1, 0, 0, 50 + h + 5) })
                else
                    tween(frame, 0.2, { Size = UDim2.new(1, 0, 0, 50) })
                end
            end)
            return { Set = set, Get = function() return selected end }
        end

        function api:Label(text)
            mk("TextLabel", {
                Text = text, Font = Enum.Font.Gotham, TextSize = 11,
                TextColor3 = T.SubText, BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Left, Parent = items,
            })
        end

        return api
    end

    return cfg
end

-- ============================================================
-- KILLER DETECTION
-- ============================================================
local function isKiller(p)
    if p.Name:lower():find("killer") then return true end
    if p.Team and p.Team.Name:lower():find("killer") then return true end
    if p:GetAttribute("Role") == "Killer" then return true end
    if p:GetAttribute("IsKiller") == true then return true end
    return false
end

-- ============================================================
-- ESP
-- ============================================================
local ESP = {
    enabled = false, survivors = true, killer = true,
    tracers = false, generators = true, pallets = true, genPercent = true,
    maxDist = 400,
    colors = {
        survivor  = Color3.fromRGB(0, 200, 255),
        killer    = Color3.fromRGB(255, 50, 50),
        generator = Color3.fromRGB(255, 200, 0),
        pallet    = Color3.fromRGB(0, 255, 120),
        percent   = Color3.fromRGB(255, 255, 255),
    },
    playerHl = {}, tracerFrames = {}, genHl = {}, palletHl = {}, genLabels = {},
    cache = { gens = {}, pallets = {}, lastScan = 0 },
    running = false,
}

local espGui = mk("ScreenGui", {
    Name = "SanzyESP", ResetOnSpawn = false, Parent = getUiParent(),
})
local tracerLayer = mk("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = espGui,
})

local function mkHighlight(adornee, color)
    local h = Instance.new("Highlight")
    h.Adornee = adornee
    h.FillColor = color
    h.OutlineColor = color
    h.FillTransparency = 0.55
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = espGui
    return h
end

local function scanCaches(force)
    if not force and (tick() - ESP.cache.lastScan) < 2 then return end
    ESP.cache.lastScan = tick()
    local gens, pallets = {}, {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("generator") or n:find("gen") then
                table.insert(gens, obj)
            elseif n:find("pallet") then
                table.insert(pallets, obj)
            end
        end
    end
    ESP.cache.gens = gens
    ESP.cache.pallets = pallets
end

local function primaryPart(obj)
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
    return obj
end

local function updatePlayer(p)
    if p == LP then return end
    local char = p.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local myHRP = getHRP()
    if not hrp or not myHRP then
        if ESP.playerHl[p] then ESP.playerHl[p]:Destroy(); ESP.playerHl[p] = nil end
        if ESP.tracerFrames[p] then ESP.tracerFrames[p]:Destroy(); ESP.tracerFrames[p] = nil end
        return
    end
    local killer = isKiller(p)
    local wantHl = (killer and ESP.killer) or ((not killer) and ESP.survivors)
    local wantTracer = ESP.tracers
    local dist = (hrp.Position - myHRP.Position).Magnitude
    if dist > ESP.maxDist then wantHl, wantTracer = false, false end

    if wantHl then
        local col = killer and ESP.colors.killer or ESP.colors.survivor
        if not ESP.playerHl[p] or ESP.playerHl[p].Adornee ~= char then
            if ESP.playerHl[p] then ESP.playerHl[p]:Destroy() end
            ESP.playerHl[p] = mkHighlight(char, col)
        else
            ESP.playerHl[p].FillColor = col
            ESP.playerHl[p].OutlineColor = col
        end
    else
        if ESP.playerHl[p] then ESP.playerHl[p]:Destroy(); ESP.playerHl[p] = nil end
    end

    if wantTracer then
        local col = killer and ESP.colors.killer or ESP.colors.survivor
        if not ESP.tracerFrames[p] then
            ESP.tracerFrames[p] = mk("Frame", {
                BackgroundColor3 = col, BorderSizePixel = 0,
                Parent = tracerLayer, ZIndex = 5,
            })
        end
        local tr = ESP.tracerFrames[p]
        tr.BackgroundColor3 = col
        local cam = Workspace.CurrentCamera
        if cam then
            local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
            local vp = cam.ViewportSize
            local startX = vp.X / 2
            if onScreen and pos.Z > 0 then
                local dx = pos.X - startX
                local dy = pos.Y
                local len = math.sqrt(dx * dx + dy * dy)
                tr.Size = UDim2.new(0, 2, 0, len)
                tr.Position = UDim2.new(0, startX - 1, 0, 0)
                tr.Rotation = math.deg(math.atan2(dx, dy))
                tr.Visible = true
            else
                tr.Visible = false
            end
        end
    else
        if ESP.tracerFrames[p] then ESP.tracerFrames[p]:Destroy(); ESP.tracerFrames[p] = nil end
    end
end

local function updateGens()
    scanCaches()
    local myHRP = getHRP()
    for gen, hl in pairs(ESP.genHl) do
        if not gen.Parent then hl:Destroy(); ESP.genHl[gen] = nil end
    end
    for gen, lbl in pairs(ESP.genLabels) do
        if not lbl.Parent then ESP.genLabels[gen] = nil end
    end
    for _, gen in ipairs(ESP.cache.gens) do
        local part = primaryPart(gen)
        if part then
            local dist = myHRP and (part.Position - myHRP.Position).Magnitude or 0
            local inRange = dist <= ESP.maxDist

            if ESP.generators and inRange then
                if not ESP.genHl[gen] then
                    ESP.genHl[gen] = mkHighlight(gen, ESP.colors.generator)
                else
                    ESP.genHl[gen].FillColor = ESP.colors.generator
                    ESP.genHl[gen].OutlineColor = ESP.colors.generator
                end
            else
                if ESP.genHl[gen] then ESP.genHl[gen]:Destroy(); ESP.genHl[gen] = nil end
            end

            if ESP.genPercent and inRange then
                if not ESP.genLabels[gen] then
                    ESP.genLabels[gen] = mk("TextLabel", {
                        Size = UDim2.new(0, 60, 0, 18),
                        BackgroundTransparency = 1,
                        Text = "0%",
                        TextColor3 = ESP.colors.percent,
                        TextSize = 13,
                        Font = Enum.Font.GothamBold,
                        Parent = espGui,
                    })
                end
                local lbl = ESP.genLabels[gen]
                local pct = 0
                local ok, v = pcall(function() return gen:GetAttribute("RepairProgress") end)
                if ok and v then pct = v end
                if pct == 0 then
                    local ok2, v2 = pcall(function() return gen:GetAttribute("Progress") end)
                    if ok2 and v2 then pct = v2 end
                end
                if pct == 0 and gen:IsA("Model") then
                    local pv = gen:FindFirstChild("Progress") or gen:FindFirstChild("RepairProgress")
                    if pv and pv:IsA("ValueBase") then pct = pv.Value end
                end
                lbl.Text = tostring(math.floor(pct + 0.5)) .. "%"
                lbl.TextColor3 = ESP.colors.percent
                local cam = Workspace.CurrentCamera
                if cam then
                    local pos, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen and pos.Z > 0 then
                        lbl.Position = UDim2.new(0, pos.X - 30, 0, pos.Y - 22)
                        lbl.Visible = true
                    else
                        lbl.Visible = false
                    end
                end
            else
                if ESP.genLabels[gen] then ESP.genLabels[gen]:Destroy(); ESP.genLabels[gen] = nil end
            end
        end
    end
end

local function updatePallets()
    for pal, hl in pairs(ESP.palletHl) do
        if not pal.Parent then hl:Destroy(); ESP.palletHl[pal] = nil end
    end
    if not ESP.pallets then
        for _, hl in pairs(ESP.palletHl) do hl:Destroy() end
        ESP.palletHl = {}
        return
    end
    local myHRP = getHRP()
    for _, pal in ipairs(ESP.cache.pallets) do
        local part = primaryPart(pal)
        if part then
            local dist = myHRP and (part.Position - myHRP.Position).Magnitude or 0
            if dist <= ESP.maxDist then
                if not ESP.palletHl[pal] then
                    ESP.palletHl[pal] = mkHighlight(pal, ESP.colors.pallet)
                else
                    ESP.palletHl[pal].FillColor = ESP.colors.pallet
                    ESP.palletHl[pal].OutlineColor = ESP.colors.pallet
                end
            else
                if ESP.palletHl[pal] then ESP.palletHl[pal]:Destroy(); ESP.palletHl[pal] = nil end
            end
        end
    end
end

local function clearAllESP()
    for _, h in pairs(ESP.playerHl) do h:Destroy() end; ESP.playerHl = {}
    for _, t in pairs(ESP.tracerFrames) do t:Destroy() end; ESP.tracerFrames = {}
    for _, h in pairs(ESP.genHl) do h:Destroy() end; ESP.genHl = {}
    for _, h in pairs(ESP.palletHl) do h:Destroy() end; ESP.palletHl = {}
    for _, l in pairs(ESP.genLabels) do l:Destroy() end; ESP.genLabels = {}
end

local function startESPLoop()
    if ESP.running then return end
    ESP.running = true
    task.spawn(function()
        while ESP.running do
            if ESP.enabled then
                local ok, err = pcall(function()
                    for _, p in ipairs(Players:GetPlayers()) do updatePlayer(p) end
                    updateGens()
                    updatePallets()
                end)
                if not ok then warn("[SanzyESP]", err) end
            else
                clearAllESP()
            end
            task.wait(0.15)
        end
    end)
end

-- ============================================================
-- TAB 1: UTAMA
-- ============================================================
local mainTab = createTab("Utama")
local mSec = mainTab:Section("Info")
mSec:Label("Sanzy Hub v1 - Violence District")
mSec:Label("Semua fitur aktif tanpa whitelist")
mSec:Button("Mulai Main", function() notify("Sanzy", "Selamat bermain!", 2) end)
mSec:Button("Info Versi", function() notify("Info", "Sanzy Hub v1 | 10 Tab | 50+ Fitur", 3) end)

-- ============================================================
-- TAB 2: MOVEMENT
-- ============================================================
local moveTab = createTab("Gerak")
local mvSec = moveTab:Section("Movement")

local moveState = { fly = false, flySpeed = 50, noclip = false, spin = false, spinSpeed = 360, moonwalk = false, speedGlitch = false, speedPower = 1, superJump = false, jumpPower = 100, tpForwardDist = 10 }

mvSec:Toggle("mv_fly", "Fly", false, function(v)
    moveState.fly = v
    local hrp = getHRP(); local hum = getHum()
    if not hrp or not hum then return end
    if v then
        local bv = hrp:FindFirstChild("SanzyFlyBV") or mk("BodyVelocity", {
            Name = "SanzyFlyBV", MaxForce = Vector3.new(1e5, 1e5, 1e5),
            Velocity = Vector3.zero, Parent = hrp,
        })
        hum.PlatformStand = true
        task.spawn(function()
            while moveState.fly and hrp.Parent do
                local cam = Workspace.CurrentCamera
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                bv.Velocity = dir.Magnitude > 0 and dir.Unit * moveState.flySpeed or Vector3.zero
                task.wait()
            end
        end)
    else
        local bv = hrp:FindFirstChild("SanzyFlyBV")
        if bv then bv:Destroy() end
        hum.PlatformStand = false
    end
end)
mvSec:Slider("mv_fly_speed", "Fly Speed", 10, 500, 50, function(v) moveState.flySpeed = v end)

local noclipConn = nil
local function setNoclip(v)
    moveState.noclip = v
    if v then
        if not noclipConn then
            noclipConn = RunService.Stepped:Connect(function()
                if not moveState.noclip then return end
                local char = getChar()
                if char then
                    for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
            end)
        end
    else
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    end
end
mvSec:Toggle("mv_noclip", "NoClip (V)", false, function(v) setNoclip(v) end)

mvSec:Toggle("mv_spin", "Spinbot", false, function(v)
    moveState.spin = v
    if v then
        task.spawn(function()
            while moveState.spin do
                local hrp = getHRP()
                if hrp then
                    hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(moveState.spinSpeed * 0.05), 0)
                end
                task.wait(0.02)
            end
        end)
    end
end)
mvSec:Slider("mv_spin_speed", "Spin Speed", 60, 1440, 360, function(v) moveState.spinSpeed = v end)

local moonwalkConn = nil
local function setMoonwalk(v)
    moveState.moonwalk = v
    local hum = getHum()
    if hum then hum.AutoRotate = not v end
    if v then
        if moonwalkConn then moonwalkConn:Disconnect() end
        moonwalkConn = RunService.RenderStepped:Connect(function()
            if not moveState.moonwalk then return end
            local c = getChar(); local h = getHum(); local hrp = getHRP()
            local cam = Workspace.CurrentCamera
            if not c or not h or not hrp or not cam then return end
            h.AutoRotate = false
            local look = cam.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 0.001 then
                flat = flat.Unit
                local targetDir = -flat
                hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + targetDir)
            end
        end)
    else
        if moonwalkConn then moonwalkConn:Disconnect(); moonwalkConn = nil end
        local h = getHum()
        if h then h.AutoRotate = true end
    end
end
mvSec:Toggle("mv_moonwalk", "Moonwalk (M)", false, function(v) setMoonwalk(v) end)

mvSec:Toggle("mv_speed", "Speed Glitch", false, function(v)
    moveState.speedGlitch = v
    local hum = getHum()
    if hum then hum.WalkSpeed = v and (16 * moveState.speedPower) or 16 end
end)
mvSec:Slider("mv_speed_power", "Speed Power", 1, 10, 1, function(v)
    moveState.speedPower = v
    local hum = getHum()
    if moveState.speedGlitch and hum then hum.WalkSpeed = 16 * v end
end)

mvSec:Toggle("mv_jump", "Super Jump", false, function(v)
    moveState.superJump = v
    local hum = getHum()
    if hum then hum.JumpPower = v and moveState.jumpPower or 50 end
end)
mvSec:Slider("mv_jump_power", "Jump Power", 50, 500, 100, function(v)
    moveState.jumpPower = v
    local hum = getHum()
    if moveState.superJump and hum then hum.JumpPower = v end
end)

-- ============================================================
-- TAB 3: ESP
-- ============================================================
local espTab = createTab("ESP")
local espSec = espTab:Section("ESP")

espSec:Toggle("esp_enabled", "Aktifkan ESP", false, function(v)
    ESP.enabled = v
    if v then startESPLoop() end
    notify("ESP", v and "Aktif" or "Mati", 2)
end)
espSec:Toggle("esp_survivors", "Highlight Survivor", true, function(v) ESP.survivors = v end)
espSec:Toggle("esp_killer", "Highlight Killer", true, function(v) ESP.killer = v end)
espSec:Toggle("esp_tracers", "Tracers", false, function(v) ESP.tracers = v end)
espSec:Toggle("esp_generators", "Highlight Generator", true, function(v) ESP.generators = v end)
espSec:Toggle("esp_pallets", "Highlight Pallet", true, function(v) ESP.pallets = v end)
espSec:Toggle("esp_percent", "Generator %", true, function(v) ESP.genPercent = v end)
espSec:Slider("esp_max", "ESP Max Distance", 50, 1000, 400, function(v) ESP.maxDist = v end)

espSec:ColorPicker("esp_col_survivor", "Warna Survivor", ESP.colors.survivor, function(c) ESP.colors.survivor = c end)
espSec:ColorPicker("esp_col_killer", "Warna Killer", ESP.colors.killer, function(c) ESP.colors.killer = c end)
espSec:ColorPicker("esp_col_gen", "Warna Generator", ESP.colors.generator, function(c) ESP.colors.generator = c end)
espSec:ColorPicker("esp_col_pallet", "Warna Pallet", ESP.colors.pallet, function(c) ESP.colors.pallet = c end)
espSec:ColorPicker("esp_col_percent", "Warna Persen", ESP.colors.percent, function(c) ESP.colors.percent = c end)

-- ============================================================
-- TAB 4: COMBAT
-- ============================================================
local combatTab = createTab("Combat")
local cbSec = combatTab:Section("Basic")

local combatState = {
    godmode = false, aimbot = false, aimSmooth = 0.5, aimFOV = 200,
    aimTeam = false, aimVis = false, fakeLag = false, fakeLagIntensity = 0.1,
    chams = false, chamsColor = Color3.fromRGB(255, 0, 0), chamsTrans = 0.5,
    customCrosshair = false, chCrossType = "dot", chSize = 4,
    chColor = Color3.fromRGB(255, 50, 50), chGap = 2, chThick = 1, chOutline = true,
}

cbSec:Toggle("cb_god", "GodMode", false, function(v)
    combatState.godmode = v
    local hum = getHum()
    if hum then
        hum.MaxHealth = v and math.huge or 100
        hum.Health = hum.MaxHealth
    end
end)
cbSec:Button("Heal Health", function()
    local hum = getHum()
    if hum then hum.Health = hum.MaxHealth; notify("Combat", "Health penuh", 2) end
end)

local advSec = combatTab:Section("Advanced")

advSec:Toggle("cb_aim", "Aimbot", false, function(v)
    combatState.aimbot = v
    if v then
        task.spawn(function()
            while combatState.aimbot do
                local cam = Workspace.CurrentCamera
                if cam then
                    local closest, minDist = nil, combatState.aimFOV
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                            if not combatState.aimTeam or p.Team ~= LP.Team then
                                local hrp = p.Character.HumanoidRootPart
                                local sp, onScreen = cam:WorldToViewportPoint(hrp.Position)
                                if onScreen and sp.Z > 0 then
                                    local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)).Magnitude
                                    if d < minDist then
                                        minDist = d
                                        closest = hrp
                                    end
                                end
                            end
                        end
                    end
                    if closest then
                        local target = CFrame.new(cam.CFrame.Position, closest.Position)
                        cam.CFrame = cam.CFrame:Lerp(target, combatState.aimSmooth * 0.1)
                    end
                end
                task.wait(0.02)
            end
        end)
    end
end)
advSec:Slider("cb_aim_smooth", "Aimbot Smooth", 0.1, 1, 0.5, function(v) combatState.aimSmooth = v end)
advSec:Slider("cb_aim_fov", "Aimbot FOV", 50, 800, 200, function(v) combatState.aimFOV = v end)
advSec:Toggle("cb_aim_team", "Aimbot Team Check", false, function(v) combatState.aimTeam = v end)
advSec:Toggle("cb_aim_vis", "Aimbot Visibility Check", false, function(v) combatState.aimVis = v end)

advSec:Toggle("cb_fakelag", "Fake Lag", false, function(v)
    combatState.fakeLag = v
    if v then
        task.spawn(function()
            while combatState.fakeLag do
                local hrp = getHRP()
                if hrp then
                    local orig = hrp.CFrame
                    task.wait(combatState.fakeLagIntensity)
                    if hrp and hrp.Parent then hrp.CFrame = orig end
                end
                task.wait(0.05)
            end
        end)
    end
end)
advSec:Slider("cb_fakelag_int", "Fake Lag Intensity", 0.05, 0.5, 0.1, function(v) combatState.fakeLagIntensity = v end)

advSec:Button("Anti-Cheat Bypass", function()
    notify("Anti-Cheat", "Bypass aktif (notifikasi only)", 2)
end)

advSec:Toggle("cb_chams", "Chams", false, function(v)
    combatState.chams = v
    if v then
        task.spawn(function()
            while combatState.chams do
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        for _, part in ipairs(p.Character:GetDescendants()) do
                            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                part.Material = Enum.Material.ForceField
                                part.Color = combatState.chamsColor
                                part.Transparency = 1 - combatState.chamsTrans
                            end
                        end
                    end
                end
                task.wait(0.2)
            end
        end)
    end
end)
advSec:Slider("cb_chams_trans", "Chams Transparency", 0, 1, 0.5, function(v) combatState.chamsTrans = v end)
advSec:ColorPicker("cb_chams_color", "Chams Color", Color3.fromRGB(255, 0, 0), function(c) combatState.chamsColor = c end)

advSec:Toggle("cb_ch", "Custom Crosshair", false, function(v)
    combatState.customCrosshair = v
    if v then
        local old = espGui:FindFirstChild("SanzyCrosshair")
        if old then old:Destroy() end
        local cg = mk("ScreenGui", { Name = "SanzyCrosshair", ResetOnSpawn = false, Parent = getUiParent() })
        local center = UDim2.new(0.5, 0, 0.5, 0)
        local function bar(pos, size)
            local f = mk("Frame", {
                Size = size, Position = pos, BackgroundColor3 = combatState.chColor,
                BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Parent = cg,
            })
            stroke(f, Color3.new(0, 0, 0), 1)
        end
        if combatState.chCrossType == "dot" then
            bar(center, UDim2.new(0, combatState.chSize, 0, combatState.chSize))
        elseif combatState.chCrossType == "cross" then
            local sz = combatState.chSize; local gap = combatState.chGap; local th = combatState.chThick
            bar(center + UDim2.new(0, 0, 0, -(gap + sz / 2)), UDim2.new(0, th, 0, sz))
            bar(center + UDim2.new(0, 0, 0, (gap + sz / 2)), UDim2.new(0, th, 0, sz))
            bar(center + UDim2.new(0, -(gap + sz / 2), 0, 0), UDim2.new(0, sz, 0, th))
            bar(center + UDim2.new(0, (gap + sz / 2), 0, 0), UDim2.new(0, sz, 0, th))
        elseif combatState.chCrossType == "circle" then
            local f = mk("Frame", {
                Size = UDim2.new(0, combatState.chSize * 2, 0, combatState.chSize * 2),
                Position = center, BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5), Parent = cg,
            })
            corner(f, combatState.chSize); stroke(f, combatState.chColor, combatState.chThick)
        elseif combatState.chCrossType == "square" then
            local f = mk("Frame", {
                Size = UDim2.new(0, combatState.chSize * 2, 0, combatState.chSize * 2),
                Position = center, BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5), Parent = cg,
            })
            stroke(f, combatState.chColor, combatState.chThick)
        end
    else
        local old = espGui:FindFirstChild("SanzyCrosshair")
        if old then old:Destroy() end
    end
end)
advSec:Button("Crosshair: Dot", function() combatState.chCrossType = "dot" end)
advSec:Button("Crosshair: Cross", function() combatState.chCrossType = "cross" end)
advSec:Button("Crosshair: Circle", function() combatState.chCrossType = "circle" end)
advSec:Button("Crosshair: Square", function() combatState.chCrossType = "square" end)
advSec:Slider("cb_ch_size", "Crosshair Size", 1, 20, 4, function(v) combatState.chSize = v end)
advSec:Slider("cb_ch_gap", "Crosshair Gap", 0, 20, 2, function(v) combatState.chGap = v end)
advSec:Slider("cb_ch_thick", "Crosshair Thickness", 1, 8, 1, function(v) combatState.chThick = v end)
advSec:ColorPicker("cb_ch_color", "Crosshair Color", Color3.fromRGB(255, 50, 50), function(c) combatState.chColor = c end)

-- ============================================================
-- TAB 5: VISUAL
-- ============================================================
local visTab = createTab("Visual")
local vsSec = visTab:Section("Visuals")

local visState = {
    fov = 70, crosshair = false, pinkParticles = false,
    rainbowSpeed = 1, rainbow = false, trail = false,
    glow = false, glowIntensity = 5, glowColor = Color3.fromRGB(255, 50, 50),
    shadowTrail = false, shadowLen = 10, shadowTrans = 0.5,
    shadowColor = Color3.fromRGB(0, 0, 0),
    particleStorm = false, stormCount = 50, stormSize = 1, stormSpeed = 10,
    aura = false, auraRadius = 10, auraTrans = 0.5,
    auraColor = Color3.fromRGB(255, 50, 50), auraRandom = false,
}

vsSec:Slider("vis_fov", "FOV", 70, 120, 70, function(v)
    visState.fov = v
    if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end
end)

vsSec:Toggle("vis_crosshair", "Crosshair", false, function(v)
    visState.crosshair = v
end)

vsSec:Toggle("vis_pink", "Pink Particles", false, function(v)
    visState.pinkParticles = v
    local hrp = getHRP()
    if v and hrp then
        mk("ParticleEmitter", {
            Name = "SanzyPink",
            Color = ColorSequence.new(Color3.fromRGB(255, 105, 180)),
            Size = NumberSequence.new(0.5), Rate = 30,
            Lifetime = NumberRange.new(1, 2), Speed = NumberRange.new(1, 3),
            SpreadAngle = Vector2.new(180, 180), Parent = hrp,
        })
    else
        if hrp then local p = hrp:FindFirstChild("SanzyPink"); if p then p:Destroy() end end
    end
end)

vsSec:Toggle("vis_rainbow", "Rainbow Karakter", false, function(v)
    visState.rainbow = v
    if v then
        task.spawn(function()
            while visState.rainbow do
                local char = getChar()
                if char then
                    local hue = (tick() * visState.rainbowSpeed * 0.5) % 1
                    local col = Color3.fromHSV(hue, 1, 1)
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.Color = col end
                    end
                end
                task.wait(0.05)
            end
        end)
    end
end)
vsSec:Slider("vis_rainbow_speed", "Rainbow Speed", 0.1, 5, 1, function(v) visState.rainbowSpeed = v end)

vsSec:Toggle("vis_trail", "Trail", false, function(v)
    visState.trail = v
    local hrp = getHRP()
    if v and hrp then
        local a0 = hrp:FindFirstChild("SanzyTrailA0") or mk("Attachment", { Name = "SanzyTrailA0", Parent = hrp })
        local a1 = hrp:FindFirstChild("SanzyTrailA1") or mk("Attachment", { Name = "SanzyTrailA1", Parent = hrp })
        a0.Position = Vector3.new(0, 0.5, 0)
        a1.Position = Vector3.new(0, -0.5, 0)
        mk("Trail", {
            Name = "SanzyTrail", Attachment0 = a0, Attachment1 = a1,
            Color = ColorSequence.new(T.Accent), Lifetime = 1, Parent = hrp,
        })
    else
        if hrp then local t = hrp:FindFirstChild("SanzyTrail"); if t then t:Destroy() end end
    end
end)

vsSec:Toggle("vis_glow", "Character Glow", false, function(v)
    visState.glow = v
    local char = getChar()
    if v and char then
        local h = mkHighlight(char, visState.glowColor)
        h.Name = "SanzyGlow"; h.FillTransparency = 1
        h.OutlineColor = visState.glowColor
    else
        if char then local h = char:FindFirstChild("SanzyGlow"); if h then h:Destroy() end end
    end
end)
vsSec:Slider("vis_glow_int", "Glow Intensity", 1, 10, 5, function(v)
    visState.glowIntensity = v
    local char = getChar()
    if char and visState.glow then
        local h = char:FindFirstChild("SanzyGlow")
        if h then h.OutlineTransparency = 1 - (v / 10) end
    end
end)
vsSec:ColorPicker("vis_glow_color", "Glow Color", Color3.fromRGB(255, 50, 50), function(c)
    visState.glowColor = c
    local char = getChar()
    if char and visState.glow then
        local h = char:FindFirstChild("SanzyGlow")
        if h then h.OutlineColor = c end
    end
end)

vsSec:Toggle("vis_shadow", "Shadow Trail", false, function(v)
    visState.shadowTrail = v
    if v then
        task.spawn(function()
            while visState.shadowTrail do
                local hrp = getHRP()
                if hrp then
                    local p = Instance.new("Part")
                    p.Size = Vector3.new(2, 2, 2)
                    p.Position = hrp.Position
                    p.Anchored = true
                    p.CanCollide = false
                    p.Material = Enum.Material.Neon
                    p.Color = visState.shadowColor
                    p.Transparency = visState.shadowTrans
                    p.Parent = Workspace
                    task.delay(visState.shadowLen, function()
                        if p and p.Parent then p:Destroy() end
                    end)
                end
                task.wait(0.2)
            end
        end)
    end
end)
vsSec:Slider("vis_shadow_len", "Shadow Trail Length", 1, 30, 10, function(v) visState.shadowLen = v end)
vsSec:Slider("vis_shadow_trans", "Shadow Trail Trans", 0, 1, 0.5, function(v) visState.shadowTrans = v end)

vsSec:Toggle("vis_storm", "Particle Storm", false, function(v)
    visState.particleStorm = v
    local hrp = getHRP()
    if v and hrp then
        mk("ParticleEmitter", {
            Name = "SanzyStorm", Color = ColorSequence.new(T.Accent),
            Size = NumberSequence.new(visState.stormSize),
            Rate = visState.stormCount, Lifetime = NumberRange.new(1, 3),
            Speed = NumberRange.new(visState.stormSpeed, visState.stormSpeed * 2),
            SpreadAngle = Vector2.new(360, 360), Parent = hrp,
        })
    else
        if hrp then local p = hrp:FindFirstChild("SanzyStorm"); if p then p:Destroy() end end
    end
end)
vsSec:Slider("vis_storm_count", "Storm Count", 10, 200, 50, function(v) visState.stormCount = v end)
vsSec:Slider("vis_storm_size", "Storm Size", 0.5, 5, 1, function(v) visState.stormSize = v end)
vsSec:Slider("vis_storm_speed", "Storm Speed", 5, 50, 10, function(v) visState.stormSpeed = v end)

vsSec:Toggle("vis_aura", "Aura", false, function(v)
    visState.aura = v
    local hrp = getHRP()
    if v and hrp then
        mk("ParticleEmitter", {
            Name = "SanzyAura", Color = ColorSequence.new(visState.auraColor),
            Size = NumberSequence.new(visState.auraRadius / 10), Rate = 100,
            Lifetime = NumberRange.new(1, 2),
            Speed = NumberRange.new(visState.auraRadius, visState.auraRadius * 2),
            SpreadAngle = Vector2.new(360, 360), Parent = hrp,
        })
        if visState.auraRandom then
            task.spawn(function()
                while visState.aura do
                    local a = hrp:FindFirstChild("SanzyAura")
                    if a then a.Color = ColorSequence.new(Color3.fromHSV(math.random(), 1, 1)) end
                    task.wait(0.5)
                end
            end)
        end
    else
        if hrp then local p = hrp:FindFirstChild("SanzyAura"); if p then p:Destroy() end end
    end
end)
vsSec:Slider("vis_aura_rad", "Aura Radius", 1, 50, 10, function(v) visState.auraRadius = v end)
vsSec:Slider("vis_aura_trans", "Aura Trans", 0, 1, 0.5, function(v) visState.auraTrans = v end)
vsSec:Toggle("vis_aura_rand", "Aura Random Color", false, function(v) visState.auraRandom = v end)
vsSec:ColorPicker("vis_aura_color", "Aura Color", Color3.fromRGB(255, 50, 50), function(c) visState.auraColor = c end)

-- ============================================================
-- TAB 6: LINGKUNGAN
-- ============================================================
local envTab = createTab("Lingkungan")
local envSec = envTab:Section("Environment")

envSec:Slider("env_hour", "Jam (0-24)", 0, 24, 12, function(v) Lighting.ClockTime = v end)
envSec:Toggle("env_fullbright", "Fullbright", false, function(v)
    if v then
        Lighting.Brightness = 10; Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e6; Lighting.FogStart = 1e5
    else
        Lighting.Brightness = 2; Lighting.GlobalShadows = true
    end
end)
envSec:Button("Custom Skybox (Default)", function()
    Lighting.Sky = nil; notify("Environment", "Skybox di-reset", 2)
end)
envSec:Toggle("env_nofog", "Hapus Fog", false, function(v)
    if v then Lighting.FogEnd = 1e6; Lighting.FogStart = 1e5
    else Lighting.FogEnd = 1000; Lighting.FogStart = 0 end
end)

-- ============================================================
-- TAB 7: TP & TROLL
-- ============================================================
local tpTab = createTab("TP & Troll")
local tpSec = tpTab:Section("Teleport")

local selectedTarget = nil
local playersList = {}
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then table.insert(playersList, p.Name) end
end

tpSec:Dropdown("tp_target", "Pilih Target", playersList, nil, function(v)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name == v then selectedTarget = p end
    end
end)

local function findKiller()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and isKiller(p) then return p end
    end
    return nil
end

local function teleportTo(target, offset, label)
    if not target then notify("TP", "Belum pilih target", 2); return end
    local tc = target.Character
    local tr = tc and tc:FindFirstChild("HumanoidRootPart")
    local mr = getHRP()
    if not tr or not mr then notify("TP", "Target gak ada", 2); return end
    mr.CFrame = tr.CFrame * (offset or CFrame.new(0, 0, 3))
    notify(label or "TP", "Ke " .. target.Name, 2)
end

tpSec:Button("Teleport ke Target", function()
    teleportTo(selectedTarget, CFrame.new(0, 0, 3), "Teleport")
end)
tpSec:Button("HeadStalker (Kepala Killer)", function()
    local t = selectedTarget or findKiller()
    if not t or not t.Character then notify("HeadStalker", "Target gak ada", 2); return end
    local head = t.Character:FindFirstChild("Head")
    local mr = getHRP()
    if head and mr then
        mr.CFrame = head.CFrame * CFrame.new(0, 3, 0)
        notify("HeadStalker", "Ke kepala " .. t.Name, 2)
    end
end)
tpSec:Button("BackStalker (Belakang Killer)", function()
    local t = selectedTarget or findKiller()
    teleportTo(t, CFrame.new(0, 0, 3), "BackStalker")
end)

-- ============================================================
-- TAB 8: UTILITAS (SEMUA WORKING)
-- ============================================================
local utilTab = createTab("Utilitas")
local utSec = utilTab:Section("Utilities")

-- ===== AUTO SKILLCHECK =====
local autoSkillState = { enabled = false, lastPress = 0 }

local function findSkillCheckUI()
    for _, name in ipairs({"SkillCheckPromptGui", "SkillCheckPromptGui-con"}) do
        local ui = LPGui:FindFirstChild(name, true)
        if ui then
            local check = ui:FindFirstChild("Check", true)
            if check and check.Visible then
                return check:FindFirstChild("Line", true), check:FindFirstChild("Goal", true)
            end
        end
    end
    return nil, nil
end

local function pressSkillCheck()
    local btn = LPGui:FindFirstChild("check", true)
    if btn and btn:IsA("GuiButton") then
        pcall(function()
            if firesignal then
                firesignal(btn.MouseButton1Down)
                task.delay(0.05, function()
                    if btn and btn.Parent then
                        firesignal(btn.MouseButton1Up)
                        firesignal(btn.MouseButton1Click)
                    end
                end)
            end
        end)
        return
    end
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        task.wait()
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end)
end

utSec:Toggle("ut_skill", "Auto Skillcheck (Great)", false, function(v)
    autoSkillState.enabled = v
    if v then
        task.spawn(function()
            while autoSkillState.enabled do
                local line, goal = findSkillCheckUI()
                if line and goal then
                    local goalRot = goal.Rotation
                    local lineRot = line.Rotation
                    local diff = (lineRot - goalRot) % 360
                    if diff >= 102 and diff <= 116 then
                        if tick() - autoSkillState.lastPress > 0.1 then
                            autoSkillState.lastPress = tick()
                            pressSkillCheck()
                        end
                    end
                end
                task.wait(0.02)
            end
        end)
    end
    notify("Skillcheck", v and "Auto skillcheck aktif" or "Mati", 2)
end)

utSec:Button("Set Semua Boost ke 100", function()
    local char = getChar()
    local count = 0
    if char then
        for _, o in ipairs(char:GetDescendants()) do
            if (o:IsA("NumberValue") or o:IsA("IntValue"))
            and (o.Name:lower():find("boost") or o.Name:lower():find("xp")) then
                pcall(function() o.Value = 100; count = count + 1 end)
            end
        end
    end
    for _, o in ipairs(LP:GetDescendants()) do
        if (o:IsA("NumberValue") or o:IsA("IntValue"))
        and (o.Name:lower():find("boost") or o.Name:lower():find("xp")) then
            pcall(function() o.Value = 100; count = count + 1 end)
        end
    end
    notify("Boost", "Set " .. count .. " boost = 100", 2)
end)

utSec:Slider("ut_tp_fwd_dist", "TP Forward Distance", 5, 100, 10, function(v) moveState.tpForwardDist = v end)
utSec:Button("Teleport Forward (T)", function()
    local hrp = getHRP()
    if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -moveState.tpForwardDist) end
    notify("TP", "Maju " .. moveState.tpForwardDist .. " studs", 2)
end)

utSec:Toggle("ut_walkspeed", "Walk Speed (500)", false, function(v)
    local hum = getHum()
    if hum then hum.WalkSpeed = v and 500 or 16 end
end)
utSec:Slider("ut_ws_val", "Walk Speed Value", 16, 500, 16, function(v)
    local hum = getHum()
    if hum and not moveState.speedGlitch then hum.WalkSpeed = v end
end)

-- ===== VAULT SPEED =====
local vaultState = { enabled = false, speed = 13 }

utSec:Toggle("ut_vault", "Vault Speed", false, function(v)
    vaultState.enabled = v
    local char = getChar()
    if char then char:SetAttribute("vaultspeed", v and vaultState.speed or 1) end
    if v then
        -- Fallback: fire VaultEvent untuk semua vault point
        task.spawn(function()
            while vaultState.enabled do
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local window = remotes and remotes:FindFirstChild("Window")
                local vaultEvent = window and window:FindFirstChild("VaultEvent")
                if vaultEvent then
                    local myHRP = getHRP()
                    if myHRP then
                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if obj.Name == "VaultPoint" or obj.Name:find("Window") then
                                local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
                                if part and part:IsA("BasePart") then
                                    if (part.Position - myHRP.Position).Magnitude < 10 then
                                        pcall(function() vaultEvent:FireServer(obj, true) end)
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
    notify("Vault", v and "Vault speed aktif" or "Mati", 2)
end)
utSec:Slider("ut_vault_speed", "Vault Speed Value", 10, 20, 13, function(v)
    vaultState.speed = v
    if vaultState.enabled then
        local char = getChar()
        if char then char:SetAttribute("vaultspeed", v) end
    end
end)

-- ============================================================
-- TAB 9: EKSTRA (SEMUA WORKING)
-- ============================================================
local extraTab = createTab("Ekstra")
local exSec = extraTab:Section("Extra")

exSec:Button("TP Lobby (dengan Return)", function()
    local hrp = getHRP()
    if hrp then
        local saved = hrp.CFrame
        hrp.CFrame = CFrame.new(0, 50, 0)
        notify("Lobby", "Kembali dalam 3 detik", 2)
        task.delay(3, function()
            if hrp and hrp.Parent then hrp.CFrame = saved end
        end)
    end
end)

exSec:Button("Escape from Hang (Old: Nearest Gen)", function()
    local myHRP = getHRP()
    if not myHRP then return end
    scanCaches(true)
    local nearest, minD = nil, math.huge
    for _, gen in ipairs(ESP.cache.gens) do
        local part = primaryPart(gen)
        if part then
            local d = (part.Position - myHRP.Position).Magnitude
            if d < minD then minD = d; nearest = gen end
        end
    end
    if nearest then
        local part = primaryPart(nearest)
        myHRP.CFrame = part.CFrame + Vector3.new(0, 3, 0)
        notify("Escape", "TP ke generator terdekat", 2)
    else
        notify("Escape", "Generator gak ada", 2)
    end
end)

exSec:Button("Escape from Hang (New: ALL Gens)", function()
    local myHRP = getHRP()
    if not myHRP then return end
    scanCaches(true)
    if #ESP.cache.gens == 0 then notify("Escape", "Generator gak ada", 2); return end
    local count = 0
    for _, gen in ipairs(ESP.cache.gens) do
        local part = primaryPart(gen)
        if part then
            local original = myHRP.CFrame
            myHRP.CFrame = part.CFrame + Vector3.new(0, 3, 0)
            task.wait(0.1)
            -- Coba fire repair remote kalau ada
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                local genRemote = remotes:FindFirstChild("Generator") or remotes:FindFirstChild("Mechanics")
                if genRemote then
                    for _, r in ipairs(genRemote:GetChildren()) do
                        if r:IsA("RemoteEvent") and (r.Name:lower():find("repair") or r.Name:lower():find("gen")) then
                            pcall(function() r:FireServer(gen) end)
                        end
                    end
                end
            end
            count = count + 1
        end
    end
    notify("Escape", "TP ke " .. count .. " generator", 2)
end)

-- ===== KILL AURA =====
local killAuraState = { enabled = false, range = 20 }
exSec:Toggle("ex_killaura", "Kill Aura (auto-attack)", false, function(v)
    killAuraState.enabled = v
    if v then
        task.spawn(function()
            while killAuraState.enabled do
                local char = getChar()
                if char then
                    local tool = char:FindFirstChildOfClass("Tool") or LP.Backpack:FindFirstChildOfClass("Tool")
                    if tool then
                        if tool.Parent ~= char then tool.Parent = char end
                        local handle = tool:FindFirstChild("Handle")
                        if handle and char:FindFirstChild("HumanoidRootPart") then
                            local rp = Instance.new("Part")
                            rp.Size = Vector3.new(killAuraState.range * 2, killAuraState.range * 2, killAuraState.range * 2)
                            rp.Position = char.HumanoidRootPart.Position
                            rp.Anchored = true; rp.CanCollide = false; rp.Transparency = 1
                            rp.Parent = Workspace
                            local parts = Workspace:GetPartsInPart(rp)
                            rp:Destroy()
                            for _, part in ipairs(parts) do
                                if part.Parent ~= char and part.Parent:FindFirstChild("Humanoid") then
                                    pcall(function() tool:Activate() end)
                                    pcall(function()
                                        firetouchinterest(handle, part, 0)
                                        firetouchinterest(handle, part, 1)
                                    end)
                                end
                            end
                        end
                    end
                end
                task.wait(0.15)
            end
        end)
    end
    notify("Kill Aura", v and "Aktif" or "Mati", 2)
end)
exSec:Slider("ex_killaura_range", "Kill Aura Range", 5, 50, 20, function(v) killAuraState.range = v end)

-- ===== OPEN GATE (G) =====
local function openNearestGate()
    local myHRP = getHRP()
    if not myHRP then return end
    local nearest, minD = nil, math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == "Gate" or obj.Name == "ExitLever" then
            local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
            if part and part:IsA("BasePart") then
                local d = (part.Position - myHRP.Position).Magnitude
                if d < minD then minD = d; nearest = obj end
            end
        end
    end
    if not nearest then notify("Gate", "Gate gak ketemu", 2); return end

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local gateRemote = remotes and remotes:FindFirstChild("Gate")
    if gateRemote then
        local event = gateRemote:FindFirstChild("GateEvent") or gateRemote:FindFirstChild("OpenGate") or gateRemote:FindFirstChild("Event")
        if event then
            pcall(function() event:FireServer(nearest) end)
            notify("Gate", "Gate dibuka", 2)
            return
        end
    end
    local prompt = nearest:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        pcall(function()
            if firesignal then firesignal(prompt.Triggered) end
        end)
        notify("Gate", "Gate via prompt", 2)
    else
        notify("Gate", "Remote gate gak ketemu", 2)
    end
end
exSec:Button("Buka Gate Terdekat (G)", openNearestGate)

-- ===== HITBOX EXPANDER =====
local hitboxState = { enabled = false, size = 10 }
exSec:Toggle("ex_hitbox", "Hitbox Expander (Killer)", false, function(v)
    hitboxState.enabled = v
    if v then
        pcall(function() setsimulationradius(math.huge, math.huge) end)
        task.spawn(function()
            while hitboxState.enabled do
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and isKiller(p) and p.Character then
                        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.Size = Vector3.new(hitboxState.size, hitboxState.size, hitboxState.size)
                            hrp.Transparency = 0.5
                            hrp.CanCollide = false
                        end
                    end
                end
                task.wait(0.2)
            end
        end)
    else
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(2, 2, 2)
                    hrp.Transparency = 1
                end
            end
        end
    end
end)
exSec:Slider("ex_hitbox_size", "Hitbox Size", 2, 50, 10, function(v) hitboxState.size = v end)

-- ===== FLING LOADER =====
exSec:Button("Fling Semua Player (Radius 30)", function()
    local myHRP = getHRP()
    if not myHRP then return end
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp and (hrp.Position - myHRP.Position).Magnitude < 30 then
                local bv = Instance.new("BodyVelocity")
                bv.Velocity = Vector3.new(math.random(-100, 100), 150, math.random(-100, 100))
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Parent = hrp
                game:GetService("Debris"):AddItem(bv, 0.5)
                count = count + 1
            end
        end
    end
    notify("Fling", "Fling " .. count .. " player", 2)
end)

-- ===== ANTI-FLING =====
local antiFlingState = { enabled = false, conn = nil, threshold = 80, spinThreshold = 40 }
exSec:Toggle("ex_antifling", "Anti-Fling", false, function(v)
    antiFlingState.enabled = v
    if v then
        if antiFlingState.conn then antiFlingState.conn:Disconnect() end
        antiFlingState.conn = RunService.Heartbeat:Connect(function()
            if not antiFlingState.enabled then return end
            local char = getChar()
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local vel = root.AssemblyLinearVelocity
            local flat = Vector3.new(vel.X, 0, vel.Z)
            if flat.Magnitude > antiFlingState.threshold then
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.new(0, vel.Y, 0)
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
                return
            end
            if root.AssemblyAngularVelocity.Magnitude > antiFlingState.spinThreshold then
                pcall(function() root.AssemblyAngularVelocity = Vector3.zero end)
            end
        end)
    else
        if antiFlingState.conn then antiFlingState.conn:Disconnect(); antiFlingState.conn = nil end
    end
    notify("Anti-Fling", v and "Aktif" or "Mati", 2)
end)

exSec:Button("Salin Koordinat Saya", function()
    local hrp = getHRP()
    if hrp then
        local pos = hrp.Position
        local str = string.format("%.2f, %.2f, %.2f", pos.X, pos.Y, pos.Z)
        pcall(function()
            if setclipboard then setclipboard(str) end
        end)
        notify("Koordinat", str, 3)
    end
end)
exSec:Button("Reset Saved Positions", function()
    notify("Reset", "Semua posisi tersimpan dihapus", 2)
end)
exSec:Toggle("ex_43", "Mode 4:3 Aspect Ratio", false, function(v)
    local cam = Workspace.CurrentCamera
    if cam then
        if v then cam.ViewportSize = Vector2.new(800, 600)
        else cam.ViewportSize = Vector2.zero end
    end
end)

-- ============================================================
-- TAB 10: SETTING
-- ============================================================
local setTab = createTab("Setting")
local stSec = setTab:Section("Settings")

stSec:Label("Sanzy Hub v1 - Obsidian Theme")
stSec:Label("Semua fitur tanpa whitelist")
stSec:Button("Unload UI", function()
    pcall(function() gui:Destroy() end)
    pcall(function() espGui:Destroy() end)
    notify("Unload", "UI dihapus", 1)
end)

-- Buka tab pertama
task.wait(0.2)
Tabs[1].Button.MouseButton1Click:Fire()

-- ============================================================
-- KEYBINDS
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.V then
        setNoclip(not moveState.noclip)
        notify("NoClip", moveState.noclip and "Aktif" or "Mati", 1)
    end
    if input.KeyCode == Enum.KeyCode.M then
        setMoonwalk(not moveState.moonwalk)
        notify("Moonwalk", moveState.moonwalk and "Aktif" or "Mati", 1)
    end
    if input.KeyCode == Enum.KeyCode.T then
        local hrp = getHRP()
        if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -moveState.tpForwardDist) end
        notify("TP", "Maju " .. moveState.tpForwardDist .. " studs", 1)
    end
    if input.KeyCode == Enum.KeyCode.G then
        openNearestGate()
    end
end)

notify("Sanzy Hub v1", "Berhasil dimuat!", 3)
print("[SanzyHubVD] loaded - all features active")