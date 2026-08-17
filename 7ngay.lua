--[[
    Script: Survive Overnight Mega Store Hack v7d
    Tác giả: palofsc
    Tương thích: "Survive Overnight in a Mega Store" (Velstorm)
    Chức năng: ESP (đồ ăn, vật phẩm chế tạo), SpeedHack Rayfield, Teleport, Menu bật/tắt.
    Phím tắt: Insert = Mở/Đóng Menu, End = Tắt toàn bộ.
--]]

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/kavo.lua"))()
local Window = Library.CreateLib("MegaStore Hack v7d - palofsc", "DarkTheme")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local UserInput = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")

local state = {
    espFood = false,
    espCraft = false,
    speedHack = false,
    speedValue = 50,
    menuOpen = true,
    teleportDistance = 10
}

-- Tab chính
local MainTab = Window:NewTab("Main")
local MainSection = MainTab:NewSection("Điều khiển")

-- ESP Đồ ăn (thường có tên: Food, Apple, Bread, Can, Box, v.v.)
MainSection:NewToggle("ESP Đồ ăn", "Hiển thị tên + khoảng cách các item ăn được", function(v)
    state.espFood = v
    if not v then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BillboardGui") and obj.Name == "ESP_Food" then
                obj:Destroy()
            end
        end
    end
end)

-- ESP Đồ chế tạo (thường có tên: Craft, Ingredient, Metal, Wood, Scrap, v.v.)
MainSection:NewToggle("ESP Đồ chế tạo", "Hiển thị tên + khoảng cách nguyên liệu", function(v)
    state.espCraft = v
    if not v then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BillboardGui") and obj.Name == "ESP_Craft" then
                obj:Destroy()
            end
        end
    end
end)

-- SpeedHack kiểu Rayfield (thanh trượt + toggle)
MainSection:NewSlider("Tốc độ di chuyển", "Giá trị từ 0 đến 500", 500, 0, 1, function(v)
    state.speedValue = v
    if state.speedHack and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v
    end
end)
MainSection:NewToggle("Bật SpeedHack", "Áp dụng tốc độ đã chọn", function(v)
    state.speedHack = v
    if v then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = state.speedValue
        end
    else
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = 16
        end
    end
end)

-- Teleport đến vị trí nhìn
MainSection:NewSlider("Khoảng cách Teleport", "Số studs về phía trước", 50, 1, 1, function(v)
    state.teleportDistance = v
end)
MainSection:NewButton("Teleport tới điểm nhìn", "Dịch chuyển theo hướng camera", function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local targetPos = Camera.CFrame.Position + Camera.CFrame.LookVector * state.teleportDistance
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(targetPos)
    end
end)

-- Nút thoát menu (không cần, dùng phím Insert bên dưới)

-- Vòng lặp ESP tự động
RunService.RenderStepped:Connect(function()
    if not state.espFood and not state.espCraft then return end
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end

    local root = LocalPlayer.Character.HumanoidRootPart

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("MeshPart") or obj:IsA("Tool") then
            local nameLower = string.lower(obj.Name)
            local isFood = nameLower:find("food") or nameLower:find("apple") or nameLower:find("bread") or nameLower:find("can") or nameLower:find("box") or nameLower:find("pizza")
            local isCraft = nameLower:find("craft") or nameLower:find("ingredient") or nameLower:find("metal") or nameLower:find("wood") or nameLower:find("scrap") or nameLower:find("plank")

            if (state.espFood and isFood) or (state.espCraft and isCraft) then
                if not obj:FindFirstChild("ESP_Food") and not obj:FindFirstChild("ESP_Craft") then
                    local bill = Instance.new("BillboardGui")
                    bill.Name = (isFood and "ESP_Food") or "ESP_Craft"
                    bill.Size = UDim2.new(0, 220, 0, 60)
                    bill.AlwaysOnTop = true
                    bill.Adornee = obj

                    local label = Instance.new("TextLabel", bill)
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = isFood and Color3.new(0, 1, 0) or Color3.new(1, 1, 0)
                    label.TextStrokeTransparency = 0.3
                    label.Font = Enum.Font.SourceSansBold
                    label.TextSize = 15
                    label.Text = obj.Name .. "\n" .. tostring((obj.Position - root.Position).Magnitude) .. "m"

                    bill.Parent = obj
                end
            end
        end
    end
end)

-- Phím Insert bật/tắt menu
UserInput.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    if input.KeyCode == Enum.KeyCode.Insert then
        state.menuOpen = not state.menuOpen
        if state.menuOpen then
            Window:Open()
        else
            Window:Close()
        end
    end

    if input.KeyCode == Enum.KeyCode.End then
        -- Hủy toàn bộ
        Window:Destroy()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BillboardGui") and (obj.Name == "ESP_Food" or obj.Name == "ESP_Craft") then
                obj:Destroy()
            end
        end
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = 16
        end
        script:Destroy()
    end
end)

-- Mở menu mặc định
Window:Open()
