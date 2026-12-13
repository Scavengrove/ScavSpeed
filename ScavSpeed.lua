local frame = CreateFrame("Frame", "ScavSpeedFrame", UIParent)
frame:SetSize(90, 36)
frame:SetPoint("CENTER")
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")

local bg = frame:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0, 0, 0, 0.85)
local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
text:SetPoint("CENTER")
text:SetTextColor(1, 1, 1)
text:SetText("0%")

frame:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, x, y = self:GetPoint()
    ScavSpeedDB = { point = point, relativePoint = relativePoint, x = x, y = y }
end)
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self)
    if type(ScavSpeedDB) == "table" and ScavSpeedDB.point then
        self:ClearAllPoints()
        self:SetPoint(ScavSpeedDB.point, UIParent, ScavSpeedDB.relativePoint, ScavSpeedDB.x, ScavSpeedDB.y)
    end
end)
local elapsedTotal = 0
local lastSpeed
frame:SetScript("OnUpdate", function(self, elapsed)
    elapsedTotal = elapsedTotal + elapsed
    if elapsedTotal < 0.05 then return end
    elapsedTotal = 0
    local ok, speed = pcall(function()
        local raw = GetUnitSpeed("player")
        if issecretvalue and issecretvalue(raw) then return nil end
        if type(raw) ~= "number" then return nil end
        return math.floor(raw / 7 * 100 + 0.5)
    end)
    if not ok or speed == nil then
        if lastSpeed ~= nil then
            text:SetText("--%")
            lastSpeed = nil
        else
            text:SetText("--%")
        end
        return
    end
    if speed ~= lastSpeed then
        text:SetText(speed .. "%")
        lastSpeed = speed
    end
end)
