--[[
	ProgressionConfig.lua
	Location: ReplicatedStorage/Modules/ProgressionConfig
	Type: ModuleScript

	Defines the ranked progression system.  Players advance through ranks
	by accumulating total Yen earned (lifetime).  Each rank unlocks new
	enemies, moves, workers, and provides stat multipliers.

	Fields (per rank)
	-----------------
	Index          : 1-based rank number
	Name           : Display title
	YenThreshold   : Lifetime Yen needed to reach this rank
	MaxEnemyTier   : Highest enemy tier that can spawn
	DamageMulti    : Multiplier on player attack
	HealthMulti    : Multiplier on player max HP
	IncomeMulti    : Multiplier on all Yen income (work + workers)
	Color          : Badge colour
]]

local ProgressionConfig = {}

ProgressionConfig.Ranks = {
	{
		Index        = 1;
		Name         = "Unranked Sorcerer";
		YenThreshold = 0;
		MaxEnemyTier = 1;
		DamageMulti  = 1.0;
		HealthMulti  = 1.0;
		IncomeMulti  = 1.0;
		Color        = Color3.fromRGB(180, 180, 180);
	};
	{
		Index        = 2;
		Name         = "Grade 4 Sorcerer";
		YenThreshold = 500;
		MaxEnemyTier = 2;
		DamageMulti  = 1.15;
		HealthMulti  = 1.10;
		IncomeMulti  = 1.10;
		Color        = Color3.fromRGB(120, 200, 120);
	};
	{
		Index        = 3;
		Name         = "Grade 2 Sorcerer";
		YenThreshold = 5000;
		MaxEnemyTier = 3;
		DamageMulti  = 1.35;
		HealthMulti  = 1.25;
		IncomeMulti  = 1.25;
		Color        = Color3.fromRGB(80, 140, 255);
	};
	{
		Index        = 4;
		Name         = "Grade 1 Sorcerer";
		YenThreshold = 50000;
		MaxEnemyTier = 4;
		DamageMulti  = 1.6;
		HealthMulti  = 1.50;
		IncomeMulti  = 1.50;
		Color        = Color3.fromRGB(180, 80, 255);
	};
	{
		Index        = 5;
		Name         = "Special Grade";
		YenThreshold = 500000;
		MaxEnemyTier = 5;
		DamageMulti  = 2.0;
		HealthMulti  = 2.0;
		IncomeMulti  = 2.0;
		Color        = Color3.fromRGB(255, 170, 40);
	};
	{
		Index        = 6;
		Name         = "Transcendent";
		YenThreshold = 5000000;
		MaxEnemyTier = 6;
		DamageMulti  = 3.0;
		HealthMulti  = 3.0;
		IncomeMulti  = 3.0;
		Color        = Color3.fromRGB(255, 50, 50);
	};
}

---------------------------------------------------------------------------
-- Player stat defaults (before rank multipliers)
---------------------------------------------------------------------------
ProgressionConfig.BasePlayerStats = {
	MaxHealth   = 100;
	Attack      = 10;
	Defense     = 5;
	Speed       = 5;
	CritDamage  = 1.5;   -- crit multiplier
}

---------------------------------------------------------------------------
-- Stat upgrade costs (purchased individually; stacks with rank bonuses)
---------------------------------------------------------------------------
ProgressionConfig.StatUpgrades = {
	{
		Id        = "hp_up";
		Stat      = "MaxHealth";
		PerLevel  = 15;
		BaseCost  = 100;
		CostScale = 1.25;
		MaxLevel  = 50;
	};
	{
		Id        = "atk_up";
		Stat      = "Attack";
		PerLevel  = 3;
		BaseCost  = 120;
		CostScale = 1.30;
		MaxLevel  = 50;
	};
	{
		Id        = "def_up";
		Stat      = "Defense";
		PerLevel  = 2;
		BaseCost  = 100;
		CostScale = 1.25;
		MaxLevel  = 50;
	};
	{
		Id        = "spd_up";
		Stat      = "Speed";
		PerLevel  = 1;
		BaseCost  = 150;
		CostScale = 1.35;
		MaxLevel  = 30;
	};
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
function ProgressionConfig.GetRankForYen(lifetimeYen)
	local best = ProgressionConfig.Ranks[1]
	for _, r in ipairs(ProgressionConfig.Ranks) do
		if lifetimeYen >= r.YenThreshold then
			best = r
		end
	end
	return best
end

function ProgressionConfig.GetStatUpgradeById(id)
	for _, s in ipairs(ProgressionConfig.StatUpgrades) do
		if s.Id == id then return s end
	end
	return nil
end

function ProgressionConfig.GetStatUpgradeCost(def, level)
	return math.floor(def.BaseCost * def.CostScale ^ level)
end

return ProgressionConfig
