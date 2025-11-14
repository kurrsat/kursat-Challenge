module challenge::hero;

use std::string;

/// Hero NFT struct
public struct Hero has key, store {
    id: sui::object::UID,
    name: string::String,
    image_url: string::String,
    power: u64,
}

/// Hero metadata for tracking
public struct HeroMetadata has key {
    id: sui::object::UID,
    hero_id: sui::object::ID,
    timestamp: u64,
}

/// Getter function for hero name
public fun hero_name(hero: &Hero): string::String {
    hero.name
}

/// Getter function for hero image URL
public fun hero_image_url(hero: &Hero): string::String {
    hero.image_url
}

/// Getter function for hero power
public fun hero_power(hero: &Hero): u64 {
    hero.power
}

public fun create_hero(name: string::String, image_url: string::String, power: u64, ctx: &mut sui::tx_context::TxContext) {
    
    // Create a new Hero struct with the given parameters
    let hero = Hero {
        id: sui::object::new(ctx),
        name: name,
        image_url: image_url,
        power: power
    };

    // Create HeroMetadata and freeze it for tracking
    let metadata = HeroMetadata {
        id: sui::object::new(ctx),
        hero_id: sui::object::id(&hero), // Get Hero ID before it's moved
        timestamp: sui::tx_context::epoch_timestamp_ms(ctx)
    };
    
    // Use transfer::freeze_object() to make metadata immutable
    sui::transfer::freeze_object(metadata);

    // Transfer the hero to the transaction sender
    sui::transfer::public_transfer(hero, sui::tx_context::sender(ctx));
}