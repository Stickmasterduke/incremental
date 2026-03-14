--[[
	DataStoreHandler.server.lua
	Location: ServerScriptService/DataStoreHandler
	Type: Script (Server)

	Handles all DataStoreService operations.
	- Loads player data on join (with retry)
	- Auto-saves every 60 seconds
	- Saves on player leave
	- Saves all on game shutdown (BindToClose)
	- Exposes API for MainServer to call Save/Load
]]

local DataStoreService = game:GetService("DataStoreService")
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules           = ReplicatedStorage:WaitForChild("Modules")
local PlayerDataModule  = require(Modules:WaitForChild("PlayerDataModule"))

---------------------------------------------------------------------------
-- Constants
---------------------------------------------------------------------------
local STORE_NAME       = "SoulSurgeaData_v1"
local AUTO_SAVE_INTERVAL = 60  -- seconds
local MAX_RETRIES      = 3
local RETRY_DELAY      = 2

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
local dataStore = DataStoreService:GetDataStore(STORE_NAME)
local playerDataCache = {}   -- [Player] = data table

-- Share the REFERENCE (not a copy) so MainServer uses the same table
shared.PlayerDataCache = playerDataCache

---------------------------------------------------------------------------
-- Retry wrapper
---------------------------------------------------------------------------
local function tryCall(func, ...)
	local args = {...}
	for attempt = 1, MAX_RETRIES do
		local ok, result = pcall(function()
			return func(unpack(args))
		end)
		if ok then return true, result end
		warn("[DataStore] Attempt " .. attempt .. " failed: " .. tostring(result))
		if attempt < MAX_RETRIES then
			task.wait(RETRY_DELAY)
		end
	end
	return false, nil
end

---------------------------------------------------------------------------
-- Load
---------------------------------------------------------------------------
local function loadPlayerData(player)
	local key = "Player_" .. player.UserId
	local success, saved = tryCall(function()
		return dataStore:GetAsync(key)
	end)

	local data
	if success and saved then
		data = PlayerDataModule.Deserialize(saved)
		print("[DataStore] Loaded data for " .. player.Name)
	else
		data = PlayerDataModule.CreateDefault()
		print("[DataStore] Created default data for " .. player.Name)
	end

	playerDataCache[player] = data
	return data
end

---------------------------------------------------------------------------
-- Save
---------------------------------------------------------------------------
local function savePlayerData(player)
	local data = playerDataCache[player]
	if not data then return end

	local key = "Player_" .. player.UserId
	local serialized = PlayerDataModule.Serialize(data)

	local success, _ = tryCall(function()
		dataStore:SetAsync(key, serialized)
	end)

	if success then
		-- silent success in production
	else
		warn("[DataStore] Failed to save data for " .. player.Name)
	end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
Players.PlayerAdded:Connect(function(player)
	loadPlayerData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
	playerDataCache[player] = nil
end)

-- Auto-save loop
task.spawn(function()
	while true do
		task.wait(AUTO_SAVE_INTERVAL)
		for player, _ in pairs(playerDataCache) do
			if player.Parent then  -- still in game
				task.spawn(savePlayerData, player)
			end
		end
	end
end)

-- Save all on shutdown
game:BindToClose(function()
	for player, _ in pairs(playerDataCache) do
		task.spawn(savePlayerData, player)
	end
	task.wait(3)  -- give DataStore calls time to complete
end)

---------------------------------------------------------------------------
-- Expose cache to other server scripts via shared table
---------------------------------------------------------------------------
-- Using a BindableFunction so MainServer can request the cache reference
local getDataFunc = Instance.new("BindableFunction")
getDataFunc.Name = "GetPlayerDataCache"
getDataFunc.Parent = game:GetService("ServerScriptService")

getDataFunc.OnInvoke = function()
	return playerDataCache
end

-- Also expose a save trigger
local saveFunc = Instance.new("BindableFunction")
saveFunc.Name = "ForceSavePlayer"
saveFunc.Parent = game:GetService("ServerScriptService")

saveFunc.OnInvoke = function(player)
	savePlayerData(player)
	return true
end

print("[DataStore] DataStoreHandler initialised.")
