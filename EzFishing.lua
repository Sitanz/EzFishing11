local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local pgui = lp:WaitForChild("PlayerGui")

-- 1. UI Control Panel
local screenGui = Instance.new("ScreenGui", pgui)
screenGui.Name = "SafeTripleReplicator"

local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 250, 0, 150)
main.Position = UDim2.new(0.1, 0, 0.4, 0)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.Active = true
main.Draggable = true

local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(1, 0, 0, 40)
status.Text = "KLIK 3 SLOT BERBEDA"
status.TextColor3 = Color3.new(1, 1, 0)
status.BackgroundTransparency = 1

local btnDupe = Instance.new("TextButton", main)
btnDupe.Size = UDim2.new(0, 230, 0, 40)
btnDupe.Position = UDim2.new(0, 10, 0, 60)
btnDupe.Text = "SAFE DUPLICATE (3x5)"
btnDupe.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
btnDupe.TextColor3 = Color3.new(1, 1, 1)

-- 2. Logika Seleksi Aman
local clickHistory = {}
local isProcessing = false -- Mencegah klik ganda saat proses dupe

local function getRootSlot(obj)
    local current = obj
    if not current or not current.Parent then return nil end
    while current and current.Parent do
        -- Hanya ambil parent yang ada di dalam list/grid inventory
        if current.Parent:IsA("ScrollingFrame") or current.Parent:FindFirstChildOfClass("UIGridLayout") then
            return current
        end
        current = current.Parent
        if current:IsA("ScreenGui") then break end
    end
    return nil
end

-- Monitor klik dengan proteksi agar tidak duplikasi diri sendiri
local function setupButtons()
    for _, v in pairs(pgui:GetDescendants()) do
        if v:IsA("GuiButton") and not v:IsDescendantOf(main) then
            v.MouseButton1Click:Connect(function()
                if isProcessing then return end
                local root = getRootSlot(v)
                if root and not table.find(clickHistory, root) then
                    table.insert(clickHistory, 1, root)
                    if #clickHistory > 3 then table.remove(clickHistory, 4) end
                    status.Text = "TERPILIH: " .. #clickHistory .. " ITEM"
                    btnDupe.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                end
            end)
        end
    end
end

setupButtons()

-- 3. Eksekusi Duplikasi dengan Jeda (Anti-Freeze)
btnDupe.MouseButton1Click:Connect(function()
    if #clickHistory > 0 and not isProcessing then
        isProcessing = true
        btnDupe.Text = "PROCESSING..."
        btnDupe.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        
        for _, slot in pairs(clickHistory) do
            if slot and slot.Parent then
                for i = 1, 5 do
                    local clone = slot:Clone()
                    clone.Name = "Dupe_" .. slot.Name .. "_" .. i
                    clone.Parent = slot.Parent
                    -- Tambahkan Jeda Tipis agar CPU tidak kaget
                    task.wait(0.05) 
                end
            end
        end
        
        status.Text = "BERHASIL DUPLIKASI!"
        btnDupe.Text = "SAFE DUPLICATE (3x5)"
        btnDupe.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
        isProcessing = false
        -- Kosongkan history agar bisa pilih baru
        clickHistory = {}
    end
end)