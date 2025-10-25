;; PropertyLedger - Real Estate Asset Management Smart Contract
;; A decentralized property ownership tracking system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-administrator tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-property-not-found (err u101))
(define-constant err-unauthorized-action (err u102))
(define-constant err-property-exists (err u103))
(define-constant err-invalid-phase (err u104))

;; Data Variables
(define-data-var property-sequence uint u0)

;; Property Phase Options
(define-constant PHASE-LISTED u0)
(define-constant PHASE-UNDER-CONTRACT u1)
(define-constant PHASE-IN-ESCROW u2)
(define-constant PHASE-TRANSFERRED u3)

;; Data Maps
(define-map properties
    { property-id: uint }
    {
        deed-reference: (string-ascii 100),
        original-owner: principal,
        active-owner: principal,
        phase: uint,
        registered-at: uint,
        modified-at: uint,
        property-address: (string-ascii 100),
        property-category: (string-ascii 100)
    }
)

(define-map transaction-record
    { property-id: uint, transaction-id: uint }
    {
        participant: principal,
        phase: uint,
        location-detail: (string-ascii 100),
        recorded-at: uint,
        notes: (string-ascii 256)
    }
)

(define-map transaction-tracker
    { property-id: uint }
    { total-transactions: uint }
)

(define-map authorized-agents
    { agent: principal, original-owner: principal }
    { authorized: bool }
)

;; Read-only functions
(define-read-only (get-property (property-id uint))
    (map-get? properties { property-id: property-id })
)

(define-read-only (get-transaction (property-id uint) (transaction-id uint))
    (map-get? transaction-record { property-id: property-id, transaction-id: transaction-id })
)

(define-read-only (get-transaction-count (property-id uint))
    (default-to { total-transactions: u0 } (map-get? transaction-tracker { property-id: property-id }))
)

(define-read-only (is-agent-authorized (agent principal) (original-owner principal))
    (default-to false (get authorized (map-get? authorized-agents { agent: agent, original-owner: original-owner })))
)

;; Private functions
(define-private (log-transaction (property-id uint))
    (let
        (
            (current-total (get total-transactions (get-transaction-count property-id)))
            (new-total (+ current-total u1))
        )
        (map-set transaction-tracker
            { property-id: property-id }
            { total-transactions: new-total }
        )
        new-total
    )
)

;; Public functions
(define-public (register-property (deed-reference (string-ascii 100)) (property-address (string-ascii 100)) (property-category (string-ascii 100)))
    (let
        (
            (property-id (var-get property-sequence))
        )
        ;; Create property entry
        (map-set properties
            { property-id: property-id }
            {
                deed-reference: deed-reference,
                original-owner: tx-sender,
                active-owner: tx-sender,
                phase: PHASE-LISTED,
                registered-at: burn-block-height,
                modified-at: burn-block-height,
                property-address: property-address,
                property-category: property-category
            }
        )
        ;; Initialize transaction tracker
        (map-set transaction-tracker
            { property-id: property-id }
            { total-transactions: u0 }
        )
        ;; Log initial transaction
        (map-set transaction-record
            { property-id: property-id, transaction-id: u0 }
            {
                participant: tx-sender,
                phase: PHASE-LISTED,
                location-detail: property-address,
                recorded-at: burn-block-height,
                notes: "Property registered and listed on blockchain"
            }
        )
        ;; Increment transaction tracker
        (log-transaction property-id)
        ;; Increment property sequence
        (var-set property-sequence (+ property-id u1))
        (ok property-id)
    )
)

(define-public (update-property-phase (property-id uint) (new-phase uint) (location-detail (string-ascii 100)) (notes (string-ascii 256)))
    (let
        (
            (property-data (unwrap! (get-property property-id) err-property-not-found))
            (next-transaction (get total-transactions (get-transaction-count property-id)))
        )
        ;; Check if caller is active owner or authorized agent
        (asserts! (or 
            (is-eq tx-sender (get active-owner property-data))
            (is-agent-authorized tx-sender (get original-owner property-data))
        ) err-unauthorized-action)
        
        ;; Validate phase
        (asserts! (<= new-phase PHASE-TRANSFERRED) err-invalid-phase)
        
        ;; Update property
        (map-set properties
            { property-id: property-id }
            (merge property-data {
                phase: new-phase,
                modified-at: burn-block-height
            })
        )
        
        ;; Add transaction record entry
        (map-set transaction-record
            { property-id: property-id, transaction-id: next-transaction }
            {
                participant: tx-sender,
                phase: new-phase,
                location-detail: location-detail,
                recorded-at: burn-block-height,
                notes: notes
            }
        )
        
        ;; Log transaction
        (log-transaction property-id)
        (ok true)
    )
)

(define-public (transfer-ownership (property-id uint) (new-owner principal) (location-detail (string-ascii 100)) (notes (string-ascii 256)))
    (let
        (
            (property-data (unwrap! (get-property property-id) err-property-not-found))
            (next-transaction (get total-transactions (get-transaction-count property-id)))
        )
        ;; Check if caller is active owner or authorized agent
        (asserts! (or 
            (is-eq tx-sender (get active-owner property-data))
            (is-agent-authorized tx-sender (get original-owner property-data))
        ) err-unauthorized-action)
        
        ;; Update property ownership
        (map-set properties
            { property-id: property-id }
            (merge property-data {
                active-owner: new-owner,
                modified-at: burn-block-height,
                phase: PHASE-IN-ESCROW
            })
        )
        
        ;; Add transaction record entry
        (map-set transaction-record
            { property-id: property-id, transaction-id: next-transaction }
            {
                participant: new-owner,
                phase: PHASE-IN-ESCROW,
                location-detail: location-detail,
                recorded-at: burn-block-height,
                notes: notes
            }
        )
        
        ;; Log transaction
        (log-transaction property-id)
        (ok true)
    )
)

(define-public (authorize-agent (agent principal))
    (begin
        (map-set authorized-agents
            { agent: agent, original-owner: tx-sender }
            { authorized: true }
        )
        (ok true)
    )
)

(define-public (revoke-agent (agent principal))
    (begin
        (map-set authorized-agents
            { agent: agent, original-owner: tx-sender }
            { authorized: false }
        )
        (ok true)
    )
)