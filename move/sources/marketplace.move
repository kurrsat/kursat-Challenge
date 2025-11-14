module challenge::marketplace;

use sui::coin::{Self, Coin};
use sui::sui::SUI;
use challenge::hero::Hero;

/// Admin capability for privileged operations
public struct AdminCap has key, store {
    id: sui::object::UID,
}

/// Listing struct for marketplace
public struct ListHero has key, store {
    id: sui::object::UID,
    nft: Hero,
    price: u64,
    seller: address,
}

/// Event emitted when a hero is listed
public struct HeroListed has copy, drop {
    listing_id: sui::object::ID,
    seller: address,
    price: u64,
}

/// Event emitted when a hero is bought
public struct HeroBought has copy, drop {
    listing_id: sui::object::ID,
    seller: address,
    buyer: address,
    price: u64,
}

/// Error code for invalid payment
const EInvalidPayment: u64 = 0;

/// Getter function for listing price
public fun listing_price(list_hero: &ListHero): u64 {
    list_hero.price
}

fun init(ctx: &mut sui::tx_context::TxContext) {

    // NOTE: The init function runs once when the module is published
    // Initialize the module by creating AdminCap
    let admin_cap = AdminCap {
        id: sui::object::new(ctx)
    };
    
    // Transfer it to the module publisher (ctx.sender())
    sui::transfer::public_transfer(admin_cap, sui::tx_context::sender(ctx));
}

#[test_only]
public fun test_init(ctx: &mut sui::tx_context::TxContext) {
    init(ctx)
}

public fun list_hero(nft: Hero, price: u64, ctx: &mut sui::tx_context::TxContext) {

    // Create a list_hero object for marketplace
    let list_hero = ListHero {
        id: sui::object::new(ctx),
        nft: nft,
        price: price,
        seller: sui::tx_context::sender(ctx)
    };

    // Emit HeroListed event with listing details
    sui::event::emit(HeroListed {
        listing_id: sui::object::id(&list_hero),
        seller: sui::tx_context::sender(ctx),
        price: price
    });
    
    // Use transfer::share_object() to make it publicly tradeable
    sui::transfer::share_object(list_hero);
}

public fun buy_hero(list_hero: ListHero, coin: Coin<SUI>, ctx: &mut sui::tx_context::TxContext) {

    // Destructure list_hero to get id, nft, price, and seller
    let ListHero { id, nft, price, seller } = list_hero;

    // Use assert! to verify coin value equals listing price
    assert!(sui::coin::value(&coin) == price, EInvalidPayment);

    // Transfer coin to seller
    sui::transfer::public_transfer(coin, seller);
    
    // Transfer hero NFT to buyer (ctx.sender())
    sui::transfer::public_transfer(nft, sui::tx_context::sender(ctx));

    // Emit HeroBought event with transaction details
    sui::event::emit(HeroBought {
        listing_id: sui::object::uid_to_inner(&id),
        seller: seller,
        buyer: sui::tx_context::sender(ctx),
        price: price
    });

    // Delete the listing ID
    sui::object::delete(id);
}

public fun delist(_: &AdminCap, list_hero: ListHero) {

    // NOTE: The AdminCap parameter ensures only admin can call this
    // Implement admin delist functionality
    // Destructure list_hero (ignore price with "price: _")
    let ListHero { id, nft, price: _, seller } = list_hero;

    // Transfer NFT back to original seller
    sui::transfer::public_transfer(nft, seller);
    
    // Delete the listing ID
    sui::object::delete(id);
}

public fun change_the_price(_: &AdminCap, list_hero: &mut ListHero, new_price: u64) {

    // NOTE: The AdminCap parameter ensures only admin can call this
    // list_hero has &mut so price can be modified     
    // Update the listing price
    list_hero.price = new_price;
}