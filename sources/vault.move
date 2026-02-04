module zaif_addr::whitelisted_vault {

    // -- Imports --
    use std::vector;
    use std::signer;
    use aptos_framework::account::{Self, SignerCapability};
    use aptos_framework::coin;
    use aptos_framework::aptos_coin;
    use aptos_framework::event;
    use aptos_framework::object::Object;
    use aptos_framework::fungible_asset;
    use aptos_framework::primary_fungible_store;

    // -- Seeds --
    const VAULT_SEED: vector<u8> = b"Vault";
    const WHITELISTED_SEED: vector<u8> = b"Whitelisted_addrs";
    const ADMIN_ADDR: address = @zaif_addr;

    // -- Error Codes
    /// Only Admin can use this function
    const E_IS_NOT_ADMIN: u64 = 1;
    /// the address already exists in list
    const E_ALREADY_EXIST: u64 = 2;
    /// the address not exists in list
    const E_NOT_EXIST: u64 = 3;
    /// the address is not whitelisted
    const E_NOT_WHITELISTED: u64 = 4;
    /// Not Enough FUnd to Transfer
    const E_NOT_ENOUGH_FUND_TO_TRANSFER: u64 = 5;

    // -- Resources --
    struct Vault has key {}

    struct VaultConfig has key {
        vault_addr: address,
        wl_addr: address
    }

    struct WhitelistedAddrs has key, store {
        allowed_addr: vector<address>
    }

    struct Capabilies has key {
        vault_cap: SignerCapability,
        wl_cap: SignerCapability
    }

    // -- Events --
    #[event]
    struct WhitelistingAddress has store, drop {
        new_addr: address
    }

    #[event]
    struct DelistingAddress has store, drop {
        removed_addr: address
    }

    #[event]
    struct Deposit has store, drop {
        client_addr: address,
        amount: u64
    }

    // -- Initialization --
    // creating resource account for Vault Treasury
    // seprate resource account for Whitelisted addresses
    // all addreses stored under Admin Address
    fun init_module(admin: &signer) {

        let (vault_signer, vault_cap) =
            account::create_resource_account(admin, VAULT_SEED);
        let (wl_signer, wl_cap) =
            account::create_resource_account(admin, WHITELISTED_SEED);

        let vault_addr = signer::address_of(&vault_signer);
        let wl_addr = signer::address_of(&wl_signer);

        move_to(&vault_signer, Vault {});
        move_to(
            &wl_signer,
            WhitelistedAddrs {
                allowed_addr: vector::empty<address>()
            }
        );
        move_to(admin, VaultConfig { vault_addr, wl_addr });
        move_to(admin, Capabilies { vault_cap, wl_cap });

    }

    // -- Public Entry Functions --
    // Whitelisting Only Admin Function 
    public entry fun whitelist_address(
        owner: &signer, address: address
    ) acquires VaultConfig, WhitelistedAddrs {

        let owner_addr = signer::address_of(owner);
        assert!(owner_addr == ADMIN_ADDR, E_IS_NOT_ADMIN);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        assert!(!wl_config.allowed_addr.contains(&address), E_ALREADY_EXIST);
        wl_config.allowed_addr.push_back(address);

        event::emit(WhitelistingAddress { new_addr: address })
    }

    // Bulk listing Only Admin
    public entry fun bulk_whitelist_address(
        owner: &signer, addresses: vector<address>
    ) acquires VaultConfig, WhitelistedAddrs {

        let owner_addr = signer::address_of(owner);
        assert!(owner_addr == ADMIN_ADDR, E_IS_NOT_ADMIN);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        for (i in 0..addresses.length()) {

            let addr = addresses.borrow(i);
            assert!(!wl_config.allowed_addr.contains(addr), E_ALREADY_EXIST);
            wl_config.allowed_addr.push_back(*addr);

            event::emit(WhitelistingAddress { new_addr: *addr })
        };
    }

    // Delisting Address Only Admin
    public entry fun delist_address(
        owner: &signer, address: address
    ) acquires VaultConfig, WhitelistedAddrs {

        let owner_addr = signer::address_of(owner);
        assert!(owner_addr == ADMIN_ADDR, E_IS_NOT_ADMIN);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);
        
        assert!(wl_config.allowed_addr.contains(&address), E_NOT_EXIST);
        wl_config.allowed_addr.remove_value(&address);

        event::emit(DelistingAddress { removed_addr: address });
    }

    // Bulk delisting Only Admin
    public entry fun bulk_delist_address(
        owner: &signer, addresses: vector<address>
    ) acquires VaultConfig, WhitelistedAddrs {

        let owner_addr = signer::address_of(owner);
        assert!(owner_addr == ADMIN_ADDR, E_IS_NOT_ADMIN);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        for (i in 0..addresses.length()) {
            let addr = addresses.borrow(i);

            assert!(wl_config.allowed_addr.contains(addr), E_NOT_EXIST);
            wl_config.allowed_addr.remove_value(addr);

            event::emit(DelistingAddress { removed_addr: *addr });

        }
    }

    // Only Whitelisted Address can Deposit Default APT coin
    public entry fun deposit(client: &signer, amount: u64) acquires WhitelistedAddrs, VaultConfig {

        let client_addr = signer::address_of(client);
        let config = borrow_global_mut<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        assert!(wl_config.allowed_addr.contains(&client_addr),E_NOT_WHITELISTED);
        coin::transfer<aptos_coin::AptosCoin>(client, config.vault_addr, amount);
        
        event::emit(Deposit { client_addr, amount });
    }


    // Admin Deposit
    public entry fun admin_deposit(admin: &signer, amount: u64) {
        let admin_addr = signer::address_of(admin);
        assert!(admin_addr == ADMIN_ADDR, E_IS_NOT_ADMIN);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        coin::transfer<aptos_coin::AptosCoin>(admin, config.vault_addr, amount);
    }

    // Admin Withdraw
    public entry fun admin_withdraw(admin: &signer, amount: u64) acquires Capabilies, VaultConfig {

        let admin_addr = signer::address_of(admin);
        assert!(admin_addr == ADMIN_ADDR, E_IS_NOT_ADMIN);

        let capability = borrow_global<Capabilies>(admin_addr);
        let vault_signer = account::create_signer_with_capability(&capability.vault_cap);
        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        assert!(coin::is_balance_at_least<aptos_coin::AptosCoin>(config.vault_addr,amount),E_NOT_ENOUGH_FUND_TO_TRANSFER);
        coin::transfer<aptos_coin::AptosCoin>(&vault_signer, admin_addr, amount);
    }

    // Deposit of FA coin by providing Metadata of an FA
    public entry fun deposit_fa(client: &signer, amount: u64, metadata : Object<fungible_asset::Metadata>){
        
        let client_addr = signer::address_of(client);
        let config = borrow_global_mut<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);
        
        assert!(wl_config.allowed_addr.contains(&client_addr),E_NOT_WHITELISTED);
        primary_fungible_store::transfer(client,metadata,config.vault_addr, amount);

    }

    // -- View Functions --
    
    // check resource account FA balance 
    #[view]
    public fun fa_balance(metadata : Object<fungible_asset::Metadata>) :u64{
        let config = borrow_global_mut<VaultConfig>(ADMIN_ADDR);
        primary_fungible_store::balance(config.vault_addr, metadata)
    }

    // Check Resources account balance Default : APT
    #[view]
    public fun view_balance(): u64 {
        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        coin::balance<aptos_coin::AptosCoin>(config.vault_addr)
    }

    // check whitelisted Addresses
    #[view]
    public fun view_addresses(): vector<address> {
        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global<WhitelistedAddrs>(config.wl_addr);
        wl_config.allowed_addr
    }

    // -- tests --
    #[test(account = @zaif_addr)]
    fun test_whitelisting(account : &signer){
        init_module(account);
        let customer_addr = @0x123;

        whitelist_address(account,customer_addr);
        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        assert!(wl_config.allowed_addr.contains(&customer_addr),101);
    }

    #[expected_failure]
    #[test(account = @0xabc123)]
    fun test_whitelisting_without_owner(account : &signer){
        init_module(account);
        let customer_addr = @0x123;

        whitelist_address(account,customer_addr);
        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        assert!(wl_config.allowed_addr.contains(&customer_addr),101);
    }

    #[test(account = @zaif_addr)]
    fun test_bulk_whitelisting(account: &signer){
        init_module(account);
        let dummy_addr1 = @0x11111;
        let dummy_addr2 = @0x22222;
        let dummy_addr3 = @0x33333;

        let addrs = vector::empty<address>();
        addrs.push_back(dummy_addr1);
        addrs.push_back(dummy_addr2);
        addrs.push_back(dummy_addr3);
        bulk_whitelist_address(account,addrs);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        assert!(wl_config.allowed_addr.contains(&dummy_addr1),101);
        assert!(wl_config.allowed_addr.contains(&dummy_addr2),101);
        assert!(wl_config.allowed_addr.contains(&dummy_addr3),101);
        
    } 

    #[expected_failure]
    #[test(account = @0xabc)]
    fun test_bulk_whitelisting_without_admin(account: &signer){
        init_module(account);
        let dummy_addr1 = @0x11111;
        let dummy_addr2 = @0x22222;
        let dummy_addr3 = @0x33333;

        let addrs = vector::empty<address>();
        addrs.push_back(dummy_addr1);
        addrs.push_back(dummy_addr2);
        addrs.push_back(dummy_addr3);
        bulk_whitelist_address(account,addrs);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);

        assert!(wl_config.allowed_addr.contains(&dummy_addr1),101);
        assert!(wl_config.allowed_addr.contains(&dummy_addr2),101);
        assert!(wl_config.allowed_addr.contains(&dummy_addr3),101);
        
    }

    #[test(account = @zaif_addr)]
    fun test_delist_addr(account: &signer){
        init_module(account);
        let customer_addr = @0x123;

        whitelist_address(account,customer_addr);
        delist_address(account,customer_addr);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);
        assert!(!wl_config.allowed_addr.contains(&customer_addr),101);

    }

    #[expected_failure]
    #[test(account = @0xabc)]
    fun test_delist_addr_without_admin(account: &signer){
        init_module(account);
        let customer_addr = @0x123;

        whitelist_address(account,customer_addr);
        delist_address(account,customer_addr);

        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);
        assert!(!wl_config.allowed_addr.contains(&customer_addr),101);
    }

    #[test(account= @zaif_addr)]
    fun test_bulk_delisting(account: &signer){
        init_module(account);
        let dummy_addr1 = @0x11111;
        let dummy_addr2 = @0x22222;
        let dummy_addr3 = @0x33333;

        let addrs = vector::empty<address>();
        addrs.push_back(dummy_addr1);
        addrs.push_back(dummy_addr2);
        addrs.push_back(dummy_addr3);
        bulk_whitelist_address(account,addrs);
        bulk_delist_address(account,addrs);
        let config = borrow_global<VaultConfig>(ADMIN_ADDR);
        let wl_config = borrow_global_mut<WhitelistedAddrs>(config.wl_addr);
        
        assert!(!wl_config.allowed_addr.contains(&dummy_addr1),101);
        assert!(!wl_config.allowed_addr.contains(&dummy_addr2),101);
        assert!(!wl_config.allowed_addr.contains(&dummy_addr3),101);
    }                

    #[expected_failure]
    #[test(account = @zaif_addr)]
    fun test_deposit_without_whitelisting(account : &signer){
        init_module(account);
        let customer = account::create_account_for_test(@0x123);
        deposit(&customer, 1000000);
    }

    #[test(account = @zaif_addr)]
    fun test_deposit(account : &signer){
        init_module(account);
        let customer = account::create_account_for_test(@0x123);
        let customer_addr = signer::address_of(&customer);
        aptos_framework::aptos_coin_tests::mint_apt_fa_to_primary_fungible_store_for_test(customer_addr,10000);
        whitelist_address(account, customer_addr);
        deposit(&customer,10000);

        let amount = view_balance();
        assert!(amount == 10000 , 101);
    }
    #[expected_failure]
    #[test(account = @0x123)]
    fun test_admin_deposit_without_admin(account: &signer){
        init_module(account);
        aptos_framework::aptos_coin_tests::mint_apt_fa_to_primary_fungible_store_for_test(signer::address_of(account),10000); 
        admin_deposit(account,10000);
    }

    #[test(account = @zaif_addr)]
    fun test_admin_deposit(account: &signer){
        init_module(account);
        aptos_framework::aptos_coin_tests::mint_apt_fa_to_primary_fungible_store_for_test(signer::address_of(account),10000); 
        admin_deposit(account,10000);
    }

    #[expected_failure]
    #[test(account = @0x123)]
    fun test_admin_withdraw_without_admin(account: &signer){
        init_module(account);
        admin_withdraw(account,10000);
    }


    #[test(account = @zaif_addr)]
    fun test_admin_withdraw(account: &signer){
        init_module(account);
        aptos_framework::aptos_coin_tests::mint_apt_fa_to_primary_fungible_store_for_test(signer::address_of(account),10000); 
        admin_deposit(account,10000);
        admin_withdraw(account,10000);
    }

    #[expected_failure(abort_code = E_NOT_WHITELISTED, location = Self)]
    #[test(account = @zaif_addr)]
    fun test_fa_deposit_without_whitelisting(account : &signer){
        init_module(account);

        let customer = account::create_account_for_test(@0x123);
        let customer_addr = signer::address_of(&customer);
        
        aptos_framework::aptos_coin_tests::mint_apt_fa_to_primary_fungible_store_for_test(customer_addr,10000);

        let metadata = coin::paired_metadata<aptos_coin::AptosCoin>();
        let real_metadata = metadata.destroy_some(); 
        
        deposit_fa(&customer,1000,real_metadata);

    }


    #[test(account = @zaif_addr)]
    fun test_fa_deposit(account : &signer){
        init_module(account);

        let customer = account::create_account_for_test(@0x123);
        let customer_addr = signer::address_of(&customer);
        
        aptos_framework::aptos_coin_tests::mint_apt_fa_to_primary_fungible_store_for_test(customer_addr,10000);
        whitelist_address(account, customer_addr);

        let metadata = coin::paired_metadata<aptos_coin::AptosCoin>();
        let real_metadata = metadata.destroy_some(); 
        
        deposit_fa(&customer,1000,real_metadata);

    }
}

