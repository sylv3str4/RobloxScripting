if getgenv().Hunter_Cleanup then pcall(getgenv().Hunter_Cleanup) end

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Player     = Players.LocalPlayer

--UI
local function builtInUI()
    local lib = {}
    local conns, gui, toasts = {}, nil, nil
    local BG    = Color3.fromRGB(14, 14, 14)
    local FIELD = Color3.fromRGB(22, 22, 22)
    local LINE  = Color3.fromRGB(55, 55, 55)
    local FG    = Color3.fromRGB(215, 215, 215)
    local RED   = Color3.fromRGB(170, 25, 30)

    local function new(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function track(signal, fn) table.insert(conns, signal:Connect(fn)) end
    local function stroke(o, color)
        new("UIStroke", { Color = color or LINE, Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
    end
    local function frame(parent, props)
        local o = new("Frame", { BackgroundColor3 = BG, BorderSizePixel = 0 }, parent)
        for k, v in pairs(props) do o[k] = v end
        return o
    end
    local function text(class, parent, props)
        local o = new(class, { BackgroundTransparency = 1, BackgroundColor3 = FIELD, BorderSizePixel = 0,
            TextColor3 = FG, Font = Enum.Font.Code, TextSize = 13, Size = UDim2.new(1, 0, 0, 16),
            TextXAlignment = Enum.TextXAlignment.Left }, parent)
        if class == "TextButton" then o.AutoButtonColor = false end
        for k, v in pairs(props) do o[k] = v end
        return o
    end
    local function field(class, parent, props)
        props.BackgroundTransparency = 0
        local o = text(class, parent, props)
        stroke(o)
        return o
    end
    local function list(parent, gap)
        new("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, parent)
    end
    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    local function isMove(i)
        return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
    end

    function lib:init()
        gui = new("ScreenGui", { Name = "HunterUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
        local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
        if not ok then gui.Parent = Player:WaitForChild("PlayerGui") end

        local mark = text("TextLabel", gui, { BackgroundTransparency = 0, BackgroundColor3 = BG,
            Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(240, 20),
            TextXAlignment = Enum.TextXAlignment.Center, Text = "Ultra Cyber Arena" })
        stroke(mark)
        local frames, last = 0, os.clock()
        track(RunService.RenderStepped, function()
            frames += 1
            local now = os.clock()
            if now - last >= 1 then
                mark.Text = ("Ultra Cyber Arena | %d fps"):format(math.floor(frames / (now - last)))
                frames, last = 0, now
            end
        end)

        toasts = frame(gui, { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(240, 300) })
        new("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
    end

    function lib:SendNotification(msg, seconds, color)
        if not toasts then return end
        local t = field("TextLabel", toasts, { Text = " " .. msg, TextColor3 = color or FG,
            Size = UDim2.new(1, 0, 0, 22) })
        task.delay(seconds or 3, function() t:Destroy() end)
    end

    function lib:Unload()
        for _, c in ipairs(conns) do c:Disconnect() end
        if gui then gui:Destroy() end
        gui, toasts = nil, nil
    end

    -- bordered box with its title sitting on the top edge
    local function section(column, name)
        local holder = frame(column, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y })
        new("UIPadding", { PaddingTop = UDim.new(0, 7) }, holder)
        local box = frame(holder, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
        stroke(box)
        frame(holder, { BackgroundColor3 = RED, Size = UDim2.new(1, 0, 0, 1) })
        text("TextLabel", holder, { Text = " " .. name .. " ", BackgroundTransparency = 0, BackgroundColor3 = BG,
            Position = UDim2.new(0, 8, 0, -7), Size = UDim2.fromOffset(#name * 7 + 14, 14), ZIndex = 2 })
        local items = frame(box, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y })
        new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, items)
        list(items, 5)

        local order = 0
        local function row(height)
            order += 1
            return frame(items, { BackgroundTransparency = 1, LayoutOrder = order,
                Size = UDim2.new(1, 0, 0, height) })
        end
        local function button(o, label)
            local b = field("TextButton", row(18), { Text = label, Size = UDim2.fromScale(1, 1),
                TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = o.risky and RED or FG })
            return b
        end

        local s = {}
        function s:AddSeparator(o)
            local r = row(16)
            frame(r, { BackgroundColor3 = LINE, Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1) })
            text("TextLabel", r, { Text = o.text, BackgroundTransparency = 0, BackgroundColor3 = BG,
                AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.fromOffset(#o.text * 7 + 14, 16), TextXAlignment = Enum.TextXAlignment.Center })
        end
        function s:AddLabel(o)
            local r = row(16)
            local l = text("TextLabel", r, { Text = o.text, TextTruncate = Enum.TextTruncate.AtEnd })
            return { Set = function(_, msg, color)
                l.Text = msg
                l.TextColor3 = color or FG
            end }
        end
        function s:AddButton(o)
            local b, armed = button(o, o.text), false
            track(b.MouseButton1Click, function()
                if o.confirm and not armed then
                    armed, b.Text = true, "Confirm?"
                    task.delay(2, function() armed, b.Text = false, o.text end)
                    return
                end
                armed, b.Text = false, o.text
                o.callback()
            end)
        end
        function s:AddToggle(o)
            local state = o.enabled and true or false
            local r = row(16)
            local check = frame(r, { Position = UDim2.fromOffset(0, 3), Size = UDim2.fromOffset(10, 10) })
            stroke(check)
            text("TextLabel", r, { Text = o.text, Position = UDim2.fromOffset(18, 0),
                Size = UDim2.new(1, -18, 1, 0), TextColor3 = o.risky and RED or FG })
            local hit = text("TextButton", r, { Text = "", Size = UDim2.fromScale(1, 1) })
            local function draw() check.BackgroundColor3 = state and RED or FIELD end
            local t = {}
            function t:Set(v)
                v = v and true or false
                if v == state then return end
                state = v; draw(); o.callback(v)
            end
            track(hit.MouseButton1Click, function() t:Set(not state) end)
            draw()
            return t
        end
        function s:AddSlider(o)
            local r = row(32)
            local label = text("TextLabel", r, {})
            local minus = text("TextButton", r, { Text = "-", Position = UDim2.new(1, -10, 0, 0),
                Size = UDim2.fromOffset(10, 16) })
            local plus = text("TextButton", r, { Text = "+", Position = UDim2.new(1, -24, 0, 0),
                Size = UDim2.fromOffset(10, 16) })
            local bar = field("TextButton", r, { Text = "", Position = UDim2.fromOffset(0, 19),
                Size = UDim2.new(1, 0, 0, 11) })
            local fill = frame(bar, { BackgroundColor3 = RED })
            local value = o.value
            local function show(v)
                value = math.clamp(v, o.min, o.max)
                fill.Size = UDim2.fromScale(math.clamp((value - o.min) / (o.max - o.min), 0, 1), 1)
                label.Text = o.text .. ": " .. value .. (o.suffix or "")
            end
            local function set(v) show(v); o.callback(value) end
            local dragging = false
            local function fromX(x)
                local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                set(math.floor(o.min + (o.max - o.min) * a + 0.5))
            end
            track(minus.MouseButton1Click, function() set(value - (o.increment or 1)) end)
            track(plus.MouseButton1Click, function() set(value + (o.increment or 1)) end)
            track(bar.InputBegan, function(i) if isPress(i) then dragging = true; fromX(i.Position.X) end end)
            track(UIS.InputEnded, function(i) if isPress(i) then dragging = false end end)
            track(UIS.InputChanged, function(i) if dragging and isMove(i) then fromX(i.Position.X) end end)
            show(value)
            return { Set = function(_, v) set(v) end }
        end
        function s:AddBox(o)
            local r = row(37)
            text("TextLabel", r, { Text = o.text })
            local b = field("TextBox", r, { Text = o.input or "", ClearTextOnFocus = false,
                Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 17) })
            track(b.FocusLost, function() o.callback(b.Text) end)
            return { Set = function(_, v) b.Text = v; o.callback(v) end }
        end
        function s:AddList(o)
            local height = (o.rows or 6) * 17 + 4
            local r = row(height + 40)
            text("TextLabel", r, { Text = o.text })
            local search = field("TextBox", r, { Text = "", PlaceholderText = "Search...",
                ClearTextOnFocus = false, Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 17) })
            local holder = frame(r, { BackgroundColor3 = FIELD, Position = UDim2.fromOffset(0, 40),
                Size = UDim2.new(1, 0, 0, height) })
            stroke(holder)
            local scroll = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ScrollBarThickness = 3,
                ScrollBarImageColor3 = RED, CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y }, holder)
            list(scroll, 1)

            local values, selected, entries = {}, {}, {}
            local function draw()
                for value, b in pairs(entries) do
                    b.Text = (selected[value] and "> " or "  ") .. value
                    b.TextColor3 = selected[value] and RED or FG
                end
            end
            local function changed() draw(); o.callback(selected) end

            -- only hides rows; selections stay as they are
            local function filter()
                local query = search.Text:lower()
                for value, b in pairs(entries) do
                    b.Visible = value:lower():find(query, 1, true) ~= nil
                end
                scroll.CanvasPosition = Vector2.new(0, 0)
            end
            track(search:GetPropertyChangedSignal("Text"), filter)

            local api = {}
            function api:SetValues(new_)
                for _, b in pairs(entries) do b:Destroy() end
                values, entries = new_, {}
                for i, value in ipairs(values) do
                    local b = text("TextButton", scroll, { LayoutOrder = i })
                    entries[value] = b
                    -- not tracked: Destroy() disconnects it when the list is rebuilt
                    b.MouseButton1Click:Connect(function()
                        if o.multi then
                            selected[value] = not selected[value] or nil
                        else
                            selected = { [value] = true }
                        end
                        changed()
                    end)
                end
                draw()
                filter()
            end
            -- takes a set like { Gunner = true }
            function api:Set(set)
                selected = {}
                for value, on in pairs(set) do if on then selected[value] = true end end
                changed()
            end
            api:SetValues(o.values)
            return api
        end
        function s:AddBind(o)
            local r = row(16)
            text("TextLabel", r, { Text = o.text })
            text("TextLabel", r, { Text = "[" .. o.bind.Name .. "]", TextXAlignment = Enum.TextXAlignment.Right })
            local hit = text("TextButton", r, { Text = "", Size = UDim2.fromScale(1, 1) })
            track(hit.MouseButton1Click, o.keycallback)
            track(UIS.InputBegan, function(i, gp)
                if not gp and i.KeyCode == o.bind then o.keycallback() end
            end)
        end
        return s
    end

    function lib.NewWindow(o)
        local win = frame(gui, { Active = true, Position = UDim2.fromOffset(40, 40), Size = o.size })
        stroke(win)
        local title = text("TextButton", win, { Text = o.title, Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 0, 20) })
        frame(win, { BackgroundColor3 = RED, Position = UDim2.fromOffset(6, 21), Size = UDim2.new(1, -12, 0, 2) })
        local inner = frame(win, { Position = UDim2.fromOffset(12, 50), Size = UDim2.new(1, -24, 1, -60) })
        stroke(inner)
        local dragFrom, startPos
        track(title.InputBegan, function(i)
            if isPress(i) then dragFrom, startPos = i.Position, win.Position end
        end)
        track(UIS.InputEnded, function(i) if isPress(i) then dragFrom = nil end end)
        track(UIS.InputChanged, function(i)
            if dragFrom and isMove(i) then
                local d = i.Position - dragFrom
                win.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
            end
        end)
        track(UIS.InputBegan, function(i)
            if i.KeyCode == Enum.KeyCode.RightShift and not UIS:GetFocusedTextBox() then win.Visible = not win.Visible end
        end)

        local w, pages, nextX = {}, {}, 12
        function w:AddTab(name)
            local width = #name * 8 + 16
            local tab = field("TextButton", win, { Text = name, Position = UDim2.fromOffset(nextX, 31),
                Size = UDim2.fromOffset(width, 19), TextXAlignment = Enum.TextXAlignment.Center })
            nextX += width

            local body = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ScrollBarThickness = 3,
                ScrollBarImageColor3 = RED, CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y }, inner)
            local columns = {}
            for side = 1, 2 do
                columns[side] = frame(body, { BackgroundTransparency = 1,
                    Position = UDim2.new((side - 1) * 0.5, 4, 0, 0), Size = UDim2.new(0.5, -8, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y })
                list(columns[side], 8)
            end

            local page = { tab = tab, body = body }
            table.insert(pages, page)
            local function select()
                for _, p in ipairs(pages) do
                    p.body.Visible = p == page
                    p.tab.TextColor3 = p == page and RED or FG
                end
            end
            track(tab.MouseButton1Click, select)
            if #pages == 1 then select() else body.Visible = false end

            return { AddSection = function(_, sectionName, side)
                return section(columns[side or 1], sectionName)
            end }
        end
        return w
    end
    lib:init()
    return lib
end

local lib = builtInUI()

local CONFIG = {
    FolderNames       = { "Enemies", "enemies", "Enemy", "Mobs", "Mob" },
    ObjectFolderNames = { "Objects", "objects", "Object", "Collectables", "Collectibles", "Coins", "Pickups" },
    CoinNames         = { CoinPickup = true, BlueCoinPickup = true, HealthPickup = true }, -- selected pickups
    Targets = {
        protector        = Color3.fromRGB(255, 170, 60),
        guardian         = Color3.fromRGB(150, 255, 120),
        ["royal blue"]   = Color3.fromRGB(65, 105, 225),
        ["voltaic blue"] = Color3.fromRGB(0, 225, 255),
    },
    Active    = {}, -- enemies to hunt (all off by default)
    EspActive = {}, -- enemies to highlight (all off by default)
    Height          = 8,
    DriftLimit      = 4,
    Tick            = 0.15,
    PerEnemyTimeout = 45,
    EspEnabled      = false,
    Esp = {
        Highlight = false, Box2D = false, Box3D = false, Tracers = false,
        Names = false, Health = false, HealthBar = false, Distance = false,
        MaxDistance = 2000, Thickness = 1, TextSize = 13, FillTransparency = 0.65,
        Color = "Enemy Colors",
    },
    PadSize         = 6,
    PadThickness    = 0.5,
    PadSmoothing    = 0.28,
    PadDrop         = 1,    -- studs the pad sits below your feet
    LiftSpeed       = 20,   -- studs per second while holding E / Q
    SpeedOn         = false,
    WalkSpeed       = 32,
    JumpOn          = false,
    JumpPower       = 100,
    InfiniteJump    = false,
    PadColor        = Color3.fromRGB(86, 217, 255),
    PadTransparency = 0.35,
    CoinTick        = 0.08,
    CoinRetry       = 3,
    Priority        = true, -- hunt by category order instead of plain nearest-first
    PriorityOrder   = { "Boss", "Protector", "Other" }, -- first = hunted first
    ReturnHome      = true, -- go back to where you started when hunting stops
    DodgeOn         = true,
    DodgeNames      = { LaserHitbox = true }, -- parts in the Objects folder that hurt you
    DodgeMargin     = 1,   -- extra studs of clearance when stepping out
    DodgeHold       = 0.5, -- seconds hunting waits after a dodge
    TelegraphOn     = true,  -- step off RedTelegraph markers, then come back
    TelegraphNames  = { RedTelegraph = true },
    TelegraphMargin = 4,   -- extra studs of clearance when stepping off
    TelegraphReturn = 2,   -- seconds before teleporting back
}

-- every enemy type in the game
local ENEMIES = {
    "Agile", "Alchemist", "Arctic", "Artist", "Aurora", "Basic",
    "Berry", "Blizzard", "Bomb", "Bone Knight", "Bone Mage", "Bone Ninja",
    "Boulder", "Brawler", "Burner", "Burst", "Charge", "Chill",
    "Darkness", "Dextera", "Dissolver", "Duelist", "Dynamite", "Fiesta",
    "Fire Mage", "Flower", "Fracture", "Freeze Ray", "Furnace", "Fury",
    "Guardian", "Gunner", "Heat Ray", "Hornet", "Hunter", "Ice Mage",
    "Icicle", "Knight", "Laser", "Light", "Lightning", "Marrow",
    "Meteor", "Miasma", "Moth", "Ninja", "Nitro", "Opus",
    "Overclocker β", "Overgrowth", "Pickaxe", "Prayer", "Protector", "Pyro",
    "Ranger", "Rapid-Fire", "Reactor", "Rocket", "Royal Blue", "Royal Red",
    "Runtime", "Savage", "Shaman", "Shotgun", "Sinistra", "Strong",
    "Tank", "Tempest", "Tomorrow", "Tornado", "Toxic", "Typhoon",
    "Voltaic Blue", "Voltaic Red", "Voltmage β", "Vortex", "Wasp", "Weak",
    "Wizard", "Zap",
}
local PROTECTORS = { "Protector", "Guardian", "Royal Blue", "Voltaic Blue" }
local BOSSES = { -- every enemy marked IsBoss in the game's enemy data
    "Miasma", "Prayer", "Opus", "Sinistra", "Dextera", "Runtime", "Aurora", "Fracture",
    "Marrow", "Royal Red", "Royal Blue", "Tomorrow", "Voltaic Red", "Voltaic Blue",
}
local PICKUPS = { "CoinPickup", "BlueCoinPickup", "HealthPickup" }

local ESP_COLOR_NAMES = { "Enemy Colors", "White", "Red", "Green", "Blue", "Yellow", "Pink" }
local ESP_COLORS = { -- "Enemy Colors" is deliberately not in here
    White = Color3.fromRGB(255, 255, 255), Red = Color3.fromRGB(255, 60, 60),
    Green = Color3.fromRGB(70, 255, 90), Blue = Color3.fromRGB(70, 140, 255),
    Yellow = Color3.fromRGB(255, 230, 60), Pink = Color3.fromRGB(255, 100, 210),
}

local hunting, esp, current = false, {}, nil
local floating, pad, padConn
local padY -- height the pad holds
local coins, coinBusy, coinCooldown = false, false, {}
local running, huntGen, coinGen = true, 0, 0
local skipUntil = {}
local dodgeUntil = 0 -- hunting holds still until this time after a dodge
local teleBusy = false -- true while standing clear of a telegraph
local coinHome, teleHome -- pending "teleport back" points: { cf, char, padY }

-- defined further down; declared here so the UI callbacks can see them
local hunt, stopHunt, setFloat, setCoins, dropEsp, clearEsp, applyPriority

-- ============================ UI ============================

local Window = lib.NewWindow({
    title = "Ultra Cyber Arena",
    size = UDim2.new(0, 525, 0, 650),
})

local funcTab   = Window:AddTab("Functionality")
local espTab    = Window:AddTab("ESP")
local playerTab = Window:AddTab("Player")
local configTab = Window:AddTab("Config")

local hunting_ = funcTab:AddSection("Hunting", 1)
local floatSec = funcTab:AddSection("Float Pad", 2)
local misc     = funcTab:AddSection("Pickup", 2)

local visuals    = espTab:AddSection("ESP", 1)
local espCfg     = espTab:AddSection("ESP Settings", 1)
local espSec     = espTab:AddSection("ESP Enemies", 2)

local moveSec = playerTab:AddSection("Movement", 1)

local configSec = configTab:AddSection("Configs", 1)
local scriptCfg = configTab:AddSection("Script", 2)

-- controls we need to redraw when a config is loaded
local controls = {}

local function show(ctrl, value)
    if ctrl then ctrl:Set(value) end
end
local syncToggle = show

local huntList

-- CONFIG.Active uses lowercase keys; the list shows the real names
local function setHunt(selected)
    for _, enemy in ipairs(ENEMIES) do
        CONFIG.Active[enemy:lower()] = selected[enemy] == true
    end
end

local function huntSet(names)
    local set = {}
    for _, enemy in ipairs(names) do set[enemy] = true end
    return set
end

hunting_:AddButton({ text = "Select All", callback = function() huntList:Set(huntSet(ENEMIES)) end })
hunting_:AddButton({ text = "Unselect All", callback = function() huntList:Set({}) end })
-- adds to what's already ticked instead of replacing it
local function huntAdd(names)
    local set = {}
    for _, enemy in ipairs(ENEMIES) do
        if CONFIG.Active[enemy:lower()] then set[enemy] = true end
    end
    for _, enemy in ipairs(names) do set[enemy] = true end
    huntList:Set(set)
end

hunting_:AddButton({ text = "Select Protectors", callback = function() huntAdd(PROTECTORS) end })
hunting_:AddButton({ text = "Select Bosses", callback = function() huntAdd(BOSSES) end })
huntList = hunting_:AddList({ text = "Hunt Enemies", values = ENEMIES, multi = true, rows = 10, callback = setHunt })
controls.huntList = huntList

hunting_:AddSeparator({ text = "Control" })

local huntToggle = hunting_:AddToggle({
    enabled = false,
    text = "Hunt",
    risky = false,
    callback = function(on)
        if on then
            if hunt then hunt() end
        elseif stopHunt then
            stopHunt()
        end
    end,
})

hunting_:AddBind({
    text = "Hunt Key",
    bind = Enum.KeyCode.K,
    risky = false,
    keycallback = function()
        if not hunt then return end
        if hunting then stopHunt() else hunt() end
        show(huntToggle, hunting)
    end,
})

local espList

-- CONFIG.EspActive uses lowercase keys; the list shows the real names
local function setEsp(selected)
    for _, enemy in ipairs(ENEMIES) do
        local key, on = enemy:lower(), selected[enemy] == true
        if CONFIG.EspActive[key] and not on and dropEsp then dropEsp(key) end
        CONFIG.EspActive[key] = on
    end
end

local function pick(names)
    local set = {}
    for _, enemy in ipairs(names) do set[enemy] = true end
    return set
end

local function currentEsp()
    local set = {}
    for _, enemy in ipairs(ENEMIES) do
        if CONFIG.EspActive[enemy:lower()] then set[enemy] = true end
    end
    return set
end

espSec:AddButton({ text = "Select All", callback = function() espList:Set(pick(ENEMIES)) end })
espSec:AddButton({ text = "Unselect All", callback = function() espList:Set({}) end })
espSec:AddButton({
    text = "Select Protectors",
    callback = function()
        local set = currentEsp()
        for _, enemy in ipairs(PROTECTORS) do set[enemy] = true end
        espList:Set(set)
    end,
})
espList = espSec:AddList({ text = "Enemy List", values = ENEMIES, multi = true, rows = 16, callback = setEsp })

local espToggle = visuals:AddToggle({
    enabled = false,
    text = "ESP",
    risky = false,
    callback = function(on)
        CONFIG.EspEnabled = on
        if not on and clearEsp then clearEsp() end
    end,
})

-- hover height: the box shows the value that is actually used (clamped 1-1000000)
controls.height = hunting_:AddBox({
    text = "Hover Height (type a number)",
    input = tostring(CONFIG.Height),
    risky = false,
    callback = function(v)
        local raw = tonumber((tostring(v or ""):gsub("[^%d%.]", "")))
        if not raw then
            -- not a number: put the current value back in the box
            return controls.height:Set(tostring(CONFIG.Height))
        end
        local n = math.clamp(raw, 1, 1000000)
        if tostring(n) ~= tostring(v) then
            -- show the cleaned / clamped number; this re-enters with the clean value
            return controls.height:Set(tostring(n))
        end
        if n == CONFIG.Height then return end
        CONFIG.Height = n
        lib:SendNotification("Hover height: " .. n, 2, Color3.fromRGB(86, 217, 255))
    end,
})

controls.drift = hunting_:AddSlider({
    text = "Drift Limit",
    suffix = " studs",
    value = CONFIG.DriftLimit,
    min = 1,
    max = 12,
    increment = 1,
    risky = false,
    callback = function(v) CONFIG.DriftLimit = v end,
})

controls.priority = hunting_:AddToggle({
    text = "Priority",
    risky = false,
    callback = function(on) CONFIG.Priority = on end,
})

local prioPick -- the row picked in the order list

controls.prioList = hunting_:AddList({
    text = "Priority Order (top = first)",
    values = table.clone(CONFIG.PriorityOrder),
    rows = 3,
    callback = function(selected) prioPick = next(selected) end,
})

local function movePriority(step)
    if not prioPick then return end
    local order = CONFIG.PriorityOrder
    for i, name in ipairs(order) do
        if name == prioPick then
            local j = i + step
            if j < 1 or j > #order then return end
            order[i], order[j] = order[j], order[i]
            break
        end
    end
    controls.prioList:SetValues(table.clone(order))
    if applyPriority then applyPriority() end
end

hunting_:AddButton({ text = "Move Up", callback = function() movePriority(-1) end })
hunting_:AddButton({ text = "Move Down", callback = function() movePriority(1) end })

controls.returnHome = hunting_:AddToggle({
    text = "Return Home After Hunt",
    risky = false,
    callback = function(on) CONFIG.ReturnHome = on end,
})

local dodgeSec = funcTab:AddSection("Dodge", 1)

controls.dodge = dodgeSec:AddToggle({
    enabled = true,
    text = "Dodge Lasers",
    risky = false,
    callback = function(on) CONFIG.DodgeOn = on end,
})

controls.dodgeMargin = dodgeSec:AddSlider({
    text = "Dodge Margin",
    suffix = " studs",
    value = CONFIG.DodgeMargin,
    min = 0,
    max = 6,
    increment = 1,
    risky = false,
    callback = function(v) CONFIG.DodgeMargin = v end,
})

controls.dodgeTele = dodgeSec:AddToggle({
    enabled = true,
    text = "Dodge Red Telegraph",
    risky = false,
    callback = function(on) CONFIG.TelegraphOn = on end,
})

controls.teleMargin = dodgeSec:AddSlider({
    text = "Telegraph Margin",
    suffix = " studs",
    value = CONFIG.TelegraphMargin,
    min = 1,
    max = 12,
    increment = 1,
    risky = false,
    callback = function(v) CONFIG.TelegraphMargin = v end,
})

local floatToggle = floatSec:AddToggle({
    enabled = false,
    text = "Float Pad (F)",
    risky = false,
    callback = function(on) if setFloat then setFloat(on) end end,
})

floatSec:AddSeparator({ text = "E = up, Q = down" })

controls.liftSpeed = floatSec:AddSlider({
    text = "Lift Speed",
    suffix = " studs/s",
    value = CONFIG.LiftSpeed,
    min = 5,
    max = 60,
    increment = 5,
    callback = function(v) CONFIG.LiftSpeed = v end,
})

controls.padSize = floatSec:AddSlider({
    text = "Pad Size",
    suffix = " studs",
    value = CONFIG.PadSize,
    min = 4,
    max = 16,
    increment = 1,
    risky = false,
    callback = function(v)
        CONFIG.PadSize = v
        if pad then pad.Size = Vector3.new(v, CONFIG.PadThickness, v) end
    end,
})

controls.padFade = floatSec:AddSlider({
    text = "Pad Transparency",
    suffix = "%",
    value = math.floor(CONFIG.PadTransparency * 100 + 0.5),
    min = 0,
    max = 100,
    increment = 5,
    callback = function(v)
        CONFIG.PadTransparency = v / 100
        if pad then pad.Transparency = CONFIG.PadTransparency end
    end,
})

controls.padDrop = floatSec:AddSlider({
    text = "Pad Drop",
    suffix = " studs",
    value = CONFIG.PadDrop,
    min = 0,
    max = 3,
    increment = 1,
    risky = false,
    callback = function(v)
        if padY then padY -= v - CONFIG.PadDrop end
        CONFIG.PadDrop = v
    end,
})

local coinsToggle = misc:AddToggle({
    enabled = false,
    text = "Auto Pickup",
    risky = false,
    callback = function(on) if setCoins then setCoins(on) end end,
})

controls.pickups = misc:AddList({
    text = "Pickup List",
    values = PICKUPS,
    multi = true,
    rows = 3,
    callback = function(selected)
        local set = {}
        for name, on in pairs(selected) do if on then set[name] = true end end
        CONFIG.CoinNames = set
    end,
})
controls.pickups:Set({ CoinPickup = true, BlueCoinPickup = true, HealthPickup = true })

misc:AddBind({
    text = "Pickup Key",
    bind = Enum.KeyCode.C,
    risky = false,
    keycallback = function()
        if not setCoins then return end
        local on = not coins
        setCoins(on)
        syncToggle(coinsToggle, on)
    end,
})

scriptCfg:AddButton({
    text = "Unload Script",
    risky = true,
    confirm = true,
    callback = function()
        local cleanup = getgenv().Hunter_Cleanup
        if cleanup then task.defer(cleanup) end
    end,
})

-- ---- esp options ----

for _, option in ipairs({
    { "Box2D", "2D Box" }, { "Box3D", "3D Box" }, { "Highlight", "Highlight (Chams)" },
    { "Tracers", "Tracers" }, { "Names", "Names" }, { "Health", "Health Text" },
    { "HealthBar", "Health Bar" }, { "Distance", "Distance" },
}) do
    local key = option[1]
    controls["esp_" .. key] = visuals:AddToggle({
        enabled = false,
        text = option[2],
        callback = function(on) CONFIG.Esp[key] = on end,
    })
end

-- scale turns the number on the slider into the number we store
local ESP_SLIDERS = {
    { key = "MaxDistance", text = "Max Distance", lo = 100, hi = 5000, step = 100, scale = 1, suffix = "m" },
    { key = "Thickness", text = "Line Thickness", lo = 1, hi = 5, step = 1, scale = 1 },
    { key = "TextSize", text = "Text Size", lo = 8, hi = 24, step = 1, scale = 1 },
    { key = "FillTransparency", text = "Chams Transparency", lo = 0, hi = 100, step = 5, scale = 0.01, suffix = "%" },
}
for _, o in ipairs(ESP_SLIDERS) do
    controls["esp_" .. o.key] = espCfg:AddSlider({
        text = o.text,
        suffix = o.suffix,
        value = math.floor(CONFIG.Esp[o.key] / o.scale + 0.5),
        min = o.lo,
        max = o.hi,
        increment = o.step,
        callback = function(v) CONFIG.Esp[o.key] = v * o.scale end,
    })
end

controls.esp_Color = espCfg:AddList({
    text = "ESP Color",
    values = ESP_COLOR_NAMES,
    rows = 7,
    callback = function(selected) CONFIG.Esp.Color = next(selected) or "Enemy Colors" end,
})
controls.esp_Color:Set({ [CONFIG.Esp.Color] = true })

-- ---- player tab ----

local function playerToggle(section, text, key)
    controls[key] = section:AddToggle({
        enabled = false,
        text = text,
        callback = function(on) CONFIG[key] = on end,
    })
end

local function playerSlider(section, text, key, lo, hi)
    controls[key] = section:AddSlider({
        text = text,
        value = CONFIG[key],
        min = lo,
        max = hi,
        increment = 1,
        callback = function(v) CONFIG[key] = v end,
    })
end

playerToggle(moveSec, "Custom WalkSpeed", "SpeedOn")
playerSlider(moveSec, "WalkSpeed", "WalkSpeed", 16, 200)
playerToggle(moveSec, "Custom JumpPower", "JumpOn")
playerSlider(moveSec, "JumpPower", "JumpPower", 50, 300)
playerToggle(moveSec, "Infinite Jump", "InfiniteJump")

-- ---- configs ----

local HttpService = game:GetService("HttpService")
local FOLDER = "TargetHunter"
local configName = "default"

local function say(msg) lib:SendNotification(msg, 3, Color3.fromRGB(86, 217, 255)) end

local function configPath()
    if not (writefile and readfile and isfile and makefolder and isfolder) then
        say("Your executor can't save files")
        return
    end
    if not isfolder(FOLDER) then makefolder(FOLDER) end
    return FOLDER .. "/" .. configName .. ".json"
end

local function saveConfig()
    local path = configPath()
    if not path then return end
    local ok = pcall(writefile, path, HttpService:JSONEncode({
        Active = CONFIG.Active, EspActive = CONFIG.EspActive, EspEnabled = CONFIG.EspEnabled, Esp = CONFIG.Esp,
        Height = CONFIG.Height, DriftLimit = CONFIG.DriftLimit,
        PadSize = CONFIG.PadSize, PadDrop = CONFIG.PadDrop, LiftSpeed = CONFIG.LiftSpeed,
        PadTransparency = CONFIG.PadTransparency,
        Float = floating == true, Coins = coins == true,
        Pickups = CONFIG.CoinNames,
        DodgeOn = CONFIG.DodgeOn, DodgeMargin = CONFIG.DodgeMargin,
        TelegraphOn = CONFIG.TelegraphOn, TelegraphMargin = CONFIG.TelegraphMargin,
        Priority = CONFIG.Priority, ReturnHome = CONFIG.ReturnHome,
        PriorityOrder = CONFIG.PriorityOrder,
        SpeedOn = CONFIG.SpeedOn, WalkSpeed = CONFIG.WalkSpeed,
        JumpOn = CONFIG.JumpOn, JumpPower = CONFIG.JumpPower, InfiniteJump = CONFIG.InfiniteJump,
    }))
    say(ok and ("Saved config: " .. configName) or "Couldn't write the config file")
end

local function loadConfig()
    local path = configPath()
    if not path then return end
    if not isfile(path) then return say("No config named " .. configName) end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data) ~= "table" then return say("Config file is damaged") end

    local function number(key, control, lo, hi)
        if type(data[key]) ~= "number" then return end
        local v = math.clamp(data[key], lo, hi)
        show(controls[control], control == "height" and tostring(v) or v)
        CONFIG[key] = v
    end
    number("Height", "height", 1, 1000000)
    number("DriftLimit", "drift", 1, 12)
    number("LiftSpeed", "liftSpeed", 5, 60)
    number("PadSize", "padSize", 4, 16)
    if pad then pad.Size = Vector3.new(CONFIG.PadSize, CONFIG.PadThickness, CONFIG.PadSize) end
    number("PadDrop", "padDrop", 0, 3)
    if type(data.PadTransparency) == "number" then
        local fade = math.clamp(data.PadTransparency, 0, 1)
        show(controls.padFade, math.floor(fade * 100 + 0.5))
        CONFIG.PadTransparency = fade
        if pad then pad.Transparency = fade end
    end
    padY = nil

    local hunted = {}
    for _, enemy in ipairs(ENEMIES) do
        hunted[enemy] = type(data.Active) == "table" and data.Active[enemy:lower()] == true
    end
    huntList:Set(hunted)

    local seen = {}
    for _, enemy in ipairs(ENEMIES) do
        seen[enemy] = type(data.EspActive) == "table" and data.EspActive[enemy:lower()] == true
    end
    espList:Set(seen)

    CONFIG.EspEnabled = data.EspEnabled == true
    show(espToggle, CONFIG.EspEnabled)
    if not CONFIG.EspEnabled then clearEsp() end

    local saved = type(data.Esp) == "table" and data.Esp or {}
    for _, key in ipairs({ "Box2D", "Box3D", "Highlight", "Tracers", "Names", "Health", "HealthBar", "Distance" }) do
        CONFIG.Esp[key] = saved[key] == true
        show(controls["esp_" .. key], CONFIG.Esp[key])
    end
    for _, o in ipairs(ESP_SLIDERS) do
        if type(saved[o.key]) == "number" then
            local v = math.clamp(math.floor(saved[o.key] / o.scale + 0.5), o.lo, o.hi)
            show(controls["esp_" .. o.key], v)
            CONFIG.Esp[o.key] = v * o.scale
        end
    end
    local color = ESP_COLORS[saved.Color] and saved.Color or "Enemy Colors"
    show(controls.esp_Color, { [color] = true })

    number("WalkSpeed", "WalkSpeed", 16, 200)
    number("JumpPower", "JumpPower", 50, 300)
    for _, key in ipairs({ "SpeedOn", "JumpOn", "InfiniteJump" }) do
        CONFIG[key] = data[key] == true
        show(controls[key], CONFIG[key])
    end

    if type(data.Pickups) == "table" then
        show(controls.pickups, data.Pickups)
    end

    if type(data.PriorityOrder) == "table" then
        local valid = { Boss = true, Protector = true, Other = true }
        local seen, order = {}, {}
        for _, name in ipairs(data.PriorityOrder) do
            if valid[name] and not seen[name] then
                seen[name] = true
                table.insert(order, name)
            end
        end
        for _, name in ipairs({ "Boss", "Protector", "Other" }) do
            if not seen[name] then table.insert(order, name) end
        end
        CONFIG.PriorityOrder = order
        controls.prioList:SetValues(table.clone(order))
        applyPriority()
    end
    CONFIG.Priority = data.Priority ~= false
    show(controls.priority, CONFIG.Priority)
    CONFIG.ReturnHome = data.ReturnHome ~= false
    show(controls.returnHome, CONFIG.ReturnHome)

    number("DodgeMargin", "dodgeMargin", 0, 6)
    CONFIG.DodgeOn = data.DodgeOn ~= false
    show(controls.dodge, CONFIG.DodgeOn)
    number("TelegraphMargin", "teleMargin", 1, 12)
    CONFIG.TelegraphOn = data.TelegraphOn ~= false
    show(controls.dodgeTele, CONFIG.TelegraphOn)

    setFloat(data.Float == true)
    show(floatToggle, data.Float == true)
    setCoins(data.Coins == true)
    show(coinsToggle, data.Coins == true)
    say("Loaded config: " .. configName)
end

local configList, nameBox
local AUTOLOAD = FOLDER .. "/autoload.txt" -- holds the name of the config to load on start

local function autoloadName()
    if isfile and readfile and isfile(AUTOLOAD) then return readfile(AUTOLOAD) end
end

-- text at the top of the Config section showing which config loads on start
-- (green = will load, red = the file no longer exists, grey = none)
local autoLabel = configSec:AddLabel({ text = "Autoload: none" })

local function showAutoload()
    if not (isfile and readfile) then
        return autoLabel:Set("Autoload: unavailable")
    end
    local name = autoloadName()
    if not name or name == "" then
        autoLabel:Set("Autoload: none")
    elseif isfile(FOLDER .. "/" .. name .. ".json") then
        autoLabel:Set("Autoload: " .. name, Color3.fromRGB(74, 222, 128))
    else
        autoLabel:Set("Autoload: " .. name .. " (missing)", Color3.fromRGB(248, 113, 113))
    end
end

local function deleteConfig()
    local path = configPath()
    if not path then return end
    if not (delfile and isfile(path)) then return say("No config to delete") end
    delfile(path)
    say("Deleted config: " .. configName)
    showAutoload() -- the autoload target may have just been deleted
end

-- press once to autoload the named config, press again to turn it off
local function toggleAutoload()
    local path = configPath()
    if not path then return end
    if autoloadName() == configName then
        writefile(AUTOLOAD, "")
        showAutoload()
        return say("Autoload off")
    end
    if not isfile(path) then return say("Save " .. configName .. " first") end
    writefile(AUTOLOAD, configName)
    showAutoload()
    say("Autoload on: " .. configName)
end

local function refreshConfigs()
    if not (listfiles and isfolder and configList) then return end
    local names = {}
    if isfolder(FOLDER) then
        for _, file in ipairs(listfiles(FOLDER)) do
            local name = file:match("([^/\\]+)%.json$")
            if name then table.insert(names, name) end
        end
    end
    table.sort(names)
    configList:SetValues(names)
end

nameBox = configSec:AddBox({
    text = "Config Name",
    input = configName,
    risky = false,
    callback = function(v)
        local name = tostring(v or ""):gsub("[^%w _%-]", "")
        if name == "" then name = configName end
        -- show the cleaned name; this re-enters with the clean value
        if name ~= v then return nameBox:Set(name) end
        configName = name
    end,
})

for _, b in ipairs({
    { "Save Config", function() saveConfig(); refreshConfigs() end },
    { "Load Config", loadConfig },
    { "Autoload", toggleAutoload },
    { "Delete Config", function() deleteConfig(); refreshConfigs() end },
    { "Refresh List", function() refreshConfigs(); showAutoload() end },
}) do
    configSec:AddButton({ text = b[1], confirm = b[1] == "Delete Config", callback = b[2] })
end

configList = configSec:AddList({
    text = "Config List",
    values = {},
    rows = 8,
    callback = function(selected)
        local name = next(selected)
        if name then nameBox:Set(name) end
    end,
})
pcall(refreshConfigs)
pcall(showAutoload) -- show what is set to autoload as soon as the menu opens

-- ============================ LOGIC ============================

local function normalize(s) return (s:lower():gsub("%s+", " ")) end

local byLower, longestFirst = {}, {}
for _, enemy in ipairs(ENEMIES) do
    byLower[enemy:lower()] = enemy
    table.insert(longestFirst, enemy:lower())
end
table.sort(longestFirst, function(a, b) return #a > #b end)

-- which enemy type an instance name is, if any (cached: scans ask this constantly)
local typeCache = {} -- name -> key, or false for "not an enemy"
local function typeOf(name)
    local cached = typeCache[name]
    if cached ~= nil then return cached or nil end
    local n = normalize(name)
    local found = byLower[n] and n or false
    if not found then
        for _, key in ipairs(longestFirst) do
            if n:find(key, 1, true) then found = key; break end
        end
    end
    typeCache[name] = found
    return found or nil
end

-- the type's key (lowercase) if it is selected in `set`
local function matchName(name, set)
    local key = typeOf(name)
    if key and (set or CONFIG.Active)[key] then return key end
end

local folderCache = {} -- avoids searching the whole workspace several times a second
local function findFolder(names)
    local hit = folderCache[names]
    if hit and os.clock() < hit.expires and hit.folder:IsDescendantOf(workspace) then
        return hit.folder
    end
    for _, n in ipairs(names) do
        local f = workspace:FindFirstChild(n) or workspace:FindFirstChild(n, true)
        if f then
            folderCache[names] = { folder = f, expires = os.clock() + 5 }
            return f
        end
    end
end
local function getFolder() return findFolder(CONFIG.FolderNames) end
local function getObjectFolder() return findFolder(CONFIG.ObjectFolderNames) end

local function getPos(o)
    if not o or not o.Parent then return end
    if o:IsA("BasePart") then return o.Position end
    local ok, p = pcall(function() return o:GetPivot().Position end)
    if ok and p then return p end
    local part = o:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position
end

local function getHum(o)
    if not o then return end
    if o:IsA("Humanoid") then return o end
    return o:FindFirstChildWhichIsA("Humanoid", true)
end

local function isAlive(o)
    if not o or not o.Parent then return false end
    local h = getHum(o)
    return h and h.Health > 0 or (not h)
end

local function scan(set)
    local folder = getFolder()
    if not folder then return {} end
    local out = {}
    for _, d in ipairs(folder:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and matchName(d.Name, set) then
            local skip, a = false, d.Parent
            while a and a ~= folder do
                if typeOf(a.Name) then skip = true; break end
                a = a.Parent
            end
            if not skip then table.insert(out, d) end
        end
    end
    return out
end

local function scanCoins()
    local folder = getObjectFolder()
    if not folder then return {} end
    local out = {}
    for item, untilTime in pairs(coinCooldown) do
        if untilTime < os.clock() then coinCooldown[item] = nil end
    end
    for _, d in ipairs(folder:GetDescendants()) do
        if CONFIG.CoinNames[d.Name] and (d:IsA("BasePart") or d:IsA("Model")) then
            if not coinCooldown[d] then table.insert(out, d) end
        end
    end
    return out
end

-- ---- esp drawing ----

local overlay = Instance.new("ScreenGui")
overlay.Name = "HunterESP"
overlay.ResetOnSpawn = false
overlay.IgnoreGuiInset = true -- same coordinates as WorldToViewportPoint
overlay.DisplayOrder = -1     -- under the menu
if not pcall(function() overlay.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) then
    overlay.Parent = Player:WaitForChild("PlayerGui")
end

local function newLine(parent)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.BorderSizePixel = 0
    f.Visible = false
    f.Parent = parent
    return f
end

local function drawLine(f, x1, y1, x2, y2, color, thickness)
    local dx, dy = x2 - x1, y2 - y1
    f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
    f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), thickness)
    f.Rotation = math.deg(math.atan2(dy, dx))
    f.BackgroundColor3 = color
    f.Visible = true
end

local function addEsp(obj)
    if esp[obj] then return end

    local root = Instance.new("Frame")
    root.BackgroundTransparency = 1
    root.Size = UDim2.fromScale(1, 1)
    root.Visible = false
    root.Parent = overlay

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.AnchorPoint = Vector2.new(0.5, 1)
    label.Font = Enum.Font.Code
    label.TextStrokeTransparency = 0
    label.Parent = root

    local d = { root = root, label = label, key = matchName(obj.Name, CONFIG.EspActive),
        box2d = {}, box3d = {}, tracer = newLine(root), barBack = newLine(root), bar = newLine(root) }
    for i = 1, 4 do d.box2d[i] = newLine(root) end
    for i = 1, 12 do d.box3d[i] = newLine(root) end

    d.hl = Instance.new("Highlight")
    d.hl.Enabled = false
    d.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    d.hl.Adornee = obj
    d.hl.Parent = obj

    esp[obj] = d
end

local function removeEsp(obj)
    local d = esp[obj]
    if not d then return end
    d.hl:Destroy()
    d.root:Destroy()
    esp[obj] = nil
end

function dropEsp(key)
    for obj, d in pairs(esp) do
        if d.key == key then removeEsp(obj) end
    end
end

function clearEsp()
    for obj in pairs(esp) do removeEsp(obj) end
end

local function espColor(key)
    return ESP_COLORS[CONFIG.Esp.Color] or CONFIG.Targets[key] or Color3.new(1, 1, 1)
end

-- the 8 corners of a box are numbered by which side of each axis they're on
local EDGES = {
    { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, -- along Z
    { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 }, -- along Y
    { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 }, -- along X
}

local function screenCorners(obj, camera)
    local cf, size
    if obj:IsA("BasePart") then
        cf, size = obj.CFrame, obj.Size
    else
        cf, size = obj:GetBoundingBox()
    end
    local points = {}
    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local corner = cf:PointToWorldSpace(Vector3.new(size.X * x, size.Y * y, size.Z * z) / 2)
                local p = camera:WorldToViewportPoint(corner)
                if p.Z <= 0 then return end -- behind the camera
                table.insert(points, p)
            end
        end
    end
    return points
end

local function drawEsp(obj, d, camera, origin)
    local o = CONFIG.Esp
    local pos = getPos(obj)
    local hum = getHum(obj)
    local dist = pos and (pos - origin).Magnitude

    if not dist or dist > o.MaxDistance or (hum and hum.Health <= 0) then
        d.root.Visible, d.hl.Enabled = false, false
        return
    end

    local color = espColor(d.key)
    d.hl.Enabled = o.Highlight
    d.hl.FillColor, d.hl.OutlineColor = color, color
    d.hl.FillTransparency = o.FillTransparency

    local points = screenCorners(obj, camera)
    d.root.Visible = points ~= nil
    if not points then return end

    local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(points) do
        left, right = math.min(left, p.X), math.max(right, p.X)
        top, bottom = math.min(top, p.Y), math.max(bottom, p.Y)
    end
    local t, mid = o.Thickness, (left + right) / 2

    if o.Box2D then
        drawLine(d.box2d[1], left, top, right, top, color, t)
        drawLine(d.box2d[2], left, bottom, right, bottom, color, t)
        drawLine(d.box2d[3], left, top, left, bottom, color, t)
        drawLine(d.box2d[4], right, top, right, bottom, color, t)
    else
        for _, line in ipairs(d.box2d) do line.Visible = false end
    end

    for i, edge in ipairs(EDGES) do
        if o.Box3D then
            local a, b = points[edge[1]], points[edge[2]]
            drawLine(d.box3d[i], a.X, a.Y, b.X, b.Y, color, t)
        else
            d.box3d[i].Visible = false
        end
    end

    if o.Tracers then
        local view = camera.ViewportSize
        drawLine(d.tracer, view.X / 2, view.Y, mid, bottom, color, t)
    else
        d.tracer.Visible = false
    end

    if o.HealthBar and hum and hum.MaxHealth > 0 then
        local ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        local x = left - 5
        drawLine(d.barBack, x, top, x, bottom, Color3.new(0, 0, 0), 4)
        drawLine(d.bar, x, bottom - (bottom - top) * ratio, x, bottom,
            Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(70, 255, 90), ratio), 2)
    else
        d.barBack.Visible, d.bar.Visible = false, false
    end

    local parts = {}
    if o.Names then table.insert(parts, obj.Name) end
    if o.Health and hum then table.insert(parts, math.floor(hum.Health) .. " hp") end
    if o.Distance then table.insert(parts, math.floor(dist) .. "m") end
    d.label.Visible = #parts > 0
    d.label.Text = table.concat(parts, "  ")
    d.label.TextSize = o.TextSize
    d.label.TextColor3 = color
    d.label.Position = UDim2.fromOffset(mid, top - 2)
    d.label.Size = UDim2.fromOffset(240, o.TextSize + 4)
end

-- ---- float pad ----

local function padGoal()
    local char = Player.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end
    if hum.Sit or hum:GetState() == Enum.HumanoidStateType.Seated then return end

    local groundY = hrp.Position.Y - (hum.HipHeight + hrp.Size.Y * 0.5)
    local flat = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
    if flat.Magnitude < 1e-3 then flat = Vector3.new(0, 0, -1) end

    local pos = Vector3.new(hrp.Position.X, groundY - CONFIG.PadThickness * 0.5, hrp.Position.Z)
    return CFrame.new(pos) * CFrame.lookAt(Vector3.zero, flat)
end

local function stepPad(dt)
    if not floating or not pad then return end

    -- hold E to rise, Q to sink (ignored while typing in a box)
    local dir = 0
    if not UIS:GetFocusedTextBox() then
        if UIS:IsKeyDown(Enum.KeyCode.E) then dir += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.Q) then dir -= 1 end
    end
    if dir ~= 0 and padY and padGoal() then
        local hrp = Player.Character.HumanoidRootPart
        local dy = dir * CONFIG.LiftSpeed * dt
        padY += dy
        -- carry you with the pad so you don't clip through or lag behind it
        hrp.CFrame += Vector3.new(0, dy, 0)
        hrp.AssemblyLinearVelocity *= Vector3.new(1, 0, 1)
    end

    local goal = padGoal()
    if not goal then return end

    -- hold one height; only move it if you drop below it or teleport far above it
    local y = goal.Position.Y
    if not padY or y < padY - 0.5 or y - padY > 15 then padY = y - CONFIG.PadDrop end
    goal += Vector3.new(0, padY - y, 0)

    local new = pad.CFrame:Lerp(goal, math.clamp(CONFIG.PadSmoothing * (dt * 60), 0, 1))
    pad.CFrame = new + Vector3.new(0, padY - new.Position.Y, 0)
end

function setFloat(on)
    if not running then return end
    on = on and true or false
    if on == (floating == true) then return end
    floating = on
    if on then
        if not pad then
            pad = Instance.new("Part")
            pad.Name = "FloatPad"
            pad.Size = Vector3.new(CONFIG.PadSize, CONFIG.PadThickness, CONFIG.PadSize)
            pad.Color = CONFIG.PadColor
            pad.Transparency = CONFIG.PadTransparency
            pad.Material = Enum.Material.Neon
            pad.Anchored, pad.CanCollide, pad.CanTouch = true, true, false
            pad.CastShadow, pad.Massless = false, true
            pad.TopSurface = Enum.SurfaceType.Smooth
            pad.BottomSurface = Enum.SurfaceType.Smooth
            pad.Parent = workspace
            padY = nil
            stepPad(1)
        end
        if not padConn then padConn = RunService.Heartbeat:Connect(stepPad) end
        lib:SendNotification("Float on", 2, Color3.fromRGB(86, 217, 255))
    else
        if padConn then padConn:Disconnect(); padConn = nil end
        if pad then pad:Destroy(); pad = nil end
        lib:SendNotification("Float off", 2, Color3.fromRGB(138, 147, 160))
    end
end

-- ---- dodge (highest priority: everything that teleports you asks this first) ----

local BODY_RADIUS = 2.5 -- roughly how far your body reaches from the root part
local SCAN_EVERY = 0.05 -- seconds between hazard scans
local dodgeParts, telegraphParts, hazardScan, dodgeNote = {}, {}, 0, 0
local returnAt = 0 -- earliest time to go back after a telegraph

local function refreshHazards()
    table.clear(dodgeParts)
    table.clear(telegraphParts)
    local folder = getObjectFolder()
    if not folder then return end
    for _, d in ipairs(folder:GetDescendants()) do
        if d:IsA("BasePart") then
            if CONFIG.DodgeNames[d.Name] then table.insert(dodgeParts, d) end
            if CONFIG.TelegraphNames[d.Name] then table.insert(telegraphParts, d) end
        end
    end
end

-- if `point` is inside the part (grown by `radius`), returns the shortest
-- world-space move that gets it back outside without pushing you down; nil when clear
local function exitOffset(part, point, radius)
    local cf = part.CFrame
    local l = cf:PointToObjectSpace(point)
    local half = part.Size / 2
    local px = half.X + radius - math.abs(l.X)
    local py = half.Y + radius - math.abs(l.Y)
    local pz = half.Z + radius - math.abs(l.Z)
    if px <= 0 or py <= 0 or pz <= 0 then return end

    local moves = {
        Vector3.new((l.X >= 0 and 1 or -1) * (px + 0.5), 0, 0),
        Vector3.new(0, (l.Y >= 0 and 1 or -1) * (py + 0.5), 0),
        Vector3.new(0, 0, (l.Z >= 0 and 1 or -1) * (pz + 0.5)),
    }
    local best
    for _, move in ipairs(moves) do
        local world = cf:VectorToWorldSpace(move)
        if world.Y > -0.5 and (not best or world.Magnitude < best.Magnitude) then best = world end
    end
    return best or cf:VectorToWorldSpace(moves[1])
end

-- true when `point` sits over or under the part, height ignored
local function overPart(part, point, radius)
    local l = part.CFrame:PointToObjectSpace(point)
    local half = part.Size / 2
    return math.abs(l.X) <= half.X + radius and math.abs(l.Z) <= half.Z + radius
end

-- nearest point clear of the part's footprint, straight out through the closest side
local function escapePoint(part, point, radius)
    local cf = part.CFrame
    local l = cf:PointToObjectSpace(point)
    local half = part.Size / 2
    local px = half.X + radius - math.abs(l.X)
    local pz = half.Z + radius - math.abs(l.Z)
    if px <= 0 or pz <= 0 then return end
    local out
    if px <= pz then
        out = Vector3.new((l.X >= 0 and 1 or -1) * (px + 0.5), 0, 0)
    else
        out = Vector3.new(0, 0, (l.Z >= 0 and 1 or -1) * (pz + 0.5))
    end
    return point + cf:VectorToWorldSpace(out)
end

-- what would hurt you at `point`: "telegraph", "laser" or nil
local function hazardAt(point)
    if CONFIG.TelegraphOn then
        local radius = BODY_RADIUS + CONFIG.TelegraphMargin
        for _, part in ipairs(telegraphParts) do
            if part.Parent and overPart(part, point, radius) then return "telegraph" end
        end
    end
    if CONFIG.DodgeOn then
        local radius = BODY_RADIUS + CONFIG.DodgeMargin
        for _, part in ipairs(dodgeParts) do
            if part.Parent and exitOffset(part, point, radius) then return "laser" end
        end
    end
end

-- `from` itself if it's safe, otherwise the closest safe point that can be found
local function safeSpot(from)
    if not hazardAt(from) then return from end

    -- first walk out of whatever is overlapping
    local point = from
    for _ = 1, 8 do
        if CONFIG.TelegraphOn then
            for _, part in ipairs(telegraphParts) do
                if part.Parent then
                    point = escapePoint(part, point, BODY_RADIUS + CONFIG.TelegraphMargin) or point
                end
            end
        end
        if CONFIG.DodgeOn then
            for _, part in ipairs(dodgeParts) do
                local move = part.Parent and exitOffset(part, point, BODY_RADIUS + CONFIG.DodgeMargin)
                if move then point += move end
            end
        end
        if not hazardAt(point) then return point end
    end

    -- boxed in by overlapping hazards: search outwards in rings
    for ring = 8, 64, 8 do
        for step = 0, 15 do
            local angle = step * math.pi / 8
            local candidate = from + Vector3.new(math.cos(angle) * ring, 0, math.sin(angle) * ring)
            if not hazardAt(candidate) then return candidate end
        end
    end
    return point -- nowhere is clear; best effort
end

local function safeCFrame(cf)
    return cf + (safeSpot(cf.Position) - cf.Position)
end

-- true while a dodge is in progress; hunting and pickup stand still
local function dodging()
    return teleBusy or os.clock() < dodgeUntil
end

local function settle(hrp, height)
    hrp.AssemblyLinearVelocity = Vector3.zero
    padY = height
    stepPad(1)
end

local function stepSafety()
    if not running then return end
    local now = os.clock()
    if now - hazardScan >= SCAN_EVERY then
        hazardScan = now
        refreshHazards()
    end

    local char = Player.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if teleHome and teleHome.char ~= char then teleHome, teleBusy = nil, false end -- respawned
    if not hrp or not hum or hum.Health <= 0 then return end

    local kind = hazardAt(hrp.Position)
    if kind then
        local goal = safeSpot(hrp.Position)
        if (goal - hrp.Position).Magnitude < 0.1 then return end
        -- only telegraphs bring you back; checked again on every new hazard
        if kind == "telegraph" and not teleHome then
            teleHome = { cf = char:GetPivot(), char = char }
        end
        if teleHome then
            teleBusy = true
            returnAt = now + CONFIG.TelegraphReturn
        end
        dodgeUntil = math.max(dodgeUntil, now + CONFIG.DodgeHold)
        char:PivotTo(char:GetPivot() + (goal - hrp.Position))
        settle(hrp)
        if now - dodgeNote > 1 then
            dodgeNote = now
            lib:SendNotification("Dodged " .. kind, 1.5, Color3.fromRGB(248, 113, 113))
        end
    elseif teleHome and now >= returnAt then
        if not hazardAt(teleHome.cf.Position) then
            local trip = teleHome
            teleHome, teleBusy = nil, false
            dodgeUntil = math.max(dodgeUntil, now + 0.2)
            char:PivotTo(trip.cf)
            settle(hrp, trip.padY)
        elseif hunting and now > returnAt + 5 then
            teleHome, teleBusy = nil, false -- spot stays marked: let hunting pick another
        end
    end
end

local dodgeConn = RunService.Heartbeat:Connect(stepSafety)

-- ---- hunt ----

-- every enemy is a Boss, a Protector or Other (a boss that is also a protector counts as a boss);
-- CONFIG.PriorityOrder decides which category is hunted first
local BOSS_SET, PROTECTOR_SET = {}, {}
for _, name in ipairs(BOSSES) do BOSS_SET[name:lower()] = true end
for _, name in ipairs(PROTECTORS) do PROTECTOR_SET[name:lower()] = true end

local RANK = {} -- category -> position in CONFIG.PriorityOrder (1 = first)

function applyPriority()
    table.clear(RANK)
    for i, name in ipairs(CONFIG.PriorityOrder) do RANK[name] = i end
end
applyPriority()

local function tierOf(obj)
    local key = typeOf(obj.Name)
    local category = (key and BOSS_SET[key] and "Boss")
        or (key and PROTECTOR_SET[key] and "Protector")
        or "Other"
    return RANK[category] or 3
end

-- best living target: lowest tier first (when Priority is on), nearest within that tier
local function pickTarget(origin)
    local target, bestTier, bestDist = nil, math.huge, math.huge
    for _, e in ipairs(scan()) do
        local p = getPos(e)
        if p and isAlive(e) and (skipUntil[e] or 0) < os.clock() then
            local tier = CONFIG.Priority and tierOf(e) or 1
            local d = (p - origin).Magnitude
            if tier < bestTier or (tier == bestTier and d < bestDist) then
                target, bestTier, bestDist = e, tier, d
            end
        end
    end
    return target, bestTier
end

local huntHome, huntHomeChar, huntHomePadY -- where you were when hunting started

local function returnFromHunt()
    if not huntHome then return end
    local char = Player.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    -- skip if you respawned or the script was unloaded meanwhile
    if CONFIG.ReturnHome and running and hrp and char == huntHomeChar then
        char:PivotTo(safeCFrame(huntHome))
        hrp.AssemblyLinearVelocity = Vector3.zero
        padY = huntHomePadY
        stepPad(1)
    end
    huntHome, huntHomeChar, huntHomePadY = nil, nil, nil
end

-- where the enemy's body actually is (root part), not just the model pivot
local function aimPos(t)
    if t:IsA("BasePart") then return t.Position end
    local root = t:FindFirstChild("HumanoidRootPart") or t.PrimaryPart
    return root and root.Position or getPos(t)
end

local function hoverPoint(t)
    local p = aimPos(t)
    return p and p + Vector3.new(0, CONFIG.Height, 0)
end

local function teleportAbove(t)
    local char = Player.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local goal = hoverPoint(t)
    if not hrp or not goal then return end
    char:PivotTo(CFrame.new(safeSpot(goal)) * (hrp.CFrame - hrp.Position))
    hrp.AssemblyLinearVelocity = Vector3.zero
    padY = nil
    stepPad(1)
end

-- runs every frame: cancels falling and re-teleports if you drift too far
local function hoverStep()
    local t = current
    if not hunting or not running or not t or coinBusy or dodging() then return end
    if not isAlive(t) then return end
    local char = Player.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    local goal = hoverPoint(t)
    if not hrp or not goal then return end
    if (hrp.Position - safeSpot(goal)).Magnitude > CONFIG.DriftLimit then
        teleportAbove(t)
    else
        local v = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end
end
local hoverConn = RunService.Heartbeat:Connect(hoverStep)

function hunt()
    if hunting or not running then return end
    hunting = true
    huntGen += 1
    local gen = huntGen
    local function active() return hunting and gen == huntGen end
    table.clear(skipUntil)
    do
        local char = Player.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        -- mid pickup / dodge, "home" is where that trip started, not where you are now
        local trip = coinHome or teleHome
        if trip and trip.char == char then
            huntHome, huntHomeChar, huntHomePadY = trip.cf, char, trip.padY
        elseif hrp then
            huntHome, huntHomeChar, huntHomePadY = hrp.CFrame, char, padY
        end
    end
    lib:SendNotification("Hunting started", 3, Color3.fromRGB(74, 222, 128))

    task.spawn(function()
        while active() do
            local char = Player.Character
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
            local origin = hrp and hrp.Position or Vector3.zero

            -- highest-priority living enemy that hasn't recently timed out
            local target, myTier = pickTarget(origin)

            if target then
                current = target
                local t0 = os.clock()
                local nextCheck = 0
                -- matchName returns nil once this enemy type is toggled off
                -- (hoverStep keeps you above `current` every frame)
                while active() and isAlive(target) and matchName(target.Name) do
                    if os.clock() - t0 >= CONFIG.PerEnemyTimeout then
                        skipUntil[target] = os.clock() + CONFIG.PerEnemyTimeout
                        break
                    end
                    -- check once a second whether a higher-priority enemy has shown up
                    if CONFIG.Priority and os.clock() >= nextCheck then
                        nextCheck = os.clock() + 1
                        local h = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                        local better, tier = pickTarget(h and h.Position or Vector3.zero)
                        if better and better ~= target and tier < myTier then break end
                    end
                    task.wait(CONFIG.Tick)
                end
                if gen == huntGen then current = nil end
            else
                task.wait(0.4)
            end
        end
    end)
end

function stopHunt()
    if not hunting then return end
    hunting = false
    current = nil
    -- if a pickup / dodge trip is still out, send that one home instead,
    -- otherwise it would drag you back to the enemy afterwards
    local trip = coinHome or teleHome
    if trip and CONFIG.ReturnHome and huntHome and trip.char == huntHomeChar then
        trip.cf, trip.padY = huntHome, huntHomePadY
        huntHome, huntHomeChar, huntHomePadY = nil, nil, nil
    else
        returnFromHunt()
    end
    lib:SendNotification("Hunting stopped", 3, Color3.fromRGB(248, 113, 113))
end

-- ---- pickups ----

local function coinLoop(gen)
    local function returnHome()
        local trip = coinHome
        if not trip then return end
        local char = Player.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        -- skip if you respawned or the script was unloaded meanwhile
        if running and hrp and char == trip.char then
            char:PivotTo(safeCFrame(trip.cf))
            hrp.AssemblyLinearVelocity = Vector3.zero
            padY = trip.padY
            stepPad(1)
        end
        coinHome = nil
    end

    while coins and gen == coinGen do
        if dodging() then -- dodging comes first
            task.wait(0.05)
            continue
        end
        local list = {} -- pickups that aren't sitting in a hazard
        for _, item in ipairs(scanCoins()) do
            local p = getPos(item)
            if p and not hazardAt(p + Vector3.new(0, 2, 0)) then table.insert(list, item) end
        end
        local char = Player.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")

        if #list > 0 and hrp then
            local origin = hrp.Position
            local coin, best = list[1], math.huge
            for _, item in ipairs(list) do
                local p = getPos(item)
                local d = p and (p - origin).Magnitude
                if d and d < best then coin, best = item, d end
            end

            coinBusy = true
            if not coinHome or coinHome.char ~= char then coinHome = { cf = hrp.CFrame, char = char, padY = padY } end
            local pos = getPos(coin)
            if pos then
                char:PivotTo(CFrame.new(pos + Vector3.new(0, 2, 0)) * (hrp.CFrame - hrp.Position))
                local t0 = os.clock()
                while coins and not dodging() and coin.Parent and (os.clock() - t0) < 1.5 do task.wait(0.05) end
                if coins and not dodging() and coin.Parent then
                    local p2 = getPos(coin)
                    if p2 and not hazardAt(p2 + Vector3.new(0, 2, 0)) then char:PivotTo(CFrame.new(p2 + Vector3.new(0, 2, 0)) * (hrp.CFrame - hrp.Position)) end
                    task.wait(0.12)
                end
            end
            if not dodging() then -- interrupted pickups are retried straight away
                coinCooldown[coin] = os.clock() + CONFIG.CoinRetry
            end
            -- coinBusy stays on so hunting waits until you're back
            task.wait(CONFIG.CoinTick)
        else
            returnHome()
            coinBusy = false
            task.wait(0.3)
        end
    end
    returnHome()
    if gen == coinGen then
        coinBusy = false
        table.clear(coinCooldown)
    end
end

function setCoins(on)
    if coins == on or not running then return end
    coins = on
    if on then
        coinGen += 1
        task.spawn(coinLoop, coinGen)
        lib:SendNotification("Pickup on", 2, Color3.fromRGB(240, 200, 90))
    else
        lib:SendNotification("Pickup off", 2, Color3.fromRGB(138, 147, 160))
    end
end

-- ---- esp loop ----

-- find new enemies a few times a second...
task.spawn(function()
    while running do
        if CONFIG.EspEnabled then
            for _, o in ipairs(scan(CONFIG.EspActive)) do
                if not esp[o] then addEsp(o) end
            end
            for o in pairs(esp) do
                if not o.Parent then removeEsp(o) end
            end
        end
        task.wait(0.3)
    end
end)

-- ...and redraw them every frame so boxes stick to them
local espConn = RunService.RenderStepped:Connect(function()
    local camera = workspace.CurrentCamera
    if not CONFIG.EspEnabled or not camera then return end
    local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    local origin = hrp and hrp.Position or camera.CFrame.Position
    for obj, d in pairs(esp) do
        if obj.Parent then drawEsp(obj, d, camera, origin) else removeEsp(obj) end
    end
end)

-- ---- player ----

-- the game's own values, remembered per character so they can be put back
local originals = setmetatable({}, { __mode = "k" })

local function applyPlayer()
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local o = originals[hum] or {}
    originals[hum] = o

    if CONFIG.SpeedOn then
        o.speed = o.speed or hum.WalkSpeed
        hum.WalkSpeed = CONFIG.WalkSpeed -- set every frame in case the game resets it
    elseif o.speed then
        hum.WalkSpeed, o.speed = o.speed, nil
    end

    if CONFIG.JumpOn then
        o.jump = o.jump or { hum.UseJumpPower, hum.JumpPower }
        hum.UseJumpPower = true
        hum.JumpPower = CONFIG.JumpPower
    elseif o.jump then
        hum.JumpPower, hum.UseJumpPower, o.jump = o.jump[2], o.jump[1], nil
    end
end

local playerConn = RunService.Heartbeat:Connect(applyPlayer)
local jumpConn = UIS.JumpRequest:Connect(function()
    if not CONFIG.InfiniteJump then return end
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

local function stopPlayerMods()
    CONFIG.SpeedOn, CONFIG.JumpOn, CONFIG.InfiniteJump = false, false, false
    applyPlayer()
end

-- ---- extra keys ----

local inputConn = UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F then
        setFloat(not floating)
        syncToggle(floatToggle, floating)
    elseif i.KeyCode == Enum.KeyCode.X then
        stopHunt()
        setFloat(false)
        setCoins(false)
        clearEsp()
        syncToggle(floatToggle, false)
        syncToggle(coinsToggle, false)
        CONFIG.EspEnabled = false
        syncToggle(espToggle, false)
        syncToggle(huntToggle, false)
        -- dodging stays on: X stops the automation, not your protection
        stopPlayerMods()
        for _, key in ipairs({ "SpeedOn", "JumpOn", "InfiniteJump" }) do show(controls[key], false) end
    end
end)

getgenv().Hunter_Cleanup = function()
    coinHome, teleHome = nil, nil
    pcall(stopHunt)
    running, hunting, coins, floating = false, false, false, false
    current = nil
    if padConn then padConn:Disconnect(); padConn = nil end
    if pad then pad:Destroy(); pad = nil end
    clearEsp()
    inputConn:Disconnect()
    espConn:Disconnect()
    overlay:Destroy()
    playerConn:Disconnect()
    jumpConn:Disconnect()
    dodgeConn:Disconnect()
    hoverConn:Disconnect()
    teleBusy = false
    table.clear(telegraphParts)
    CONFIG.DodgeOn = false
    CONFIG.TelegraphOn = false
    stopPlayerMods()

    lib:Unload()
    getgenv().Hunter_Cleanup = nil
end

-- run the autoload last, once every feature exists
pcall(function()
    local name = autoloadName()
    if name and name ~= "" and isfile(FOLDER .. "/" .. name .. ".json") then
        nameBox:Set(name)
        loadConfig()
    end
end)

lib:SendNotification("Target Hunter loaded", 4, Color3.fromRGB(86, 217, 255))
