# Trevius - Medieval Kingdom Revenue Sharing Contract

A decentralized smart contract built on Clarity (Stacks blockchain) that implements a medieval-themed revenue distribution system. The contract allows a sovereign ruler to distribute kingdom treasures proportionally to noble landowners based on their land holdings.

## Overview

Trevius enables:
- **Land Management**: Grant and transfer land between nobles
- **Treasure Distribution**: Create treasure vaults with proportional payouts
- **Decentralized Claims**: Nobles can claim their share of treasures independently
- **Transparent Tracking**: All transactions and holdings are recorded on-chain

## Contract Architecture

### Constants
- `ROYAL_SOVEREIGN`: The deployer of the contract (the kingdom's ruler)
- Error codes for various failure conditions (200-206)

### Core Data Structures

#### Data Variables
- `kingdom-territories`: Total available land in the kingdom (default: 1,000,000 acres)
- `treasure-vault-id`: Counter for treasure vault IDs

#### Data Maps
- `noble-landholdings`: Maps nobles (principals) to their land holdings (uint)
- `treasure-vaults`: Stores treasure vault information
- `treasure-collections`: Tracks which nobles have claimed from which vaults

## Functions

### Administrative Functions (Sovereign Only)

#### `grant-land`
```clarity
(grant-land (noble principal) (acres uint))
```
Grants land to a noble. Only the sovereign can call this function.

**Parameters:**
- `noble`: The principal to receive land
- `acres`: Amount of land to grant

**Returns:** `(ok true)` on success

#### `decree-treasure-distribution`
```clarity
(decree-treasure-distribution (total-gold uint))
```
Creates a new treasure vault for distribution among nobles.

**Parameters:**
- `total-gold`: Total amount of treasure to distribute

**Returns:** Vault ID on success

**Logic:**
- Calculates `gold-per-acre` by dividing total gold by kingdom territories
- Creates a new vault with unique ID
- Sets vault as available for claims

#### `close-vault`
```clarity
(close-vault (vault-id uint))
```
Closes a treasure vault, preventing further claims.

**Parameters:**
- `vault-id`: ID of the vault to close

**Returns:** `(ok true)` on success

### Public Functions (Noble Actions)

#### `transfer-land`
```clarity
(transfer-land (recipient principal) (acres uint))
```
Allows nobles to transfer land to other nobles.

**Parameters:**
- `recipient`: Principal receiving the land
- `acres`: Amount of land to transfer

**Requirements:**
- Sender must have sufficient land
- Transfer amount must be greater than 0

#### `collect-treasure`
```clarity
(collect-treasure (vault-id uint))
```
Allows nobles to claim their share from a treasure vault.

**Parameters:**
- `vault-id`: ID of the vault to claim from

**Requirements:**
- Noble must own land
- Cannot have already claimed from this vault
- Vault must be available
- Calculated treasure amount must be greater than 0

**Returns:** Amount of treasure claimed

### Read-Only Functions

#### `get-noble-landholdings`
```clarity
(get-noble-landholdings (noble principal))
```
Returns the land holdings of a specific noble.

#### `get-treasure-vault`
```clarity
(get-treasure-vault (vault-id uint))
```
Returns information about a specific treasure vault:
- `total-gold`: Total treasure in the vault
- `gold-per-acre`: Treasure amount per acre of land
- `decreed-at`: Block height when vault was created
- `is-available`: Whether the vault is open for claims

#### `has-collected-treasure`
```clarity
(has-collected-treasure (vault-id uint) (noble principal))
```
Checks if a noble has already claimed from a specific vault.

#### `get-kingdom-territories`
```clarity
(get-kingdom-territories)
```
Returns the total territories in the kingdom.

#### `get-current-vault-id`
```clarity
(get-current-vault-id)
```
Returns the current vault ID counter.

#### `get-potential-treasure`
```clarity
(get-potential-treasure (noble principal) (vault-id uint))
```
Calculates how much treasure a noble can claim from a specific vault.

## Usage Examples

### 1. Grant Land to a Noble
```clarity
;; Sovereign grants 1000 acres to a noble
(grant-land 'SP1234...NOBLE1 u1000)
```

### 2. Create Treasure Distribution
```clarity
;; Sovereign creates a treasure vault with 100,000 gold
(decree-treasure-distribution u100000)
;; Returns vault ID, e.g., u1
```

### 3. Noble Claims Treasure
```clarity
;; Noble with 1000 acres claims from vault 1
;; Will receive: 1000 * (100000 / 1000000) = 100 gold
(collect-treasure u1)
```

### 4. Transfer Land Between Nobles
```clarity
;; Noble transfers 500 acres to another noble
(transfer-land 'SP5678...NOBLE2 u500)
```

## Error Handling

| Error Code | Constant | Description |
|------------|----------|-------------|
| 200 | ERR_SOVEREIGN_ONLY | Action requires sovereign privileges |
| 201 | ERR_NOT_NOBLE | Caller has no land holdings |
| 202 | ERR_INSUFFICIENT_LANDS | Not enough land for transfer |
| 203 | ERR_TREASURE_CLAIMED | Treasure already claimed from this vault |
| 204 | ERR_NO_TREASURE | No treasure available to claim |
| 205 | ERR_INVALID_HOLDINGS | Invalid land amount (must be > 0) |
| 206 | ERR_VAULT_NOT_FOUND | Treasure vault doesn't exist |

## Economic Model

The contract implements a **proportional distribution system**:

1. **Land-Based Shares**: Treasure distribution is proportional to land ownership
2. **Fixed Supply**: Total kingdom territories remain constant (1M acres)
3. **One-Time Claims**: Each noble can only claim once per vault
4. **Sovereign Control**: Only the sovereign can grant land and create distributions

### Example Calculation
- Kingdom has 1,000,000 total territories
- Noble owns 10,000 acres (1% of kingdom)
- Treasure vault contains 50,000 gold
- Noble's share: 10,000 × (50,000 ÷ 1,000,000) = 500 gold

## Security Considerations

1. **Sovereign Trust**: The system relies on the sovereign's integrity for land grants
2. **No Token Integration**: Contract doesn't handle actual token transfers (implementation-specific)
3. **Immutable Records**: Land grants and treasure claims are permanently recorded
4. **Access Control**: Administrative functions are restricted to the sovereign

## Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the `ROYAL_SOVEREIGN`
3. Sovereign can immediately start granting land and creating treasure distributions

## Integration

This contract can be integrated with:
- **Token Contracts**: For actual gold/treasure token distributions
- **NFT Systems**: For representing land as non-fungible assets
- **Governance Systems**: For decentralized decision-making on distributions
- **Frontend Applications**: For user-friendly interfaces