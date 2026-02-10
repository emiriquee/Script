local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()
local Window = OrionLib:MakeWindow({Name = "MvsS: Mevlana Elite V16", HidePremium = false, SaveConfig = true, ConfigFolder = "MvsS_Elite"})

-- === DEĞİŞKENLER ===
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local Mouse = LocalPlayer:GetMouse()

_G.Aimbot = false
_G.Mevlana = false
_G.MevlanaSpeed = 50
_G.ESP = false
_G.FOV = 200
_G.WalkSpeed = 16

-- === MEVLANA (SPINBOT) SİSTEMİ ===
local function DoMevlana()
    if _G.Mevlana and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.MevlanaSpeed), 0)
    end
end

-- === EN YAKIN HEDEFİ BULMA ===
function GetTarget()
    local target = nil
    local dist = _G.FOV
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
            -- Takım kontrolü MvsS'te genelde gerekmez ama kalsın
            local pos, vis = Camera:WorldToViewportPoint(v.Character.Head.Position)
            if vis then
                local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if mag < dist then
                    target = v
                    dist = mag
                end
            end
        end
    end
    return target
end

-- === SEKME: ANA AYARLAR ===
local MainTab = Window:MakeTab({Name = "Ana Ayarlar", Icon = "rbxassetid://4483362458"})

MainTab:AddToggle({
	Name = "Aimbot (Sağ Tık Tutunca)",
	Default = false,
	Callback = function(v) _G.Aimbot = v end
})

MainTab:AddToggle({
	Name = "Mevlana (Spinbot)",
	Default = false,
	Callback = function(v) _G.Mevlana = v end
})

MainTab:AddSlider({
	Name = "Mevlana Hızı",
	Min = 10,
	Max = 150,
	Default = 50,
	Callback = function(v) _G.MevlanaSpeed = v end
})

-- === SEKME: KARAKTER ===
local CharTab = Window:MakeTab({Name = "Karakter", Icon = "rbxassetid://4483362458"})

CharTab:AddSlider({
	Name = "Yürüme Hızı (Speed)",
	Min = 16,
	Max = 100,
	Default = 16,
	Callback = function(v) 
        _G.WalkSpeed = v
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = v
        end
    end
})

CharTab:AddToggle({
	Name = "Duvar Arkası Görme (ESP)",
	Default = false,
	Callback = function(v) _G.ESP = v end
})

-- === ANA DÖNGÜ ===
RunService.RenderStepped:Connect(function()
    DoMevlana() -- Mevlana her karede döner

    -- Aimbot
    if _G.Aimbot and game:GetService("UserInputService"):IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = GetTarget()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end

    -- Hız Kontrolü (Ölünce sıfırlanmaması için)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = _G.WalkSpeed
    end

    -- ESP
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character then
            local hl = p.Character:FindFirstChild("MvsS_HL")
            if _G.ESP and p ~= LocalPlayer then
                if not hl then
                    hl = Instance.new("Highlight", p.Character)
                    hl.Name = "MvsS_HL"
                    hl.FillColor = Color3.fromRGB(255, 0, 255) -- Pembe (Daha belli olur)
                end
            else
                if hl then hl:Destroy() end
            end
        end
    end
end)

OrionLib:Init()
