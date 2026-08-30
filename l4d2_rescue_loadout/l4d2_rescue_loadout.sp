#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define PLUGIN_VERSION "1.0.0"

ConVar g_cvEnable;
ConVar g_cvSlot0;
ConVar g_cvSlot1;
ConVar g_cvSlot2;
ConVar g_cvSlot3;
ConVar g_cvSlot4;
ConVar g_cvLaserSight;
ConVar g_cvHealth;
ConVar g_cvNotify;

char g_sMeleeList[][] = {
    "baseball_bat",
    "cricket_bat",
    "crowbar",
    "electric_guitar",
    "fireaxe",
    "frying_pan",
    "golfclub",
    "katana",
    "knife",
    "machete",
    "tonfa",
    "pitchfork",
    "shovel"
};

char g_sPistols[][] = {
    "weapon_pistol",
    "dual_pistol",
    "weapon_pistol_magnum"
};

char g_sAllGuns[][] = {
    "weapon_smg",
    "weapon_smg_silenced",
    "weapon_smg_mp5",
    "weapon_pumpshotgun",
    "weapon_shotgun_chrome",
    "weapon_rifle",
    "weapon_rifle_ak47",
    "weapon_rifle_desert",
    "weapon_rifle_sg552",
    "weapon_autoshotgun",
    "weapon_shotgun_spas",
    "weapon_hunting_rifle",
    "weapon_sniper_military",
    "weapon_sniper_scout",
    "weapon_sniper_awp",
    "weapon_rifle_m60",
    "weapon_grenade_launcher"
};

char g_sThrowables[][] = {
    "weapon_pipe_bomb",
    "weapon_molotov",
    "weapon_vomitjar"
};

char g_sSlot3Items[][] = {
    "weapon_first_aid_kit",
    "weapon_defibrillator",
    "weapon_upgradepack_incendiary",
    "weapon_upgradepack_explosive"
};

char g_sSlot4Items[][] = {
    "weapon_pain_pills",
    "weapon_adrenaline"
};

public Plugin myinfo = 
{
    name = "[L4D2] Rescue Closet Custom Loadout",
    author = "Ares2303",
    description = "Equips custom weapons, health and items when survivors are rescued from closets.",
    version = PLUGIN_VERSION,
    url = ""
};

public void OnPluginStart()
{
    LoadTranslations("l4d2_rescue_loadout.phrases");

    CreateConVar("l4d2_rescue_loadout_version", PLUGIN_VERSION, "Rescue Closet Loadout Version", FCVAR_NOTIFY | FCVAR_DONTRECORD);

    g_cvEnable = CreateConVar("l4d2_rescue_enable", "1", "Enable custom loadout for rescued survivors (0 = Disabled, 1 = Enabled)", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvSlot0 = CreateConVar("l4d2_rescue_slot0", "weapon_rifle_m60", "Primary Weapon (Slot 0). Can be specific weapon, comma list, or 'random_gun'. Leave empty \"\" to disable.", FCVAR_NOTIFY);
    g_cvSlot1 = CreateConVar("l4d2_rescue_slot1", "random_melee", "Secondary Weapon (Slot 1). Can be weapon_pistol, weapon_pistol_magnum, specific melee, comma list, 'random_pistol', 'random_melee', or 'random_secondary'. Leave empty \"\" to disable.", FCVAR_NOTIFY);
    g_cvSlot2 = CreateConVar("l4d2_rescue_slot2", "weapon_pipe_bomb", "Throwable (Slot 2). Can be specific weapon, comma list, or 'random_throwable'. Leave empty \"\" to disable.", FCVAR_NOTIFY);
    g_cvSlot3 = CreateConVar("l4d2_rescue_slot3", "weapon_first_aid_kit", "Slot 3 Item (Medkit/Defib/Ammo Packs). Can be specific item, comma list, or 'random_slot3'. Leave empty \"\" to disable.", FCVAR_NOTIFY);
    g_cvSlot4 = CreateConVar("l4d2_rescue_slot4", "weapon_pain_pills", "Slot 4 Item (Pills/Adrenaline). Can be specific item, comma list, or 'random_slot4'. Leave empty \"\" to disable.", FCVAR_NOTIFY);
    g_cvLaserSight = CreateConVar("l4d2_rescue_laser", "1", "Automatically add laser sights to primary weapon (0 = Disabled, 1 = Enabled)", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvHealth = CreateConVar("l4d2_rescue_health", "100", "Health amount given upon rescue (0 = Do not modify).", FCVAR_NOTIFY, true, 0.0);
    g_cvNotify = CreateConVar("l4d2_rescue_notify", "1", "Show in-game chat notification to rescued player (0 = Disabled, 1 = Enabled)", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    AutoExecConfig(true, "l4d2_rescue_loadout");

    HookEvent("survivor_rescued", Event_SurvivorRescued);
}

public void Event_SurvivorRescued(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_cvEnable.BoolValue) return;

    int victim = GetClientOfUserId(event.GetInt("victim"));
    if (victim > 0 && victim <= MaxClients && IsClientInGame(victim) && GetClientTeam(victim) == 2 && IsPlayerAlive(victim))
    {
        CreateTimer(0.1, Timer_GiveRescueLoadout, GetClientUserId(victim), TIMER_FLAG_NO_MAPCHANGE);
    }
}

public Action Timer_GiveRescueLoadout(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client <= 0 || !IsClientInGame(client) || GetClientTeam(client) != 2 || !IsPlayerAlive(client))
    {
        return Plugin_Stop;
    }

    char sSlot0[256], sSlot1[256], sSlot2[256], sSlot3[256], sSlot4[256];
    g_cvSlot0.GetString(sSlot0, sizeof(sSlot0)); TrimString(sSlot0);
    g_cvSlot1.GetString(sSlot1, sizeof(sSlot1)); TrimString(sSlot1);
    g_cvSlot2.GetString(sSlot2, sizeof(sSlot2)); TrimString(sSlot2);
    g_cvSlot3.GetString(sSlot3, sizeof(sSlot3)); TrimString(sSlot3);
    g_cvSlot4.GetString(sSlot4, sizeof(sSlot4)); TrimString(sSlot4);

    ClearInventory(client);

    if (sSlot0[0] != '\0') ProcessAndGiveItem(client, sSlot0);
    if (sSlot1[0] != '\0') ProcessAndGiveItem(client, sSlot1);
    if (sSlot2[0] != '\0') ProcessAndGiveItem(client, sSlot2);
    if (sSlot3[0] != '\0') ProcessAndGiveItem(client, sSlot3);
    if (sSlot4[0] != '\0') ProcessAndGiveItem(client, sSlot4);

    if (g_cvLaserSight.BoolValue)
    {
        int primary = GetPlayerWeaponSlot(client, 0);
        if (primary > 0 && IsValidEntity(primary))
        {
            if (HasEntProp(primary, Prop_Send, "m_upgradeBitVec"))
            {
                int upgrades = GetEntProp(primary, Prop_Send, "m_upgradeBitVec");
                SetEntProp(primary, Prop_Send, "m_upgradeBitVec", upgrades | 4);
            }
            ExecuteCheatCommand(client, "upgrade_add", "LASER_SIGHT");
        }
    }

    int targetHealth = g_cvHealth.IntValue;
    if (targetHealth > 0)
    {
        SetEntityHealth(client, targetHealth);
        SetEntPropFloat(client, Prop_Send, "m_healthBuffer", 0.0);
        SetEntPropFloat(client, Prop_Send, "m_healthBufferTime", GetGameTime());
    }

    if (g_cvNotify.BoolValue)
    {
        SetGlobalTransTarget(client);
        PrintToChat(client, "\x04[%t]\x01 %t", "Rescue_Tag", "Rescue_Gear_Delivered");
    }

    return Plugin_Stop;
}

void ProcessAndGiveItem(int client, const char[] input)
{
    if (StrContains(input, ",") != -1)
    {
        char items[16][64];
        int count = ExplodeString(input, ",", items, sizeof(items), sizeof(items[]));
        if (count > 0)
        {
            int randIdx = GetRandomInt(0, count - 1);
            TrimString(items[randIdx]);
            if (items[randIdx][0] != '\0')
            {
                GiveRescueItem(client, items[randIdx]);
            }
        }
        return;
    }

    GiveRescueItem(client, input);
}

void GiveRescueItem(int client, const char[] item)
{
    if (StrEqual(item, "random_melee", false))
    {
        int rand = GetRandomInt(0, sizeof(g_sMeleeList) - 1);
        ExecuteCheatCommand(client, "give", g_sMeleeList[rand]);
    }
    else if (StrEqual(item, "random_pistol", false))
    {
        int rand = GetRandomInt(0, sizeof(g_sPistols) - 1);
        GiveRescueItem(client, g_sPistols[rand]);
    }
    else if (StrEqual(item, "random_secondary", false))
    {
        int total = sizeof(g_sMeleeList) + sizeof(g_sPistols);
        int rand = GetRandomInt(0, total - 1);
        if (rand < sizeof(g_sMeleeList))
        {
            ExecuteCheatCommand(client, "give", g_sMeleeList[rand]);
        }
        else
        {
            GiveRescueItem(client, g_sPistols[rand - sizeof(g_sMeleeList)]);
        }
    }
    else if (StrEqual(item, "dual_pistol", false) || StrEqual(item, "dual_pistols", false))
    {
        GivePlayerItem(client, "weapon_pistol");
        GivePlayerItem(client, "weapon_pistol");
    }
    else if (StrEqual(item, "magnum", false))
    {
        GivePlayerItem(client, "weapon_pistol_magnum");
    }
    else if (StrEqual(item, "random_gun", false) || StrEqual(item, "random_primary", false))
    {
        int rand = GetRandomInt(0, sizeof(g_sAllGuns) - 1);
        GivePlayerItem(client, g_sAllGuns[rand]);
    }
    else if (StrEqual(item, "random_throwable", false) || StrEqual(item, "random_grenade", false))
    {
        int rand = GetRandomInt(0, sizeof(g_sThrowables) - 1);
        GivePlayerItem(client, g_sThrowables[rand]);
    }
    else if (StrEqual(item, "random_slot3", false))
    {
        int rand = GetRandomInt(0, sizeof(g_sSlot3Items) - 1);
        GivePlayerItem(client, g_sSlot3Items[rand]);
    }
    else if (StrEqual(item, "random_slot4", false))
    {
        int rand = GetRandomInt(0, sizeof(g_sSlot4Items) - 1);
        GivePlayerItem(client, g_sSlot4Items[rand]);
    }
    else if (IsMeleeWeaponName(item))
    {
        ExecuteCheatCommand(client, "give", item);
    }
    else
    {
        GivePlayerItem(client, item);
    }
}

bool IsMeleeWeaponName(const char[] name)
{
    for (int i = 0; i < sizeof(g_sMeleeList); i++)
    {
        if (StrEqual(name, g_sMeleeList[i], false))
        {
            return true;
        }
    }
    return false;
}

void ClearInventory(int client)
{
    for (int i = 0; i < 5; i++)
    {
        int wpn = GetPlayerWeaponSlot(client, i);
        if (wpn > 0 && IsValidEntity(wpn))
        {
            RemovePlayerItem(client, wpn);
            AcceptEntityInput(wpn, "Kill");
        }
    }
}

void ExecuteCheatCommand(int client, const char[] command, const char[] value)
{
    int flags = GetCommandFlags(command);
    SetCommandFlags(command, flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "%s %s", command, value);
    SetCommandFlags(command, flags);
}