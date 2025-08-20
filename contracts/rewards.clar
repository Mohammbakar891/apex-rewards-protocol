;; Apex Rewards Protocol - Professional Dividend Distribution System
;; Enterprise-grade protocol for transparent and efficient reward distribution

;; Constants
(define-constant PROTOCOL-ADMIN tx-sender)
(define-constant ERR-ADMIN-ONLY (err u300))
(define-constant ERR-INSUFFICIENT-REWARDS (err u301))
(define-constant ERR-TRANSFER-FAILED (err u302))
(define-constant ERR-INVALID-AMOUNT (err u303))
(define-constant ERR-BALANCE-UPDATE-FAILED (err u304))
(define-constant ERR-COOLDOWN-PERIOD-ACTIVE (err u305))
(define-constant ERR-NO-UNCLAIMED-REWARDS (err u306))
(define-constant REWARD-COOLDOWN-BLOCKS u10000)

;; Protocol state variables
(define-data-var total-rewards-pool uint u0)
(define-data-var reward-rate-per-unit uint u0)
(define-data-var last-distribution-block uint u0)
(define-data-var total-participant-stakes uint u0)
(define-data-var total-claimed-rewards uint u0)

;; Participant tracking maps
(define-map participant-claimed-rewards principal uint)
(define-map participant-stake-balance principal uint)

;; Protocol query functions
(define-read-only (get-current-reward-rate)
  (var-get reward-rate-per-unit)
)

(define-read-only (get-claimable-rewards (participant principal))
  (let (
    (stake-balance (stx-get-balance participant))
    (already-claimed (default-to u0 (map-get? participant-claimed-rewards participant)))
    (total-reward-entitlement (* stake-balance (var-get reward-rate-per-unit)))
  )
    (if (> total-reward-entitlement already-claimed)
        (- total-reward-entitlement already-claimed)
        u0)
  )
)

(define-read-only (get-protocol-balance)
  (stx-get-balance (as-contract tx-sender))
)

;; Internal protocol functions
(define-private (update-reward-rate (new-rewards uint))
  (let (
    (current-stake-total (var-get total-participant-stakes))
    (updated-rewards-pool (+ (var-get total-rewards-pool) new-rewards))
  )
    (if (> current-stake-total u0)
        (var-set reward-rate-per-unit (/ updated-rewards-pool current-stake-total))
        (var-set reward-rate-per-unit u0))
    (var-set total-rewards-pool updated-rewards-pool)
  )
)

;; Protocol administration functions
(define-public (deposit-rewards (reward-amount uint))
  (begin
    (asserts! (is-eq tx-sender PROTOCOL-ADMIN) ERR-ADMIN-ONLY)
    (asserts! (> reward-amount u0) ERR-INVALID-AMOUNT)
    (try! (stx-transfer? reward-amount tx-sender (as-contract tx-sender)))
    (update-reward-rate reward-amount)
    (var-set last-distribution-block block-height)
    (ok true)
  )
)

(define-public (update-participant-balance)
  (let (
    (current-balance (stx-get-balance tx-sender))
    (previous-balance (default-to u0 (map-get? participant-stake-balance tx-sender)))
  )
    (map-set participant-stake-balance tx-sender current-balance)
    (var-set total-participant-stakes (+ (var-get total-participant-stakes) (- current-balance previous-balance)))
    (ok current-balance)
  )
)

(define-public (claim-rewards)
  (let (
    (participant-balance (unwrap! (update-participant-balance) ERR-BALANCE-UPDATE-FAILED))
    (claimable-amount (get-claimable-rewards tx-sender))
  )
    (asserts! (> claimable-amount u0) ERR-INSUFFICIENT-REWARDS)
    (map-set participant-claimed-rewards tx-sender 
             (+ (default-to u0 (map-get? participant-claimed-rewards tx-sender)) claimable-amount))
    (var-set total-claimed-rewards (+ (var-get total-claimed-rewards) claimable-amount))
    (as-contract (stx-transfer? claimable-amount tx-sender tx-sender))
  )
)

(define-public (refresh-total-stakes)
  (begin
    (asserts! (is-eq tx-sender PROTOCOL-ADMIN) ERR-ADMIN-ONLY)
    (var-set total-participant-stakes (stx-get-balance (as-contract tx-sender)))
    (ok (var-get total-participant-stakes))
  )
)

(define-public (withdraw-unclaimed-rewards)
  (let (
    (current-block block-height)
    (last-reward-block (var-get last-distribution-block))
    (unclaimed-amount (- (var-get total-rewards-pool) (var-get total-claimed-rewards)))
  )
    (asserts! (is-eq tx-sender PROTOCOL-ADMIN) ERR-ADMIN-ONLY)
    (asserts! (> (- current-block last-reward-block) REWARD-COOLDOWN-BLOCKS) ERR-COOLDOWN-PERIOD-ACTIVE)
    (asserts! (> unclaimed-amount u0) ERR-NO-UNCLAIMED-REWARDS)
    (var-set total-rewards-pool (- (var-get total-rewards-pool) unclaimed-amount))
    (as-contract (stx-transfer? unclaimed-amount tx-sender PROTOCOL-ADMIN))
  )
)

;; Protocol initialization
(begin
  (var-set total-rewards-pool u0)
  (var-set reward-rate-per-unit u0)
  (var-set last-distribution-block block-height)
  (var-set total-participant-stakes u0)
  (var-set total-claimed-rewards u0)
)