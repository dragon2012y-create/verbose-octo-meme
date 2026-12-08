--// DRAGON HUB — UI ใหม่ตามรูปอ้างอิง
--// เก็บ: แถบเมนูซ้าย (โลโก้ + ไอคอนแท็บ), ช่องค้นหา, ปุ่มย้าย, แถบล่าง + ปุ่มย่อขยาย
--// เอาออก: เนื้อหาข้างใน (ปุ่ม/สวิตช์/สไลเดอร์ทั้งหมด) -> เหลือพื้นที่ว่างให้เติมเอง

local IMAGE_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-octo-eureka/refs/heads/main/file_0000000024948211ae4abd9ee23ce8ef.png"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local camera = workspace.CurrentCamera

--------------------------------------------------
-- ธีมสี (น้ำเงินเข้มแบบในรูป)
--------------------------------------------------
local C = {
    Bg       = Color3.fromRGB(8, 14, 28),
    Side     = Color3.fromRGB(10, 20, 40),
    Panel    = Color3.fromRGB(12, 24, 46),
    Line     = Color3.fromRGB(40, 110, 220),
    LineDim  = Color3.fromRGB(28, 70, 140),
    Text     = Color3.fromRGB(235, 240, 250),
    TextDim  = Color3.fromRGB(120, 150, 200),
    Accent   = Color3.fromRGB(70, 160, 255),
}

--------------------------------------------------
-- โหลดรูป
--------------------------------------------------
local function loadImage(url)
    if not url or url == "" then return "" end
    if url:find("^rbxassetid://") then return url end
    local ok, asset = pcall(function()
        local data = game:HttpGet(url)
        local fileName = "DRAGON_" .. (url:match("([^/]+)$") or "logo.png")
        writefile(fileName, data)
        return getcustomasset(fileName)
    end)
    return ok and asset or ""
end

--------------------------------------------------
-- ตัวช่วยสร้าง UI
--------------------------------------------------
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(obj, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r) }, obj)
end

local function stroke(obj, color, thick, transp)
    return new("UIStroke", {
        Color = color, Thickness = thick, Transparency = transp or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, obj)
end

--------------------------------------------------
-- ScreenGui
--------------------------------------------------
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local old = parentGui:FindFirstChild("DRAGON_UI")
if old then old:Destroy() end

local gui = new("ScreenGui", {
    Name = "DRAGON_UI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

-- ขนาดหน้าต่าง (ย่อให้พอดีจอมือถือ)
local vp = camera.ViewportSize
local W = math.min(500, vp.X - 30)
local H = math.min(340, vp.Y - 30)
local MIN_W, MIN_H = 380, 260

local main = new("Frame", {
    Name = "Main",
    Position = UDim2.fromOffset((vp.X - W) / 2, (vp.Y - H) / 2),
    Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = C.Bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
corner(main, 18)
stroke(main, C.Line, 1.5, 0.1)

--------------------------------------------------
-- แถบเมนูซ้าย (วงขาว — เก็บไว้)
--------------------------------------------------
local SIDE_W = 56

local sidebar = new("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, SIDE_W, 1, 0),
    BackgroundColor3 = C.Side,
    BorderSizePixel = 0,
}, main)

-- เส้นคั่นขวาของแถบ
new("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.fromScale(1, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = C.LineDim,
    BorderSizePixel = 0,
}, sidebar)

-- โลโก้ด้านบน
local logo = new("ImageLabel", {
    Name = "Logo",
    Position = UDim2.fromOffset(6, 8),
    Size = UDim2.fromOffset(SIDE_W - 12, SIDE_W - 12),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    Image = loadImage(IMAGE_URL),
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, sidebar)
corner(logo, 10)
stroke(logo, C.LineDim, 1, 0.2)

-- รายการแท็บ (ไอคอน)
local tabHolder = new("Frame", {
    Name = "Tabs",
    Position = UDim2.fromOffset(0, SIDE_W + 14),
    Size = UDim2.new(1, -1, 1, -(SIDE_W + 14)),
    BackgroundTransparency = 1,
}, sidebar)
new("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, tabHolder)

--------------------------------------------------
-- ส่วนบน: ช่องค้นหา + ปุ่มย้าย
--------------------------------------------------
local top = new("Frame", {
    Name = "Top",
    Position = UDim2.fromOffset(SIDE_W + 8, 10),
    Size = UDim2.new(1, -(SIDE_W + 8) - 10, 0, 40),
    BackgroundTransparency = 1,
}, main)

local searchFrame = new("Frame", {
    Name = "Search",
    Size = UDim2.new(1, -52, 1, 0),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
}, top)
corner(searchFrame, 20)
local searchStroke = stroke(searchFrame, C.Line, 1.2, 0.2)

new("TextLabel", {
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.fromOffset(24, 40),
    BackgroundTransparency = 1,
    Text = "🔍",
    TextSize = 16,
    TextColor3 = C.TextDim,
    Font = Enum.Font.Code,
}, searchFrame)

local searchBox = new("TextBox", {
    Name = "SearchBox",
    Position = UDim2.fromOffset(40, 0),
    Size = UDim2.new(1, -80, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Search",
    PlaceholderColor3 = C.TextDim,
    TextColor3 = C.Text,
    TextSize = 18,
    Font = Enum.Font.Code,
    ClearTextOnFocus = false,
}, searchFrame)

searchBox.Focused:Connect(function()
    TweenService:Create(searchStroke, TweenInfo.new(0.2), { Transparency = 0, Color = C.Accent }):Play()
end)
searchBox.FocusLost:Connect(function()
    TweenService:Create(searchStroke, TweenInfo.new(0.2), { Transparency = 0.2, Color = C.Line }):Play()
end)

-- ปุ่มย้ายหน้าต่าง ✥
local moveBtn = new("TextButton", {
    Name = "Move",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.fromScale(1, 0),
    Size = UDim2.fromOffset(40, 40),
    BackgroundTransparency = 1,
    Text = "✥",
    TextSize = 30,
    TextColor3 = C.Accent,
    Font = Enum.Font.Code,
    AutoButtonColor = false,
}, top)

--------------------------------------------------
-- พื้นที่เนื้อหา (วงแดง — ลบของเดิมออกหมด เหลือกรอบว่าง)
--------------------------------------------------
local content = new("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(SIDE_W + 8, 60),
    Size = UDim2.new(1, -(SIDE_W + 8) - 10, 1, -60 - 38),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, main)

--------------------------------------------------
-- แถบล่าง + ปุ่มย่อ/ขยาย
--------------------------------------------------
local footer = new("Frame", {
    Name = "Footer",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, SIDE_W + 8, 1, -6),
    Size = UDim2.new(1, -(SIDE_W + 8) - 10, 0, 28),
    BackgroundTransparency = 1,
}, main)

local gameName = "DRAGON HUB"
pcall(function()
    gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)

new("TextLabel", {
    Size = UDim2.new(1, -40, 1, 0),
    BackgroundTransparency = 1,
    Text = gameName,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextSize = 16,
    TextColor3 = C.TextDim,
    Font = Enum.Font.Code,
}, footer)

local resizeBtn = new("TextButton", {
    Name = "Resize",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.fromScale(1, 0.5),
    Size = UDim2.fromOffset(32, 28),
    BackgroundTransparency = 1,
    Text = "⤡",
    TextSize = 24,
    TextColor3 = C.Accent,
    Font = Enum.Font.Code,
    AutoButtonColor = false,
}, footer)

--------------------------------------------------
-- แท็บ (ไอคอนซ้าย) + หน้าเนื้อหาว่าง
--------------------------------------------------
local TAB_DEFS = {
    { Name = "ข้อมูล",       Icon = "i"  },
    { Name = "ภาพ",          Icon = "👁" },
    { Name = "ผู้เล่น",       Icon = "👤" },
    { Name = "ปรับแต่ง",      Icon = "☰"  },
    { Name = "พิเศษ",         Icon = "✦"  },
    { Name = "ตั้งค่า",        Icon = "⚙"  },
}
local DEFAULT_TAB = 3   -- เริ่มที่แท็บผู้เล่น เหมือนในรูป

local tabs = {}
local currentTab

local function selectTab(t)
    if currentTab == t then return end
    currentTab = t
    for _, other in ipairs(tabs) do
        local on = (other == t)
        TweenService:Create(other.Button, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0.75 or 1,
        }):Play()
        TweenService:Create(other.Indicator, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        TweenService:Create(other.Label, TweenInfo.new(0.15), {
            TextColor3 = on and C.Accent or C.TextDim,
        }):Play()
        other.Page.Visible = on
    end
end

for i, def in ipairs(TAB_DEFS) do
    local btn = new("TextButton", {
        Name = "Tab_" .. i,
        LayoutOrder = i,
        Size = UDim2.new(1, -8, 0, 44),
        BackgroundColor3 = C.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, tabHolder)
    corner(btn, 10)

    local indicator = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 24),
        BackgroundColor3 = C.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, btn)
    corner(indicator, 2)

    local label = new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = def.Icon,
        TextSize = 24,
        TextColor3 = C.TextDim,
        Font = Enum.Font.GothamBold,
    }, btn)

    -- หน้าเนื้อหาของแท็บ (ว่าง)
    local page = new("Frame", {
        Name = "Page_" .. def.Name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, content)

    local tab = { Name = def.Name, Button = btn, Indicator = indicator, Label = label, Page = page }
    tabs[i] = tab
    btn.MouseButton1Click:Connect(function() selectTab(tab) end)
end

selectTab(tabs[DEFAULT_TAB])

--------------------------------------------------
-- ลากย้ายหน้าต่าง (กด ✥ ค้างแล้วลาก)
--------------------------------------------------
local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end
local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local dragging, dragStart, startPos
moveBtn.InputBegan:Connect(function(input)
    if not isPointer(input) then return end
    dragging = true
    dragStart = input.Position
    startPos = main.Position
    input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then dragging = false end
    end)
end)

--------------------------------------------------
-- ย่อ/ขยายหน้าต่าง (กด ⤡ ค้างแล้วลาก)
--------------------------------------------------
local resizing, resizeStart, startSize
resizeBtn.InputBegan:Connect(function(input)
    if not isPointer(input) then return end
    resizing = true
    resizeStart = input.Position
    startSize = main.AbsoluteSize
    input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then resizing = false end
    end)
end)

UserInputService.InputChanged:Connect(function(input)
    if not isMove(input) then return end
    if dragging then
        local d = input.Position - dragStart
        main.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
    elseif resizing then
        local d = input.Position - resizeStart
        local v = camera.ViewportSize
        local nw = math.clamp(startSize.X + d.X, MIN_W, v.X - 10)
        local nh = math.clamp(startSize.Y + d.Y, MIN_H, v.Y - 10)
        main.Size = UDim2.fromOffset(nw, nh)
    end
end)

--------------------------------------------------
-- ใช้งานต่อ: เพิ่มของลงหน้าแท็บได้ที่นี่
--   tabs[3].Page  = หน้าของแท็บ "ผู้เล่น"
--------------------------------------------------
-- ตัวอย่าง: local label = Instance.new("TextLabel", tabs[3].Page)
