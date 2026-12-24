#include "Bag.h"
#include "Chat.h"
#include "Creature.h"
#include "DataMap.h"
#include "GameTime.h"
#include "Item.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "PlayerScript.h"
#include "StringFormat.h"
#include "Trainer.h"
#include "WorldPacket.h"
#include "WorldSession.h"

#include <array>
#include <charconv>
#include <string_view>

namespace
{
struct ProfessionTool
{
    uint32 Skill;
    uint32 ItemId;
};

constexpr std::array<ProfessionTool, 11> ProfessionTools = {{
    {SKILL_FISHING, 6256},         // Fishing Pole
    {SKILL_SKINNING, 7005},        // Skinning Knife
    {SKILL_MINING, 2901},          // Mining Pick
    {SKILL_BLACKSMITHING, 5956},   // Blacksmith Hammer
    {SKILL_ENGINEERING, 5956},     // Blacksmith Hammer (shared with blacksmithing)
    {SKILL_ENGINEERING, 6219},     // Arclight Spanner (usable at Engineering 50)
    {SKILL_ENGINEERING, 10498},    // Gyromatic Micro-Adjustor
    {SKILL_ENCHANTING, 6218},      // Runed Copper Rod
    {SKILL_INSCRIPTION, 39505},    // Virtuoso Inking Set
    {SKILL_JEWELCRAFTING, 20815},  // Jeweler's Kit
    {SKILL_JEWELCRAFTING, 20824}   // Simple Grinder
}};

bool IsEligiblePlayer(Player const* player)
{
    if (!player || !player->IsInWorld() || !player->GetSession() || player->GetSession()->PlayerLoading())
        return false;

#ifdef MOD_PLAYERBOTS
    if (player->GetSession()->IsBot())
        return false;
#endif

    return true;
}

bool IsEquivalentTool(Player const* player, Item const* item, ItemTemplate const* tool)
{
    if (!item)
        return false;

    ItemTemplate const* owned = item->GetTemplate();
    if (owned->ItemId == tool->ItemId)
        return true;

    // Fishing poles do not have a tool category. An already usable upgraded
    // pole counts, including an equipped pole or one kept in the bank.
    if (tool->Class == ITEM_CLASS_WEAPON && tool->SubClass == ITEM_SUBCLASS_WEAPON_FISHING_POLE)
        return owned->Class == ITEM_CLASS_WEAPON && owned->SubClass == ITEM_SUBCLASS_WEAPON_FISHING_POLE &&
            player->CanUseItem(owned) == EQUIP_ERR_OK;

    // This also recognizes upgraded enchanting rods and multi-purpose tools.
    return tool->TotemCategory && player->IsTotemCategoryCompatiableWith(owned, tool->TotemCategory);
}

bool OwnsTool(Player const* player, ItemTemplate const* tool)
{
    // Equipped items, backpack, bank slots, carried bags and bank bags. Do not
    // include vendor buyback: a sold tool is no longer owned by the character.
    for (uint8 slot = EQUIPMENT_SLOT_START; slot < BANK_SLOT_BAG_END; ++slot)
    {
        if (IsEquivalentTool(player, player->GetItemByPos(INVENTORY_SLOT_BAG_0, slot), tool))
            return true;

        bool const bagSlot = (slot >= INVENTORY_SLOT_BAG_START && slot < INVENTORY_SLOT_BAG_END) ||
            (slot >= BANK_SLOT_BAG_START && slot < BANK_SLOT_BAG_END);
        if (bagSlot)
            if (Bag const* bag = player->GetBagByPos(slot))
                for (uint32 bagSlotIndex = 0; bagSlotIndex < bag->GetBagSize(); ++bagSlotIndex)
                    if (IsEquivalentTool(player, bag->GetItemByPos(bagSlotIndex), tool))
                        return true;
    }

    return false;
}

void GrantMissingProfessionTools(Player* player, uint32 learnedSkill = 0)
{
    if (!IsEligiblePlayer(player))
        return;

    for (ProfessionTool const& tool : ProfessionTools)
    {
        if ((learnedSkill && tool.Skill != learnedSkill) || !player->HasSkill(tool.Skill))
            continue;

        ItemTemplate const* itemTemplate = sObjectMgr->GetItemTemplate(tool.ItemId);
        if (!itemTemplate || OwnsTool(player, itemTemplate))
            continue;

        // AddItem uses normal inventory storage and item notification. Never
        // replace equipped weapons or bypass bag capacity to supply a tool.
        if (!player->AddItem(tool.ItemId, 1))
        {
            ChatHandler(player->GetSession()).SendSysMessage(
                "Starter profession tools could not be added. Free bag space and log in again to receive missing tools.");
            return;
        }
    }
}

constexpr std::string_view ArtisansRefreshPrefix = "COA_ARTISANS\t";
constexpr std::string_view ArtisansRefreshRequest = "Q|1|";
constexpr char ArtisansRefreshStateKey[] = "LocalArtisansRefresh";
constexpr Milliseconds ArtisansRefreshInterval{500};

struct ArtisansRefreshState final : DataMap::Base
{
    Milliseconds NextRequest = Milliseconds::zero();
};

class LocalArtisansRefresh final : public PlayerScript
{
public:
    LocalArtisansRefresh() : PlayerScript("LocalArtisansRefresh",
        {PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT}) { }

    bool OnPlayerCanUseChat(Player* player, uint32 type, uint32 language, std::string& message,
        Player* receiver) override
    {
        if (type != CHAT_MSG_WHISPER || language != LANG_ADDON ||
            !std::string_view(message).starts_with(ArtisansRefreshPrefix))
            return true;

        if (!IsEligiblePlayer(player) || receiver != player || !player->FindMap() || player->IsBeingTeleported() ||
            !player->IsAlive())
            return false;

        std::string_view request = std::string_view(message).substr(ArtisansRefreshPrefix.size());
        if (!request.starts_with(ArtisansRefreshRequest))
            return false;
        request.remove_prefix(ArtisansRefreshRequest.size());
        if (request.empty() || request.size() > 10 || request.front() == '0')
            return false;

        uint32 nonce = 0;
        auto const parsed = std::from_chars(request.data(), request.data() + request.size(), nonce);
        if (parsed.ec != std::errc{} || parsed.ptr != request.data() + request.size() || nonce > 2147483647)
            return false;

        Creature* book = player->GetNPCIfCanInteractWith(player->GetCritterGUID(), UNIT_NPC_FLAG_TRAINER);
        if (!book || !book->IsAlive() || book->GetOwnerGUID() != player->GetGUID() ||
            (book->GetEntry() != 57500 && book->GetEntry() != 57524))
            return false;
        Trainer::Trainer const* trainer = Trainer::GetTrainerFor(book, player);
        if (!trainer || !trainer->IsTrainerValidForPlayer(player))
            return false;

        ArtisansRefreshState* state = player->CustomData.GetDefault<ArtisansRefreshState>(ArtisansRefreshStateKey);
        Milliseconds const now = GameTime::GetGameTimeMS();
        if (now < state->NextRequest)
            return false;
        state->NextRequest = now + ArtisansRefreshInterval;

        WorldPacket reply;
        ChatHandler::BuildChatPacket(reply, CHAT_MSG_WHISPER, LANG_ADDON, player, player,
            Acore::StringFormat("{}R|1|{}|{:016x}", ArtisansRefreshPrefix, nonce, book->GetGUID().GetRawValue()));
        player->SendDirectMessage(&reply);
        player->GetSession()->SendTrainerList(book);
        return false;
    }
};

class LocalProfessionTools : public PlayerScript
{
public:
    LocalProfessionTools() : PlayerScript("LocalProfessionTools", {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_SET_SKILL}) { }

    void OnPlayerLogin(Player* player) override
    {
        GrantMissingProfessionTools(player);
    }

    void OnPlayerSetSkill(Player* player, uint32 skillId, uint32 /*value*/, uint32 /*max*/,
        uint32 /*step*/, uint32 newValue) override
    {
        // The hook runs after the skill is stored. Ignore profession unlearning
        // and mapless character loading; the login hook covers existing skills.
        if (newValue)
            GrantMissingProfessionTools(player, skillId);
    }
};
}

void AddLocalGatheringAlertsScripts();

void Addmod_local_profession_toolsScripts()
{
    new LocalProfessionTools();
    new LocalArtisansRefresh();
    AddLocalGatheringAlertsScripts();
}
