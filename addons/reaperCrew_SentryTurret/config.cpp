class CfgPatches
{
	class reaperCrew_SentryTurret
	{
		units[] = {"reaperCrew_SentryTurret_B", "reaperCrew_SentryTurret_O", "reaperCrew_SentryTurret_I", "reaperCrew_SentryTurret_Scrap"};
		weapons[] = {"reaperCrew_Sentry_Minigun"};
		requiredVersion = 2.02;
		requiredAddons[] = {"ReaperCrew_Common", "cba_common", "ace_interact_menu", "ace_common", "ace_interaction", "ace_dragging", "A3_Weapons_F", "A3_Static_F", "A3_Data_F_ParticleEffects"};
	};
};
class Extended_PreInit_EventHandlers
{
	class reaperCrew_SentryTurret_preInit
	{
		init = "call compile preProcessFileLineNumbers 'rc_assets_pack\addons\reaperCrew_SentryTurret\cba\XEH_preInit.sqf'";
	};
};
class Extended_InitPost_EventHandlers
{
	class reaperCrew_SentryTurret_base
	{
		class reaperCrew_SentryTurret_init
		{
			init = "_this call reapercrew_sentryturret_fnc_sentryTurretInit";
		};
	};
};
class CfgFunctions
{
	class reapercrew_sentryturret
	{
		class SentryTurret
		{
			file = "rc_assets_pack\addons\reaperCrew_SentryTurret\functions";
			class sentryTurretIdle{};
			class sentryTurretInit{};
			class sentryTurretKilled{};
			class sentryTurretPickUp{};
			class sentryTurretDeploy{};
			class sentryTurretDisplay{};
			class sentryTurretPlace{};
			class sentryTurretPlaceEnd{};
		};
	};
};
// The sentry turret's ejected cases: Bohemia's 7.62 case model at its native size, as the vanilla rifle case
// FxCartridge_762 (the vanilla machine gun effect draws it at 1.8x).
class CfgCloudlets
{
	class MachineGunCartridge;
	class reaperCrew_Sentry_Cartridge762: MachineGunCartridge
	{
		size[] = {1};
	};
};
class reaperCrew_Sentry_Cartridge762
{
	class Cartridge
	{
		simulation = "particles";
		type = "reaperCrew_Sentry_Cartridge762";
		position[] = {0, 0, 0};
		intensity = 1;
		interval = 1;
		lifeTime = 0.05;
		qualityLevel = 2;
	};
	class CartridgeMed: Cartridge
	{
		qualityLevel = 1;
	};
};

class CfgWeapons
{
	class MGunCore;
	class M134_minigun: MGunCore {};
	// The sentry turret's gun: the 7.62 mm Pawnee and Blackfoot minigun, keeping its AI fire modes (out to 1500 m),
	// with smoke and cases from the sentry's own memory points.
	class reaperCrew_Sentry_Minigun: M134_minigun
	{
		magazines[] = {"1000Rnd_762x51_Belt_T_Red"};
		class GunParticles
		{
			class effect1
			{
				positionName = "machinegun_eject_pos";
				directionName = "machinegun_eject_dir";
				effectName = "reaperCrew_Sentry_Cartridge762";
			};
			class effect2
			{
				positionName = "machinegun_end";
				directionName = "machinegun_beg";
				effectName = "MachineGun1";
			};
		};
	};
};
// The sentry turret as an inventory item. A magazine shown as a misc item: its round count is the turret's remaining
// rounds plus one, so an empty turret still gives an item.
class CfgMagazines
{
	class CA_Magazine;
	class reaperCrew_SentryTurret_Item: CA_Magazine
	{
		author = "Reaper Crew";
		scope = 2;
		displayName = "Sentry Turret";
		descriptionShort = "Deployable AI sentry turret. Place it with the ACE self interaction menu.";
		picture = "\rc_assets_pack\addons\reaperCrew_SentryTurret\data\SentryTurret\sentryturret_icon_ca.paa";
		count = 1001;
		mass = 240;
		ACE_asItem = 1;
		ace_disableRepacking = 1;
	};
};
class CfgVehicles
{
	class House_F;
	class LandVehicle;
	class StaticWeapon: LandVehicle
	{
		class Turrets;
	};
	class StaticMGWeapon: StaticWeapon
	{
		class Turrets: Turrets
		{
			class MainTurret;
		};
	};
	class HMG_01_base_F: StaticMGWeapon
	{
		class Turrets: Turrets
		{
			class MainTurret: MainTurret {};
		};
	};
	class HMG_01_A_base_F: HMG_01_base_F
	{
		class Turrets: Turrets
		{
			class MainTurret: MainTurret {};
		};
	};
	// AI sentry turret: an autonomous static weapon, one class per side. Placed from the inventory item, or in Eden and
	// Zeus under each side's Turrets, beside the vanilla autonomous turrets.
	class reaperCrew_SentryTurret_base: HMG_01_A_base_F
	{
		author = "Reaper Crew";
		scope = 0;
		scopeCurator = 0;
		displayName = "Sentry Turret";
		model = "rc_assets_pack\addons\reaperCrew_SentryTurret\data\SentryTurret\SentryTurret.p3d";
		picture = "\rc_assets_pack\addons\reaperCrew_SentryTurret\data\SentryTurret\sentryturret_icon_ca.paa";
		UiPicture = "\rc_assets_pack\addons\reaperCrew_SentryTurret\data\SentryTurret\sentryturret_icon_ca.paa";
		// Round counter and status screens, written by script; blank until then.
		hiddenSelections[] = {"display_count", "display_status"};
		hiddenSelectionsTextures[] = {"#(argb,8,8,3)color(0,0,0,1,co)", "#(argb,8,8,3)color(0,0,0,1,co)"};
		armor = 40;
		// Replaces the inherited StaticWeapon list, whose HitGun and HitTurret duplicate the turret's own.
		class HitPoints
		{
			class HitBody
			{
				armor = 1;
				material = -1;
				name = "body";
				visual = "";
				passThrough = 1;
				radius = 0.25;
			};
		};
		class Damage		// no damage material swaps
		{
			tex[] = {};
			mat[] = {};
		};
		// Barrel spin and the other weapon driven sources follow the sentry's own gun.
		class AnimationSources
		{
			class Revolving
			{
				source = "revolving";
				weapon = "reaperCrew_Sentry_Minigun";
			};
			class muzzle_source
			{
				source = "reload";
				weapon = "reaperCrew_Sentry_Minigun";
			};
			class muzzle_source_rot
			{
				source = "ammorandom";
				weapon = "reaperCrew_Sentry_Minigun";
			};
			class ReloadAnim
			{
				source = "reload";
				weapon = "reaperCrew_Sentry_Minigun";
			};
			class ReloadMagazine
			{
				source = "reloadmagazine";
				weapon = "reaperCrew_Sentry_Minigun";
			};
		};
		class Turrets: Turrets
		{
			class MainTurret: MainTurret
			{
				body = "mainTurret";
				gun = "mainGun";
				animationSourceBody = "mainTurret";
				animationSourceGun = "mainGun";
				gunBeg = "usti hlavne";
				gunEnd = "konec hlavne";
				memoryPointGun = "usti hlavne";
				memoryPointGunnerOptics = "gunnerview";
				selectionFireAnim = "zasleh";		// muzzle flash proxy, shown while firing
				minTurn = -360;
				maxTurn = 360;
				weapons[] = {"reaperCrew_Sentry_Minigun"};
				magazines[] = {"1000Rnd_762x51_Belt_T_Red"};
				gunnerOpticsModel = "\a3\weapons_f\reticle\optics_empty";
				gunnerRightHandAnimName = "";
				gunnerLeftHandAnimName = "";
				class HitPoints
				{
					class HitGun
					{
						armor = 1;
						material = -1;
						name = "gun";
						visual = "";
						passThrough = 1;
						radius = 0.2;
					};
					class HitTurret: HitGun
					{
						name = "turret";
						class DestructionEffects
						{
							class Smoke
							{
								simulation = "particles";
								type = "WeaponWreckSmoke";
								position = "destructionEffect";
								intensity = 1;
								interval = 1;
								lifeTime = 5;
							};
						};
					};
				};
			};
		};
	};
	class reaperCrew_SentryTurret_B: reaperCrew_SentryTurret_base
	{
		scope = 2;
		scopeCurator = 2;
		side = 1;
		faction = "BLU_F";
		crew = "B_UAV_AI";
	};
	class reaperCrew_SentryTurret_O: reaperCrew_SentryTurret_base
	{
		scope = 2;
		scopeCurator = 2;
		side = 0;
		faction = "OPF_F";
		crew = "O_UAV_AI";
	};
	class reaperCrew_SentryTurret_I: reaperCrew_SentryTurret_base
	{
		scope = 2;
		scopeCurator = 2;
		side = 2;
		faction = "IND_F";
		crew = "I_UAV_AI";
	};
	// The remains of a destroyed sentry turret.
	class reaperCrew_SentryTurret_Scrap: House_F
	{
		author = "Reaper Crew";
		scope = 1;
		scopeCurator = 0;
		displayName = "Sentry Turret Scrap";
		model = "rc_assets_pack\addons\reaperCrew_SentryTurret\data\SentryTurret\SentryScrap.p3d";
		destrType = "DestructNo";
		mapSize = 1.2;
	};
};
