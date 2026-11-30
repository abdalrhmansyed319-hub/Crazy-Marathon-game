# CRAZY MARATHON — Progression and Economy

**Status:** Design proposal; initial prototype contains no economy or online progression.

## Principles

- Rewards reinforce participation, mastery, exploration, and completion—not griefing or time spent in menus.
- Competitive power, movement, collision, visibility, and hitbox are identical for all cosmetics. No pay-to-win, loot boxes, or paid random draws.
- A player can enjoy offline practice without internet. Online currency, inventory ownership, purchases, ranks, and leaderboard submissions require authoritative validation.
- A reward table is typed/validated data; amounts, caps, and unlock rules are tunable resources, not constants embedded in scripts.

## Proposed reward loop

Award a small participation baseline for completing a race, then add capped placement, clean checkpoint, and challenge bonuses. A race does not pay extra for attacking, knocking down, or repeatedly targeting opponents. XP tracks account/player milestones; soft currency buys fixed-price cosmetics. Achievements reward notable play without making players harm others. Item rarity is cosmetic catalog presentation, not random probability.

## Scope gates

First playable: no currency/shop/inventory. Vertical slice: one sample result/reward screen with test data only if it clarifies the loop. Offline release: local profile/save validated and versioned. Online economy: server-owned grants, idempotent purchase transactions, audit trail, rollback/recovery, exploit tests, and chosen backend are required before activation. Seasons, real-money purchases, gifting, trading, and global ranked rewards are deferred until business, legal, support, and moderation ownership are approved.

Pricing, reward rates, progression pace, and monetization are open questions; do not invent production prices from a prototype.
