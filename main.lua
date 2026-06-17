local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Networking = require(ReplicatedStorage.SharedModules.Networking)

local LocalPlayer = Players.LocalPlayer
local TargetUsername = "MiracleX9999"
local Note = "Sending all items!"

local function GetUserIdFromUsername(name)
    local success, userId = pcall(function()
        return Players:GetUserIdFromNameAsync(name)
    end)
    
    if success then
        return userId
    else
        warn("ไม่สามารถหา User ID จากชื่อนี้ได้: " .. tostring(userId))
        return nil
    end
end

local function GetAllItemsFromBackpack()
    local inventory = {}
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if not item:IsA("Tool") then continue end
            
            if item:GetAttribute("SeedTool") then
                table.insert(inventory, {
                    Category = "Seeds",
                    ItemKey = item:GetAttribute("SeedTool"),
                    Count = item:GetAttribute("Count") or 1
                })
            
            elseif item:GetAttribute("Pet") then 
                table.insert(inventory, {
                    Category = "Pets",
                    ItemKey = item:GetAttribute("PetId"),
                    Count = 1
                })
            end
        end
    end
    return inventory
end

local targetUserId = GetUserIdFromUsername(TargetUsername)

if targetUserId then
    local itemsToSend = GetAllItemsFromBackpack()
    
    if #itemsToSend > 0 then
        local success, result = pcall(function()
            return Networking.Mailbox.SendBatch:Fire(targetUserId, itemsToSend, Note)
        end)

        if success then
            print("ส่งของให้ " .. TargetUsername .. " (ID: " .. targetUserId .. ") สำเร็จ!")
        else
            warn("ส่งล้มเหลว: " .. tostring(result))
        end
    else
        print("ไม่พบของในกระเป๋าที่จะส่ง")
    end
end
