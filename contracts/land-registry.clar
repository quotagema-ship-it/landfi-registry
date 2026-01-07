;; LandFi Registry - Blockchain Land Title Management System
;; A comprehensive smart contract for managing property ownership, transfers, and verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-property-not-found (err u102))
(define-constant err-property-exists (err u103))
(define-constant err-not-property-owner (err u104))
(define-constant err-transfer-not-found (err u105))
(define-constant err-invalid-transfer (err u106))
(define-constant err-property-disputed (err u107))
(define-constant err-invalid-price (err u108))
(define-constant err-invalid-area (err u109))
(define-constant err-not-registrar (err u110))
(define-constant err-already-registrar (err u111))
(define-constant err-transfer-pending (err u112))
(define-constant err-invalid-coordinates (err u113))
(define-constant err-empty-address (err u114))

;; Data Variables
(define-data-var property-id-nonce uint u0)
(define-data-var transfer-id-nonce uint u0)
(define-data-var total-properties-registered uint u0)
(define-data-var total-transfers-completed uint u0)
(define-data-var contract-initialized bool false)

;; Data Maps

;; Store authorized registrars who can register new properties
(define-map registrars principal bool)

;; Core property information
(define-map properties
  { property-id: uint }
  {
    owner: principal,
    property-address: (string-ascii 256),
    legal-description: (string-ascii 512),
    area-square-meters: uint,
    latitude: int,
    longitude: int,
    zoning-type: (string-ascii 64),
    purchase-price: uint,
    registration-date: uint,
    last-transfer-date: uint,
    is-disputed: bool,
    dispute-reason: (optional (string-ascii 256))
  }
)

;; Property transfer records
(define-map pending-transfers
  { transfer-id: uint }
  {
    property-id: uint,
    from-owner: principal,
    to-buyer: principal,
    proposed-price: uint,
    initiated-at: uint,
    buyer-approved: bool,
    status: (string-ascii 32)
  }
)

;; Track ownership history for each property
(define-map ownership-history
  { property-id: uint, entry-index: uint }
  {
    previous-owner: principal,
    new-owner: principal,
    transfer-price: uint,
    transfer-date: uint,
    transfer-id: uint
  }
)

;; Count history entries per property
(define-map property-history-count
  { property-id: uint }
  { count: uint }
)

;; Map property IDs by owner for quick lookup
(define-map owner-properties
  { owner: principal, index: uint }
  { property-id: uint }
)

;; Count properties owned by each principal
(define-map owner-property-count
  { owner: principal }
  { count: uint }
)

;; Active transfer for each property (only one at a time)
(define-map property-active-transfer
  { property-id: uint }
  { transfer-id: uint }
)

;; Private Functions

(define-private (increment-property-nonce)
  (let ((current-nonce (var-get property-id-nonce)))
    (var-set property-id-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (increment-transfer-nonce)
  (let ((current-nonce (var-get transfer-id-nonce)))
    (var-set transfer-id-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (add-to-owner-properties (owner principal) (prop-id uint))
  (let (
    (current-count (default-to u0 (get count (map-get? owner-property-count { owner: owner }))))
  )
    (map-set owner-properties { owner: owner, index: current-count } { property-id: prop-id })
    (map-set owner-property-count { owner: owner } { count: (+ current-count u1) })
  )
)

(define-private (record-ownership-history (prop-id uint) (prev-owner principal) (new-owner principal) (price uint) (trans-id uint))
  (let (
    (current-count (default-to u0 (get count (map-get? property-history-count { property-id: prop-id }))))
  )
    (map-set ownership-history
      { property-id: prop-id, entry-index: current-count }
      {
        previous-owner: prev-owner,
        new-owner: new-owner,
        transfer-price: price,
        transfer-date: stacks-block-height,
        transfer-id: trans-id
      }
    )
    (map-set property-history-count { property-id: prop-id } { count: (+ current-count u1) })
  )
)

;; Public Functions

;; Initialize contract and set first registrar
(define-public (initialize-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get contract-initialized)) err-not-authorized)
    (map-set registrars contract-owner true)
    (var-set contract-initialized true)
    (ok true)
  )
)

;; Add a new authorized registrar
(define-public (add-registrar (new-registrar principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? registrars new-registrar)) err-already-registrar)
    (map-set registrars new-registrar true)
    (ok true)
  )
)

;; Remove a registrar
(define-public (remove-registrar (registrar principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq registrar contract-owner)) err-not-authorized)
    (map-delete registrars registrar)
    (ok true)
  )
)

;; Register a new property (registrars only)
(define-public (register-property
    (owner principal)
    (property-address (string-ascii 256))
    (legal-description (string-ascii 512))
    (area-square-meters uint)
    (latitude int)
    (longitude int)
    (zoning-type (string-ascii 64))
    (purchase-price uint)
  )
  (let (
    (new-property-id (increment-property-nonce))
    (is-registrar (default-to false (map-get? registrars tx-sender)))
  )
    (asserts! is-registrar err-not-registrar)
    (asserts! (> area-square-meters u0) err-invalid-area)
    (asserts! (> purchase-price u0) err-invalid-price)
    (asserts! (> (len property-address) u0) err-empty-address)
    
    (map-set properties
      { property-id: new-property-id }
      {
        owner: owner,
        property-address: property-address,
        legal-description: legal-description,
        area-square-meters: area-square-meters,
        latitude: latitude,
        longitude: longitude,
        zoning-type: zoning-type,
        purchase-price: purchase-price,
        registration-date: stacks-block-height,
        last-transfer-date: stacks-block-height,
        is-disputed: false,
        dispute-reason: none
      }
    )
    
    (add-to-owner-properties owner new-property-id)
    (var-set total-properties-registered (+ (var-get total-properties-registered) u1))
    (ok new-property-id)
  )
)

;; Initiate a property transfer (current owner only)
(define-public (initiate-transfer (property-id uint) (buyer principal) (proposed-price uint))
  (let (
    (property (unwrap! (map-get? properties { property-id: property-id }) err-property-not-found))
    (new-transfer-id (increment-transfer-nonce))
  )
    (asserts! (is-eq tx-sender (get owner property)) err-not-property-owner)
    (asserts! (not (get is-disputed property)) err-property-disputed)
    (asserts! (is-none (map-get? property-active-transfer { property-id: property-id })) err-transfer-pending)
    (asserts! (> proposed-price u0) err-invalid-price)
    (asserts! (not (is-eq buyer tx-sender)) err-invalid-transfer)
    
    (map-set pending-transfers
      { transfer-id: new-transfer-id }
      {
        property-id: property-id,
        from-owner: tx-sender,
        to-buyer: buyer,
        proposed-price: proposed-price,
        initiated-at: stacks-block-height,
        buyer-approved: false,
        status: "pending"
      }
    )
    
    (map-set property-active-transfer { property-id: property-id } { transfer-id: new-transfer-id })
    (ok new-transfer-id)
  )
)

;; Buyer approves and completes the transfer
(define-public (approve-transfer (transfer-id uint))
  (let (
    (transfer (unwrap! (map-get? pending-transfers { transfer-id: transfer-id }) err-transfer-not-found))
    (property-id (get property-id transfer))
    (property (unwrap! (map-get? properties { property-id: property-id }) err-property-not-found))
  )
    (asserts! (is-eq tx-sender (get to-buyer transfer)) err-not-authorized)
    (asserts! (is-eq (get status transfer) "pending") err-invalid-transfer)
    (asserts! (not (get is-disputed property)) err-property-disputed)
    
    ;; Update transfer status
    (map-set pending-transfers
      { transfer-id: transfer-id }
      (merge transfer { buyer-approved: true, status: "completed" })
    )
    
    ;; Update property ownership
    (map-set properties
      { property-id: property-id }
      (merge property {
        owner: (get to-buyer transfer),
        purchase-price: (get proposed-price transfer),
        last-transfer-date: stacks-block-height
      })
    )
    
    ;; Record in history
    (record-ownership-history
      property-id
      (get from-owner transfer)
      (get to-buyer transfer)
      (get proposed-price transfer)
      transfer-id
    )
    
    ;; Add to new owner's properties
    (add-to-owner-properties (get to-buyer transfer) property-id)
    
    ;; Clear active transfer
    (map-delete property-active-transfer { property-id: property-id })
    
    (var-set total-transfers-completed (+ (var-get total-transfers-completed) u1))
    (ok true)
  )
)

;; Cancel a pending transfer (owner only)
(define-public (cancel-transfer (transfer-id uint))
  (let (
    (transfer (unwrap! (map-get? pending-transfers { transfer-id: transfer-id }) err-transfer-not-found))
    (property-id (get property-id transfer))
  )
    (asserts! (is-eq tx-sender (get from-owner transfer)) err-not-authorized)
    (asserts! (is-eq (get status transfer) "pending") err-invalid-transfer)
    
    (map-set pending-transfers
      { transfer-id: transfer-id }
      (merge transfer { status: "cancelled" })
    )
    
    (map-delete property-active-transfer { property-id: property-id })
    (ok true)
  )
)

;; Flag a property as disputed (owner only)
(define-public (flag-dispute (property-id uint) (reason (string-ascii 256)))
  (let (
    (property (unwrap! (map-get? properties { property-id: property-id }) err-property-not-found))
  )
    (asserts! (is-eq tx-sender (get owner property)) err-not-property-owner)
    
    (map-set properties
      { property-id: property-id }
      (merge property {
        is-disputed: true,
        dispute-reason: (some reason)
      })
    )
    (ok true)
  )
)

;; Resolve a dispute (registrars only)
(define-public (resolve-dispute (property-id uint) (new-owner principal))
  (let (
    (property (unwrap! (map-get? properties { property-id: property-id }) err-property-not-found))
    (is-registrar (default-to false (map-get? registrars tx-sender)))
  )
    (asserts! is-registrar err-not-registrar)
    (asserts! (get is-disputed property) err-invalid-transfer)
    
    (map-set properties
      { property-id: property-id }
      (merge property {
        owner: new-owner,
        is-disputed: false,
        dispute-reason: none,
        last-transfer-date: stacks-block-height
      })
    )
    
    (add-to-owner-properties new-owner property-id)
    (ok true)
  )
)

;; Update property details (owner only)
(define-public (update-property-address (property-id uint) (new-address (string-ascii 256)))
  (let (
    (property (unwrap! (map-get? properties { property-id: property-id }) err-property-not-found))
  )
    (asserts! (is-eq tx-sender (get owner property)) err-not-property-owner)
    (asserts! (> (len new-address) u0) err-empty-address)
    
    (map-set properties
      { property-id: property-id }
      (merge property { property-address: new-address })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get complete property information
(define-read-only (get-property-info (property-id uint))
  (map-get? properties { property-id: property-id })
)

;; Verify property owner
(define-read-only (verify-owner (property-id uint) (claimed-owner principal))
  (match (map-get? properties { property-id: property-id })
    property (ok (is-eq (get owner property) claimed-owner))
    err-property-not-found
  )
)

;; Get pending transfer details
(define-read-only (get-transfer-info (transfer-id uint))
  (map-get? pending-transfers { transfer-id: transfer-id })
)

;; Get ownership history entry
(define-read-only (get-ownership-history (property-id uint) (entry-index uint))
  (map-get? ownership-history { property-id: property-id, entry-index: entry-index })
)

;; Get total history entries for a property
(define-read-only (get-history-count (property-id uint))
  (default-to u0 (get count (map-get? property-history-count { property-id: property-id })))
)

;; Check if address is a registrar
(define-read-only (is-registrar (address principal))
  (default-to false (map-get? registrars address))
)

;; Get properties owned by an address
(define-read-only (get-owner-property-count (owner principal))
  (default-to u0 (get count (map-get? owner-property-count { owner: owner })))
)

;; Get specific property ID owned by address at index
(define-read-only (get-owner-property-at-index (owner principal) (index uint))
  (map-get? owner-properties { owner: owner, index: index })
)

;; Get active transfer for a property
(define-read-only (get-active-transfer (property-id uint))
  (map-get? property-active-transfer { property-id: property-id })
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  (ok {
    total-properties: (var-get total-properties-registered),
    total-transfers: (var-get total-transfers-completed),
    next-property-id: (var-get property-id-nonce),
    next-transfer-id: (var-get transfer-id-nonce)
  })
)

;; Get current block height (for testing/debugging)
(define-read-only (get-block-info)
  (ok stacks-block-height)
)

;; title: land-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

