--[[
	MainServer.server.luau
	Location: ServerScriptService/MainServer
	Added: Raid system (Gojo boss, 5min cooldown, tokens, IV drop),
	       Clan rolling system, Raid leaderboard, Raid shop.
]]

local Players             = game:GetService("Players")
local ReplicatedStorage   = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local DataStoreService    = game:GetService("DataStoreService")
local RunService          = game:GetService("RunService")

local playerDataCache
repeat task.wait(0.1) until shared.PlayerDataCache
playerDataCache = shared.PlayerDataCache
print("[MainServer] Got PlayerDataCache.")

local Modules           = ReplicatedStorage:WaitForChild("Modules")
local PlayerDataModule  = require(Modules:WaitForChild("PlayerDataModule"))
local CombatModule      = require(Modules:WaitForChild("CombatModule"))
local EnemyConfig       = require(Modules:WaitForChild("EnemyConfig"))
local MoveConfig        = require(Modules:WaitForChild("MoveConfig"))
local WorkerConfig      = require(Modules:WaitForChild("WorkerConfig"))
local ProgressionConfig = require(Modules:WaitForChild("ProgressionConfig"))
local LevelConfig       = require(Modules:WaitForChild("LevelConfig"))
local ItemConfig        = require(Modules:WaitForChild("ItemConfig"))
local StoryConfig       = require(Modules:WaitForChild("StoryConfig"))
local ClanConfig        = require(Modules:WaitForChild("ClanConfig"))

---------------------------------------------------------------------------
-- Raid constants
---------------------------------------------------------------------------
local RAID_COOLDOWN_SEC   = 300   -- 5 minutes
local RAID_WIN_TOKENS     = 15
local RAID_PART_TOKENS    = 5    -- participation (any damage)
local RAID_IV_DROP_CHANCE = 0.01  -- 1%
local RAID_IV_COOLDOWN    = 4     -- Gojo uses IV every N player moves

-- Gojo's battle quips, indexed by context
local GOJO_QUIPS = {
	PlayerAttacks = {
		"\"Hm. You're aiming for the gaps in Infinity. Smart. Wrong, but smart.\"",
		"\"Oh, that one actually grazed me. Don't tell anyone.\"",
		"\"You've got good instincts. They're just a few orders of magnitude short.\"",
		"\"I felt that one in my pinky. Literally just my pinky.\"",
		"\"Keep going. You're somewhere between entertaining and threatening. Closer to entertaining.\"",
		"\"That technique's getting sharper. I'm taking notes.\"",
		"\"One in every few thousand people has eyes like that. You know what you're aiming for, not just what's there.\"",
		"\"The gap you just found? I closed it already. But you found it. That matters.\"",
		"\"You're adapting faster than anyone I've fought since Toji. I'm not comparing you to Toji. He had no cursed energy. But still.\"",
		"\"See, THIS is why I agreed to be the raid boss. Everyone else is boring.\"",
	};
	GojoAttacks = {
		"\"Hollow Purple is overkill. I know. I still used it.\"",
		"\"Red. Simple. I'm almost disappointed by how simple it needed to be.\"",
		"\"Blue alone isn't even trying. But for you, right now, it's plenty.\"",
		"\"I could've ended this three moves ago. I'm giving you time to impress me. Use it.\"",
		"\"That's the ceiling for most people. You're going to need to become the exception.\"",
		"\"I'm using about eight percent of what I'd use on Sukuna. Adjust accordingly.\"",
		"\"Don't think about surviving. Think about what comes after surviving. That's where the real technique is.\"",
	};
	InfiniteVoid = {
		"\"Domain Expansion: Infinite Void. Every piece of information in the universe, delivered directly to your nervous system. Don't worry \x97 it only feels like eternity.\"",
		"\"Infinite Void. I know it's not fair. I know. I also don't particularly care.\"",
		"\"The thing about Infinite Void is that it doesn't hurt, exactly. It just\xe2\x80\x94 saturates. You'll understand in a moment.\"",
		"\"This is the only move I use that I feel slightly guilty about. Slightly.\"",
	};
	PhaseTransitions = {
		["25"] = "\"Alright. You've pushed me past a quarter of my real output. That's further than most people get in a lifetime.\"";
		["50"] = "\"Fifty percent. You've done something no one in the past thirty years has managed: made me think. Genuinely think, mid-fight.\"";
		["75"] = "\"Three quarters. I'm going to be honest with you \x97 I'm not sure exactly where my ceiling is. I'm looking forward to finding out.\"";
	};
	VictoryLines = {
		"\"You did it. You actually did it. I need a minute.\"",
		"\"In thirty-three years of life, including the part where I could see the future probability of every technique\xe2\x80\x94 I did not see this coming. Well done.\"",
		"\"You know what the funniest part is? I wasn't even holding back for the last three moves. That was real. And you still won.\"",
	};
	DefeatLines = {
		"\"I'm fine. I'm completely fine. There's just something in both my eyes simultaneously.\"",
		"\"I won't forget this. Not in a threatening way. In the way that means it was worth remembering.\"",
	};
}

local function pickGojoQuip(category)
	local pool = GOJO_QUIPS[category]
	if not pool or #pool == 0 then return "" end
	return pool[math.random(1, #pool)]
end

local GOJO_DEF = {
	Id       = "gojo_satoru_raid";
	Name     = "Gojo Satoru";
	Health   = 250000;
	Attack   = 1;
	Defense  = 50;
	Speed    = 50;
	IsBoss   = true;
	YenReward     = 2000000;
	EssenceReward = 200;
	FragmentChance= 5;
	Loot = {};
}

-- In-memory raid leaderboard (top 100 by damage this server session)
-- For cross-server persistence use a DataStore (shown below)
local raidLeaderboardStore = DataStoreService:GetDataStore("RaidLeaderboard_v1")
local raidLeaderboard = {}  -- { {Name, Damage} } sorted desc, top 100

local function loadLeaderboard()
	local ok, data = pcall(function()
		return raidLeaderboardStore:GetAsync("top100")
	end)
	if ok and data then raidLeaderboard = data end
end

local function saveLeaderboard()
	pcall(function()
		raidLeaderboardStore:SetAsync("top100", raidLeaderboard)
	end)
end

local function updateLeaderboard(name, damage)
	-- Remove old entry for this player
	for i = #raidLeaderboard, 1, -1 do
		if raidLeaderboard[i].Name == name then
			table.remove(raidLeaderboard, i); break
		end
	end
	table.insert(raidLeaderboard, { Name=name; Damage=damage })
	table.sort(raidLeaderboard, function(a,b) return a.Damage > b.Damage end)
	if #raidLeaderboard > 100 then
		raidLeaderboard[101] = nil
	end
	saveLeaderboard()
end

task.spawn(loadLeaderboard)

---------------------------------------------------------------------------
-- Events folder
---------------------------------------------------------------------------
local eventsFolder = Instance.new("Folder")
eventsFolder.Name   = "Events"
eventsFolder.Parent = ReplicatedStorage

local function makeRemote(cls, name)
	local r = Instance.new(cls); r.Name=name; r.Parent=eventsFolder; return r
end

-- Client ? Server
local doWorkEvent            = makeRemote("RemoteEvent",    "DoWork")
local buyWorkerEvent         = makeRemote("RemoteEvent",    "BuyWorker")
local buyWorkUpgradeEvent    = makeRemote("RemoteEvent",    "BuyWorkUpgrade")
local buyStatUpgradeEvent    = makeRemote("RemoteEvent",    "BuyStatUpgrade")
local startCombatEvent       = makeRemote("RemoteEvent",    "StartCombat")
local startStoryCombatEvent  = makeRemote("RemoteEvent",    "StartStoryCombat")
local combatMoveEvent        = makeRemote("RemoteEvent",    "CombatMove")
local equipMoveEvent         = makeRemote("RemoteEvent",    "EquipMove")
local unequipMoveEvent       = makeRemote("RemoteEvent",    "UnequipMove")
local buyMoveEvent           = makeRemote("RemoteEvent",    "BuyMove")
local useItemEvent           = makeRemote("RemoteEvent",    "UseItem")
local startRaidEvent         = makeRemote("RemoteEvent",    "StartRaid")
local raidMoveEvent          = makeRemote("RemoteEvent",    "RaidMove")
local rollClanEvent          = makeRemote("RemoteEvent",    "RollClan")
local buyRaidItemEvent       = makeRemote("RemoteEvent",    "BuyRaidItem")

-- Server ? Client
local updateDataEvent        = makeRemote("RemoteEvent",    "UpdateData")
local combatStartedEvent     = makeRemote("RemoteEvent",    "CombatStarted")
local combatTurnEvent        = makeRemote("RemoteEvent",    "CombatTurn")
local combatEndEvent         = makeRemote("RemoteEvent",    "CombatEnd")
local notifyEvent            = makeRemote("RemoteEvent",    "Notify")
local levelUpEvent           = makeRemote("RemoteEvent",    "LevelUp")
local itemDropEvent          = makeRemote("RemoteEvent",    "ItemDrop")
local storyChapterCompleteEvent = makeRemote("RemoteEvent","StoryChapterComplete")
local raidStartedEvent       = makeRemote("RemoteEvent",    "RaidStarted")
local raidTurnEvent          = makeRemote("RemoteEvent",    "RaidTurn")
local raidEndEvent           = makeRemote("RemoteEvent",    "RaidEnd")
local raidUpdateEvent        = makeRemote("RemoteEvent",    "RaidUpdate")

-- Remote Functions
local getDataFunc            = makeRemote("RemoteFunction", "GetData")
local getRaidLeaderboardFunc = makeRemote("RemoteFunction", "GetRaidLeaderboard")
local getRaidCooldownFunc    = makeRemote("RemoteFunction", "GetRaidCooldown")

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
local activeCombats  = {}  -- [player] = {state, enemyDef, isStory, chapterId, isReplay}
local activeRaids    = {}  -- [player] = {state, damageDealt, moveCount, lastIVTurn}
local lastWorkTime   = {}
local raidCooldowns  = {}  -- [player] = tick() when last raid started

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function getData(player)
	if not playerDataCache then return nil end
	return playerDataCache[player]
end

local function sendUpdate(player)
	local data = getData(player)
	if data then updateDataEvent:FireClient(player, data) end
end

getDataFunc.OnServerInvoke = function(player)
	local attempts = 0
	while not getData(player) and attempts < 40 do
		task.wait(0.25); attempts = attempts + 1
	end
	return getData(player)
end

getRaidLeaderboardFunc.OnServerInvoke = function()
	return raidLeaderboard
end

getRaidCooldownFunc.OnServerInvoke = function(player)
	local last = raidCooldowns[player] or 0
	local remaining = math.max(0, RAID_COOLDOWN_SEC - (tick() - last))
	return remaining
end

---------------------------------------------------------------------------
-- XP / Level
---------------------------------------------------------------------------
local function grantXP(player, amount)
	local data = getData(player)
	if not data then return end
	local LevelConfig = require(Modules:WaitForChild("LevelConfig"))
	data.XP = data.XP + amount
	while true do
		local needed = LevelConfig.XPToNextLevel(data.Level)
		if needed == math.huge or data.XP < needed then break end
		data.XP    = data.XP - needed
		data.Level = data.Level + 1
		levelUpEvent:FireClient(player, data.Level)
		notifyEvent:FireClient(player, "? Level Up! Now Level "..data.Level, Color3.fromRGB(255,215,0))
		-- Level-up item drop every 5 levels
		if data.Level % 5 == 0 then
			local rarity = ItemConfig.RollRarity(2)
			local item   = ItemConfig.RollItemAtRarity(rarity)
			if item then
				if not data.Inventory[item.Id] then data.Inventory[item.Id] = 0 end
				data.Inventory[item.Id] = data.Inventory[item.Id] + 1
				itemDropEvent:FireClient(player, item.Id, "levelup")
			end
		end
	end
end

---------------------------------------------------------------------------
-- WORK
---------------------------------------------------------------------------
doWorkEvent.OnServerEvent:Connect(function(player)
	local data = getData(player); if not data then return end
	local now  = tick()
	local last = lastWorkTime[player] or 0
	if (now - last) < WorkerConfig.ManualWork.CooldownSec then return end
	lastWorkTime[player] = now
	local incomeMult = ItemConfig.GetBoostMultiplier(data.ActiveBoosts, "IncomeMult")
	local yen = math.floor(PlayerDataModule.GetWorkYen(data) * incomeMult)
	data.Yen         = data.Yen + yen
	data.LifetimeYen = data.LifetimeYen + yen
	data.TotalWorked = data.TotalWorked + 1
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- BUY WORKER
---------------------------------------------------------------------------
buyWorkerEvent.OnServerEvent:Connect(function(player, workerId)
	local data = getData(player); if not data then return end
	local wDef = WorkerConfig.GetWorkerById(workerId); if not wDef then return end
	local rank = ProgressionConfig.GetRankForYen(data.LifetimeYen)
	if rank.Index < wDef.RequiredRank then
		notifyEvent:FireClient(player,"Rank too low!",Color3.fromRGB(255,80,80)); return
	end
	local owned = data.WorkersOwned[workerId] or 0
	local cost  = WorkerConfig.GetCost(wDef, owned)
	if data.Yen < cost then
		notifyEvent:FireClient(player,"Not enough Yen!",Color3.fromRGB(255,80,80)); return
	end
	data.Yen = data.Yen - cost
	data.WorkersOwned[workerId] = owned + 1
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- BUY WORK UPGRADE
---------------------------------------------------------------------------
buyWorkUpgradeEvent.OnServerEvent:Connect(function(player, upgradeId)
	local data = getData(player); if not data then return end
	local upg  = WorkerConfig.GetUpgradeById(upgradeId); if not upg then return end
	local rank = ProgressionConfig.GetRankForYen(data.LifetimeYen)
	if rank.Index < upg.RequiredRank then
		notifyEvent:FireClient(player,"Rank too low!",Color3.fromRGB(255,80,80)); return
	end
	local lvl = data.WorkUpgradeLevels[upgradeId] or 0
	if lvl >= upg.MaxLevel then
		notifyEvent:FireClient(player,"Max level!",Color3.fromRGB(255,200,80)); return
	end
	local costYen, costEss = WorkerConfig.GetUpgradeCost(upg, lvl)
	if data.Yen < costYen or data.SoulEssence < costEss then
		notifyEvent:FireClient(player,"Not enough currency!",Color3.fromRGB(255,80,80)); return
	end
	data.Yen         = data.Yen - costYen
	data.SoulEssence = data.SoulEssence - costEss
	data.WorkUpgradeLevels[upgradeId] = lvl + 1
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- BUY STAT UPGRADE
---------------------------------------------------------------------------
buyStatUpgradeEvent.OnServerEvent:Connect(function(player, upgradeId)
	local data = getData(player); if not data then return end
	local upg  = ProgressionConfig.GetStatUpgradeById(upgradeId); if not upg then return end
	local lvl  = data.StatLevels[upgradeId] or 0
	if lvl >= upg.MaxLevel then
		notifyEvent:FireClient(player,"Max level!",Color3.fromRGB(255,200,80)); return
	end
	local cost = ProgressionConfig.GetStatUpgradeCost(upg, lvl)
	if data.Yen < cost then
		notifyEvent:FireClient(player,"Not enough Yen!",Color3.fromRGB(255,80,80)); return
	end
	data.Yen = data.Yen - cost
	data.StatLevels[upgradeId] = lvl + 1
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- BUY MOVE
---------------------------------------------------------------------------
buyMoveEvent.OnServerEvent:Connect(function(player, moveId)
	local data    = getData(player); if not data then return end
	local moveDef = MoveConfig.GetById(moveId); if not moveDef then return end
	for _, id in ipairs(data.OwnedMoves) do
		if id == moveId then
			notifyEvent:FireClient(player,"Already owned!",Color3.fromRGB(255,200,80)); return
		end
	end
	if moveDef.CostYen == 0 and moveDef.CostEssence == 0 then
		notifyEvent:FireClient(player,"Drop only!",Color3.fromRGB(255,200,80)); return
	end
	if data.Yen < moveDef.CostYen or data.SoulEssence < moveDef.CostEssence then
		notifyEvent:FireClient(player,"Not enough currency!",Color3.fromRGB(255,80,80)); return
	end
	data.Yen         = data.Yen - moveDef.CostYen
	data.SoulEssence = data.SoulEssence - moveDef.CostEssence
	table.insert(data.OwnedMoves, moveId)
	notifyEvent:FireClient(player,"Learned "..moveDef.Name.."!",Color3.fromRGB(80,255,120))
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- EQUIP / UNEQUIP
---------------------------------------------------------------------------
equipMoveEvent.OnServerEvent:Connect(function(player, moveId)
	local data = getData(player); if not data then return end
	local owned = false
	for _, id in ipairs(data.OwnedMoves) do if id == moveId then owned=true; break end end
	if not owned then return end
	for _, id in ipairs(data.EquippedMoves) do if id == moveId then return end end
	if #data.EquippedMoves >= 4 then
		notifyEvent:FireClient(player,"Unequip a move first!",Color3.fromRGB(255,200,80)); return
	end
	table.insert(data.EquippedMoves, moveId)
	sendUpdate(player)
end)

unequipMoveEvent.OnServerEvent:Connect(function(player, moveId)
	local data = getData(player); if not data then return end
	for i, id in ipairs(data.EquippedMoves) do
		if id == moveId then table.remove(data.EquippedMoves, i); break end
	end
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- USE ITEM
---------------------------------------------------------------------------
useItemEvent.OnServerEvent:Connect(function(player, itemId)
	local data = getData(player); if not data then return end
	if not data.Inventory[itemId] or data.Inventory[itemId] <= 0 then return end
	local iDef = ItemConfig.GetById(itemId); if not iDef then return end
	data.Inventory[itemId]    = data.Inventory[itemId] - 1
	data.ActiveBoosts[itemId] = true
	notifyEvent:FireClient(player,"Used "..iDef.Name.."!",Color3.fromRGB(80,255,160))
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- finishCombat
---------------------------------------------------------------------------
local function finishCombat(player)
	local combat = activeCombats[player]; if not combat then return end
	local state   = combat.state
	local enemyDef= combat.enemyDef
	local data    = getData(player); if not data then activeCombats[player]=nil; return end

	local rewards = { Yen=0; SoulEssence=0; SpiritFragments=0; MoveDrop=nil; XP=0 }

	if state.Winner == "Player" then
		local r = CombatModule.GetRewards(state, enemyDef, data)
		rewards.Yen            = r.Yen
		rewards.SoulEssence    = r.SoulEssence
		rewards.SpiritFragments= r.SpiritFragments
		rewards.MoveDrop       = r.MoveDrop

		data.Yen             = data.Yen + rewards.Yen
		data.LifetimeYen     = data.LifetimeYen + rewards.Yen
		data.SoulEssence     = data.SoulEssence + rewards.SoulEssence
		data.SpiritFragments = data.SpiritFragments + rewards.SpiritFragments
		data.Wins            = data.Wins + 1
		data.WinStreak       = data.WinStreak + 1
		if data.WinStreak > data.BestStreak then data.BestStreak = data.WinStreak end
		if enemyDef.IsBoss then data.BossKills = data.BossKills + 1 end

		if rewards.MoveDrop then
			local alreadyOwned = false
			for _, id in ipairs(data.OwnedMoves) do if id == rewards.MoveDrop then alreadyOwned=true; break end end
			if not alreadyOwned then
				table.insert(data.OwnedMoves, rewards.MoveDrop)
			else
				rewards.MoveDrop = nil
			end
		end

		-- Item drop
		if math.random() < ItemConfig.CombatDropChance then
			local rarity = ItemConfig.RollRarity()
			local item   = ItemConfig.RollItemAtRarity(rarity)
			if item then
				if not data.Inventory[item.Id] then data.Inventory[item.Id] = 0 end
				data.Inventory[item.Id] = data.Inventory[item.Id] + 1
				rewards.ItemDrop = item.Id
				itemDropEvent:FireClient(player, item.Id, "combat")
			end
		end

		-- XP
		local xpGain = math.floor(enemyDef.YenReward * 0.5 + 100)
		local xpMult = ItemConfig.GetBoostMultiplier(data.ActiveBoosts, "XPMult")
		xpGain = math.floor(xpGain * xpMult)
		rewards.XP = xpGain
		grantXP(player, xpGain)

		-- Story completion
		if combat.isStory and not combat.isReplay then
			local chapter = StoryConfig.GetChapter(combat.chapterId)
			if chapter and not data.StoryProgress[combat.chapterId] then
				data.StoryProgress[combat.chapterId] = true
				data.Yen             = data.Yen + (chapter.Rewards.Yen or 0)
				data.LifetimeYen     = data.LifetimeYen + (chapter.Rewards.Yen or 0)
				data.SoulEssence     = data.SoulEssence + (chapter.Rewards.SoulEssence or 0)
				data.SpiritFragments = data.SpiritFragments + (chapter.Rewards.SpiritFragments or 0)
				grantXP(player, chapter.Rewards.XP or 0)
				storyChapterCompleteEvent:FireClient(player, combat.chapterId, chapter.DialogueAfter, chapter.Rewards)
				notifyEvent:FireClient(player, "? Chapter "..combat.chapterId.." Complete! +"..chapter.Rewards.Yen.."¥", Color3.fromRGB(255,215,0))
			end
		end
	else
		data.Losses    = data.Losses + 1
		data.WinStreak = 0
	end

	combatEndEvent:FireClient(player, { Winner=state.Winner; Rewards=rewards })
	activeCombats[player] = nil
	sendUpdate(player)
end

---------------------------------------------------------------------------
-- FREE COMBAT
---------------------------------------------------------------------------
startCombatEvent.OnServerEvent:Connect(function(player)
	local data = getData(player); if not data then return end
	if activeCombats[player] then
		notifyEvent:FireClient(player,"Already in combat!",Color3.fromRGB(255,200,80)); return
	end
	if #data.EquippedMoves == 0 then
		notifyEvent:FireClient(player,"Equip a move first!",Color3.fromRGB(255,80,80)); return
	end
	local rank     = ProgressionConfig.GetRankForYen(data.LifetimeYen)
	local enemyDef = EnemyConfig.PickRandom(rank.MaxEnemyTier)
	local stats    = PlayerDataModule.GetEffectiveStats(data)
	local state    = CombatModule.StartCombat(stats, data.EquippedMoves, enemyDef)
	activeCombats[player] = { state=state; enemyDef=enemyDef; isStory=false }
	combatStartedEvent:FireClient(player, {
		EnemyName=enemyDef.Name; EnemyTier=enemyDef.Tier; EnemyMaxHP=enemyDef.Health;
		EnemyHP=enemyDef.Health; EnemyIsBoss=enemyDef.IsBoss;
		PlayerMaxHP=stats.MaxHealth; PlayerHP=stats.MaxHealth;
		EquippedMoves=data.EquippedMoves; IsStory=false;
	})
end)

---------------------------------------------------------------------------
-- STORY COMBAT
---------------------------------------------------------------------------
startStoryCombatEvent.OnServerEvent:Connect(function(player, chapterId)
	local data = getData(player); if not data then return end
	if activeCombats[player] then
		notifyEvent:FireClient(player,"Already in combat!",Color3.fromRGB(255,200,80)); return
	end
	if #data.EquippedMoves == 0 then
		notifyEvent:FireClient(player,"Equip a move first!",Color3.fromRGB(255,80,80)); return
	end
	local chapter = StoryConfig.GetChapter(chapterId); if not chapter then return end
	if chapterId > 1 and not (data.StoryProgress[chapterId - 1] == true) then
		notifyEvent:FireClient(player,"Complete Chapter "..(chapterId-1).." first!",Color3.fromRGB(255,100,100)); return
	end
	local isReplay = data.StoryProgress[chapterId] == true
	local enemyDef = EnemyConfig.GetById(chapter.EnemyId); if not enemyDef then return end
	local stats    = PlayerDataModule.GetEffectiveStats(data)
	local state    = CombatModule.StartCombat(stats, data.EquippedMoves, enemyDef)
	activeCombats[player] = { state=state; enemyDef=enemyDef; isStory=true; chapterId=chapterId; isReplay=isReplay }
	combatStartedEvent:FireClient(player, {
		EnemyName=enemyDef.Name; EnemyTier=enemyDef.Tier; EnemyMaxHP=enemyDef.Health;
		EnemyHP=enemyDef.Health; EnemyIsBoss=enemyDef.IsBoss;
		PlayerMaxHP=stats.MaxHealth; PlayerHP=stats.MaxHealth;
		EquippedMoves=data.EquippedMoves; IsStory=true; ChapterId=chapterId;
	})
end)

---------------------------------------------------------------------------
-- COMBAT MOVES
---------------------------------------------------------------------------
combatMoveEvent.OnServerEvent:Connect(function(player, moveId)
	local combat = activeCombats[player]; if not combat then return end
	local state  = combat.state
	local valid  = false
	for _, id in ipairs(state.EquippedMoves) do if id == moveId then valid=true; break end end
	if not valid then return end

	local playerResult = CombatModule.ProcessPlayerTurn(state, moveId)
	combatTurnEvent:FireClient(player, playerResult)
	if state.Winner then task.wait(0.3); finishCombat(player); return end
	task.wait(0.6)
	local enemyResult = CombatModule.ProcessEnemyTurn(state)
	if enemyResult then combatTurnEvent:FireClient(player, enemyResult) end
	if state.Winner then task.wait(0.3); finishCombat(player) end
end)

---------------------------------------------------------------------------
-- RAID SYSTEM
---------------------------------------------------------------------------
startRaidEvent.OnServerEvent:Connect(function(player)
	local data = getData(player); if not data then return end
	if activeRaids[player] or activeCombats[player] then
		notifyEvent:FireClient(player,"Already in a fight!",Color3.fromRGB(255,200,80)); return
	end
	if #data.EquippedMoves == 0 then
		notifyEvent:FireClient(player,"Equip a move first!",Color3.fromRGB(255,80,80)); return
	end
	-- Cooldown check
	local last = raidCooldowns[player] or 0
	local remaining = RAID_COOLDOWN_SEC - (tick() - last)
	if remaining > 0 then
		local mins = math.ceil(remaining/60)
		notifyEvent:FireClient(player,"Raid on cooldown! "..mins.."m remaining.",Color3.fromRGB(255,200,80))
		return
	end
	raidCooldowns[player] = tick()

	local stats = PlayerDataModule.GetEffectiveStats(data)
	local state = CombatModule.StartCombat(stats, data.EquippedMoves, GOJO_DEF)
	state.RaidIVCooldown = 0  -- moves until Gojo's next Infinite Void

	activeRaids[player] = {
		state       = state;
		damageDealt = 0;
		moveCount   = 0;
	}

	raidStartedEvent:FireClient(player, {
		EnemyName   = "Gojo Satoru";
		EnemyMaxHP  = GOJO_DEF.Health;
		EnemyHP     = GOJO_DEF.Health;
		PlayerMaxHP = stats.MaxHealth;
		PlayerHP    = stats.MaxHealth;
		EquippedMoves = data.EquippedMoves;
	})
end)

raidMoveEvent.OnServerEvent:Connect(function(player, moveId)
	local raid = activeRaids[player]; if not raid then return end
	local state = raid.state
	local valid = false
	for _, id in ipairs(state.EquippedMoves) do if id == moveId then valid=true; break end end
	if not valid then return end

	-- Player attacks
	local playerResult = CombatModule.ProcessPlayerTurn(state, moveId)
	local dmg = playerResult.Damage or 0
	raid.damageDealt = raid.damageDealt + dmg
	raid.moveCount   = raid.moveCount  + 1

	playerResult.GojoReaction = pickGojoQuip("PlayerAttacks")
	raidTurnEvent:FireClient(player, playerResult)
	raidUpdateEvent:FireClient(player, { BossHP=state.EnemyHP; DamageDealt=raid.damageDealt })

	if state.Winner == "Player" then
		-- Player killed Gojo
		finishRaid(player, true)
		return
	end

	task.wait(0.5)

	-- Gojo's turn \x97 check IV cooldown
	state.RaidIVCooldown = (state.RaidIVCooldown or 0) + 1
	local enemyResult
	if state.RaidIVCooldown >= RAID_IV_COOLDOWN then
		state.RaidIVCooldown = 0
		local ivDamage = 200000
		state.PlayerHP = math.max(0, state.PlayerHP - ivDamage)
		enemyResult = {
			Turn       = state.Turn + 1;
			Actor      = "Enemy";
			MoveName   = "Domain Expansion: Infinite Void";
			MoveElement= "Void";
			Hit        = true;
			Damage     = ivDamage;
			Crit       = false;
			Effect     = "Stun";
			HealAmount = 0;
			ShieldGain = 0;
			StatusTicks= {};
			PlayerHP   = state.PlayerHP;
			EnemyHP    = state.EnemyHP;
			IsRaidIV   = true;
			GojoQuip   = pickGojoQuip("InfiniteVoid");
		}
	else
		enemyResult = CombatModule.ProcessEnemyTurn(state)
		if enemyResult then
			enemyResult.GojoQuip = pickGojoQuip("GojoAttacks")
		end
	end

	-- Phase transition quips
	local hpPct = math.floor((state.EnemyHP / (GOJO_DEF.Health or 250000)) * 100)
	if not raid.phasesSent then raid.phasesSent = {} end
	for _, threshold in ipairs({"75","50","25"}) do
		if hpPct <= tonumber(threshold) and not raid.phasesSent[threshold] then
			raid.phasesSent[threshold] = true
			if enemyResult then
				enemyResult.GojoQuip = GOJO_QUIPS.PhaseTransitions[threshold]
			end
		end
	end

	if enemyResult then raidTurnEvent:FireClient(player, enemyResult) end
	raidUpdateEvent:FireClient(player, { BossHP=state.EnemyHP; DamageDealt=raid.damageDealt })

	if state.PlayerHP <= 0 or state.Winner == "Enemy" then
		state.Winner = "Enemy"
		task.wait(0.3)
		finishRaid(player, false)
	end
end)

function finishRaid(player, won)
	local raid = activeRaids[player]; if not raid then return end
	local data = getData(player); if not data then activeRaids[player]=nil; return end
	local dmg  = raid.damageDealt

	local tokens  = won and RAID_WIN_TOKENS or (dmg > 0 and RAID_PART_TOKENS or 0)
	local moveDrop = nil

	-- Update highscore
	if dmg > (data.RaidHighscore or 0) then
		data.RaidHighscore = dmg
	end
	updateLeaderboard(player.Name, data.RaidHighscore)

	if won then
		data.Wins     = data.Wins + 1
		-- 1% Infinite Void drop
		if math.random() < RAID_IV_DROP_CHANCE then
			local alreadyOwned = false
			for _, id in ipairs(data.OwnedMoves) do if id=="infinite_void" then alreadyOwned=true; break end end
			if not alreadyOwned then
				table.insert(data.OwnedMoves, "infinite_void")
				moveDrop = "infinite_void"
				notifyEvent:FireClient(player, "?? INFINITE VOID DROPPED!", Color3.fromRGB(160,60,255))
			end
		end
		notifyEvent:FireClient(player, "? RAID WIN! +"..tokens.." Raid Tokens!", Color3.fromRGB(255,215,0))
	else
		if dmg > 0 then
			notifyEvent:FireClient(player, "Raid ended — +"..tokens.." Tokens for participation", Color3.fromRGB(180,180,255))
		end
	end

	data.RaidTokens = data.RaidTokens + tokens

	raidEndEvent:FireClient(player, {
		Won        = won;
		DamageDealt= dmg;
		Tokens     = tokens;
		MoveDrop   = moveDrop;
	})

	activeRaids[player] = nil
	sendUpdate(player)
end

---------------------------------------------------------------------------
-- CLAN ROLLING
---------------------------------------------------------------------------
rollClanEvent.OnServerEvent:Connect(function(player)
	local data = getData(player); if not data then return end
	if (data.ClanRolls or 0) <= 0 then
		notifyEvent:FireClient(player,"No clan rolls remaining!",Color3.fromRGB(255,80,80)); return
	end
	data.ClanRolls = data.ClanRolls - 1
	local clan = ClanConfig.RollClan()
	data.Clan = clan.Id
	notifyEvent:FireClient(player, clan.Icon.." Clan: "..clan.Name.."!", clan.Color)
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- RAID SHOP
---------------------------------------------------------------------------
local RAID_SHOP = {
	{ Id="shop_clan_roll";  Name="Clan Roll";           Cost=10; Type="clanroll"  };
	{ Id="shop_essence_500";Name="Soul Essence ×500";   Cost=20; Type="essence";   Amount=500   };
	{ Id="shop_frag_50";    Name="Spirit Fragments ×50";Cost=15; Type="fragments"; Amount=50    };
	{ Id="shop_rare_item";  Name="Random Rare Item";     Cost=50; Type="item";      Rarity=3    };
	{ Id="shop_epic_item";  Name="Random Epic Item";     Cost=100;Type="item";      Rarity=4    };
	{ Id="shop_leg_item";   Name="Random Legendary Item";Cost=200;Type="item";      Rarity=5    };
}

-- Expose shop to client
local raidShopFolder = Instance.new("Folder")
raidShopFolder.Name  = "RaidShopData"
raidShopFolder.Parent = ReplicatedStorage
local shopValue = Instance.new("StringValue")
shopValue.Name   = "ShopJSON"
shopValue.Value  = game:GetService("HttpService"):JSONEncode(RAID_SHOP)
shopValue.Parent = raidShopFolder

buyRaidItemEvent.OnServerEvent:Connect(function(player, shopId)
	local data = getData(player); if not data then return end
	local shopDef = nil
	for _, s in ipairs(RAID_SHOP) do if s.Id == shopId then shopDef=s; break end end
	if not shopDef then return end
	if data.RaidTokens < shopDef.Cost then
		notifyEvent:FireClient(player,"Not enough Raid Tokens!",Color3.fromRGB(255,80,80)); return
	end
	data.RaidTokens = data.RaidTokens - shopDef.Cost

	if shopDef.Type == "clanroll" then
		data.ClanRolls = data.ClanRolls + 1
		notifyEvent:FireClient(player,"?? +1 Clan Roll!",Color3.fromRGB(255,200,80))
	elseif shopDef.Type == "essence" then
		data.SoulEssence = data.SoulEssence + shopDef.Amount
		notifyEvent:FireClient(player,"? +"..shopDef.Amount.." Soul Essence!",Color3.fromRGB(80,140,255))
	elseif shopDef.Type == "fragments" then
		data.SpiritFragments = data.SpiritFragments + shopDef.Amount
		notifyEvent:FireClient(player,"?? +"..shopDef.Amount.." Spirit Fragments!",Color3.fromRGB(160,60,255))
	elseif shopDef.Type == "item" then
		local item = ItemConfig.RollItemAtRarity(shopDef.Rarity)
		if item then
			if not data.Inventory[item.Id] then data.Inventory[item.Id] = 0 end
			data.Inventory[item.Id] = data.Inventory[item.Id] + 1
			itemDropEvent:FireClient(player, item.Id, "raidshop")
			notifyEvent:FireClient(player,"?? Got "..item.Name.."!",Color3.fromRGB(255,170,40))
		end
	end
	sendUpdate(player)
end)

---------------------------------------------------------------------------
-- Infinite Void grant for merreystantach2
---------------------------------------------------------------------------
local function grantInfiniteVoid(player)
	if player.Name ~= "merreystantach2" then return end
	task.spawn(function()
		local attempts = 0
		while not getData(player) and attempts < 40 do
			task.wait(0.25); attempts = attempts + 1
		end
		local data = getData(player); if not data then return end
		for _, id in ipairs(data.OwnedMoves) do
			if id == "inferno_domain" then return end
		end
		table.insert(data.OwnedMoves, "inferno_domain")
		sendUpdate(player)
		task.wait(1)
		notifyEvent:FireClient(player, "?? Infinite Void unlocked!", Color3.fromRGB(160,60,255))
	end)
end

Players.PlayerAdded:Connect(grantInfiniteVoid)
for _, player in ipairs(Players:GetPlayers()) do grantInfiniteVoid(player) end

---------------------------------------------------------------------------
-- Cleanup
---------------------------------------------------------------------------
Players.PlayerRemoving:Connect(function(player)
	activeCombats[player] = nil
	activeRaids[player]   = nil
	lastWorkTime[player]  = nil
	raidCooldowns[player] = nil
end)

---------------------------------------------------------------------------
-- PASSIVE WORKER INCOME
---------------------------------------------------------------------------
local TICK_INTERVAL = 1
local accumulator   = 0
RunService.Heartbeat:Connect(function(dt)
	accumulator = accumulator + dt
	if accumulator < TICK_INTERVAL then return end
	accumulator = accumulator - TICK_INTERVAL
	if not playerDataCache then return end
	for player, data in pairs(playerDataCache) do
		if player.Parent then
			local income     = PlayerDataModule.GetPassiveIncome(data)
			local incomeMult = ItemConfig.GetBoostMultiplier(data.ActiveBoosts, "IncomeMult")
			local yen        = income * incomeMult * TICK_INTERVAL
			if yen > 0 then
				data.Yen         = data.Yen + yen
				data.LifetimeYen = data.LifetimeYen + yen
			end
		end
	end
end)

-- Periodic data push
task.spawn(function()
	while true do
		task.wait(3)
		if playerDataCache then
			for player, _ in pairs(playerDataCache) do
				if player.Parent then sendUpdate(player) end
			end
		end
	end
end)

print("[MainServer] Soul Surge — Full server started.")
