--=====================================================================
--  DEMON ARENA · Satın Alma Menüsü (Delta Executor)
--  Kullanım: Delta'ya yapıştır → Execute.
--=====================================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local StarterGui        = game:GetService("StarterGui")

local LP = Players.LocalPlayer

-- Ayarlar (elle remote yolu vermek istersen)
getgenv().DA_Ayar = getgenv().DA_Ayar or {
    RemoteYolu    = "",   -- örn: "ReplicatedStorage.Remotes.BuyItem"
    EkstraEsyalar = {},   -- örn: {"Katana", "Shadow Blade"}
}
local AYAR = getgenv().DA_Ayar

-- Tema
local COL = {
    bg      = Color3.fromRGB(20, 21, 27),
    panel   = Color3.fromRGB(30, 32, 41),
    panel2  = Color3.fromRGB(38, 40, 52),
    accent  = Color3.fromRGB(255, 59, 48),
    accent2 = Color3.fromRGB(255, 122, 69),
    text    = Color3.fromRGB(232, 232, 239),
    muted   = Color3.fromRGB(138, 140, 160),
    green   = Color3.fromRGB(76, 209, 130),
    yellow  = Color3.fromRGB(255, 199, 71),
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

--=====================================================================
--  GUI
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
local okParent, errParent = pcall(function() gui.Parent = guiParent end)
if not okParent then
    gui.Parent = LP:WaitForChild("PlayerGui")
end

local main = make("Frame", {
    Name = "Ana",
    Size = UDim2.fromOffset(600, 440),
    Position = UDim2.new(0.5, -300, 0.5, -220),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    Parent = gui,
})
corner(main, 12)

-- Başlık
local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
    Parent = main,
})
corner(header, 12)

make("TextLabel", {
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -60, 1, 0),
    BackgroundTransparency = 1,
    Text = "DEMON ARENA · SATIN ALMA MENÜSÜ",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.accent,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    Parent = header,
})

local closeBtn = make("TextButton", {
    Position = UDim2.new(1, -38, 0, 8),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "X",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Parent = header,
})
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
end)

-- Sürükleme
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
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
    Position = UDim2.fromOffset(10, 54),
    Size = UDim2.new(0, 270, 1, -64),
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
--  SAĞ PANEL: REMOTE SEÇİCİ + LOG
--=====================================================================
local right = make("Frame", {
    Position = UDim2.new(0, 290, 0, 54),
    Size = UDim2.new(1, -300, 1, -64),
    BackgroundColor3 = COL.panel,
    BorderSizePixel = 0,
    Parent = main,
})
corner(right, 10)

make("TextLabel", {
    Position = UDim2.fromOffset(10, 6),
    Size = UDim2.new(1, -20, 0, 16),
    BackgroundTransparency = 1,
    Text = "REMOTE SEÇ (satın alma olayları)",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.muted,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    Parent = right,
})

local remoteScroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 24),
    Size = UDim2.new(1, -16, 0, 92),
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
    Position = UDim2.fromOffset(8, 120),
    Size = UDim2.new(1, -40, 0, 24),
    BackgroundColor3 = COL.panel2,
    BorderSizePixel = 0,
    Text = "",
    PlaceholderText = "remote yolu: ReplicatedStorage.Remotes.BuyItem",
    PlaceholderColor3 = COL.muted,
    TextColor3 = COL.text,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    ClearTextOnFocus = false,
    Parent = right,
})
corner(remoteBox, 6)

local remoteAddBtn = make("TextButton", {
    Position = UDim2.new(1, -30, 0, 120),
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

make("TextLabel", {
    Position = UDim2.fromOffset(10, 150),
    Size = UDim2.new(1, -20, 0, 14),
    BackgroundTransparency = 1,
    Text = "LOG",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = COL.muted,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    Parent = right,
})

local logScroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 166),
    Size = UDim2.new(1, -16, 1, -206),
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
    Size = UDim2.new(1, -118, 1, 0),
    BackgroundTransparency = 1,
    Text = "Seçili eşya: (yok)",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextColor3 = COL.yellow,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    Parent = footer,
})

local trigMain = make("TextButton", {
    Position = UDim2.new(1, -112, 0, 0),
    Size = UDim2.fromOffset(112, 28),
    BackgroundColor3 = COL.accent,
    BorderSizePixel = 0,
    Text = "TETİKLE",
    TextColor3 = COL.text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Parent = footer,
})
corner(trigMain, 6)

-- Aç/kapat yüzen butonu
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
})
corner(toggleBtn, 23)
toggleBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

--=====================================================================
--  DURUM
--=====================================================================
local State = {
    items = {},
    remotes = {},         -- { remote = Instance, score = number }
    selectedItem = nil,
    selectedRemote = "AUTO",
    busy = false,
}

--=====================================================================
--  YARDIMCILAR
--=====================================================================
local logOrder = 0
local LOG_MAX = 90

local function log(msg, color)
    logOrder = logOrder + 1
    local line = make("TextLabel", {
        Size = UDim2.new(1, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = os.date("%H:%M:%S") .. "  " .. msg,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = color or COL.text,
        LayoutOrder = logOrder,
        Parent = logScroll,
    })

    -- eski satırları kırp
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
    local done, ok, result = false, false, nil
    task.spawn(function()
        ok, result = pcall(rf.InvokeServer, rf, ...)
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
--  SATIN ALMA TETİKLEME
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
    if State.busy then return end
    if not name then
        log("Önce listeden bir eşya seç.", COL.yellow)
        return
    end

    State.busy = true
    trigMain.Text = "TETİKLENİYOR..."
    trigMain.BackgroundColor3 = COL.accent2

    local targets = targetsForSelected()
    if #targets == 0 then
        log("Satın alma remote'u bulunamadı. Sağ taraftaki kutuya remote yolunu gir.", COL.yellow)
        State.busy = false
        trigMain.Text = "TETİKLE"
        trigMain.BackgroundColor3 = COL.accent
        return
    end

    log("-- '" .. name .. "' için tetikleme başladı (" .. #targets .. " remote)", COL.accent2)

    local idx = table.find(State.items, name) or 1
    local shapes = payloadsFor(name, idx)

    for _, payload in ipairs(shapes) do
        for _, r in ipairs(targets) do
            if r:IsA("RemoteEvent") then
                local ok, err = pcall(r.FireServer, r, table.unpack(payload))
                local argStr = name
                if payload[2] ~= nil then
                    argStr = argStr .. ", " .. tostring(payload[2])
                end
                log((ok and "[E] " or "[HATA] ") .. r.Name .. " <- {" .. argStr .. "}",
                    ok and COL.text or COL.yellow)
            else
                local ok, res = invokeTimeout(r, 1.2, table.unpack(payload))
                log("[F] " .. r.Name .. " -> " .. tostring(res), COL.text)
            end
            task.wait(0.18)
        end
        task.wait(0.1)
    end

    local pc = tryPrompts(name)
    local cc = tryClickDetectors(name)
    if pc > 0 then log("ProximityPrompt tetiklendi: " .. pc, COL.green) end
    if cc > 0 then log("ClickDetector tetiklendi: " .. cc, COL.green) end

    log("Bitti. Envanterini kontrol et.", COL.green)

    State.busy = false
    trigMain.Text = "TETİKLE"
    trigMain.BackgroundColor3 = COL.accent
end

selectItem = function(name)
    State.selectedItem = name
    selLabel.Text = "Seçili eşya: " .. name
end

--=====================================================================
--  LİSTE ÇİZİMLERİ
--=====================================================================
local function makeItemRow(name, order)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 28),
        BackgroundColor3 = COL.panel2,
        BorderSizePixel = 0,
        LayoutOrder = order,
        Parent = itemScroll,
    })
    corner(row, 6)

    local nameBtn = make("TextButton", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -62, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = COL.text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        Parent = row,
    })
    make("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = nameBtn })

    local trigBtn = make("TextButton", {
        Position = UDim2.new(1, -56, 0, 3),
        Size = UDim2.fromOffset(52, 22),
        BackgroundColor3 = COL.accent,
        BorderSizePixel = 0,
        Text = "TETİKLE",
        TextColor3 = COL.text,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        Parent = row,
    })
    corner(trigBtn, 5)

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
            makeItemRow(name, order)
        end
    end

    if order == 0 then
        make("TextLabel", {
            Size = UDim2.new(1, -4, 0, 24),
            BackgroundTransparency = 1,
            Text = "Sonuç yok — aşağıdaki kutuya adını yazıp ekle.",
            TextColor3 = COL.muted,
            Font = Enum.Font.Gotham,
            TextSize = 11,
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
            Size = UDim2.new(1, -4, 0, 22),
            BackgroundColor3 = selected and Color3.fromRGB(84, 30, 28) or COL.panel2,
            BorderSizePixel = 0,
            Text = text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = selected and COL.yellow or COL.text,
            Font = Enum.Font.Gotham,
            TextSize = 10,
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
            Size = UDim2.new(1, -4, 0, 20),
            BackgroundTransparency = 1,
            Text = "(aday remote bulunamadı — elle yol gir)",
            TextColor3 = COL.muted,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            LayoutOrder = 2,
            Parent = remoteScroll,
        })
        return
    end

    for i, w in ipairs(State.remotes) do
        if i > 12 then break end
        local r = w.remote
        local tag = r:IsA("RemoteFunction") and "[F] " or "[E] "
        local isSel = State.selectedRemote == r
        addRow(tag .. r.Name .. "  ·  " .. r.Parent.Name, isSel, function()
            State.selectedRemote = r
            selLabel.Text = selLabel.Text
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
        log("Eşya eklendi: " .. nm, COL.green)
        renderItems()
    else
        log("Bu eşya zaten listede: " .. nm, COL.yellow)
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
        log("Remote eklendi: " .. r:GetFullName(), COL.green)
        renderRemotes()
    else
        log("Remote bulunamadı: " .. path, COL.yellow)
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
--  BAŞLAT
--=====================================================================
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

    renderItems()
    renderRemotes()

    if demoMode then
        log("Uyarı: oyun içi eşya klasörü bulunamadı, örnek liste yüklendi.", COL.yellow)
        log("Gerçek eşya adlarını sol alttaki kutuya ekleyebilirsin.", COL.yellow)
    else
        log("Eşya taraması: " .. #State.items .. " aday bulundu.", COL.green)
    end

    log("Remote taraması: " .. #State.remotes .. " satın alma adayı bulundu.", COL.green)
    local shown = 0
    for _, w in ipairs(State.remotes) do
        shown = shown + 1
        if shown > 8 then break end
        log("  · " .. w.remote.Name .. "  (" .. w.remote:GetFullName() ..)", COL.muted)
    end
    if #State.remotes == 0 then
        log("Oyundaki buy/shop remote'unu Studio Explorer'dan bulup sağ üstteki kutuya yaz.", COL.yellow)
    end

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Demon Arena Menüsü",
            Text = "Menü açıldı. Sağdaki DA butonu ile aç/kapat.",
            Duration = 4,
        })
    end)
end
