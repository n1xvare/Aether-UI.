--[[ Aether UI — single-file script: paste the whole file into your executor and run it.
     Icons are downloaded once from GitHub (n1xvare/Aether-UI./assets) and cached in workspace/Aether. ]]
local function AetherLibrary()
    --[[
        Aether UI  ·  dark navy cheat-menu style interface for Roblox executors
        sidebar with categories, sub-tabs, two-column group boxes, switches, sliders with value bubbles, dropdowns,
        colour pickers, keybinds, gear settings popups, inventory grid, config list, global search, toasts, acrylic blur.

        local Aether = loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/Aether-UI./main/Aether.lua"))()
    ]]

    local cloneref = cloneref or function(o) return o end
    local function Svc(n) return cloneref(game:GetService(n)) end
    local Aether = { Version = "1.0.0", Flags = {}, Options = {}, _Hooks = {} }

    local Players, TweenService, UserInputService = Svc("Players"), Svc("TweenService"), Svc("UserInputService")
    local RunService, TextService, HttpService = Svc("RunService"), Svc("TextService"), Svc("HttpService")
    local Lighting, CoreGui = Svc("Lighting"), Svc("CoreGui")
    local LocalPlayer = Players.LocalPlayer

    ------------------------------------------------------------------------ theme
    local rgb = Color3.fromRGB
    local Theme = {
        Accent = rgb(38, 158, 255),
        Win = rgb(11, 15, 25), WinT = 0.38,
        Side = rgb(8, 11, 19), SideT = 0.3,
        Group = rgb(15, 20, 32), GroupT = 0.42, GroupEdge = rgb(40, 52, 78),
        Opacity = 1,
        Line = rgb(26, 33, 50),
        Text = rgb(222, 229, 241), Sub = rgb(122, 134, 156), Dim = rgb(78, 89, 110),
        Field = rgb(20, 27, 42), FieldEdge = rgb(44, 56, 82),
        Off = rgb(32, 40, 58), Knob = rgb(150, 162, 184),
    }
    Aether.Theme = Theme
    local function OnTheme(fn) table.insert(Aether._Hooks, fn); fn(true) end
    -- medium-transparent glass: every surface keeps its own transparency, scaled by Theme.Opacity (0..1)
    local function Alpha(t) return 1 - (1 - t) * Theme.Opacity end
    local FONT = "rbxasset://fonts/families/GothamSSm.json"
    local FW = Enum.FontWeight

    ------------------------------------------------------------------------ helpers
    local function New(c, p)
        local o = Instance.new(c)
        local parent
        if p then for k, v in pairs(p) do if k == "Parent" then parent = v else o[k] = v end end end
        if parent then o.Parent = parent end
        return o
    end
    local function Tween(o, t, props, style, dir, delay)
        local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out, 0, false, delay or 0), props)
        tw:Play()
        return tw
    end
    local function Set(o, instant, t, props) if instant then for k, v in pairs(props) do o[k] = v end else Tween(o, t, props) end end
    local function Corner(p, r) return New("UICorner", { CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0), Parent = p }) end
    local function Stroke(p, c, t, th) return New("UIStroke", { Color = c or Theme.GroupEdge, Transparency = t or 0, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p }) end
    local function Text(parent, txt, size, weight, props)
        local l = New("TextLabel", { BackgroundTransparency = 1, FontFace = Font.new(FONT, weight or FW.Medium), Text = txt or "", TextSize = size or 13,
            TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Parent = parent })
        if props then for k, v in pairs(props) do l[k] = v end end
        return l
    end
    local function Btn(parent, props)
        local b = New("TextButton", { BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = parent })
        if props then for k, v in pairs(props) do b[k] = v end end
        return b
    end
    local function Measure(txt, size, weight)
        local ok, v = pcall(function()
            local p = Instance.new("GetTextBoundsParams")
            p.Text, p.Size, p.Width, p.Font = txt, size, 1e4, Font.new(FONT, weight or FW.Medium)
            return TextService:GetTextBoundsAsync(p)
        end)
        if ok and typeof(v) == "Vector2" then return v end
        ok, v = pcall(function() return TextService:GetTextSize(txt, size, Enum.Font.GothamMedium, Vector2.new(1e4, 1e4)) end)
        return ok and v or Vector2.new(#txt * size * 0.56, size)
    end
    local function SafeCall(fn, ...)
        if not fn then return end
        local a = table.pack(...)
        task.spawn(function() local ok, e = pcall(fn, table.unpack(a, 1, a.n)); if not ok then warn("[Aether] " .. tostring(e)) end end)
    end
    local function IsClick(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    local function IsMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
    local function Round(n, s) s = s or 1; return math.floor(n / s + 0.5) * s end

    ------------------------------------------------------------------------ assets (GitHub -> workspace cache -> getcustomasset)
    local Assets = { BaseURL = "https://raw.githubusercontent.com/n1xvare/Aether-UI./main/assets/", Folder = "Aether", Version = "1", Cache = {} }
    Aether.Assets = Assets
    local function Asset(name)
        if Assets.Cache[name] then return Assets.Cache[name] end
        local gca = getcustomasset or getsynasset
        if not (writefile and isfile and isfolder and makefolder and gca) then Assets.Cache[name] = ""; return "" end
        local dir = Assets.Folder .. "/v" .. Assets.Version
        local path = dir .. "/" .. name
        local ok = pcall(function()
            if not isfolder(Assets.Folder) then makefolder(Assets.Folder) end
            if not isfolder(dir) then makefolder(dir) end
            if not isfile(path) then
                local data = game:HttpGet(Assets.BaseURL .. name)
                if not data or #data < 64 then error("download failed") end
                writefile(path, data)
            end
        end)
        local id = ""
        if ok then local ok2, r = pcall(gca, path); if ok2 then id = r end end
        Assets.Cache[name] = id
        return id
    end
    local PRELOAD = { "icons.png", "glow.png", "shadow.png" }
    local ICELL = 64
    local IconMap = { ragebot = { 0, 0 }, antiaim = { 1, 0 }, legitbot = { 2, 0 }, players = { 3, 0 }, world = { 4, 0 }, view = { 5, 0 }, main = { 6, 0 }, inventory = { 7, 0 },
        scripts = { 0, 1 }, configs = { 1, 1 }, search = { 2, 1 }, save = { 3, 1 }, chevron = { 4, 1 }, check = { 5, 1 }, x = { 6, 1 }, plus = { 7, 1 },
        trash = { 0, 2 }, upload = { 1, 2 }, download = { 2, 2 }, gear = { 3, 2 }, palette = { 4, 2 }, keyboard = { 5, 2 }, star = { 6, 2 }, movement = { 7, 2 },
        sword = { 0, 3 }, sound = { 1, 3 }, package = { 2, 3 }, bell = { 3, 3 }, bolt = { 4, 3 }, user = { 5, 3 } }
    Aether.Icons = IconMap
    local function Icon(parent, name, size, props)
        local i = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), ImageColor3 = Theme.Sub, ScaleType = Enum.ScaleType.Fit, Parent = parent })
        local c = IconMap[name]
        if c then i.Image = Asset("icons.png"); i.ImageRectSize = Vector2.new(ICELL, ICELL); i.ImageRectOffset = Vector2.new(c[1] * ICELL, c[2] * ICELL)
        else i.Image = name and Asset(name) or "" end
        if props then for k, v in pairs(props) do i[k] = v end end
        return i
    end

    ------------------------------------------------------------------------ acrylic blur behind the window (glass part + depth of field)
    local Acrylic = {}
    Acrylic.__index = Acrylic
    function Acrylic.new(frame)
        local self = setmetatable({ Frame = frame, Enabled = true }, Acrylic)
        self.DOF = New("DepthOfFieldEffect", { Name = "Aether_Blur", FarIntensity = 0, FocusDistance = 51.6, InFocusRadius = 50, NearIntensity = 1, Parent = Lighting })
        local p = Instance.new("Part")
        p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Locked = true
        p.Material = Enum.Material.Glass; p.Transparency = 0.98; p.Color = Color3.new(0, 0, 0); p.Size = Vector3.new(1, 1, 0)
        p.Parent = workspace.CurrentCamera
        self.Part = p
        self.Mesh = New("SpecialMesh", { MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -0.000001), Parent = p })
        self.Bind = "Aether_Acrylic_" .. tostring(math.random(1, 1e6))
        local ok = pcall(function() RunService:BindToRenderStep(self.Bind, ((Enum.RenderPriority.Camera.Value) or 200) + 1, function() self:Update() end) end)
        if not ok then self.Bind = nil; self.Conn = RunService.RenderStepped:Connect(function() self:Update() end) end
        return self
    end
    function Acrylic:SetEnabled(v) self.Enabled = v; self.DOF.Enabled = v; self.Part.Transparency = v and 0.98 or 1 end
    function Acrylic:Update()
        if not self.Enabled then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        if self.Part.Parent ~= cam then self.Part.Parent = cam end
        local pos, size = self.Frame.AbsolutePosition, self.Frame.AbsoluteSize
        if size.X < 8 then return end
        pos, size = pos + Vector2.new(6, 6), size - Vector2.new(12, 12)
        local function W(x, y) local r = cam:ScreenPointToRay(x, y, 0); return r.Origin + r.Direction * 0.001 end
        local tl, tr, br = W(pos.X, pos.Y), W(pos.X + size.X, pos.Y), W(pos.X + size.X, pos.Y + size.Y)
        local cf = cam.CFrame
        self.Part.CFrame = CFrame.fromMatrix((tl + br) / 2, cf.XVector, cf.YVector, cf.ZVector)
        self.Mesh.Scale = Vector3.new((tr - tl).Magnitude, (tr - br).Magnitude, 0)
    end
    function Acrylic:Destroy()
        if self.Bind then pcall(function() RunService:UnbindFromRenderStep(self.Bind) end) end
        if self.Conn then self.Conn:Disconnect() end
        self.Part:Destroy(); self.DOF:Destroy()
    end

    ------------------------------------------------------------------------ layout (native px at 1080p)
    local L = { W = 780, H = 540, Radius = 10, Side = 196, Top = 58, Pad = 16, Gap = 12, Row = 32 }
    Aether.Layout = L

    local Window = {}; Window.__index = Window
    local Page = {}; Page.__index = Page
    local Tab = {}; Tab.__index = Tab
    local Group = {}; Group.__index = Group

    local function GuiParent(g)
        pcall(function() if protectgui then protectgui(g) elseif syn and syn.protect_gui then syn.protect_gui(g) end end)
        local ok = pcall(function() g.Parent = (gethui and gethui()) or CoreGui end)
        if not ok or not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    end

    function Aether:CreateWindow(o)
        o = o or {}
        local self = setmetatable({ Pages = {}, Connections = {}, Popups = {}, Elements = {}, SideY = 84 }, Window)
        Aether._Window = self
        self.ToggleKey = o.ToggleKey or Enum.KeyCode.Insert
        if o.Accent then Theme.Accent = o.Accent end
        if o.AssetsURL then Assets.BaseURL = o.AssetsURL end
        for _, n in ipairs(PRELOAD) do task.spawn(Asset, n) end
        local t0 = os.clock()
        while os.clock() - t0 < 6 do
            local done = true
            for _, n in ipairs(PRELOAD) do if Assets.Cache[n] == nil then done = false end end
            if done then break end
            task.wait()
        end
        local gui = New("ScreenGui", { Name = "Aether_" .. string.sub(HttpService:GenerateGUID(false), 1, 6), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999 })
        GuiParent(gui)
        self.Gui = gui
        local holder = New("Frame", { Name = "Holder", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(L.W, L.H),
            BackgroundTransparency = 1, Parent = gui })
        self.Holder = holder
        self.Scale = New("UIScale", { Parent = holder })
        New("ImageLabel", { Name = "Shadow", BackgroundTransparency = 1, Position = UDim2.fromOffset(-30, -24), Size = UDim2.new(1, 60, 1, 60), Image = Asset("shadow.png"),
            ImageColor3 = rgb(0, 0, 0), ImageTransparency = 0.35, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(48, 48, 80, 80), Parent = holder })
        local main = New("CanvasGroup", { Name = "Main", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Theme.Win, BackgroundTransparency = Theme.WinT, Parent = holder })
        OnTheme(function() main.BackgroundTransparency = Alpha(Theme.WinT) end)
        Corner(main, L.Radius)
        Stroke(main, Theme.GroupEdge, 0.2)
        self.Main = main

        -- sidebar
        local side = New("Frame", { Name = "Sidebar", Size = UDim2.new(0, L.Side, 1, 0), BorderSizePixel = 0, BackgroundColor3 = Theme.Side, BackgroundTransparency = Theme.SideT, Parent = main })
        OnTheme(function() side.BackgroundTransparency = Alpha(Theme.SideT) end)
        New("Frame", { Name = "Edge", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), BorderSizePixel = 0, BackgroundColor3 = Theme.Line, Parent = side })
        self.Side = side
        local logoGlow = New("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(L.Side / 2, 38), Size = UDim2.fromOffset(170, 60),
            Image = Asset("glow.png"), ImageColor3 = Theme.Accent, ImageTransparency = 0.82, Parent = side })
        self.Logo = Text(side, o.Title or "AETHER", 24, FW.Heavy, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(L.Side / 2, 38), Size = UDim2.fromOffset(L.Side - 20, 30),
            TextXAlignment = Enum.TextXAlignment.Center })
        local lstroke = New("UIStroke", { Color = Theme.Accent, Thickness = 1.2, Transparency = 0.55, Parent = self.Logo })
        New("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(196, 224, 255)), Parent = self.Logo })
        OnTheme(function() logoGlow.ImageColor3 = Theme.Accent; lstroke.Color = Theme.Accent end)
        self.NavScroll = New("ScrollingFrame", { Name = "Nav", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 1, -72 - 66),
            ScrollBarThickness = 0, CanvasSize = UDim2.fromOffset(0, 0), Parent = side })
        self.NavHL = New("Frame", { Name = "Active", Size = UDim2.fromOffset(L.Side - 24, 34), Position = UDim2.fromOffset(12, -100), BorderSizePixel = 0, BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.86, ZIndex = 1, Parent = self.NavScroll })
        Corner(self.NavHL, 7)
        self.NavBar = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 16), BorderSizePixel = 0, BackgroundColor3 = Theme.Accent, Parent = self.NavHL })
        Corner(self.NavBar, 2)
        OnTheme(function() self.NavHL.BackgroundColor3 = Theme.Accent; self.NavBar.BackgroundColor3 = Theme.Accent end)
        -- user card
        local user = New("Frame", { Name = "User", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, Parent = side })
        New("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0), BorderSizePixel = 0, BackgroundColor3 = Theme.Line, Parent = user })
        local av = New("ImageLabel", { Position = UDim2.fromOffset(16, 15), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Theme.Field, Parent = user })
        Corner(av)
        local avs = Stroke(av, Theme.Accent, 0.3, 1.5)
        OnTheme(function() avs.Color = Theme.Accent end)
        task.spawn(function()
            local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
            if ok and img then av.Image = img end
        end)
        Text(user, o.User or (LocalPlayer and LocalPlayer.Name) or "user", 13, FW.SemiBold, { Position = UDim2.fromOffset(62, 16), Size = UDim2.new(1, -70, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
        local till = Text(user, "Till: ", 12, FW.Medium, { Position = UDim2.fromOffset(62, 34), Size = UDim2.new(1, -70, 0, 14), TextColor3 = Theme.Sub, RichText = true })
        local function tillText() till.Text = string.format('Till: <font color="#%s">%s</font>', Theme.Accent:ToHex(), o.Expiry or "Never") end
        pcall(tillText)
        OnTheme(function() pcall(tillText) end)

        -- top bar
        local top = New("Frame", { Name = "Top", Position = UDim2.fromOffset(L.Side, 0), Size = UDim2.new(1, -L.Side, 0, L.Top), BackgroundTransparency = 1, Parent = main })
        New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Theme.Line, Parent = top })
        self.Top = top
        self.TabBar = New("Frame", { Name = "Tabs", Position = UDim2.fromOffset(L.Pad, 13), Size = UDim2.new(1, -L.Pad - 330, 0, 32), BackgroundTransparency = 1, Parent = top })
        self.PageTitle = Text(top, "", 16, FW.SemiBold, { Position = UDim2.fromOffset(L.Pad, 13), Size = UDim2.fromOffset(240, 32) })
        -- search
        local sb = New("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -120, 0, 13), Size = UDim2.fromOffset(190, 32), BorderSizePixel = 0, BackgroundColor3 = Theme.Field, Parent = top })
        Corner(sb, 7)
        local sbs = Stroke(sb, Theme.FieldEdge)
        Icon(sb, "search", 14, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0) })
        local box = New("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0), FontFace = Font.new(FONT, FW.Medium), TextSize = 13,
            Text = "", PlaceholderText = "Search", PlaceholderColor3 = Theme.Dim, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = sb })
        box.Focused:Connect(function() Tween(sbs, 0.2, { Color = Theme.Accent }) end)
        box.FocusLost:Connect(function() Tween(sbs, 0.2, { Color = Theme.FieldEdge }) end)
        box:GetPropertyChangedSignal("Text"):Connect(function() self:_Search(box.Text) end)
        self.SearchBox = box
        -- save
        local save = Btn(top, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -L.Pad, 0, 13), Size = UDim2.fromOffset(94, 32), BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent })
        Corner(save, 7)
        New("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(200, 210, 225)), Parent = save })
        Icon(save, "save", 14, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), ImageColor3 = rgb(255, 255, 255) })
        Text(save, "Save", 13, FW.SemiBold, { Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -40, 1, 0), TextColor3 = rgb(255, 255, 255) })
        local ss = New("UIScale", { Parent = save })
        OnTheme(function() save.BackgroundColor3 = Theme.Accent end)
        save.MouseEnter:Connect(function() Tween(ss, 0.2, { Scale = 1.04 }) end)
        save.MouseLeave:Connect(function() Tween(ss, 0.2, { Scale = 1 }) end)
        save.MouseButton1Click:Connect(function()
            ss.Scale = 0.94; Tween(ss, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
            local name = self.ConfigName or "default"
            local ok = Aether:SaveConfig(name)
            Aether:Notify({ Title = ok and "Config saved" or "Save failed", Text = ok and ("Saved as " .. name) or "writefile is not available", Icon = "save" })
        end)

        -- content
        self.Content = New("Frame", { Name = "Content", Position = UDim2.fromOffset(L.Side, L.Top), Size = UDim2.new(1, -L.Side, 1, -L.Top), BackgroundTransparency = 1, ClipsDescendants = true, Parent = main })

        -- overlay for popups and toasts
        self.Overlay = New("Frame", { Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = gui })
        self.Catcher = Btn(self.Overlay, { Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 1 })
        self.Catcher.MouseButton1Down:Connect(function() self:ClosePopups() end)
        self.Toasts = New("Frame", { Name = "Toasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(300, 400), BackgroundTransparency = 1, ZIndex = 30, Parent = gui })
        self.ToastScale = New("UIScale", { Parent = self.Toasts })

        -- drag by the logo area / top bar
        self:_Drag(side)
        self:_Drag(top)
        if o.Blur ~= false then local ok, a = pcall(Acrylic.new, main); if ok then self.Acrylic = a end end
        table.insert(self.Connections, UserInputService.InputBegan:Connect(function(i, gp)
            if not gp and i.KeyCode == self.ToggleKey then self:Toggle() end
        end))
        local cam = workspace.CurrentCamera
        self.BaseScale = o.Scale or 1
        if not o.Scale and cam then self.BaseScale = math.clamp(cam.ViewportSize.Y / 1080, 0.6, 1.6) end
        self.ToastScale.Scale = self.BaseScale
        self.Visible = true
        main.GroupTransparency = 1
        self.Scale.Scale = self.BaseScale * 0.95
        task.defer(function()
            Tween(main, 0.4, { GroupTransparency = 0 })
            Tween(self.Scale, 0.55, { Scale = self.BaseScale }, Enum.EasingStyle.Back)
        end)
        return self
    end

    function Window:_Drag(handle)
        local down, start, startPos
        handle.InputBegan:Connect(function(i)
            if IsClick(i) then down, start, startPos = true, i.Position, self.Holder.Position end
        end)
        table.insert(self.Connections, UserInputService.InputChanged:Connect(function(i)
            if down and IsMove(i) then
                local d = i.Position - start
                Tween(self.Holder, 0.1, { Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y) })
            end
        end))
        table.insert(self.Connections, UserInputService.InputEnded:Connect(function(i) if IsClick(i) then down = false end end))
    end

    ------------------------------------------------------------------------ sidebar: categories and pages
    function Window:Category(name)
        local t = Text(self.NavScroll, string.upper(name), 11, FW.Bold, { Position = UDim2.fromOffset(22, self.SideY - 72 + 8), Size = UDim2.fromOffset(150, 14), TextColor3 = Theme.Dim })
        self.SideY = self.SideY + 26
        self.NavScroll.CanvasSize = UDim2.fromOffset(0, self.SideY - 72 + 8)
        return t
    end

    function Window:Page(o)
        o = o or {}
        local p = setmetatable({ Window = self, Title = o.Title or "Page", IconName = o.Icon or "main", Tabs = {} }, Page)
        table.insert(self.Pages, p)
        local y = self.SideY - 72
        local b = Btn(self.NavScroll, { Name = "Page_" .. p.Title, Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(L.Side - 24, 34), ZIndex = 2 })
        p.Button, p.Y = b, y
        p.Icon = Icon(b, p.IconName, 16, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), ZIndex = 3 })
        p.Label = Text(b, p.Title, 14, FW.Medium, { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -46, 1, 0), TextColor3 = Theme.Sub, ZIndex = 3 })
        self.SideY = self.SideY + 36
        self.NavScroll.CanvasSize = UDim2.fromOffset(0, self.SideY - 72 + 8)
        b.MouseEnter:Connect(function() if self.Current ~= p then Tween(p.Label, 0.2, { TextColor3 = Theme.Text }); Tween(p.Icon, 0.2, { ImageColor3 = Theme.Text }) end end)
        b.MouseLeave:Connect(function() if self.Current ~= p then Tween(p.Label, 0.2, { TextColor3 = Theme.Sub }); Tween(p.Icon, 0.2, { ImageColor3 = Theme.Sub }) end end)
        b.MouseButton1Click:Connect(function() self:SelectPage(p) end)
        OnTheme(function() if self.Current == p then p.Icon.ImageColor3 = Theme.Accent end end)
        -- every page owns a tab strip in the top bar
        p.TabStrip = New("Frame", { Name = "Strip_" .. p.Title, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = self.TabBar })
        p.StripHL = New("Frame", { Name = "Active", Size = UDim2.fromOffset(60, 32), BorderSizePixel = 0, BackgroundColor3 = Theme.Field, Parent = p.TabStrip })
        Corner(p.StripHL, 7)
        p.StripStroke = Stroke(p.StripHL, Theme.FieldEdge)
        p.StripX = 0
        if not self.Current then self:SelectPage(p, true) end
        return p
    end

    function Window:SelectPage(p, instant)
        if type(p) == "number" then p = self.Pages[p] end
        if not p or self.Current == p then return end
        self:ClosePopups()
        local old = self.Current
        self.Current = p
        if old then
            Tween(old.Label, 0.25, { TextColor3 = Theme.Sub }); Tween(old.Icon, 0.25, { ImageColor3 = Theme.Sub })
            old.TabStrip.Visible = false
            if old.CurrentTab then old.CurrentTab:_Hide() end
        end
        Tween(p.Label, 0.25, { TextColor3 = Theme.Text }); Tween(p.Icon, 0.25, { ImageColor3 = Theme.Accent })
        if instant then self.NavHL.Position = UDim2.fromOffset(12, p.Y)
        else
            Tween(self.NavHL, 0.4, { Position = UDim2.fromOffset(12, p.Y) }, Enum.EasingStyle.Quint)
            self.NavBar.Size = UDim2.fromOffset(3, 4); Tween(self.NavBar, 0.45, { Size = UDim2.fromOffset(3, 16) }, Enum.EasingStyle.Back, nil, 0.1)
        end
        -- a page with one tab shows its title instead of a tab strip
        local single = #p.Tabs <= 1
        p.TabStrip.Visible = not single
        self.PageTitle.Visible = single
        self.PageTitle.Text = p.Title
        if p.CurrentTab then p.CurrentTab:_Show(instant) end
        if self.SearchBox.Text ~= "" then self.SearchBox.Text = "" end
    end

    function Page:Tab(o)
        if type(o) == "string" then o = { Title = o } end
        o = o or {}
        local w = self.Window
        local t = setmetatable({ Window = w, Page = self, Title = o.Title or "Tab", Groups = { Left = {}, Right = {} } }, Tab)
        table.insert(self.Tabs, t)
        local tw = Measure(t.Title, 13, FW.SemiBold).X + 28
        local b = Btn(self.TabStrip, { Name = "Tab_" .. t.Title, Position = UDim2.fromOffset(self.StripX, 0), Size = UDim2.fromOffset(tw, 32), ZIndex = 2 })
        t.Button, t.X, t.W = b, self.StripX, tw
        self.StripX = self.StripX + tw + 4
        t.Label = Text(b, t.Title, 13, FW.SemiBold, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Theme.Sub, ZIndex = 3 })
        b.MouseEnter:Connect(function() if self.CurrentTab ~= t then Tween(t.Label, 0.2, { TextColor3 = Theme.Text }) end end)
        b.MouseLeave:Connect(function() if self.CurrentTab ~= t then Tween(t.Label, 0.2, { TextColor3 = Theme.Sub }) end end)
        b.MouseButton1Click:Connect(function() self:SelectTab(t) end)
        t.Root = New("ScrollingFrame", { Name = "Tab_" .. self.Title .. "_" .. t.Title, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
            ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.FieldEdge, CanvasSize = UDim2.fromOffset(0, 0), Visible = false, Parent = w.Content })
        t.Cols = {
            Left = New("Frame", { Name = "Left", BackgroundTransparency = 1, Position = UDim2.fromOffset(L.Pad, L.Pad), Size = UDim2.new(0.5, -L.Pad - L.Gap / 2, 1, 0), Parent = t.Root }),
            Right = New("Frame", { Name = "Right", BackgroundTransparency = 1, Position = UDim2.new(0.5, L.Gap / 2, 0, L.Pad), Size = UDim2.new(0.5, -L.Pad - L.Gap / 2, 1, 0), Parent = t.Root }),
        }
        if not self.CurrentTab then
            self.CurrentTab = t
            t.Label.TextColor3 = Theme.Text
            self.StripHL.Position, self.StripHL.Size = UDim2.fromOffset(t.X, 0), UDim2.fromOffset(t.W, 32)
            if w.Current == self then t:_Show(true) end
        end
        if w.Current == self then
            local single = #self.Tabs <= 1
            self.TabStrip.Visible = not single
            w.PageTitle.Visible = single
        end
        return t
    end

    function Page:SelectTab(t)
        if type(t) == "number" then t = self.Tabs[t] end
        local old = self.CurrentTab
        if not t or old == t then return end
        self.Window:ClosePopups()
        self.CurrentTab = t
        if old then Tween(old.Label, 0.25, { TextColor3 = Theme.Sub }); if self.Window.Current == self then old:_Hide() end end
        Tween(t.Label, 0.25, { TextColor3 = Theme.Text })
        Tween(self.StripHL, 0.35, { Position = UDim2.fromOffset(t.X, 0), Size = UDim2.fromOffset(t.W, 32) })
        if self.Window.Current == self then t:_Show() end
    end

    function Tab:_Show(instant)
        local r = self.Root
        self:_Stack()
        r.Visible = true
        r.CanvasPosition = Vector2.new(0, 0)
        if instant then return end
        -- groups rise in one by one
        local i = 0
        for _, side in ipairs({ "Left", "Right" }) do
            for _, g in ipairs(self.Groups[side]) do
                i = i + 1
                local f = g.Frame
                local y = f.Position.Y.Offset
                f.Position = UDim2.fromOffset(0, y + 14)
                f.Visible = false
                task.delay(0.03 * i, function()
                    f.Visible = not g.Hidden
                    Tween(f, 0.45, { Position = UDim2.fromOffset(0, y) })
                end)
            end
        end
    end
    function Tab:_Hide() self.Root.Visible = false end

    function Tab:_Stack()
        local maxY = 0
        for _, side in ipairs({ "Left", "Right" }) do
            local y = 0
            for _, g in ipairs(self.Groups[side]) do
                if not g.Hidden then
                    g.Frame.Position = UDim2.fromOffset(0, y)
                    g.Frame.Size = UDim2.new(1, 0, 0, g.H)
                    y = y + g.H + L.Gap
                end
                g.Frame.Visible = not g.Hidden
            end
            maxY = math.max(maxY, y)
        end
        self.Root.CanvasSize = UDim2.fromOffset(0, maxY + L.Pad)
    end

    -- shortcuts so a page without explicit tabs can hold groups directly
    function Page:Group(o)
        if #self.Tabs == 0 then self:Tab({ Title = self.Title }) end
        return self.Tabs[#self.Tabs]:Group(o)
    end

    function Tab:Group(o)
        if type(o) == "string" then o = { Title = o } end
        o = o or {}
        local side = o.Side
        if side ~= "Left" and side ~= "Right" then
            local l, r = 0, 0
            for _, g in ipairs(self.Groups.Left) do l = l + g.H end
            for _, g in ipairs(self.Groups.Right) do r = r + g.H end
            side = l <= r and "Left" or "Right"
        end
        local g = setmetatable({ Window = self.Window, Tab = self, Title = o.Title or "Group", Side = side, Rows = {}, Y = 40, H = 48 }, Group)
        local f = New("Frame", { Name = "Group_" .. g.Title, BorderSizePixel = 0, BackgroundColor3 = Theme.Group, BackgroundTransparency = Theme.GroupT, Size = UDim2.new(1, 0, 0, g.H), Parent = self.Cols[side] })
        Corner(f, 8)
        local gs = Stroke(f, Theme.GroupEdge, 0.25)
        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.6), Parent = gs })
        OnTheme(function() f.BackgroundTransparency = Alpha(Theme.GroupT) end)
        g.Frame = f
        g.TitleLabel = Text(f, g.Title, 13, FW.SemiBold, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 38), TextColor3 = Theme.Text })
        New("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Theme.Line, Parent = f })
        table.insert(self.Groups[side], g)
        self:_Stack()
        return g
    end

    ------------------------------------------------------------------------ rows
    local function Register(el, flag, v) if flag then Aether.Flags[flag] = v; Aether.Options[flag] = el end end

    function Group:_Row(h, title)
        h = h or L.Row
        local f = New("Frame", { Name = title or "Row", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, self.Y), Size = UDim2.new(1, 0, 0, h), Parent = self.Body or self.Frame })
        local r = { Frame = f, H = h, Group = self, Title = title or "" }
        self.Y = self.Y + h
        self.H = self.Y + 8
        table.insert(self.Rows, r)
        if self.Tab then self.Tab:_Stack() end
        if self.OnGrow then self.OnGrow(self.H) end
        if title and not self.Popup then table.insert(self.Window.Elements, r) end
        return r
    end

    -- label on the left, optional gear button that opens a settings popup
    local function RowLabel(r, title, o, rightW)
        r.Label = Text(r.Frame, title, 13, FW.Medium, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28 - (rightW or 0), 1, 0), TextColor3 = Theme.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
        if o and o.Settings then
            local gb = Btn(r.Frame, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14 - (rightW or 0) - 8, 0.5, 0), Size = UDim2.fromOffset(16, 16), ZIndex = 3 })
            local gi = Icon(gb, "gear", 14, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Theme.Dim, ZIndex = 3 })
            gb.MouseEnter:Connect(function() Tween(gi, 0.3, { ImageColor3 = Theme.Accent, Rotation = 60 }) end)
            gb.MouseLeave:Connect(function() Tween(gi, 0.3, { ImageColor3 = Theme.Dim, Rotation = 0 }) end)
            gb.MouseButton1Click:Connect(function() r.Group.Window:_SettingsPopup(r, gb, o.Settings) end)
            r.Gear = gb
        end
    end

    function Group:Toggle(o)
        o = o or {}
        local r = self:_Row(L.Row, o.Title)
        r.Value = o.Default == true
        RowLabel(r, o.Title or "Toggle", o, 34)
        local track = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(32, 16), BorderSizePixel = 0, Parent = r.Frame })
        Corner(track)
        local knob = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BorderSizePixel = 0, Parent = track })
        Corner(knob)
        local glow = New("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(56, 34),
            Image = Asset("glow.png"), ImageTransparency = 1, ZIndex = 0, Parent = track })
        local function style(instant)
            local on = r.Value
            Set(track, instant, 0.25, { BackgroundColor3 = on and Theme.Accent or Theme.Off })
            Set(knob, instant, 0.35, { Position = UDim2.new(0, on and 24 or 8, 0.5, 0), BackgroundColor3 = on and rgb(255, 255, 255) or Theme.Knob })
            Set(r.Label, instant, 0.25, { TextColor3 = on and Theme.Text or Theme.Sub })
            glow.ImageColor3 = Theme.Accent
            Set(glow, instant, 0.3, { ImageTransparency = on and 0.8 or 1 })
        end
        OnTheme(style)
        function r:Set(v, silent)
            r.Value = v == true
            style(false)
            -- knob stretches while it travels
            knob.Size = UDim2.fromOffset(14, 10); Tween(knob, 0.35, { Size = UDim2.fromOffset(10, 10) }, Enum.EasingStyle.Back)
            if o.Flag then Aether.Flags[o.Flag] = r.Value end
            if not silent then SafeCall(o.Callback, r.Value) end
        end
        function r:Get() return r.Value end
        local hit = Btn(r.Frame, { Size = UDim2.new(1, o.Settings and -52 or 0, 1, 0), ZIndex = 2 })
        hit.MouseEnter:Connect(function() if not r.Value then Tween(r.Label, 0.15, { TextColor3 = Theme.Text }) end end)
        hit.MouseLeave:Connect(function() if not r.Value then Tween(r.Label, 0.15, { TextColor3 = Theme.Sub }) end end)
        hit.MouseButton1Click:Connect(function() r:Set(not r.Value) end)
        Register(r, o.Flag, r.Value)
        return r
    end

    function Group:Slider(o)
        o = o or {}
        local w = self.Window
        local r = self:_Row(L.Row, o.Title)
        local min, max, step = o.Min or 0, o.Max or 100, o.Increment or 1
        r.Value = math.clamp(o.Default or min, min, max)
        local TW = o.Width or 96
        RowLabel(r, o.Title or "Slider", o, TW + 40)
        local val = Text(r.Frame, "", 12, FW.Medium, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14 - TW - 8, 0.5, 0), Size = UDim2.fromOffset(44, 16),
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.Sub })
        local track = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(TW, 4), BorderSizePixel = 0, BackgroundColor3 = Theme.Off, Parent = r.Frame })
        Corner(track)
        local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = Theme.Accent, Parent = track })
        Corner(fill)
        local knob = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(10, 10), BorderSizePixel = 0, BackgroundColor3 = rgb(255, 255, 255), Parent = track })
        Corner(knob)
        local ks = Stroke(knob, Theme.Accent, 0, 2)
        -- value bubble above the knob while dragging
        local bubble = New("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -6), Size = UDim2.fromOffset(40, 20), BorderSizePixel = 0, BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1, ZIndex = 5, Parent = knob })
        Corner(bubble, 5)
        local bt = Text(bubble, "", 11, FW.SemiBold, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = rgb(255, 255, 255), TextTransparency = 1, ZIndex = 6 })
        OnTheme(function() fill.BackgroundColor3 = Theme.Accent; ks.Color = Theme.Accent; bubble.BackgroundColor3 = Theme.Accent end)
        local function fmt(v)
            if type(o.Format) == "function" then return o.Format(v) end
            local s = step % 1 == 0 and tostring(math.floor(v + 0.5)) or string.format("%." .. math.max(1, #tostring(step) - 2) .. "f", v)
            return s .. (o.Suffix or "")
        end
        function r:Set(v, silent, instant)
            v = math.clamp(Round(v, step), min, max)
            r.Value = v
            local a = max == min and 0 or (v - min) / (max - min)
            if instant then fill.Size = UDim2.fromScale(a, 1); knob.Position = UDim2.fromScale(a, 0.5)
            else Tween(fill, 0.15, { Size = UDim2.fromScale(a, 1) }); Tween(knob, 0.15, { Position = UDim2.fromScale(a, 0.5) }) end
            val.Text = fmt(v); bt.Text = fmt(v)
            bubble.Size = UDim2.fromOffset(math.max(32, Measure(bt.Text, 11, FW.SemiBold).X + 14), 20)
            if o.Flag then Aether.Flags[o.Flag] = v end
            if not silent then SafeCall(o.Callback, v) end
        end
        function r:Get() return r.Value end
        local hit = Btn(r.Frame, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(TW + 12, 24), ZIndex = 4 })
        local dragging = false
        local function upd(x) r:Set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)) end
        local function show(on)
            Tween(bubble, 0.2, { BackgroundTransparency = on and 0 or 1 }); Tween(bt, 0.2, { TextTransparency = on and 0 or 1 })
            Tween(knob, 0.25, { Size = on and UDim2.fromOffset(13, 13) or UDim2.fromOffset(10, 10) }, Enum.EasingStyle.Back)
            Tween(val, 0.2, { TextColor3 = on and Theme.Text or Theme.Sub })
        end
        hit.InputBegan:Connect(function(i) if IsClick(i) then dragging = true; show(true); upd(i.Position.X) end end)
        hit.MouseEnter:Connect(function() if not dragging then Tween(knob, 0.2, { Size = UDim2.fromOffset(12, 12) }) end end)
        hit.MouseLeave:Connect(function() if not dragging then Tween(knob, 0.2, { Size = UDim2.fromOffset(10, 10) }) end end)
        table.insert(w.Connections, UserInputService.InputChanged:Connect(function(i) if dragging and IsMove(i) then upd(i.Position.X) end end))
        table.insert(w.Connections, UserInputService.InputEnded:Connect(function(i) if dragging and IsClick(i) then dragging = false; show(false) end end))
        r:Set(r.Value, true, true)
        Register(r, o.Flag, r.Value)
        return r
    end

    local function OptText(x) return type(x) == "table" and (x.Text or x[1]) or tostring(x) end

    function Group:Dropdown(o)
        o = o or {}
        local w = self.Window
        local r = self:_Row(L.Row, o.Title)
        local opts = o.Options or {}
        r.Multi = o.Multi
        if r.Multi then r.Value = {}; for _, v in ipairs(o.Default or {}) do r.Value[v] = true end else r.Value = o.Default or (opts[1] and OptText(opts[1])) or "" end
        local FWd = o.Width or 130
        RowLabel(r, o.Title or "Dropdown", o, FWd)
        local f = Btn(r.Frame, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(FWd, 24), BackgroundTransparency = 0, BackgroundColor3 = Theme.Field })
        Corner(f, 6)
        local fs = Stroke(f, Theme.FieldEdge)
        local t = Text(f, "", 12, FW.Medium, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = Theme.Text })
        local chev = Icon(f, "chevron", 10, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -13, 0.5, 0), ImageColor3 = Theme.Sub })
        function r:Get()
            if not r.Multi then return r.Value end
            local out = {}
            for _, x in ipairs(opts) do if r.Value[OptText(x)] then out[#out + 1] = OptText(x) end end
            return out
        end
        local function show() t.Text = r.Multi and (#r:Get() > 0 and table.concat(r:Get(), ", ") or "-") or r.Value end
        function r:Set(v, silent)
            if r.Multi then r.Value = {}; for _, x in ipairs(v or {}) do r.Value[x] = true end else r.Value = v end
            show()
            if r.Refresh then r.Refresh() end
            if o.Flag then Aether.Flags[o.Flag] = r:Get() end
            if not silent then SafeCall(o.Callback, r:Get()) end
        end
        function r:SetOptions(list) opts = list or {}; show() end
        f.MouseEnter:Connect(function() Tween(fs, 0.2, { Color = Theme.Accent }) end)
        f.MouseLeave:Connect(function() if not r.Open then Tween(fs, 0.2, { Color = Theme.FieldEdge }) end end)
        f.MouseButton1Click:Connect(function()
            if r.Open then w:_PopTo(r) return end
            r.Open = true
            Tween(chev, 0.3, { Rotation = 180, ImageColor3 = Theme.Accent }); Tween(fs, 0.2, { Color = Theme.Accent })
            w:_ListPopup(f, opts, function(name) return (r.Multi and r.Value[name]) or (not r.Multi and r.Value == name) end, function(name)
                if r.Multi then r.Value[name] = not r.Value[name] or nil; r:Set(r:Get()) return false end
                r:Set(name)
                return true
            end, r, function()
                r.Open = false; r.Refresh = nil
                Tween(chev, 0.3, { Rotation = 0, ImageColor3 = Theme.Sub }); Tween(fs, 0.2, { Color = Theme.FieldEdge })
            end, r.Multi)
        end)
        show()
        Register(r, o.Flag, r:Get())
        return r
    end

    local function Hex(c) return string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end

    function Group:ColorPicker(o)
        o = o or {}
        local w = self.Window
        local r = self:_Row(L.Row, o.Title)
        r.Value = o.Default or rgb(255, 255, 255)
        RowLabel(r, o.Title or "Color", o, 26)
        local sw = Btn(r.Frame, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(24, 14), BackgroundTransparency = 0, BackgroundColor3 = r.Value })
        Corner(sw, 4)
        Stroke(sw, rgb(255, 255, 255), 0.75)
        r.Label.TextColor3 = Theme.Text
        function r:Set(c, silent)
            r.Value = c; sw.BackgroundColor3 = c
            if o.Flag then Aether.Flags[o.Flag] = c end
            if not silent then SafeCall(o.Callback, c) end
        end
        function r:Get() return r.Value end
        sw.MouseButton1Click:Connect(function() w:_ColorPopup(sw, r.Value, function(c) r:Set(c) end, r) end)
        Register(r, o.Flag, r.Value)
        return r
    end

    local Short = { MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3", LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
        LeftAlt = "LAlt", RightAlt = "RAlt", Unknown = "-" }
    local function KeyName(k) if not k then return "-" end return Short[k.Name] or k.Name end

    function Group:Keybind(o)
        o = o or {}
        local w = self.Window
        local r = self:_Row(L.Row, o.Title)
        r.Key, r.Mode, r.State = o.Default, o.Mode or "Toggle", false
        local bw = 64
        RowLabel(r, o.Title or "Keybind", o, bw)
        r.Label.TextColor3 = Theme.Text
        local b = Btn(r.Frame, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(bw, 24), BackgroundTransparency = 0, BackgroundColor3 = Theme.Field })
        Corner(b, 6)
        local bs = Stroke(b, Theme.FieldEdge)
        local t = Text(b, KeyName(r.Key), 12, FW.SemiBold, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Theme.Sub })
        local listening = false
        local function fit() Tween(b, 0.2, { Size = UDim2.fromOffset(math.max(bw, Measure(t.Text, 12, FW.SemiBold).X + 20), 24) }) end
        b.MouseButton1Click:Connect(function() listening = true; t.Text = "..."; Tween(bs, 0.2, { Color = Theme.Accent }); Tween(t, 0.2, { TextColor3 = Theme.Accent }); fit() end)
        function r:Set(k)
            r.Key = k; t.Text = KeyName(k); fit()
            if o.Flag then Aether.Flags[o.Flag] = k and k.Name end
            SafeCall(o.Changed, k)
        end
        function r:Get() return r.Key, r.State end
        table.insert(w.Connections, UserInputService.InputBegan:Connect(function(i, gp)
            if listening then
                local k
                if i.UserInputType == Enum.UserInputType.Keyboard then k = i.KeyCode
                elseif i.UserInputType == Enum.UserInputType.MouseButton2 or i.UserInputType == Enum.UserInputType.MouseButton3 then k = i.UserInputType end
                if k then
                    listening = false
                    if k == Enum.KeyCode.Escape or k == Enum.KeyCode.Backspace then k = nil end
                    Tween(bs, 0.2, { Color = Theme.FieldEdge }); Tween(t, 0.2, { TextColor3 = Theme.Sub })
                    r:Set(k)
                end
                return
            end
            if gp or not r.Key then return end
            if i.KeyCode == r.Key or i.UserInputType == r.Key then
                if r.Mode == "Toggle" then r.State = not r.State else r.State = true end
                SafeCall(o.Callback, r.State)
            end
        end))
        table.insert(w.Connections, UserInputService.InputEnded:Connect(function(i)
            if r.Mode == "Hold" and r.State and r.Key and (i.KeyCode == r.Key or i.UserInputType == r.Key) then r.State = false; SafeCall(o.Callback, false) end
        end))
        Register(r, o.Flag, r.Key and r.Key.Name)
        return r
    end

    function Group:Button(o)
        o = o or {}
        local r = self:_Row(38, o.Title)
        local b = Btn(r.Frame, { Position = UDim2.fromOffset(14, 5), Size = UDim2.new(1, -28, 0, 28), BackgroundTransparency = 0, BackgroundColor3 = Theme.Field })
        Corner(b, 6)
        local bs = Stroke(b, Theme.FieldEdge)
        local t = Text(b, o.Title or "Button", 13, FW.SemiBold, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Theme.Text })
        local sc = New("UIScale", { Parent = b })
        b.MouseEnter:Connect(function() Tween(bs, 0.2, { Color = Theme.Accent }); Tween(t, 0.2, { TextColor3 = Theme.Accent }) end)
        b.MouseLeave:Connect(function() Tween(bs, 0.2, { Color = Theme.FieldEdge }); Tween(t, 0.2, { TextColor3 = Theme.Text }) end)
        b.MouseButton1Click:Connect(function()
            sc.Scale = 0.96; Tween(sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
            Tween(b, 0.08, { BackgroundColor3 = Theme.Accent }); task.delay(0.08, function() Tween(b, 0.35, { BackgroundColor3 = Theme.Field }) end)
            SafeCall(o.Callback)
        end)
        r.Label = t
        return r
    end

    function Group:Label(txt)
        local r = self:_Row(24, type(txt) == "table" and txt.Title or txt)
        r.Label = Text(r.Frame, type(txt) == "table" and txt.Title or txt or "", 12, FW.Medium, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), TextColor3 = Theme.Dim, TextWrapped = true })
        function r:Set(t) r.Label.Text = t end
        return r
    end

    function Group:TextBox(o)
        o = o or {}
        local r = self:_Row(L.Row, o.Title)
        local FWd = o.Width or 130
        RowLabel(r, o.Title or "Text", o, FWd)
        r.Label.TextColor3 = Theme.Text
        local f = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(FWd, 24), BorderSizePixel = 0, BackgroundColor3 = Theme.Field, Parent = r.Frame })
        Corner(f, 6)
        local fs = Stroke(f, Theme.FieldEdge)
        local box = New("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), FontFace = Font.new(FONT, FW.Medium), TextSize = 12,
            Text = o.Default or "", PlaceholderText = o.Placeholder or "", PlaceholderColor3 = Theme.Dim, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = f })
        box.Focused:Connect(function() Tween(fs, 0.2, { Color = Theme.Accent }) end)
        box.FocusLost:Connect(function(enter)
            Tween(fs, 0.2, { Color = Theme.FieldEdge })
            if o.Flag then Aether.Flags[o.Flag] = box.Text end
            SafeCall(o.Callback, box.Text, enter)
        end)
        r.Box = box
        function r:Set(v) box.Text = v; if o.Flag then Aether.Flags[o.Flag] = v end end
        function r:Get() return box.Text end
        Register(r, o.Flag, box.Text)
        return r
    end

    -- inventory grid: cards with rarity strip, selection outline, filter box
    function Group:Grid(o)
        o = o or {}
        local w = self.Window
        local cols = o.Columns or 3
        local items = o.Items or {}
        local rows = math.ceil(#items / cols)
        local CH = o.CardHeight or 84
        local r = self:_Row(rows * (CH + 8) + 6, o.Title)
        r.Cards = {}
        r.Selected = o.Default
        local function select(name, silent)
            r.Selected = name
            for _, c in ipairs(r.Cards) do
                local on = c.Name == name
                Tween(c.Stroke, 0.2, { Color = on and Theme.Accent or Theme.FieldEdge, Thickness = on and 1.5 or 1 })
                Tween(c.Check, 0.2, { ImageTransparency = on and 0 or 1 })
            end
            if not silent then SafeCall(o.Callback, name) end
        end
        for i, it in ipairs(items) do
            local cx, cy = (i - 1) % cols, math.floor((i - 1) / cols)
            local card = Btn(r.Frame, { Position = UDim2.new(cx / cols, 14 - cx * (28 + (cols - 1) * 8) / cols + cx * 8, 0, cy * (CH + 8)),
                Size = UDim2.new(1 / cols, -(28 + (cols - 1) * 8) / cols, 0, CH), BackgroundTransparency = 0, BackgroundColor3 = Theme.Field })
            Corner(card, 7)
            local cs = Stroke(card, Theme.FieldEdge)
            local rar = it.Color or Theme.Accent
            local glow = New("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 30), Size = UDim2.new(1, 10, 0, 64),
                Image = Asset("glow.png"), ImageColor3 = rar, ImageTransparency = 0.8, Parent = card })
            local ic = Icon(card, it.Icon or "package", 26, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 30), ImageColor3 = rar:Lerp(rgb(255, 255, 255), 0.35) })
            if it.Image then ic.Image = it.Image; ic.ImageRectSize = Vector2.new(0, 0); ic.ImageColor3 = rgb(255, 255, 255); ic.Size = UDim2.fromOffset(54, 40) end
            Text(card, it.Name or "Item", 11, FW.SemiBold, { Position = UDim2.new(0, 8, 1, -30), Size = UDim2.new(1, -16, 0, 14), TextColor3 = Theme.Text, TextTruncate = Enum.TextTruncate.AtEnd })
            Text(card, it.Sub or "", 10, FW.Medium, { Position = UDim2.new(0, 8, 1, -17), Size = UDim2.new(1, -16, 0, 12), TextColor3 = Theme.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
            local strip = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 3), BorderSizePixel = 0, BackgroundColor3 = rar, Parent = card })
            Corner(strip, 2)
            local chk = Icon(card, "check", 12, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), ImageColor3 = Theme.Accent, ImageTransparency = 1 })
            local sc = New("UIScale", { Parent = card })
            local c = { Name = it.Name, Stroke = cs, Check = chk, Frame = card }
            table.insert(r.Cards, c)
            card.MouseEnter:Connect(function() Tween(sc, 0.25, { Scale = 1.04 }, Enum.EasingStyle.Back); Tween(glow, 0.25, { ImageTransparency = 0.6 }) end)
            card.MouseLeave:Connect(function() Tween(sc, 0.25, { Scale = 1 }); Tween(glow, 0.25, { ImageTransparency = 0.8 }) end)
            card.MouseButton1Click:Connect(function() select(it.Name) end)
        end
        if r.Selected then select(r.Selected, true) end
        function r:Set(name) select(name) end
        function r:Get() return r.Selected end
        Register(r, o.Flag, r.Selected)
        return r
    end

    -- config list: entries with load / save / delete, plus a field to create a new one
    function Group:ConfigList(o)
        o = o or {}
        local w = self.Window
        local folder = Assets.Folder .. "/configs"
        local nameRow = self:TextBox({ Title = "Name", Placeholder = "new config", Width = 150 })
        local listRow = self:_Row(6 * 34 + 8, "Configs")
        local list = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 1, -8), ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.FieldEdge, CanvasSize = UDim2.fromOffset(0, 0), Parent = listRow.Frame })
        local function names()
            local out = {}
            pcall(function()
                if listfiles and isfolder(folder) then
                    for _, f in ipairs(listfiles(folder)) do
                        local n = string.match(f, "([^/\\]+)%.json$")
                        if n then table.insert(out, n) end
                    end
                end
            end)
            if #out == 0 and o.Placeholder then out = o.Placeholder end
            return out
        end
        local refresh
        refresh = function()
            for _, c in ipairs(list:GetChildren()) do c:Destroy() end
            local ns = names()
            for i, n in ipairs(ns) do
                local row = New("Frame", { Position = UDim2.fromOffset(0, (i - 1) * 34), Size = UDim2.new(1, 0, 0, 30), BorderSizePixel = 0, BackgroundColor3 = Theme.Field, Parent = list })
                Corner(row, 6)
                local rs = Stroke(row, w.ConfigName == n and Theme.Accent or Theme.FieldEdge)
                Icon(row, "configs", 13, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), ImageColor3 = w.ConfigName == n and Theme.Accent or Theme.Sub })
                Text(row, n, 12, FW.SemiBold, { Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -120, 1, 0), TextColor3 = Theme.Text })
                local function act(icon, idx, fn)
                    local b = Btn(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8 - (idx - 1) * 26, 0.5, 0), Size = UDim2.fromOffset(22, 22) })
                    local ic = Icon(b, icon, 12, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Theme.Sub })
                    b.MouseEnter:Connect(function() Tween(ic, 0.15, { ImageColor3 = icon == "trash" and rgb(255, 90, 90) or Theme.Accent }) end)
                    b.MouseLeave:Connect(function() Tween(ic, 0.15, { ImageColor3 = Theme.Sub }) end)
                    b.MouseButton1Click:Connect(fn)
                end
                act("trash", 1, function()
                    pcall(function() if delfile then delfile(folder .. "/" .. n .. ".json") end end)
                    Aether:Notify({ Title = "Config deleted", Text = n, Icon = "trash" })
                    refresh()
                end)
                act("save", 2, function() w.ConfigName = n; Aether:SaveConfig(n); Aether:Notify({ Title = "Config saved", Text = n, Icon = "save" }); refresh() end)
                act("download", 3, function()
                    w.ConfigName = n
                    local ok = Aether:LoadConfig(n)
                    Aether:Notify({ Title = ok and "Config loaded" or "Load failed", Text = n, Icon = "download" })
                    refresh()
                end)
                row.MouseEnter:Connect(function() Tween(rs, 0.15, { Color = Theme.Accent }) end)
                row.MouseLeave:Connect(function() if w.ConfigName ~= n then Tween(rs, 0.15, { Color = Theme.FieldEdge }) end end)
            end
            list.CanvasSize = UDim2.fromOffset(0, #ns * 34)
        end
        self:Button({ Title = "Create config", Callback = function()
            local n = nameRow:Get()
            if n == "" then return end
            w.ConfigName = n
            Aether:SaveConfig(n)
            nameRow:Set("")
            Aether:Notify({ Title = "Config created", Text = n, Icon = "plus" })
            refresh()
        end })
        refresh()
        return { Refresh = refresh }
    end

    ------------------------------------------------------------------------ popups
    function Window:_Rel(obj) return obj.AbsolutePosition - self.Overlay.AbsolutePosition end
    function Window:_Push(p) table.insert(self.Popups, p); self.Catcher.Visible = true; return p end
    function Window:_Pop()
        local p = table.remove(self.Popups)
        if p and p.Close then p.Close() end
        self.Catcher.Visible = #self.Popups > 0
    end
    function Window:_PopTo(owner)
        for i = #self.Popups, 1, -1 do
            local p = self.Popups[i]
            self:_Pop()
            if p.Owner == owner then break end
        end
    end
    function Window:ClosePopups() while #self.Popups > 0 do self:_Pop() end end

    local function PopupFrame(self, x, y, w, h, z)
        local s = self.Scale.Scale
        local pop = New("CanvasGroup", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BorderSizePixel = 0, BackgroundColor3 = Theme.Group,
            BackgroundTransparency = Alpha(0.12), GroupTransparency = 1, ZIndex = z, Parent = self.Overlay })
        local us = New("UIScale", { Scale = s * 0.96, Parent = pop })
        Corner(pop, 8)
        Stroke(pop, Theme.FieldEdge)
        Tween(pop, 0.2, { GroupTransparency = 0 }); Tween(us, 0.3, { Scale = s }, Enum.EasingStyle.Back)
        return pop, us
    end
    local function CloseFrame(pop, us, s)
        Tween(pop, 0.14, { GroupTransparency = 1 }); Tween(us, 0.14, { Scale = s * 0.96 })
        task.delay(0.16, function() pop:Destroy() end)
    end

    function Window:_ListPopup(field, opts, isSel, pick, owner, onClose, multi)
        local s = self.Scale.Scale
        local ap, as = self:_Rel(field), field.AbsoluteSize
        local n = math.min(#opts, 8)
        local W, H = as.X / s, n * 26 + 8
        local z = 2 + (#self.Popups + 1) * 3
        local pop, us = PopupFrame(self, ap.X, ap.Y + as.Y + 4 * s, W, H, z)
        local list = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 1, -8),
            CanvasSize = UDim2.fromOffset(0, #opts * 26), ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.FieldEdge, ZIndex = z + 1, Parent = pop })
        local rows = {}
        local function refresh()
            for _, q in ipairs(rows) do
                local sel = isSel(q.name)
                Tween(q.row, 0.15, { BackgroundTransparency = sel and 0.86 or 1 })
                Tween(q.lbl, 0.15, { TextColor3 = sel and Theme.Accent or Theme.Sub })
                if q.ck then Tween(q.ck, 0.15, { ImageTransparency = sel and 0 or 1 }) end
            end
        end
        for i, x in ipairs(opts) do
            local name = OptText(x)
            local row = Btn(list, { Position = UDim2.fromOffset(4, (i - 1) * 26), Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, ZIndex = z + 2 })
            Corner(row, 5)
            local lbl = Text(row, name, 12, FW.Medium, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -28, 1, 0), TextColor3 = Theme.Sub, ZIndex = z + 3 })
            local ck = Icon(row, "check", 10, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), ImageColor3 = Theme.Accent, ImageTransparency = 1, ZIndex = z + 3 })
            rows[i] = { row = row, lbl = lbl, name = name, ck = ck }
            row.MouseEnter:Connect(function() if not isSel(name) then Tween(lbl, 0.12, { TextColor3 = Theme.Text }) end end)
            row.MouseLeave:Connect(refresh)
            row.MouseButton1Click:Connect(function() if pick(name) then self:_PopTo(owner) else refresh() end end)
        end
        if owner then owner.Refresh = refresh end
        refresh()
        self:_Push({ Owner = owner, Close = function() if onClose then onClose() end; CloseFrame(pop, us, s) end })
    end

    -- gear settings: a small group in a popup beside the row
    function Window:_SettingsPopup(row, gear, build)
        for _, p in ipairs(self.Popups) do if p.Owner == row then self:_PopTo(row) return end end
        self:ClosePopups()
        local s = self.Scale.Scale
        local W = 250
        local ap, as = self:_Rel(gear), gear.AbsoluteSize
        local ov = self.Overlay.AbsoluteSize
        local x = math.clamp(ap.X + as.X + 10 * s, 4, ov.X - W * s - 4)
        local y = math.clamp(ap.Y - 12 * s, 4, ov.Y - 60 * s)
        local z = 2 + (#self.Popups + 1) * 3
        local pop, us = PopupFrame(self, x, y, W, 60, z)
        local g = setmetatable({ Window = self, Title = row.Title, Rows = {}, Y = 40, H = 48, Popup = true, Frame = pop }, Group)
        Text(pop, row.Title, 13, FW.SemiBold, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 38), TextColor3 = Theme.Text, ZIndex = z + 1 })
        New("Frame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Theme.Line, ZIndex = z + 1, Parent = pop })
        g.Body = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z + 1, Parent = pop })
        g.OnGrow = function(h) pop.Size = UDim2.fromOffset(W, h) end
        row.SettingsState = row.SettingsState or {}
        local proxy = setmetatable({}, { __index = function(_, k)
            return function(_, o)
                o = o or {}
                local key = o.Flag or o.Title or k
                if row.SettingsState[key] ~= nil then o.Default = row.SettingsState[key] end
                local cb = o.Callback
                o.Callback = function(v) row.SettingsState[key] = v; if cb then cb(v) end end
                local el = g[k](g, o)
                if row.SettingsState[key] == nil and el.Get then row.SettingsState[key] = el:Get() end
                return el
            end
        end })
        build(proxy)
        self:_Push({ Owner = row, Close = function() CloseFrame(pop, us, s) end })
    end

    function Window:_ColorPopup(anchor, color, onChange, owner)
        for _, p in ipairs(self.Popups) do if p.Owner == owner then self:_PopTo(owner) return end end
        self:ClosePopups()
        local s = self.Scale.Scale
        local W, H = 200, 196
        local ap, as = self:_Rel(anchor), anchor.AbsoluteSize
        local ov = self.Overlay.AbsoluteSize
        local x = math.clamp(ap.X + as.X - W * s, 4, ov.X - W * s - 4)
        local y = math.clamp(ap.Y + as.Y + 6 * s, 4, ov.Y - H * s - 4)
        local z = 2 + (#self.Popups + 1) * 3
        local pop, us = PopupFrame(self, x, y, W, H, z)
        local h, sat, v = color:ToHSV()
        local sv = Btn(pop, { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(W - 20, 120), BackgroundTransparency = 0, ZIndex = z + 1 })
        Corner(sv, 6)
        local wh = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, ZIndex = z + 1, Parent = sv }); Corner(wh, 6)
        New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = wh })
        local bl = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0, 0, 0), BorderSizePixel = 0, ZIndex = z + 2, Parent = sv }); Corner(bl, 6)
        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = bl })
        local cur = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = z + 3, Parent = sv }); Corner(cur)
        New("UIStroke", { Color = rgb(255, 255, 255), Thickness = 2, Parent = cur })
        local hue = Btn(pop, { Position = UDim2.fromOffset(10, 138), Size = UDim2.fromOffset(W - 20, 10), BackgroundTransparency = 0, BackgroundColor3 = rgb(255, 255, 255), ZIndex = z + 1 })
        Corner(hue)
        local keys = {}
        for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1)) end
        New("UIGradient", { Color = ColorSequence.new(keys), Parent = hue })
        local hk = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = rgb(255, 255, 255), ZIndex = z + 2, Parent = hue }); Corner(hk)
        local hks = Stroke(hk, rgb(0, 0, 0), 0.6, 1)
        local hexF = New("Frame", { Position = UDim2.fromOffset(10, 158), Size = UDim2.new(1, -20, 0, 28), BorderSizePixel = 0, BackgroundColor3 = Theme.Field, ZIndex = z + 1, Parent = pop })
        Corner(hexF, 6); Stroke(hexF, Theme.FieldEdge)
        local swc = New("Frame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(16, 16), ZIndex = z + 2, Parent = hexF }); Corner(swc, 4)
        local hexBox = New("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), FontFace = Font.new(FONT, FW.SemiBold), TextSize = 12,
            TextColor3 = Theme.Text, Text = "", TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = z + 2, Parent = hexF })
        local function refresh(fire)
            local col = Color3.fromHSV(h, sat, v)
            sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            cur.Position = UDim2.fromScale(sat, 1 - v)
            hk.Position = UDim2.fromScale(h, 0.5)
            hk.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            swc.BackgroundColor3 = col
            hexBox.Text = "#" .. Hex(col)
            if fire then onChange(col) end
        end
        refresh(false)
        hexBox.FocusLost:Connect(function()
            local t = string.gsub(hexBox.Text, "#", "")
            if #t == 6 then
                local r, g, b = tonumber(string.sub(t, 1, 2), 16), tonumber(string.sub(t, 3, 4), 16), tonumber(string.sub(t, 5, 6), 16)
                if r and g and b then h, sat, v = rgb(r, g, b):ToHSV(); refresh(true) return end
            end
            refresh(false)
        end)
        local mode
        local function apply(pt)
            if mode == "sv" then
                sat = math.clamp((pt.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
                v = 1 - math.clamp((pt.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
            elseif mode == "hue" then h = math.clamp((pt.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999) end
            refresh(true)
        end
        sv.InputBegan:Connect(function(i) if IsClick(i) then mode = "sv"; apply(i.Position) end end)
        hue.InputBegan:Connect(function(i) if IsClick(i) then mode = "hue"; apply(i.Position) end end)
        local c1 = UserInputService.InputChanged:Connect(function(i) if mode and IsMove(i) then apply(i.Position) end end)
        local c2 = UserInputService.InputEnded:Connect(function(i) if IsClick(i) then mode = nil end end)
        self:_Push({ Owner = owner, Close = function() c1:Disconnect(); c2:Disconnect(); CloseFrame(pop, us, s) end })
    end

    ------------------------------------------------------------------------ search: results from every page in one list
    function Window:_Search(q)
        q = string.lower(q or "")
        local p = self.Current
        if not p then return end
        -- filter rows of the visible page; groups without hits collapse
        for _, tb in ipairs(p.Tabs) do
            for _, side in ipairs({ "Left", "Right" }) do
                for _, g in ipairs(tb.Groups[side]) do
                    local hits = 0
                    for _, r in ipairs(g.Rows) do
                        local match = q == "" or string.find(string.lower(r.Title or ""), q, 1, true) ~= nil or string.find(string.lower(g.Title), q, 1, true) ~= nil
                        if match then hits = hits + 1 end
                        r.Frame.Visible = match
                    end
                    -- re-pack visible rows
                    local y = 40
                    for _, r in ipairs(g.Rows) do if r.Frame.Visible then r.Frame.Position = UDim2.fromOffset(0, y); y = y + r.H end end
                    g.H = y + 8
                    g.Hidden = hits == 0
                end
            end
            tb:_Stack()
        end
    end

    ------------------------------------------------------------------------ toasts
    function Aether:Notify(o)
        o = o or {}
        local w = self._Window
        if not w then return end
        w.ToastList = w.ToastList or {}
        local t = New("CanvasGroup", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 40, 1, 0), Size = UDim2.fromOffset(280, 58), BorderSizePixel = 0,
            BackgroundColor3 = Theme.Group, GroupTransparency = 1, Parent = w.Toasts })
        Corner(t, 8)
        Stroke(t, Theme.FieldEdge)
        local ic = New("Frame", { Position = UDim2.fromOffset(12, 13), Size = UDim2.fromOffset(32, 32), BorderSizePixel = 0, BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.82, Parent = t })
        Corner(ic, 8)
        Icon(ic, o.Icon or "bell", 15, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Theme.Accent })
        Text(t, o.Title or "Aether", 13, FW.SemiBold, { Position = UDim2.fromOffset(54, 11), Size = UDim2.new(1, -64, 0, 16), TextColor3 = Theme.Text })
        Text(t, o.Text or "", 12, FW.Medium, { Position = UDim2.fromOffset(54, 29), Size = UDim2.new(1, -64, 0, 16), TextColor3 = Theme.Sub, TextTruncate = Enum.TextTruncate.AtEnd })
        local bar = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0, BackgroundColor3 = Theme.Accent, Parent = t })
        table.insert(w.ToastList, 1, t)
        local function layout() for i, x in ipairs(w.ToastList) do Tween(x, 0.35, { Position = UDim2.new(1, 0, 1, -(i - 1) * 66) }) end end
        layout()
        Tween(t, 0.3, { GroupTransparency = 0 })
        local life = o.Duration or 3
        Tween(bar, life, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
        task.delay(life, function()
            Tween(t, 0.3, { GroupTransparency = 1, Position = UDim2.new(1, 40, 1, t.Position.Y.Offset) })
            task.delay(0.32, function()
                for i, x in ipairs(w.ToastList) do if x == t then table.remove(w.ToastList, i) break end end
                t:Destroy(); layout()
            end)
        end)
    end

    ------------------------------------------------------------------------ accent, visibility, config
    function Aether:SetOpacity(v)
        Theme.Opacity = math.clamp(v, 0, 1)
        for _, fn in ipairs(self._Hooks) do pcall(fn, true) end
    end

    function Aether:SetAccent(c)
        Theme.Accent = c
        for _, fn in ipairs(self._Hooks) do pcall(fn, false) end
    end

    function Window:SetVisible(v)
        if v == self.Visible then return end
        self.Visible = v
        self:ClosePopups()
        if self.Acrylic then self.Acrylic:SetEnabled(v) end
        if v then
            self.Holder.Visible = true
            Tween(self.Main, 0.3, { GroupTransparency = 0 })
            Tween(self.Scale, 0.45, { Scale = self.BaseScale }, Enum.EasingStyle.Back)
        else
            Tween(self.Main, 0.2, { GroupTransparency = 1 })
            Tween(self.Scale, 0.2, { Scale = self.BaseScale * 0.95 })
            task.delay(0.22, function() if not self.Visible then self.Holder.Visible = false end end)
        end
    end
    function Window:Toggle() self:SetVisible(not self.Visible) end
    function Window:Destroy()
        for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
        if self.Acrylic then self.Acrylic:Destroy() end
        self.Gui:Destroy()
    end

    local function Enc(v) if typeof(v) == "Color3" then return { __c = { v.R, v.G, v.B } } elseif typeof(v) == "EnumItem" then return { __e = tostring(v) } end return v end
    local function Dec(v)
        if type(v) == "table" and v.__c then return Color3.new(v.__c[1], v.__c[2], v.__c[3]) end
        if type(v) == "table" and v.__e then local a, b = string.match(v.__e, "^Enum%.(%w+)%.(%w+)$"); return a and Enum[a][b] end
        return v
    end
    function Aether:SaveConfig(name)
        if not writefile then return false end
        local out = {}
        for flag, el in pairs(self.Options) do
            local v = el.Key ~= nil and el.Key or (el.Get and el:Get())
            out[flag] = Enc(v)
        end
        out.__accent = Enc(Theme.Accent)
        local ok = pcall(function()
            local folder = Assets.Folder .. "/configs"
            if not isfolder(Assets.Folder) then makefolder(Assets.Folder) end
            if not isfolder(folder) then makefolder(folder) end
            writefile(folder .. "/" .. (name or "default") .. ".json", HttpService:JSONEncode(out))
        end)
        return ok
    end
    function Aether:LoadConfig(name)
        local path = Assets.Folder .. "/configs/" .. (name or "default") .. ".json"
        if not (isfile and isfile(path)) then return false end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if not ok then return false end
        for flag, v in pairs(data) do
            local el = self.Options[flag]
            if el and el.Set then el:Set(Dec(v)) end
        end
        if data.__accent then self:SetAccent(Dec(data.__accent)) end
        return true
    end

    print("[Aether] loaded v" .. Aether.Version)
    return Aether
end

-- Aether UI example (UI only: every callback just prints)
local Aether = AetherLibrary()
_G.Aether = Aether -- other scripts can reach the menu: _G.Aether.Flags, _G.Aether:Notify(...)

local Window = Aether:CreateWindow({ Title = "AETHER", Expiry = "Never", ToggleKey = Enum.KeyCode.Insert })
local function log(n) return function(v) print("[Aether]", n, v) end end

---------------------------------------------------------------- Aimbot
Window:Category("Aimbot")
local Rage = Window:Page({ Title = "Ragebot", Icon = "ragebot" })
local G = Rage:Group({ Title = "Main", Side = "Left" })
G:Toggle({ Title = "Enabled", Default = true, Flag = "rage", Callback = log("rage") })
G:Dropdown({ Title = "Target selection", Options = { "Crosshair", "Distance", "Health" }, Default = "Crosshair" })
G:Slider({ Title = "Field of view", Min = 0, Max = 180, Default = 180, Suffix = "°" })
G:Toggle({ Title = "Silent aim", Default = true })
G:Keybind({ Title = "Force key", Default = Enum.KeyCode.E })
G = Rage:Group({ Title = "Accuracy", Side = "Right" })
G:Slider({ Title = "Hit chance", Default = 62, Suffix = "%" })
G:Slider({ Title = "Minimum damage", Default = 30 })
G:Toggle({ Title = "Auto stop", Default = true, Settings = function(S)
    S:Dropdown({ Title = "Mode", Options = { "Early", "Between shots", "Full" }, Default = "Early" })
    S:Toggle({ Title = "Force accuracy", Default = true })
end })
G:Dropdown({ Title = "Hitboxes", Options = { "Head", "Chest", "Stomach", "Arms", "Legs" }, Default = { "Head", "Chest" }, Multi = true })

local Legit = Window:Page({ Title = "Legitbot", Icon = "legitbot" })
G = Legit:Group({ Title = "General", Side = "Left" })
G:Toggle({ Title = "Enabled" })
G:Slider({ Title = "Smoothing", Min = 1, Max = 20, Default = 6 })
G:Slider({ Title = "Field of view", Min = 0, Max = 30, Increment = 0.5, Default = 4.5, Suffix = "°" })

---------------------------------------------------------------- Visuals
Window:Category("Visuals")
local Pl = Window:Page({ Title = "Players", Icon = "players" })
local En = Pl:Tab({ Title = "Enemies" })
G = En:Group({ Title = "ESP", Side = "Left" })
G:Toggle({ Title = "Box", Default = true, Settings = function(S)
    S:Dropdown({ Title = "Style", Options = { "Default", "Corners" }, Default = "Corners" })
    S:Toggle({ Title = "Outline", Default = true })
end })
G:ColorPicker({ Title = "Box color", Default = Color3.fromRGB(38, 158, 255) })
G:Toggle({ Title = "Name", Default = true })
G:Toggle({ Title = "Health bar", Default = true })
G:Toggle({ Title = "Weapon" })
G = En:Group({ Title = "Chams", Side = "Right" })
G:Toggle({ Title = "Visible", Default = true })
G:ColorPicker({ Title = "Visible color", Default = Color3.fromRGB(150, 120, 255) })
G:Toggle({ Title = "Through walls" })
G:Dropdown({ Title = "Material", Options = { "Flat", "Glow", "Metallic" }, Default = "Glow" })
local Tm = Pl:Tab({ Title = "Teammates" })
G = Tm:Group({ Title = "ESP", Side = "Left" })
G:Toggle({ Title = "Box" })
G:Toggle({ Title = "Name", Default = true })
Pl:Tab({ Title = "Local" }):Group({ Title = "Self", Side = "Left" }):Toggle({ Title = "Self chams" })

local Wd = Window:Page({ Title = "World", Icon = "world" })
G = Wd:Group({ Title = "World", Side = "Left" })
G:Toggle({ Title = "Night mode", Default = true })
G:Slider({ Title = "Brightness", Default = 40, Suffix = "%" })
G:ColorPicker({ Title = "Ambient", Default = Color3.fromRGB(70, 90, 140) })

---------------------------------------------------------------- Miscellaneous
Window:Category("Miscellaneous")
local Main = Window:Page({ Title = "Main", Icon = "main" })
local Mv = Main:Tab({ Title = "Movement" })
G = Mv:Group({ Title = "Movement", Side = "Left" })
G:Toggle({ Title = "Bunny hop", Default = true })
G:Toggle({ Title = "Air strafe", Default = true, Settings = function(S)
    S:Slider({ Title = "Smoothing", Default = 75, Suffix = "%" })
    S:Toggle({ Title = "WASD strafe", Default = true })
    S:Toggle({ Title = "Directional" })
end })
G:Toggle({ Title = "Jump bug" })
G:Keybind({ Title = "Jump bug key", Default = Enum.KeyCode.LeftAlt, Mode = "Hold" })
G:Toggle({ Title = "Quick stop", Default = true })
G:Toggle({ Title = "Edge jump" })
G = Mv:Group({ Title = "Helpers", Side = "Right" })
G:Toggle({ Title = "Auto peek", Settings = function(S) S:ColorPicker({ Title = "Circle color", Default = Color3.fromRGB(38, 158, 255) }) end })
G:Keybind({ Title = "Auto peek key", Default = Enum.UserInputType.MouseButton2 })
G:Toggle({ Title = "Fast duck" })
G:Toggle({ Title = "Slide walk" })
local Ot = Main:Tab({ Title = "Other" })
G = Ot:Group({ Title = "Events", Side = "Left" })
G:Toggle({ Title = "Hit sound", Default = true, Settings = function(S)
    S:Dropdown({ Title = "Sound", Options = { "Click", "Bell", "Pop", "Custom" }, Default = "Bell" })
    S:Slider({ Title = "Volume", Default = 60, Suffix = "%" })
end })
G:Toggle({ Title = "Kill sound" })
G:Dropdown({ Title = "Event log", Options = { "Hits", "Misses", "Purchases" }, Default = { "Hits" }, Multi = true })
G = Ot:Group({ Title = "Interface", Side = "Right" })
G:ColorPicker({ Title = "Accent", Default = Aether.Theme.Accent, Callback = function(c) Aether:SetAccent(c) end })
G:Slider({ Title = "Menu opacity", Default = 100, Suffix = "%", Callback = function(v) Aether:SetOpacity(v / 100) end })
G:Dropdown({ Title = "Language", Options = { "English", "Русский", "Deutsch" }, Default = "English" })
G:Toggle({ Title = "Safe mode", Default = true })
G:Toggle({ Title = "Watermark", Default = true })
G:Keybind({ Title = "Menu key", Default = Enum.KeyCode.Insert, Changed = function(k) Window.ToggleKey = k end })
G:Button({ Title = "Test notification", Callback = function() Aether:Notify({ Title = "Hello", Text = "Notifications work", Icon = "bell" }) end })

local Inv = Window:Page({ Title = "Inventory", Icon = "inventory" })
local Sk = Inv:Tab({ Title = "Skins" })
G = Sk:Group({ Title = "Weapon", Side = "Left" })
G:Dropdown({ Title = "Weapon", Options = { "Rifle", "Pistol", "Sniper", "Knife" }, Default = "Rifle" })
G:TextBox({ Title = "Name tag", Placeholder = "custom name" })
G:Slider({ Title = "Wear", Min = 0, Max = 1, Increment = 0.01, Default = 0.07 })
G:Slider({ Title = "Seed", Min = 0, Max = 1000, Default = 661 })
G:Toggle({ Title = "StatTrak", Default = true })
G = Sk:Group({ Title = "Finish", Side = "Right" })
G:Grid({ Columns = 3, Default = "Nebula", Callback = log("skin"), Items = {
    { Name = "Nebula", Sub = "Covert", Color = Color3.fromRGB(235, 75, 75), Icon = "sword" },
    { Name = "Frostbite", Sub = "Classified", Color = Color3.fromRGB(211, 46, 230), Icon = "sword" },
    { Name = "Neon Rider", Sub = "Restricted", Color = Color3.fromRGB(136, 71, 255), Icon = "sword" },
    { Name = "Carbon", Sub = "Mil-spec", Color = Color3.fromRGB(75, 105, 255), Icon = "sword" },
    { Name = "Sandstorm", Sub = "Industrial", Color = Color3.fromRGB(94, 152, 217), Icon = "sword" },
    { Name = "Gold Leaf", Sub = "Contraband", Color = Color3.fromRGB(228, 174, 57), Icon = "star" },
} })
local St = Inv:Tab({ Title = "Stickers" })
St:Group({ Title = "Slots", Side = "Left" }):Dropdown({ Title = "Slot 1", Options = { "None", "Holo", "Foil", "Gold" }, Default = "Holo" })
Inv:Tab({ Title = "Agents" }):Group({ Title = "Agent", Side = "Left" }):Dropdown({ Title = "Model", Options = { "Default", "Operator", "Specialist" }, Default = "Operator" })

local Cfg = Window:Page({ Title = "Configs", Icon = "configs" })
local CG = Cfg:Group({ Title = "Configs", Side = "Left" })
CG:ConfigList({ Placeholder = { "default", "legit", "hvh" } })
G = Cfg:Group({ Title = "Info", Side = "Right" })
G:Label("Configs are saved to workspace/Aether/configs")
G:Label("Insert hides and shows the menu")

Aether:Notify({ Title = "Aether loaded", Text = "Press Insert to toggle the menu", Icon = "bolt" })
