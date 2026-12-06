---
name: generate-campaign-trappings
description: Generates setting-specific, tier-aware character creation option tables for Epic Destiny using the Genre/Group/Tier/Domain/Trappings ontology. Use when asked to create setting flavour lists, campaign character options, or Domain/Trappings tables for any genre or campaign world.
---

# Instructions

## Generate Campaign Trappings

Generate compact, setting-specific, tier-scoped character creation tables for Epic Destiny while keeping flavour decoupled from Class mechanics.

## When to Use

- The user asks to populate Domain and Trappings lists for a campaign, setting, or genre.
- The user wants fast character creation flavour tables (Looks, Background, Drive, Weapon, Armour, Mobility, Kit) without hardcoding options into Classes.
- The user wants to add a specific Group (faction, stratum, or sub-genre) table inside an existing Genre, or scale options for a specific Tier.

## System Ontology (Genre / Group / Tier / Domain / Trappings)

Use the formalized Domain categories, Tier definitions, and Trappings tags below.

### Tiers (Default: One Tier at a Time; [I] = Beginning Character)
- [I] Heist / Street Scale: Personal, immediate, scene-level stakes affecting an individual, object, or local encounter. Everyday tricks, habits, or personal quirks with small, local stakes and light physical/magical weight (typically Heart 1-2, no high-tier casting).
- [II] Adventure Scale: Bold exploits affecting crews, rivals, set-pieces, or trouble across a district or settlement.
- [III] Domain Scale: Faction, institutional, city, warfront, or kingdom-level leverage where moves reshape territories, laws, factions, armies, or campaign conditions (for example, holding strongholds, estates, or castles).

Keep Group optional - include it only when the campaign calls for distinct faction, social, or sub-genre slices; otherwise generate directly for the Genre. Unless a specific Tier is requested, default to [I]. Only generate one Tier at a time unless explicitly asked to compare or generate multiple Tiers.

### Domains and Trappingss
- Looks: Unassuming, Imposing, Eccentric, Polished, Ragged, Striking, Exotic
- Background: Underworld, Military, Elite, Trade, Academic, Clerical, Rural, Outsider
- Drive: Duty, Ambition, Protection, Rebellion, Justice, Revenge, Curiosity, Survival, Devotion
- Weapon: Improvised, Light, Martial, Heavy, Exotic
- Armour: None, Light, Standard, Heavy, Superior, Exotic
- Mobility: Foot, Augmented, Ridden, Vehicle, Transport
- Kit: Subterfuge, Combat, Survival, Scholarly, Technical, Medical, Influence, Esoteric

## Steps

1. Identify Scope: Confirm the target Genre, optional Group slice, and target Tier ([I], [II], or [III]). If no Tier is specified, use [I].
2. Scale to the Target Tier and Respect Trappings Boundaries:
   - Match the scale, stakes, leverage, and material weight of the selected Tier ([I] personal/scene, [II] crew/district/set-piece, [III] faction/territory/institution/stronghold).
   - Keep options true to each Trappings' physical, functional, or thematic weight:
     - Weapon and Armour reflect scale, reach, and protection on the Harm 1-5 spectrum rather than flat stat bonuses.
     - Mobility distinguishes unassisted movement (Foot), worn/carried traversal gear (Augmented), living mounts (Ridden), personal craft (Vehicle), and shared/commercial passage (Transport).
     - Kit reflects functional toolsets rather than professions.
   - Ensure higher-Tier options escalate in scope, provenance, or complication rather than silently breaking their Trappings category (for instance, a [III] Light weapon or Foot mobility still fits its category's nature, even when tied to greater clout, rarity, or territory).
3. For each Domain, produce one row per Trappings tag (e.g. Weapon → Improvised, Light, Martial, Heavy, Exotic), each with its own 6 options. Do not collapse a Domain into a single 6-option list.
4. Generate 6 Options per Trappings: Produce exactly 6 concrete, evocative, semicolon-separated options per Trappings row, tuned to the setting's register and material culture and appropriate to the chosen Tier.
5. Format Cleanly: State the Genre, optional Group, and Tier clearly, then present one Markdown table per Domain with columns Trappings and 6 Campaign Options.

## Gotchas

- Generate one Tier at a time by default: Do not dump [I], [II], and [III] together unless explicitly asked.
- Do not hardcode Class names: Tables belong to the Genre (and optional Group) at a given Tier, never to individual Classes, so multiclass builds can draw from the same lists.
- Avoid generic filler and Tier recycling: Every item should feel grounded in the requested setting and fit that Tier's scale rather than repeating identical options across Tiers or reading like generic filler.
- Keep items concise: Write each option as a crisp noun phrase (2-6 words) so players can scan or roll d6 quickly.
- Do not flatten Domains: A Domain is not one 6-item list; it is one row per Trappings tag, each with 6 options. Omitting tags (e.g. dropping Exotic, or merging Light/Martial) is an error.
- Cover every tag: The table must include all tags defined for that Domain in the ontology, even if some feel similar at Tier I.
