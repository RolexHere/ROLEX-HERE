--=====================================================================
--  DEMON ARENA · SATIN ALMA MENÜSÜ v2 (Delta Executor)
--  Terminal takibi: F9 konsolu, tüm satırlar [DA] etiketli
--=====================================================================

local Players            = game:GetService("Players")
local UserInputService   = game:GetService("UserInputService")
local StarterGui         = game:GetService("StarterGui")
local TweenService       = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")

local LP = Players.LocalPlayer

getgenv().DA_Ayar = getgenv().DA_Ayar or {
    RemoteYolu          = "",
    EkstraEsyalar       = {},
    RobuxEkraniniYakala = true,
}
local AYAR = getgenv().DA_Ayar

local COL = {
    bg      = Color3.fromRGB(17, 18, 24),
    panel   = Color3.fromRGB(27, 29, 38),
    panel2  = Color3.fromRGB(38, 41, 54),
    accent  = Color3.fromRGB(255, 59, 48),
    accent2 = Color3.fromRGB(255, 128, 64),
    text    = Color3.fromRGB(235, 235, 242),
    muted   = Color3.fromRGB(140, 142, 165),
    green   = Color3.fromRGB(64, 214, 128),
    yellow  = Color3.fromRGB(255, 200, 70),
    red     = Color3.fromRGB(255, 80, 80),
    darkred = Color3.fromRGB(88, 34, 30),
}

local function make(cls, props, children)
    local inst = Instance.new(cls)
    for k, v in pairs(props) do
        if k ~= "Parent" then inst[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if props.Parent then inst.Parent = props.Parent end
    return inst
end

local function corner(parent, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

local function stroke(parent, color, thickness)
    return make("UIStroke", { Color = color or COL.panel2, Thickness = thickness or 1, Parent = parent })
end

local function tw(obj, time, style, dir, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

--=====================================================================
--  GUI İSKELET
--=====================================================================
local guiParent
do
    local ok, hui = pcall(gethui)
    guiParent = (ok and hui) or game:GetService("CoreGui")
end

local gui = make("ScreenGui", {
    Name = "DemonArenaMenu",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
if not pcall(function() gui.Parent = guiParent end) then
    gui.Parent = LP:WaitForChild("PlayerGui")
end

local main = make("Frame", {
    Name = "Ana",
    Size = UDim2.fromOffset(620, 480),
    Position = UDim2.new(0.5, -310, 0.5, -240),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    Parent = gui,
})
corner(main, 14)
stroke(main, COL.panel2, 1)
local uiscale = make("UIScale", { Scale = 0.94, Parent = main })
tw(uiscale, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })

--=====================================================================
--  BAŞLIK
--=====================================================================
local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
    Parent = main,
})
corner(header, 12)

local headerStripe = make("Frame", {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.fromOffset(4, 22),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Parent = header,
})
corner(headerStripe, 2)

make("TextLabel", {
    Position = UDim2.fromOffset(26, 5),
    Size = UDim2.new(1, -80, 0, 20),
    BackgroundTransparency = 1,
    Text = "DEMON ARENA · SATIN ALMA MENÜSÜ",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    Parent = header,
})

make("TextLabel", {
    Position = UDim2.fromOffset(26, 23),
    Size = UDim2.new(1, -80, 0, 16),
    BackgroundTransparency = 1,
    Text = "remote tetikleyici · terminal izlemeli",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.muted,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    Parent = header,
})

local closeBtn = make("TextButton", {
    Position = UDim2.new(1, -40, 0, 9),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "X",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Parent = header,
})
corner(closeBtn, 7)
closeBtn.MouseButton1Click:Connect(function()
    tw(main, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundTransparency = 1 })
    tw(uiscale, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.94 })
    task.delay(0.12, function()
        main.Visible = false
        main.BackgroundTransparency = 0
        uiscale.Scale = 1
    end)
end)

-- sürükleme
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                  startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

--=====================================================================
--  SOL PANEL: EŞYA LİSTESİ
--=====================================================================
local left = make("Frame", {
    Position = UDim2.fromOffset(10, 56),
    Size = UDim2.new(0, 280, 1, -66),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
    Parent = main,
})
corner(left, 10)

local searchBox = make("TextBox", {
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.new(1, -16, 0, 28),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "",
    PlaceholderText = "eşya ara...",
    PlaceholderColor3 = COL.muted,
    TextColor3 = COL.text,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false,
    Parent = left,
})
corner(searchBox, 6)

local itemScroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 42),
    Size = UDim2.new(1, -16, 1, -86),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COL.accent,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = left,
})
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = itemScroll })
make("UIPadding", { PaddingBottom = UDim.new(0, 6), Parent = itemScroll })

local addBox = make("TextBox", {
    Position = UDim2.new(0, 8, 1, -38),
    Size = UDim2.new(1, -46, 0, 28),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "",
    PlaceholderText = "eşya adı ekle...",
    PlaceholderColor3 = COL.muted,
    TextColor3 = COL.text,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    Parent = left,
})
corner(addBox, 6)

local addBtn = make("TextButton", {
    Position = UDim2.new(1, -36, 1, -38),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Text = "+",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Parent = left,
})
corner(addBtn, 6)

--=====================================================================
--  SAĞ PANEL
--=====================================================================
local right = make("Frame", {
    Position = UDim2.new(0, 300, 0, 56),
    Size = UDim2.new(1, -310, 1, -66),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
    Parent = main,
})
corner(right, 10)

make("TextLabel", {
    Position = UDim2.fromOffset(10, 5),
    Size = UDim2.new(1, -20, 0, 14),
    BackgroundTransparency = 1,
    Text = "REMOTE SEÇ (satın alma olayları)",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.muted,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    Parent = right,
})

local remoteScroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 22),
    Size = UDim2.new(1, -16, 0, 64),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COL.accent,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = right,
})
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = remoteScroll })

local remoteBox = make("TextBox", {
    Position = UDim2.fromOffset(8, 90),
    Size = UDim2.new(1, -40, 0, 24),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "",
    PlaceholderText = "remote yolu: ReplicatedStorage.Remotes.BuyItem",
    PlaceholderColor3 = COL.muted,
    TextColor3 = COL.text,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    ClearTextOnFocus = false,
    Parent = right,
})
corner(remoteBox, 6)

local remoteAddBtn = make("TextButton", {
    Position = UDim2.new(1, -30, 0, 90),
    Size = UDim2.fromOffset(24, 24),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Text = "+",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    Parent = right,
})
corner(remoteAddBtn, 6)

-- SATIN ALMA EKRANI KARTI
local buyCard = make("Frame", {
    Position = UDim2.fromOffset(8, 120),
    Size = UDim2.new(1, -16, 0, 96),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    Parent = right,
})
corner(buyCard, 8)
stroke(buyCard, COL.panel2, 1)

make("TextLabel", {
    Position = UDim2.fromOffset(10, 6),
    Size = UDim2.new(1, -100, 0, 12),
    BackgroundTransparency = 1,
    Text = "SATIN ALMA EKRANI",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.accent,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    Parent = buyCard,
})

local cardStatus = make("TextLabel", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 6),
    Size = UDim2.fromOffset(82, 16),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "BEKLİYOR",
    TextColor3 = COL.muted,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    Parent = buyCard,
})
corner(cardStatus, 4)

local cardItem = make("TextLabel", {
    Position = UDim2.fromOffset(10, 20),
    Size = UDim2.new(1, -20, 0, 18),
    BackgroundTransparency = 1,
    Text = "(eşya seçilmedi)",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    Parent = buyCard,
})

local cardRemote = make("TextLabel", {
    Position = UDim2.fromOffset(10, 40),
    Size = UDim2.new(1, -20, 0, 12),
    BackgroundTransparency = 1,
    Text = "remote: -",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextColor3 = COL.muted,
    Font = Enum.Font.Code,
    TextSize = 9,
    Parent = buyCard,
})

local cardPayload = make("TextLabel", {
    Position = UDim2.fromOffset(10, 52),
    Size = UDim2.new(1, -20, 0, 12),
    BackgroundTransparency = 1,
    Text = "payload: -",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextColor3 = COL.accent2,
    Font = Enum.Font.Code,
    TextSize = 9,
    Parent = buyCard,
})

local cardReply = make("TextLabel", {
    Position = UDim2.fromOffset(10, 66),
    Size = UDim2.new(1, -20, 0, 12),
    BackgroundTransparency = 1,
    Text = "cevap: -",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextColor3 = COL.text,
    Font = Enum.Font.Code,
    TextSize = 9,
    Parent = buyCard,
})

local cardBarBg = make("Frame", {
    Position = UDim2.new(0, 10, 1, -10),
    Size = UDim2.new(1, -20, 0, 4),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Parent = buyCard,
})
corner(cardBarBg, 2)

local cardBar = make("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Parent = cardBarBg,
})
corner(cardBar, 2)

-- LOG
make("TextLabel", {
    Position = UDim2.fromOffset(10, 222),
    Size = UDim2.new(1, -20, 0, 12),
    BackgroundTransparency = 1,
    Text = "LOG  (F9 konsolu ile aynı)",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.muted,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    Parent = right,
})

local logScroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 238),
    Size = UDim2.new(1, -16, 0, 138),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COL.accent,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = right,
})
corner(logScroll, 6)
make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = logScroll })
make("UIPadding", {
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 4),
    Parent = logScroll,
})

local footer = make("Frame", {
    Position = UDim2.new(0, 8, 1, -34),
    Size = UDim2.new(1, -16, 0, 28),
    BackgroundTransparency = 1,
    Parent = right,
})

local selLabel = make("TextLabel", {
    Size = UDim2.new(1, -136, 1, 0),
    BackgroundTransparency = 1,
    Text = "Seçili: (yok)",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextColor3 = COL.yellow,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Parent = footer,
})

local trigMain = make("TextButton", {
    Position = UDim2.new(1, -130, 0, 0),
    Size = UDim2.fromOffset(130, 28),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Text = "SATIN AL",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Parent = footer,
})
corner(trigMain, 7)

-- TOAST HOLDER
local toastHolder = make("Frame", {
    Name = "Toasts",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 12),
    Size = UDim2.fromOffset(288, 260),
    BackgroundTransparency = 1,
    Parent = gui,
    ZIndex = 60,
})
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = toastHolder })

-- AÇ/KAPAT BUTONU
local toggleBtn = make("TextButton", {
    Size = UDim2.fromOffset(46, 46),
    Position = UDim2.new(1, -58, 0.5, -23),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Text = "DA",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    Parent = gui,
    ZIndex = 70,
})
corner(toggleBtn, 23)
stroke(toggleBtn, COL.accent2, 2)
toggleBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

--=====================================================================
--  DURUM
--=====================================================================
local State = {
    items = {},
    remotes = {},
    selectedItem = nil,
    selectedRemote = "AUTO",
    busy = false,
}

local replyLast = setmetatable({}, { __mode = "k" })
local lastReplyAt = {}
local watchedRemotes = {}

--=====================================================================
--  TERMİNAL + EKRAN LOG
--=====================================================================
local logOrder = 0
local LOG_MAX = 150

local function screenLog(msg, color)
    logOrder = logOrder + 1
    make("TextLabel", {
        Size = UDim2.new(1, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = os.date("%H:%M:%S") .. "  " .. msg,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Font = Enum.Font.Code,
        TextSize = 10,
        TextColor3 = color or COL.text,
        LayoutOrder = logOrder,
        Parent = logScroll,
    })
    local lines = {}
    for _, c in ipairs(logScroll:GetChildren()) do
        if c:IsA("TextLabel") then lines[#lines + 1] = c end
    end
    if #lines > LOG_MAX then
        table.sort(lines, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        for i = 1, (#lines - LOG_MAX) do lines[i]:Destroy() end
    end
    task.defer(function()
        pcall(function()
            logScroll.CanvasPosition = Vector2.new(0, logScroll.AbsoluteCanvasSize.Y)
        end)
    end)
end

local TERM_RENK = {
    OK    = COL.green,
    FAIL  = COL.yellow,
    ERR   = COL.red,
    RECV  = COL.accent2,
    ROBUX = COL.yellow,
    START = COL.accent,
    SCAN  = COL.muted,
    INFO  = COL.muted,
    SEND  = COL.text,
}

local function term(kind, msg)
    print("[DA][" .. kind .. "] " .. msg)
    if kind == "FAIL" or kind == "ERR" then
        warn("[DA][" .. kind .. "] " .. msg)
    end
    screenLog(kind .. " · " .. msg, TERM_RENK[kind])
end

--=====================================================================
--  TOAST
--=====================================================================
local CanvasGroupOK = pcall(function() Instance.new("CanvasGroup") end)
local toastSeq = 0

local function toast(title, body, kind)
    toastSeq = toastSeq + 1
    local c
    if kind == "ok" then c = COL.green
    elseif kind == "fail" then c = COL.accent
    elseif kind == "warn" then c = COL.yellow
    else c = COL.accent2 end

    local holder
    if CanvasGroupOK then
        holder = Instance.new("CanvasGroup")
        holder.GroupTransparency = 1
    else
        holder = Instance.new("Frame")
    end
    holder.Size = UDim2.new(1, 0, 0, 52)
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.LayoutOrder = -toastSeq
    holder.Parent = toastHolder

    local bg = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = COL.panel,
        BorderSizePixel = 0,
        Parent = holder,
    })
    corner(bg, 8)
    stroke(bg, c, 1)

    make("Frame", {
        Size = UDim2.new(0, 5, 1, 0),
        BackgroundColor3 = c,
        BorderSizePixel = 0,
        Parent = bg,
    })

    make("TextLabel", {
        Position = UDim2.fromOffset(16, 7),
        Size = UDim2.new(1, -24, 0, 16),
        BackgroundTransparency = 1,
        Text = title,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = c,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        Parent = bg,
    })

    make("TextLabel", {
        Position = UDim2.fromOffset(16, 25),
        Size = UDim2.new(1, -24, 0, 20),
        BackgroundTransparency = 1,
        Text = body,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextColor3 = COL.text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Parent = bg,
    })

    if CanvasGroupOK then
        tw(holder, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { GroupTransparency = 0 })
        task.delay(3.4, function()
            if holder.Parent then
                local t = tw(holder, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
                t.Completed:Connect(function()
                    holder:Destroy()
                end)
            end
        end)
    else
        task.delay(3.6, function()
            if holder.Parent then holder:Destroy() end
        end)
    end
end

--=====================================================================
--  SATIN ALMA KARTI
--=====================================================================
local STATUS_RENK = {
    ["BEKLİYOR"]     = COL.muted,
    ["GÖNDERİLİYOR"] = COL.yellow,
    ["BAŞARILI"]     = COL.green,
    ["BAŞARISIZ"]    = COL.red,
    ["GÖNDERİLDİ"]   = COL.accent2,
}

local function setCard(status, replyText)
    cardStatus.Text = status
    cardStatus.TextColor3 = STATUS_RENK[status] or COL.text
    if replyText ~= nil then
        cardReply.Text = replyText
    end
end

local function cardProgress(pct)
    local p = math.clamp(pct or 0, 0, 1)
    tw(cardBar, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
        Size = UDim2.new(p, 0, 1, 0),
    })
end

--=====================================================================
--  YARDIMCI: YOL ÇÖZÜMLEME / INVOKE TIMEOUT
--=====================================================================
local function resolvePath(path)
    local cur = game
    for seg in string.gmatch(path, "[^%.]+") do
        local nxt = cur:FindFirstChild(seg)
        if not nxt then return nil end
        cur = nxt
    end
    return cur
end

local function invokeTimeout(rf, seconds, ...)
    local args = table.pack(...)
    local done, ok, result = false, false, nil
    task.spawn(function()
        ok, result = pcall(rf.InvokeServer, rf, table.unpack(args, 1, args.n))
        done = true
    end)
    local t0 = os.clock()
    while not done and (os.clock() - t0) < seconds do
        task.wait()
    end
    if done then return ok, result end
    return false, "zaman aşımı"
end

--=====================================================================
--  SUNUCU CEVABI DİNLEYİCİ
--=====================================================================
local function watchRemote(r)
    if watchedRemotes[r] then return end
    watchedRemotes[r] = true
    if r:IsA("RemoteEvent") then
        r.OnClientEvent:Connect(function(...)
            local args = table.pack(...)
            local parts = {}
            for i = 1, args.n do
                parts[i] = tostring(args[i])
            end
            local txt = table.concat(parts, ", ")
            replyLast[r] = txt

            local now = os.clock()
            if not lastReplyAt[r] or now - lastReplyAt[r] > 0.4 then
                lastReplyAt[r] = now
                term("RECV", "[Event] " .. r.Name .. " -> " .. txt)
            end
        end)
    end
end

--=====================================================================
--  SONUÇ YORUMLAMA
--=====================================================================
local OK_KELIMELER = {
    "success", "purchased", "bought", "done", "ok", "true", "granted",
    "added", "equipped", "gifted", "satın", "satinal", "başarı",
}
local FAIL_KELIMELER = {
    "false", "not enough", "yetersiz", "error", "invalid", "denied",
    "fail", "cooldown", "already", "owned", "locked", "bad request",
    "no money", "para", "bekle", "try again",
}

local function judge(response)
    if response == nil then
        return "none", "-"
    end
    local tp = typeof(response)
    if tp == "boolean" then
        return response and "ok" or "fail", tostring(response)
    end
    if tp == "number" then
        return response ~= 0 and "ok" or "fail", tostring(response)
    end
    if tp == "string" then
        local low = string.lower(response)
        for _, w in ipairs(OK_KELIMELER) do
            if string.find(low, w, 1, true) then return "ok", response end
        end
        for _, w in ipairs(FAIL_KELIMELER) do
            if string.find(low, w, 1, true) then return "fail", response end
        end
        return "fail", response
    end
    return "ok", tostring(response)
end

--=====================================================================
--  TARAMA
--=====================================================================
local BUY_KELIMELER = {
    "satinal", "buy", "purchase", "shop", "store", "item", "weapon",
    "skin", "sword", "tool", "aura", "trail", "unlock", "spin", "chest",
    "claim", "equip",
}
local HARIC_KELIMELER = {
    "hit", "damage", "attack", "punch", "move", "jump", "emote", "chat",
    "click", "visual", "effect", "anim", "sfx", "sound", "ragdoll", "stun",
    "kill", "respawn", "death", "combat", "skill", "ability", "cast",
    "block", "dodge", "parry", "sprint", "carry", "grab", "throw",
    "teleport", "vote", "queue", "match", "round",
}
local ITEM_KAP_KELIMELER = {
    "item", "catalog", "weapon", "skin", "tool", "sword", "product",
    "upgrade", "shop", "store", "trail", "aura",
}
local JUNK_KELIMELER = {
    "frame", "button", "label", "image", "template", "price", "container",
    "tab", "panel", "scroll", "textbox", "layout", "padding", "stroke",
    "corner", "effect", "hitbox", "attachment", "humanoid", "animator",
    "meshpart", "mesh", "sound", "highlight", "billboard", "prompt",
    "root", "motor", "welded", "stat", "bar", "icon", "grid", "slot",
    "line", "title", "desc", "count", "amount", "timer", "handle",
    "grip", "guard", "blade", "part",
}

local function remoteScore(r)
    local n = string.lower(r.Name)
    local full = string.lower(r:GetFullName())
    if string.find(full, "playergui", 1, true) then return 0 end
    for _, k in ipairs(HARIC_KELIMELER) do
        if string.find(n, k, 1, true) then return 0 end
    end
    local s = 0
    for _, k in ipairs(BUY_KELIMELER) do
        if string.find(n, k, 1, true) then s = s + #k end
    end
    if string.find(full, "shop", 1, true) then s = s + 4 end
    if string.find(full, "store", 1, true) then s = s + 4 end
    if string.find(full, "buy", 1, true) then s = s + 4 end
    if r:IsA("RemoteFunction") then s = s + 2 end
    return s
end

local function collectRemotes()
    local list = {}
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            local sc = remoteScore(d)
            if sc > 0 then
                table.insert(list, { remote = d, score = sc })
            end
        end
    end
    table.sort(list, function(a, b) return a.score > b.score end)
    return list
end

local function detectItems()
    local out, seen = {}, {}
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("Folder") or d:IsA("Configuration") or d:IsA("Model") then
            local nm = string.lower(d.Name)
            local hit = false
            for _, k in ipairs(ITEM_KAP_KELIMELER) do
                if string.find(nm, k, 1, true) then hit = true break end
            end
            if hit then
                for _, c in ipairs(d:GetChildren()) do
                    local cn = c.Name
                    if type(cn) == "string" and #cn >= 2 and #cn <= 40 then
                        local low = string.lower(cn)
                        local junk = false
                        for _, j in ipairs(JUNK_KELIMELER) do
                            if string.find(low, j, 1, true) then junk = true break end
                        end
                        if not junk and not seen[cn] then
                            seen[cn] = true
                            out[#out + 1] = cn
                        end
                    end
                end
            end
        end
    end
    table.sort(out)
    if #out > 80 then
        for i = #out, 81, -1 do out[i] = nil end
    end
    return out
end

--=====================================================================
--  TETİKLEME
--=====================================================================
local triggerItem
local selectItem
local renderItems
local renderRemotes

local function targetsForSelected()
    if typeof(State.selectedRemote) == "Instance" then
        return { State.selectedRemote }
    end
    local t = {}
    if AYAR.RemoteYolu ~= "" then
        local r2 = resolvePath(AYAR.RemoteYolu)
        if r2 and (r2:IsA("RemoteEvent") or r2:IsA("RemoteFunction")) then
            table.insert(t, r2)
        end
    end
    for i, w in ipairs(State.remotes) do
        if i <= 8 then t[#t + 1] = w.remote end
    end
    return t
end

local function payloadsFor(name, idx)
    return {
        { name },
        { name, 1 },
        { name, idx },
        { name, 0 },
        { name, true },
        { name, false },
        { name, { name } },
    }
end

local function tryPrompts(name)
    local n = 0
    local q = string.lower(name)
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local txt = string.lower(d.ObjectText .. " " .. d.ActionText .. " " ..
                (d.Parent and d.Parent.Name or ""))
            if string.find(txt, q, 1, true) then
                d.HoldDuration = 0
                pcall(function()
                    d:InputHoldBegin()
                    task.wait(0.05)
                    d:InputHoldEnd()
                end)
                n = n + 1
            end
        end
    end
    return n
end

local function tryClickDetectors(name)
    if type(fireclickdetector) ~= "function" then return 0 end
    local n = 0
    local q = string.lower(name)
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("ClickDetector") then
            local pn = d.Parent and string.lower(d.Parent.Name) or ""
            local dn = string.lower(d.Name)
            if string.find(pn, q, 1, true) or string.find(dn, q, 1, true) then
                pcall(fireclickdetector, d, 0)
                n = n + 1
            end
        end
    end
    return n
end

triggerItem = function(name)
    if State.busy then
        term("INFO", "Zaten bir tetikleme sürüyor.")
        return
    end
    if not name then
        term("FAIL", "Önce bir eşya seç.")
        toast("EŞYA SEÇİLMEDİ", "Sol listeden bir eşya seç.", "warn")
        return
    end

    local targets = targetsForSelected()
    if #targets == 0 then
        term("FAIL", "Satın alma remote'u bulunamadı.")
        toast("REMOTE YOK", "Sağ üstteki kutuya remote yolunu gir.", "fail")
        return
    end

    State.busy = true
    trigMain.Text = "GÖNDERİLİYOR..."
    trigMain.BackgroundColor3 = COL.accent2
    cardItem.Text = name
    cardPayload.Text = "payload: -"
    cardReply.Text = "cevap: bekleniyor..."
    setCard("GÖNDERİLİYOR")
    cardProgress(0)

    term("START", "'" .. name .. "' için satın alma başladı (" .. #targets .. " remote)")
    toast("İSTEK GÖNDERİLİYOR", name, "info")

    local okMsg, failMsg, attempts
    okMsg, failMsg, attempts = nil, nil, 0

    local okRun, errRun = pcall(function()
        local idx = table.find(State.items, name) or 1
        local shapes = payloadsFor(name, idx)
        local totalAttempts = #shapes * #targets
        local doneAttempts = 0

        for _, payload in ipairs(shapes) do
            for _, r in ipairs(targets) do
                doneAttempts = doneAttempts + 1
                attempts = doneAttempts

                local argTxt = name
                if payload[2] ~= nil then
                    argTxt = argTxt .. ", " .. tostring(payload[2])
                end
                local pstr = "{ " .. argTxt .. " }"

                cardRemote.Text = "remote: " .. r.Name
                cardPayload.Text = "payload: " .. pstr
                cardProgress(doneAttempts / totalAttempts)
                replyLast[r] = nil

                if r:IsA("RemoteEvent") then
                    term("SEND", "[Event] " .. r.Name .. " <- " .. pstr)
                    local okSend, errSend = pcall(r.FireServer, r, table.unpack(payload))
                    if not okSend then
                        term("FAIL", "FireServer hatası (" .. r.Name .. "): " .. tostring(errSend))
                    end
                    task.wait(0.18)
                    local reply = replyLast[r]
                    if reply ~= nil then
                        local v, txt = judge(reply)
                        if v == "ok" then
                            okMsg = okMsg or txt
                            term("OK", "[Cevap] " .. r.Name .. " -> " .. txt)
                        else
                            failMsg = failMsg or txt
                            term("FAIL", "[Cevap] " .. r.Name .. " -> " .. txt)
                        end
                    end
                else
                    term("SEND", "[Function] " .. r.Name .. " <- " .. pstr)
                    local okCall, res = invokeTimeout(r, 1.5, table.unpack(payload))
                    if okCall then
                        local v, txt = judge(res)
                        if v == "ok" then
                            okMsg = okMsg or txt
                            term("OK", "[Cevap] " .. r.Name .. " -> " .. txt)
                        else
                            failMsg = failMsg or txt
                            term("FAIL", "[Cevap] " .. r.Name .. " -> " .. txt)
                        end
                    else
                        failMsg = failMsg or tostring(res)
                        term("FAIL", r.Name .. " -> " .. tostring(res))
                    end
                end
                task.wait(0.12)
            end
        end
    end)

    if not okRun then
        term("ERR", "Tetikleme sırasında hata: " .. tostring(errRun))
    end

    local pc = tryPrompts(name)
    local cc = tryClickDetectors(name)
    if pc > 0 then term("OK", "ProximityPrompt tetiklendi (" .. pc .. ")") end
    if cc > 0 then term("OK", "ClickDetector tetiklendi (" .. cc .. ")") end

    cardProgress(1)

    if okMsg then
        setCard("BAŞARILI", "cevap: " .. okMsg)
        toast("SATIN ALMA BAŞARILI", name .. " · " .. okMsg, "ok")
        term("OK", "'" .. name .. "' satın alma cevabı başarılı görünüyor.")
    elseif failMsg then
        setCard("BAŞARISIZ", "cevap: " .. failMsg)
        toast("SATIN ALMA BAŞARISIZ", name .. " · " .. failMsg, "fail")
        term("FAIL", "'" .. name .. "' için sunucu cevabı başarısız: " .. failMsg)
    else
        setCard("GÖNDERİLDİ", "cevap: yok (istemci senkron gecikmesi olabilir)")
        toast("İSTEK GÖNDERİLDİ", attempts .. " deneme · envanteri kontrol et", "info")
        term("INFO", "Cevap gelmedi (" .. attempts .. " deneme). Envanteri kontrol et.")
    end

    State.busy = false
    trigMain.Text = "SATIN AL"
    trigMain.BackgroundColor3 = COL.accent
end

selectItem = function(name)
    State.selectedItem = name
    selLabel.Text = "Seçili: " .. name
    cardItem.Text = name
    renderItems()
end

--=====================================================================
--  LİSTELER
--=====================================================================
local function makeItemRow(name, order, selected)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 28),
        BackgroundColor3 = selected and COL.darkred or COL.panel2,
        BorderSizePixel = 0,
        LayoutOrder = order,
        Parent = itemScroll,
    })
    corner(row, 6)

    local nameBtn = make("TextButton", {
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = selected and COL.yellow or COL.text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        Parent = row,
    })
    make("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = nameBtn })

    local trigBtn = make("TextButton", {
        Position = UDim2.new(1, -44, 0, 3),
        Size = UDim2.fromOffset(40, 22),
        BackgroundColor3 = COL.accent,
        BorderSizePixel = 0,
        Text = "AL",
        TextColor3 = COL.text,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        Parent = row,
    })
    corner(trigBtn, 5)

    nameBtn.MouseEnter:Connect(function()
        if not selected then row.BackgroundColor3 = COL.panel2:Lerp(COL.accent, 0.15) end
    end)
    nameBtn.MouseLeave:Connect(function()
        row.BackgroundColor3 = selected and COL.darkred or COL.panel2
    end)

    nameBtn.MouseButton1Click:Connect(function()
        selectItem(name)
    end)
    trigBtn.MouseButton1Click:Connect(function()
        selectItem(name)
        triggerItem(name)
    end)
end

renderItems = function()
    for _, c in ipairs(itemScroll:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
    end

    local q = string.lower(string.gsub(searchBox.Text or "", "^%s*(.-)%s*$", "%1"))
    local order = 0
    for _, name in ipairs(State.items) do
        if q == "" or string.find(string.lower(name), q, 1, true) then
            order = order + 1
            makeItemRow(name, order, State.selectedItem == name)
        end
    end

    if order == 0 then
        make("TextLabel", {
            Size = UDim2.new(1, -4, 0, 24),
            BackgroundTransparency = 1,
            Text = "Sonuç yok — alttaki kutuya adını yazıp ekle.",
            TextColor3 = COL.muted,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            LayoutOrder = 999,
            Parent = itemScroll,
        })
    end
end

renderRemotes = function()
    for _, c in ipairs(remoteScroll:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
    end

    local function addRow(text, selected, onClick, order)
        local btn = make("TextButton", {
            Size = UDim2.new(1, -4, 0, 20),
            BackgroundColor3 = selected and COL.darkred or COL.panel2,
            BorderSizePixel = 0,
            Text = text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = selected and COL.yellow or COL.text,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            LayoutOrder = order,
            Parent = remoteScroll,
        })
        corner(btn, 5)
        make("UIPadding", { PaddingLeft = UDim.new(0, 6), Parent = btn })
        btn.MouseButton1Click:Connect(onClick)
    end

    addRow("OTO · buy benzeri tüm remotes (max 8)", State.selectedRemote == "AUTO",
        function()
            State.selectedRemote = "AUTO"
            renderRemotes()
        end, 1)

    if #State.remotes == 0 then
        make("TextLabel", {
            Size = UDim2.new(1, -4, 0, 18),
            BackgroundTransparency = 1,
            Text = "(aday remote yok — elle yol gir)",
            TextColor3 = COL.muted,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            LayoutOrder = 2,
            Parent = remoteScroll,
        })
        return
    end

    for i, w in ipairs(State.remotes) do
        if i > 12 then break end
        local r = w.remote
        local tag = r:IsA("RemoteFunction") and "[F] " or "[E] "
        addRow(tag .. r.Name .. " · " .. r.Parent.Name, State.selectedRemote == r, function()
            State.selectedRemote = r
            renderRemotes()
        end, i + 1)
    end
end

--=====================================================================
--  OLAYLAR
--=====================================================================
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    renderItems()
end)

addBtn.MouseButton1Click:Connect(function()
    local nm = string.gsub(addBox.Text or "", "^%s*(.-)%s*$", "%1")
    if nm == "" then return end
    if not table.find(State.items, nm) then
        table.insert(State.items, nm)
        table.sort(State.items)
        term("INFO", "Eşya eklendi: " .. nm)
        renderItems()
    else
        term("INFO", "Bu eşya zaten listede: " .. nm)
    end
    addBox.Text = ""
end)

remoteAddBtn.MouseButton1Click:Connect(function()
    local path = string.gsub(remoteBox.Text or "", "^%s*(.-)%s*$", "%1")
    if path == "" then return end
    local r = resolvePath(path)
    if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
        table.insert(State.remotes, 1, { remote = r, score = 999 })
        State.selectedRemote = r
        watchRemote(r)
        term("OK", "Remote eklendi: " .. r:GetFullName())
        renderRemotes()
    else
        term("FAIL", "Remote bulunamadı: " .. path)
        toast("REMOTE BULUNAMADI", path, "warn")
    end
    remoteBox.Text = ""
end)

trigMain.MouseEnter:Connect(function()
    if not State.busy then
        trigMain.BackgroundColor3 = COL.accent2
    end
end)
trigMain.MouseLeave:Connect(function()
    if not State.busy then
        trigMain.BackgroundColor3 = COL.accent
    end
end)
trigMain.MouseButton1Click:Connect(function()
    triggerItem(State.selectedItem)
end)

--=====================================================================
--  ROBUX SATIN ALMA PENCERESİ YAKALAYICI
--=====================================================================
local robuxHookOK = false
if AYAR.RobuxEkraniniYakala ~= false and type(hookfunction) == "function" then
    robuxHookOK = pcall(function()
        local oldProduct
        oldProduct = hookfunction(MarketplaceService.PromptProductPurchase, function(...)
            local args = table.pack(...)
            local pid = args.n >= 2 and args[2] or "?"
            term("ROBUX", "PromptProductPurchase yakalandı · productId=" .. tostring(pid) .. " (pencere engellendi)")
            toast("ROBUX SATIN ALMA", "Ürün ID: " .. tostring(pid), "warn")
            setCard("GÖNDERİLDİ", "cevap: robux prompt yakalandı · productId=" .. tostring(pid))
            return oldProduct
        end)
        return true
    end)
end

--=====================================================================
--  BAŞLAT
--=====================================================================
print("==================================================")
print(" DEMON ARENA · Satın Alma Menüsü v2")
print(" Tüm kayıtlar [DA] etiketli · F9 konsolunu aç")
print("==================================================")

do
    State.items = detectItems()
    for _, extra in ipairs(AYAR.EkstraEsyalar or {}) do
        if not table.find(State.items, extra) then
            table.insert(State.items, extra)
        end
    end

    local demoMode = false
    if #State.items == 0 then
        demoMode = true
        State.items = {
            "Katana", "Dual Katana", "Shadow Blade", "Demon Slayer Blade",
            "Soul Reaper", "Blood Sword", "Thunder Katana", "Crimson Edge",
        }
        table.sort(State.items)
    end

    State.remotes = collectRemotes()
    for _, w in ipairs(State.remotes) do
        watchRemote(w.remote)
    end

    renderItems()
    renderRemotes()
    setCard("BEKLİYOR", "cevap: -")

    if demoMode then
        term("SCAN", "Uyarı: eşya klasörü bulunamadı, örnek liste yüklendi.")
        term("SCAN", "Gerçek adları sol alttaki kutuya ekleyebilirsin.")
    else
        term("SCAN", "Eşya taraması: " .. #State.items .. " aday bulundu.")
    end

    term("SCAN", "Remote taraması: " .. #State.remotes .. " satın alma adayı bulundu.")
    local shown = 0
    for _, w in ipairs(State.remotes) do
        shown = shown + 1
        if shown > 8 then break end
        term("SCAN", "aday › " .. w.remote.Name .. " (" .. w.remote:GetFullName() .. ")")
    end
    if #State.remotes == 0 then
        term("FAIL", "buy/shop remote bulunamadı. Studio'dan yolunu bulup sağ üstteki kutuya gir.")
    end
    if robuxHookOK then
        term("INFO", "Robux satın alma penceresi yakalayıcı aktif.")
    end

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Demon Arena Menüsü v2",
            Text = "Menü açıldı · Sağdaki DA butonu ile aç/kapat",
            Duration = 4,
        })
    end)
end
