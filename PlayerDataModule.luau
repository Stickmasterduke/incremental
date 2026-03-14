--[[
	PlayerDataModule.luau
	Location: ReplicatedStorage/Modules/PlayerDataModule
	Added: RaidTokens, ClanRolls, Clan, RaidHighscore fields.
]]

local MoveConfig        = require(script.Parent:WaitForChild("MoveConfig"))
local ProgressionConfig = require(script.Parent:WaitForChild("ProgressionConfig"))
local WorkerConfig      = require(script.Parent:WaitForChild("WorkerConfig"))

local PlayerDataModule = {}

function PlayerDataModule.CreateDefault()
	local starterMoves = MoveConfig.GetStarterMoves()
	return {
		Yen               = 0;
		LifetimeYen       = 0;
		SoulEssence       = 0;
		SpiritFragments   = 0;
		Level             = 1;
		XP                = 0;
		EquippedMoves     = { starterMoves[1], starterMoves[2] };
		OwnedMoves        = { starterMoves[1], starterMoves[2] };
		StatLevels        = { hp_up=0; atk_up=0; def_up=0; spd_up=0 };
		WorkUpgradeLevels = {};
		WorkersOwned      = {};
		Inventory         = {};
		ActiveBoosts      = {};
		Wins              = 0;
		Losses            = 0;
		WinStreak         = 0;
		BestStreak        = 0;
		BossKills         = 0;
		TotalWorked       = 0;
		StoryProgress     = {};
		-- New fields
		RaidTokens        = 0;    -- currency for raid shop
		ClanRolls         = 5;    -- 5 free rolls on start
		Clan              = nil;  -- current clan id (string or nil)
		RaidHighscore     = 0;    -- best single-session damage to Gojo
	}
end

function PlayerDataModule.GetEffectiveStats(data)
	local base  = ProgressionConfig.BasePlayerStats
	local rank  = ProgressionConfig.GetRankForYen(data.LifetimeYen)
	local maxHp = base.MaxHealth
	local atk   = base.Attack
	local def   = base.Defense
	local spd   = base.Speed

	for _, upg in ipairs(ProgressionConfig.StatUpgrades) do
		local lvl = data.StatLevels[upg.Id] or 0
		if     upg.Stat == "MaxHealth" then maxHp = maxHp + upg.PerLevel * lvl
		elseif upg.Stat == "Attack"    then atk   = atk   + upg.PerLevel * lvl
		elseif upg.Stat == "Defense"   then def   = def   + upg.PerLevel * lvl
		elseif upg.Stat == "Speed"     then spd   = spd   + upg.PerLevel * lvl
		end
	end

	maxHp = math.floor(maxHp * rank.HealthMulti)
	atk   = math.floor(atk   * rank.DamageMulti)

	-- Item boosts
	local ItemConfig = require(script.Parent:WaitForChild("ItemConfig"))
	for itemId, active in pairs(data.ActiveBoosts or {}) do
		if active then
			local iDef = ItemConfig.GetById(itemId)
			if iDef and iDef.Boost then
				local b = iDef.Boost
				maxHp = math.floor(maxHp * (b.HealthMult  or 1))
				atk   = math.floor(atk   * (b.AttackMult  or 1))
				def   = math.floor(def   * (b.DefenseMult or 1))
				spd   = math.floor(spd   * (b.SpeedMult   or 1))
			end
		end
	end

	-- Clan boosts (combat-only)
	local stats = {
		MaxHealth  = math.max(1, maxHp);
		Attack     = math.max(0, atk);
		Defense    = math.max(0, def);
		Speed      = math.max(1, spd);
		CritDamage = 1.5;
	}

	if data.Clan then
		local ClanConfig = require(script.Parent:WaitForChild("ClanConfig"))
		stats = ClanConfig.ApplyBoosts(stats, data.Clan)
	end

	return stats
end

function PlayerDataModule.GetWorkYen(data)
	local rank     = ProgressionConfig.GetRankForYen(data.LifetimeYen)
	local baseWork = WorkerConfig.ManualWork.BaseYen
	for _, upg in ipairs(WorkerConfig.WorkUpgrades) do
		local lvl = data.WorkUpgradeLevels[upg.Id] or 0
		baseWork  = baseWork + upg.BonusYen * lvl
	end
	return math.floor(baseWork * rank.IncomeMulti)
end

function PlayerDataModule.GetPassiveIncome(data)
	local rank  = ProgressionConfig.GetRankForYen(data.LifetimeYen)
	local total = 0
	for _, wDef in ipairs(WorkerConfig.Workers) do
		local count = data.WorkersOwned[wDef.Id] or 0
		total = total + wDef.IncomePerSec * count
	end
	return total * rank.IncomeMulti
end

function PlayerDataModule.Serialize(data)
	local HttpService = game:GetService("HttpService")
	return HttpService:JSONDecode(HttpService:JSONEncode(data))
end

function PlayerDataModule.Deserialize(saved)
	local fresh = PlayerDataModule.CreateDefault()
	if not saved then return fresh end
	for k, v in pairs(saved) do
		if fresh[k] ~= nil then fresh[k] = v end
	end
	-- Safety guards for older saves
	if not fresh.StoryProgress  then fresh.StoryProgress  = {} end
	if not fresh.RaidTokens     then fresh.RaidTokens     = 0  end
	if fresh.ClanRolls == nil   then fresh.ClanRolls      = 5  end
	if fresh.RaidHighscore == nil then fresh.RaidHighscore = 0 end
	-- Clan is nil by default so the loop above skips it — restore manually
	if saved.Clan ~= nil then fresh.Clan = saved.Clan end
	return fresh
end

return PlayerDataModule
