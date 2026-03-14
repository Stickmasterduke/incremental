--[[
	WorkerConfig.luau
	Location: ReplicatedStorage/Modules/WorkerConfig
	More JJK-themed workers and upgrades.
]]

local WorkerConfig = {}

WorkerConfig.ManualWork = {
	BaseYen     = 8;
	CooldownSec = 0.8;
}

---------------------------------------------------------------------------
-- Work Power Upgrades
---------------------------------------------------------------------------
WorkerConfig.WorkUpgrades = {
	{
		Id="work_power_1"; Name="Focused Training";
		BonusYen=5; CostYen=80; CostEssence=0;
		MaxLevel=25; CostScale=1.30; RequiredRank=1;
		Icon="??"; Description="Train harder, earn more per click.";
	};
	{
		Id="work_power_2"; Name="Spiritual Channeling";
		BonusYen=14; CostYen=500; CostEssence=0;
		MaxLevel=25; CostScale=1.38; RequiredRank=2;
		Icon="?"; Description="Channel cursed energy into your work power.";
	};
	{
		Id="work_power_3"; Name="Cursed Energy Focus";
		BonusYen=35; CostYen=3000; CostEssence=5;
		MaxLevel=20; CostScale=1.45; RequiredRank=3;
		Icon="??"; Description="Focus your cursed energy — dramatic power gain.";
	};
	{
		Id="work_power_4"; Name="Domain Mastery";
		BonusYen=100; CostYen=15000; CostEssence=20;
		MaxLevel=15; CostScale=1.55; RequiredRank=5;
		Icon="??"; Description="Your domain radiates passive energy into your work.";
	};
	{
		Id="work_power_5"; Name="Reverse Cursed Output";
		BonusYen=280; CostYen=80000; CostEssence=80;
		MaxLevel=10; CostScale=1.65; RequiredRank=5;
		Icon="??"; Description="Convert healing energy into raw Yen production.";
	};
	{
		Id="work_power_6"; Name="Six Eyes Focus";
		BonusYen=800; CostYen=500000; CostEssence=300;
		MaxLevel=5; CostScale=1.80; RequiredRank=6;
		Icon="???"; Description="The Six Eyes see infinite potential — and infinite profit.";
	};
}

---------------------------------------------------------------------------
-- Passive Workers
---------------------------------------------------------------------------
WorkerConfig.Workers = {
	{
		Id="student_sorcerer"; Name="Sorcerer Student";
		Tier=1; BaseCostYen=20; CostMulti=1.34; IncomePerSec=8;
		RequiredRank=1; Icon="??";
		Description="A first-year student channeling small amounts of cursed energy.";
	};
	{
		Id="apprentice"; Name="Apprentice Sorcerer";
		Tier=1; BaseCostYen=240; CostMulti=1.45; IncomePerSec=24;
		RequiredRank=1; Icon="?";
		Description="A novice who channels spiritual Yen with growing skill.";
	};
	{
		Id="shrine_maiden"; Name="Shrine Maiden";
		Tier=2; BaseCostYen=700; CostMulti=1.55; IncomePerSec=42;
		RequiredRank=1; Icon="??";
		Description="Blesses your earnings with holy barrier energy.";
	};
	{
		Id="grade3_sorcerer"; Name="Grade 3 Sorcerer";
		Tier=2; BaseCostYen=1500; CostMulti=1.66; IncomePerSec=96;
		RequiredRank=2; Icon="???";
		Description="A certified sorcerer on active exorcism duty.";
	};
	{
		Id="ronin"; Name="Ronin Mercenary";
		Tier=3; BaseCostYen=5000; CostMulti=1.67; IncomePerSec=322;
		RequiredRank=2; Icon="??";
		Description="A wandering swordsman who fights cursed spirits for coin.";
	};
	{
		Id="grade2_sorcerer"; Name="Grade 2 Sorcerer";
		Tier=3; BaseCostYen=35000; CostMulti=1.78; IncomePerSec=1253;
		RequiredRank=3; Icon="??";
		Description="A seasoned sorcerer with proven technique mastery.";
	};
	{
		Id="jujutsu_teacher"; Name="Jujutsu High Teacher";
		Tier=3; BaseCostYen=200000; CostMulti=1.78; IncomePerSec=3000;
		RequiredRank=3; Icon="??";
		Description="Trains the next generation — each lesson generates cursed income.";
	};
	{
		Id="demon_smith"; Name="Cursed Tool Blacksmith";
		Tier=4; BaseCostYen=430000; CostMulti=1.78; IncomePerSec=7432;
		RequiredRank=3; Icon="??";
		Description="Forges cursed tools and sells them at high margins.";
	};
	{
		Id="grade1_sorcerer"; Name="Grade 1 Sorcerer";
		Tier=4; BaseCostYen=896444; CostMulti=1.78; IncomePerSec=12000;
		RequiredRank=4; Icon="??";
		Description="Elite sorcerer handling Special Grade threats daily.";
	};
	{
		Id="semi_grade1"; Name="Semi-Grade 1 Sorcerer";
		Tier=4; BaseCostYen=2200000; CostMulti=1.78; IncomePerSec=40000;
		RequiredRank=4; Icon="??";
		Description="On the verge of Special Grade — immense earning potential.";
	};
	{
		Id="spirit_merchant"; Name="Cursed Spirit Merchant";
		Tier=5; BaseCostYen=17000000; CostMulti=1.78; IncomePerSec=78599;
		RequiredRank=4; Icon="??";
		Description="Trades in the spirit realm for otherworldly profit.";
	};
	{
		Id="barrier_master"; Name="Barrier Technique Master";
		Tier=5; BaseCostYen=37000000; CostMulti=1.89; IncomePerSec=120000;
		RequiredRank=5; Icon="???";
		Description="Their barriers generate passive cursed energy income.";
	};
	{
		Id="reverse_curse_healer"; Name="Reverse Cursed Healer";
		Tier=5; BaseCostYen=60000000; CostMulti=1.89; IncomePerSec=240000;
		RequiredRank=5; Icon="??";
		Description="Converts positive energy into premium Yen streams.";
	};
	{
		Id="celestial_sage"; Name="Celestial Sage";
		Tier=6; BaseCostYen=200000000; CostMulti=1.89; IncomePerSec=350000;
		RequiredRank=5; Icon="??";
		Description="An ancient sage whose wisdom generates boundless wealth.";
	};
	{
		Id="domain_user"; Name="Domain Expansion User";
		Tier=6; BaseCostYen=1000000000; CostMulti=1.99; IncomePerSec=500000;
		RequiredRank=6; Icon="??";
		Description="A domain expander whose reality bends to produce infinite Yen.";
	};
	{
		Id="six_eyes_vessel"; Name="Six Eyes Vessel";
		Tier=6; BaseCostYen=10000000000; CostMulti=1.99; IncomePerSec=1000000;
		RequiredRank=6; Icon="???";
		Description="Born with the Six Eyes — a once-in-a-century event. Limitless income.";
	};
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
function WorkerConfig.GetWorkerById(id)
	for _, w in ipairs(WorkerConfig.Workers) do
		if w.Id == id then return w end
	end
	return nil
end

function WorkerConfig.GetCost(workerDef, owned)
	return math.floor(workerDef.BaseCostYen * workerDef.CostMulti ^ owned)
end

function WorkerConfig.GetUpgradeById(id)
	for _, u in ipairs(WorkerConfig.WorkUpgrades) do
		if u.Id == id then return u end
	end
	return nil
end

function WorkerConfig.GetUpgradeCost(upgDef, level)
	local yenCost = math.floor(upgDef.CostYen     * upgDef.CostScale ^ level)
	local essCost = math.floor(upgDef.CostEssence * upgDef.CostScale ^ level)
	return yenCost, essCost
end

return WorkerConfig
