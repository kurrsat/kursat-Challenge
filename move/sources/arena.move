module challenge::arena;

use challenge::hero::{Self as hero, Hero};

/// Arena struct for battles
public struct Arena has key {
    id: sui::object::UID,
    warrior: Hero,
    owner: address,
}

/// Event emitted when an arena is created
public struct ArenaCreated has copy, drop {
    arena_id: sui::object::ID,
    timestamp: u64,
}

/// Event emitted when a battle is completed
public struct ArenaCompleted has copy, drop {
    winner_id: sui::object::ID,
    loser_id: sui::object::ID,
}

public fun create_arena(hero: Hero, ctx: &mut sui::tx_context::TxContext) {

    // Create an arena object
    let arena = Arena {
        id: sui::object::new(ctx),
        warrior: hero,
        owner: sui::tx_context::sender(ctx)
    };

    // Emit ArenaCreated event
    sui::event::emit(ArenaCreated {
        arena_id: sui::object::id(&arena),
        timestamp: sui::tx_context::epoch_timestamp_ms(ctx)
    });
    
    // Use transfer::share_object() to make it publicly tradeable
    sui::transfer::share_object(arena);
}

public fun battle(hero: Hero, arena: Arena, ctx: &mut sui::tx_context::TxContext) {
    
    // Implement battle logic
    // Destructure arena to get id, warrior, and owner
    let Arena { id, warrior, owner } = arena;

    // Get object IDs before they are moved/consumed
    let hero_id = sui::object::id(&hero);
    let warrior_id = sui::object::id(&warrior);

    // Compare hero.hero_power() with warrior.hero_power()
    if (hero::hero_power(&hero) > hero::hero_power(&warrior)) {
        // If hero wins: both heroes go to ctx.sender()
        sui::transfer::public_transfer(hero, sui::tx_context::sender(ctx));
        sui::transfer::public_transfer(warrior, sui::tx_context::sender(ctx));

        // Emit ArenaCompleted event
        sui::event::emit(ArenaCompleted {
            winner_id: hero_id,
            loser_id: warrior_id
        });
    } else {
        // If warrior wins: both heroes go to battle place owner
        sui::transfer::public_transfer(hero, owner);
        sui::transfer::public_transfer(warrior, owner);

        // Emit ArenaCompleted event
        sui::event::emit(ArenaCompleted {
            winner_id: warrior_id,
            loser_id: hero_id
        });
    };
    
    // Delete the battle place ID 
    sui::object::delete(id);
}