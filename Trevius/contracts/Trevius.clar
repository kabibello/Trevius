;; Trevius - Medieval Kingdom Revenue Sharing Contract
;; A decentralized system for distributing kingdom treasures to noble landowners

;; Constants
(define-constant ROYAL_SOVEREIGN tx-sender)
(define-constant ERR_SOVEREIGN_ONLY (err u200))
(define-constant ERR_NOT_NOBLE (err u201))
(define-constant ERR_INSUFFICIENT_LANDS (err u202))
(define-constant ERR_TREASURE_CLAIMED (err u203))
(define-constant ERR_NO_TREASURE (err u204))
(define-constant ERR_INVALID_HOLDINGS (err u205))
(define-constant ERR_VAULT_NOT_FOUND (err u206))

;; Data Variables
(define-data-var kingdom-territories uint u1000000)
(define-data-var treasure-vault-id uint u0)

;; Data Maps
(define-map noble-landholdings principal uint)
(define-map treasure-vaults uint {
    total-gold: uint,
    gold-per-acre: uint,
    decreed-at: uint,
    is-available: bool
})
(define-map treasure-collections {vault-id: uint, noble: principal} bool)

;; Private Functions
(define-private (calculate-noble-share (noble principal) (vault-id uint))
    (let (
        (noble-acres (default-to u0 (map-get? noble-landholdings noble)))
        (vault-data (unwrap! (map-get? treasure-vaults vault-id) (err ERR_VAULT_NOT_FOUND)))
    )
    (ok (* noble-acres (get gold-per-acre vault-data)))
    )
)

(define-private (is-royal-sovereign)
    (is-eq tx-sender ROYAL_SOVEREIGN)
)

;; Public Functions

;; Grant land to a noble
(define-public (grant-land (noble principal) (acres uint))
    (begin
        (asserts! (is-royal-sovereign) ERR_SOVEREIGN_ONLY)
        (asserts! (> acres u0) ERR_INVALID_HOLDINGS)
        (ok (map-set noble-landholdings noble acres))
    )
)

;; Transfer land between nobles
(define-public (transfer-land (recipient principal) (acres uint))
    (let (
        (sender-acres (default-to u0 (map-get? noble-landholdings tx-sender)))
    )
    (asserts! (>= sender-acres acres) ERR_INSUFFICIENT_LANDS)
    (asserts! (> acres u0) ERR_INVALID_HOLDINGS)
    
    (map-set noble-landholdings tx-sender (- sender-acres acres))
    (map-set noble-landholdings recipient (+ (default-to u0 (map-get? noble-landholdings recipient)) acres))
    (ok true)
    )
)

;; Create a new treasure vault for distribution
(define-public (decree-treasure-distribution (total-gold uint))
    (let (
        (new-vault-id (+ (var-get treasure-vault-id) u1))
        (gold-per-territory (/ total-gold (var-get kingdom-territories)))
    )
    (asserts! (is-royal-sovereign) ERR_SOVEREIGN_ONLY)
    (asserts! (> total-gold u0) ERR_INVALID_HOLDINGS)
    
    (var-set treasure-vault-id new-vault-id)
    (map-set treasure-vaults new-vault-id {
        total-gold: total-gold,
        gold-per-acre: gold-per-territory,
        decreed-at: stacks-block-height,
        is-available: true
    })
    (ok new-vault-id)
    )
)

;; Collect treasure from a specific vault
(define-public (collect-treasure (vault-id uint))
    (let (
        (noble-acres (default-to u0 (map-get? noble-landholdings tx-sender)))
        (vault-data (unwrap! (map-get? treasure-vaults vault-id) ERR_VAULT_NOT_FOUND))
        (already-collected (default-to false (map-get? treasure-collections {vault-id: vault-id, noble: tx-sender})))
        (treasure-amount (unwrap! (calculate-noble-share tx-sender vault-id) ERR_NO_TREASURE))
    )
    (asserts! (> noble-acres u0) ERR_NOT_NOBLE)
    (asserts! (not already-collected) ERR_TREASURE_CLAIMED)
    (asserts! (get is-available vault-data) ERR_VAULT_NOT_FOUND)
    (asserts! (> treasure-amount u0) ERR_NO_TREASURE)
    
    (map-set treasure-collections {vault-id: vault-id, noble: tx-sender} true)
    (ok treasure-amount)
    )
)

;; Close a treasure vault
(define-public (close-vault (vault-id uint))
    (let (
        (vault-data (unwrap! (map-get? treasure-vaults vault-id) ERR_VAULT_NOT_FOUND))
    )
    (asserts! (is-royal-sovereign) ERR_SOVEREIGN_ONLY)
    
    (map-set treasure-vaults vault-id (merge vault-data {is-available: false}))
    (ok true)
    )
)

;; Read-only Functions

;; Get noble's land holdings
(define-read-only (get-noble-landholdings (noble principal))
    (default-to u0 (map-get? noble-landholdings noble))
)

;; Get treasure vault information
(define-read-only (get-treasure-vault (vault-id uint))
    (map-get? treasure-vaults vault-id)
)

;; Check if treasure has been collected
(define-read-only (has-collected-treasure (vault-id uint) (noble principal))
    (default-to false (map-get? treasure-collections {vault-id: vault-id, noble: noble}))
)

;; Get total kingdom territories
(define-read-only (get-kingdom-territories)
    (var-get kingdom-territories)
)

;; Get current vault ID
(define-read-only (get-current-vault-id)
    (var-get treasure-vault-id)
)

;; Calculate potential treasure for a noble
(define-read-only (get-potential-treasure (noble principal) (vault-id uint))
    (calculate-noble-share noble vault-id)
)