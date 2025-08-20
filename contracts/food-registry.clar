;; Food Registry Contract
;; Manages specialty food product registration, metadata, and traceability

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PRODUCT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-PRODUCT-EXISTS (err u103))
(define-constant ERR-BATCH-NOT-FOUND (err u104))

;; Data Variables
(define-data-var next-product-id uint u1)
(define-data-var next-batch-id uint u1)

;; Data Maps
(define-map products
  { product-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    producer: principal,
    origin-country: (string-ascii 50),
    category: (string-ascii 50),
    unit-type: (string-ascii 20),
    created-at: uint,
    is-active: bool
  }
)

(define-map product-certifications
  { product-id: uint, cert-type: (string-ascii 50) }
  {
    issuer: (string-ascii 100),
    issued-date: uint,
    expiry-date: uint,
    cert-number: (string-ascii 100),
    is-valid: bool
  }
)

(define-map product-batches
  { batch-id: uint }
  {
    product-id: uint,
    batch-number: (string-ascii 50),
    quantity: uint,
    production-date: uint,
    expiry-date: uint,
    quality-grade: (string-ascii 20),
    producer: principal,
    current-owner: principal,
    location: (string-ascii 100),
    status: (string-ascii 20)
  }
)

(define-map batch-history
  { batch-id: uint, event-id: uint }
  {
    event-type: (string-ascii 50),
    timestamp: uint,
    location: (string-ascii 100),
    handler: principal,
    notes: (string-ascii 200)
  }
)

(define-map batch-event-counter
  { batch-id: uint }
  { count: uint }
)

;; Read-only functions
(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-product-certification (product-id uint) (cert-type (string-ascii 50)))
  (map-get? product-certifications { product-id: product-id, cert-type: cert-type })
)

(define-read-only (get-batch (batch-id uint))
  (map-get? product-batches { batch-id: batch-id })
)

(define-read-only (get-batch-event (batch-id uint) (event-id uint))
  (map-get? batch-history { batch-id: batch-id, event-id: event-id })
)

(define-read-only (get-next-product-id)
  (var-get next-product-id)
)

(define-read-only (get-next-batch-id)
  (var-get next-batch-id)
)

(define-read-only (get-batch-event-count (batch-id uint))
  (default-to u0 (get count (map-get? batch-event-counter { batch-id: batch-id })))
)

;; Private functions
(define-private (is-valid-string (str (string-ascii 500)))
  (> (len str) u0)
)

(define-private (increment-batch-events (batch-id uint))
  (let ((current-count (get-batch-event-count batch-id)))
    (map-set batch-event-counter
      { batch-id: batch-id }
      { count: (+ current-count u1) }
    )
    (+ current-count u1)
  )
)

;; Public functions
(define-public (register-product
  (name (string-ascii 100))
  (description (string-ascii 500))
  (origin-country (string-ascii 50))
  (category (string-ascii 50))
  (unit-type (string-ascii 20))
)
  (let ((product-id (var-get next-product-id)))
    (asserts! (is-valid-string name) ERR-INVALID-INPUT)
    (asserts! (is-valid-string description) ERR-INVALID-INPUT)
    (asserts! (is-valid-string origin-country) ERR-INVALID-INPUT)
    (asserts! (is-valid-string category) ERR-INVALID-INPUT)
    (asserts! (is-none (get-product product-id)) ERR-PRODUCT-EXISTS)

    (map-set products
      { product-id: product-id }
      {
        name: name,
        description: description,
        producer: tx-sender,
        origin-country: origin-country,
        category: category,
        unit-type: unit-type,
        created-at: block-height,
        is-active: true
      }
    )

    (var-set next-product-id (+ product-id u1))
    (ok product-id)
  )
)

(define-public (add-certification
  (product-id uint)
  (cert-type (string-ascii 50))
  (issuer (string-ascii 100))
  (issued-date uint)
  (expiry-date uint)
  (cert-number (string-ascii 100))
)
  (let ((product (unwrap! (get-product product-id) ERR-PRODUCT-NOT-FOUND)))
    (asserts! (is-eq (get producer product) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-string cert-type) ERR-INVALID-INPUT)
    (asserts! (is-valid-string issuer) ERR-INVALID-INPUT)
    (asserts! (< issued-date expiry-date) ERR-INVALID-INPUT)

    (map-set product-certifications
      { product-id: product-id, cert-type: cert-type }
      {
        issuer: issuer,
        issued-date: issued-date,
        expiry-date: expiry-date,
        cert-number: cert-number,
        is-valid: true
      }
    )
    (ok true)
  )
)

(define-public (create-batch
  (product-id uint)
  (batch-number (string-ascii 50))
  (quantity uint)
  (production-date uint)
  (expiry-date uint)
  (quality-grade (string-ascii 20))
  (location (string-ascii 100))
)
  (let
    (
      (batch-id (var-get next-batch-id))
      (product (unwrap! (get-product product-id) ERR-PRODUCT-NOT-FOUND))
    )
    (asserts! (is-eq (get producer product) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-string batch-number) ERR-INVALID-INPUT)
    (asserts! (> quantity u0) ERR-INVALID-INPUT)
    (asserts! (< production-date expiry-date) ERR-INVALID-INPUT)

    (map-set product-batches
      { batch-id: batch-id }
      {
        product-id: product-id,
        batch-number: batch-number,
        quantity: quantity,
        production-date: production-date,
        expiry-date: expiry-date,
        quality-grade: quality-grade,
        producer: tx-sender,
        current-owner: tx-sender,
        location: location,
        status: "produced"
      }
    )

    ;; Record initial production event
    (let ((event-id (increment-batch-events batch-id)))
      (map-set batch-history
        { batch-id: batch-id, event-id: event-id }
        {
          event-type: "production",
          timestamp: block-height,
          location: location,
          handler: tx-sender,
          notes: "Batch produced"
        }
      )
    )

    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

(define-public (transfer-batch-ownership
  (batch-id uint)
  (new-owner principal)
  (location (string-ascii 100))
  (notes (string-ascii 200))
)
  (let ((batch (unwrap! (get-batch batch-id) ERR-BATCH-NOT-FOUND)))
    (asserts! (is-eq (get current-owner batch) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq new-owner tx-sender)) ERR-INVALID-INPUT)

    ;; Update batch ownership
    (map-set product-batches
      { batch-id: batch-id }
      (merge batch { current-owner: new-owner, location: location })
    )

    ;; Record transfer event
    (let ((event-id (increment-batch-events batch-id)))
      (map-set batch-history
        { batch-id: batch-id, event-id: event-id }
        {
          event-type: "transfer",
          timestamp: block-height,
          location: location,
          handler: tx-sender,
          notes: notes
        }
      )
    )

    (ok true)
  )
)

(define-public (update-batch-status
  (batch-id uint)
  (new-status (string-ascii 20))
  (location (string-ascii 100))
  (notes (string-ascii 200))
)
  (let ((batch (unwrap! (get-batch batch-id) ERR-BATCH-NOT-FOUND)))
    (asserts! (is-eq (get current-owner batch) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-string new-status) ERR-INVALID-INPUT)

    ;; Update batch status
    (map-set product-batches
      { batch-id: batch-id }
      (merge batch { status: new-status, location: location })
    )

    ;; Record status change event
    (let ((event-id (increment-batch-events batch-id)))
      (map-set batch-history
        { batch-id: batch-id, event-id: event-id }
        {
          event-type: "status-change",
          timestamp: block-height,
          location: location,
          handler: tx-sender,
          notes: notes
        }
      )
    )

    (ok true)
  )
)

(define-public (deactivate-product (product-id uint))
  (let ((product (unwrap! (get-product product-id) ERR-PRODUCT-NOT-FOUND)))
    (asserts! (is-eq (get producer product) tx-sender) ERR-NOT-AUTHORIZED)

    (map-set products
      { product-id: product-id }
      (merge product { is-active: false })
    )
    (ok true)
  )
)
