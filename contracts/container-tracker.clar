;; Maritime Container Tracker
;; Comprehensive container tracking system for maritime cargo shipments
;; Tracks containers through ports, vessels, customs, and delivery

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CONTAINER-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STATUS (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-PORT (err u104))
(define-constant ERR-VESSEL-NOT-FOUND (err u105))
(define-constant ERR-CUSTOMS-PENDING (err u106))

;; Container Status Types
(define-constant STATUS-REGISTERED u0)
(define-constant STATUS-IN-TRANSIT u1)
(define-constant STATUS-AT-PORT u2)
(define-constant STATUS-ON-VESSEL u3)
(define-constant STATUS-CUSTOMS-HOLD u4)
(define-constant STATUS-CUSTOMS-CLEARED u5)
(define-constant STATUS-DELIVERED u6)

;; Data Maps and Variables

;; Container registry - main container data
(define-map containers
  { container-id: (string-ascii 20) }
  {
    owner: principal,
    consignee: principal,
    current-location: (string-ascii 50),
    status: uint,
    vessel-id: (optional (string-ascii 20)),
    cargo-description: (string-ascii 100),
    weight: uint,
    created-at: uint,
    last-updated: uint
  }
)

;; Container location history
(define-map location-history
  { container-id: (string-ascii 20), sequence: uint }
  {
    location: (string-ascii 50),
    timestamp: uint,
    event-type: (string-ascii 30),
    operator: principal
  }
)

;; Port registry
(define-map ports
  { port-code: (string-ascii 10) }
  {
    port-name: (string-ascii 50),
    country: (string-ascii 30),
    active: bool
  }
)

;; Vessel registry
(define-map vessels
  { vessel-id: (string-ascii 20) }
  {
    vessel-name: (string-ascii 50),
    imo-number: (string-ascii 15),
    operator: principal,
    capacity: uint,
    current-port: (optional (string-ascii 10))
  }
)

;; Customs records
(define-map customs-records
  { container-id: (string-ascii 20) }
  {
    customs-officer: principal,
    inspection-status: uint,
    documents-submitted: bool,
    clearance-date: (optional uint),
    notes: (string-ascii 200)
  }
)

;; Container sequence counters
(define-data-var container-sequence-counter uint u0)
(define-map container-sequences { container-id: (string-ascii 20) } { sequence: uint })

;; Authorized operators
(define-map authorized-operators { operator: principal } { role: (string-ascii 20) })

;; Private Functions

;; Check if caller is authorized
(define-private (is-authorized (role (string-ascii 20)))
  (or (is-eq tx-sender CONTRACT-OWNER)
      (is-eq (get role (default-to { role: "" } (map-get? authorized-operators { operator: tx-sender }))) role)
  )
)

;; Get next sequence number for container location history
(define-private (get-next-sequence (container-id (string-ascii 20)))
  (let ((current-seq (default-to u0 (get sequence (map-get? container-sequences { container-id: container-id })))))
    (begin
      (map-set container-sequences { container-id: container-id } { sequence: (+ current-seq u1) })
      (+ current-seq u1)
    )
  )
)

;; Add location history entry
(define-private (add-location-history (container-id (string-ascii 20)) (location (string-ascii 50)) (event-type (string-ascii 30)))
  (let ((sequence (get-next-sequence container-id)))
    (map-set location-history
      { container-id: container-id, sequence: sequence }
      {
        location: location,
        timestamp: block-height,
        event-type: event-type,
        operator: tx-sender
      }
    )
  )
)

;; Public Functions

;; Register a new container
(define-public (register-container (container-id (string-ascii 20)) (consignee principal) 
                                 (cargo-description (string-ascii 100)) (weight uint))
  (begin
    (asserts! (is-none (map-get? containers { container-id: container-id })) ERR-ALREADY-EXISTS)
    (map-set containers
      { container-id: container-id }
      {
        owner: tx-sender,
        consignee: consignee,
        current-location: "ORIGIN",
        status: STATUS-REGISTERED,
        vessel-id: none,
        cargo-description: cargo-description,
        weight: weight,
        created-at: block-height,
        last-updated: block-height
      }
    )
    (add-location-history container-id "ORIGIN" "REGISTERED")
    (ok true)
  )
)

;; Register a new port
(define-public (register-port (port-code (string-ascii 10)) (port-name (string-ascii 50)) (country (string-ascii 30)))
  (begin
    (asserts! (is-authorized "PORT_ADMIN") ERR-NOT-AUTHORIZED)
    (map-set ports
      { port-code: port-code }
      {
        port-name: port-name,
        country: country,
        active: true
      }
    )
    (ok true)
  )
)

;; Register a new vessel
(define-public (register-vessel (vessel-id (string-ascii 20)) (vessel-name (string-ascii 50)) 
                              (imo-number (string-ascii 15)) (capacity uint))
  (begin
    (asserts! (is-authorized "VESSEL_ADMIN") ERR-NOT-AUTHORIZED)
    (map-set vessels
      { vessel-id: vessel-id }
      {
        vessel-name: vessel-name,
        imo-number: imo-number,
        operator: tx-sender,
        capacity: capacity,
        current-port: none
      }
    )
    (ok true)
  )
)

;; Container enters port
(define-public (port-entry (container-id (string-ascii 20)) (port-code (string-ascii 10)))
  (let ((container (unwrap! (map-get? containers { container-id: container-id }) ERR-CONTAINER-NOT-FOUND))
        (port (unwrap! (map-get? ports { port-code: port-code }) ERR-INVALID-PORT)))
    (begin
      (asserts! (is-authorized "PORT_OPERATOR") ERR-NOT-AUTHORIZED)
      (map-set containers
        { container-id: container-id }
        (merge container {
          current-location: port-code,
          status: STATUS-AT-PORT,
          last-updated: block-height
        })
      )
      (add-location-history container-id port-code "PORT_ENTRY")
      (ok true)
    )
  )
)

;; Container exits port
(define-public (port-exit (container-id (string-ascii 20)) (port-code (string-ascii 10)))
  (let ((container (unwrap! (map-get? containers { container-id: container-id }) ERR-CONTAINER-NOT-FOUND)))
    (begin
      (asserts! (is-authorized "PORT_OPERATOR") ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get current-location container) port-code) ERR-INVALID-STATUS)
      (map-set containers
        { container-id: container-id }
        (merge container {
          status: STATUS-IN-TRANSIT,
          last-updated: block-height
        })
      )
      (add-location-history container-id port-code "PORT_EXIT")
      (ok true)
    )
  )
)

;; Assign container to vessel
(define-public (assign-vessel (container-id (string-ascii 20)) (vessel-id (string-ascii 20)))
  (let ((container (unwrap! (map-get? containers { container-id: container-id }) ERR-CONTAINER-NOT-FOUND))
        (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) ERR-VESSEL-NOT-FOUND)))
    (begin
      (asserts! (is-authorized "VESSEL_OPERATOR") ERR-NOT-AUTHORIZED)
      (map-set containers
        { container-id: container-id }
        (merge container {
          vessel-id: (some vessel-id),
          status: STATUS-ON-VESSEL,
          last-updated: block-height
        })
      )
      (add-location-history container-id vessel-id "VESSEL_LOADED")
      (ok true)
    )
  )
)

;; Submit customs documentation
(define-public (submit-customs-docs (container-id (string-ascii 20)) (notes (string-ascii 200)))
  (let ((container (unwrap! (map-get? containers { container-id: container-id }) ERR-CONTAINER-NOT-FOUND)))
    (begin
      (map-set customs-records
        { container-id: container-id }
        {
          customs-officer: tx-sender,
          inspection-status: u0,
          documents-submitted: true,
          clearance-date: none,
          notes: notes
        }
      )
      (add-location-history container-id (get current-location container) "CUSTOMS_DOCS_SUBMITTED")
      (ok true)
    )
  )
)

;; Process customs clearance
(define-public (customs-clearance (container-id (string-ascii 20)) (approved bool))
  (let ((container (unwrap! (map-get? containers { container-id: container-id }) ERR-CONTAINER-NOT-FOUND))
        (customs-record (unwrap! (map-get? customs-records { container-id: container-id }) ERR-CONTAINER-NOT-FOUND)))
    (begin
      (asserts! (is-authorized "CUSTOMS_OFFICER") ERR-NOT-AUTHORIZED)
      (asserts! (get documents-submitted customs-record) ERR-CUSTOMS-PENDING)
      (if approved
        (begin
          (map-set containers
            { container-id: container-id }
            (merge container {
              status: STATUS-CUSTOMS-CLEARED,
              last-updated: block-height
            })
          )
          (map-set customs-records
            { container-id: container-id }
            (merge customs-record {
              inspection-status: u1,
              clearance-date: (some block-height)
            })
          )
          (add-location-history container-id (get current-location container) "CUSTOMS_CLEARED")
        )
        (begin
          (map-set containers
            { container-id: container-id }
            (merge container {
              status: STATUS-CUSTOMS-HOLD,
              last-updated: block-height
            })
          )
          (add-location-history container-id (get current-location container) "CUSTOMS_HOLD")
        )
      )
      (ok approved)
    )
  )
)

;; Mark container as delivered
(define-public (mark-delivered (container-id (string-ascii 20)) (delivery-location (string-ascii 50)))
  (let ((container (unwrap! (map-get? containers { container-id: container-id }) ERR-CONTAINER-NOT-FOUND)))
    (begin
      (asserts! (or (is-eq tx-sender (get owner container)) 
                   (is-eq tx-sender (get consignee container))
                   (is-authorized "DELIVERY_AGENT")) ERR-NOT-AUTHORIZED)
      (map-set containers
        { container-id: container-id }
        (merge container {
          current-location: delivery-location,
          status: STATUS-DELIVERED,
          last-updated: block-height
        })
      )
      (add-location-history container-id delivery-location "DELIVERED")
      (ok true)
    )
  )
)

;; Add authorized operator
(define-public (add-operator (operator principal) (role (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-operators { operator: operator } { role: role })
    (ok true)
  )
)

;; Read-only functions

;; Get container details
(define-read-only (get-container (container-id (string-ascii 20)))
  (map-get? containers { container-id: container-id })
)

;; Get container location history
(define-read-only (get-location-history (container-id (string-ascii 20)) (sequence uint))
  (map-get? location-history { container-id: container-id, sequence: sequence })
)

;; Get customs record
(define-read-only (get-customs-record (container-id (string-ascii 20)))
  (map-get? customs-records { container-id: container-id })
)

;; Get port details
(define-read-only (get-port (port-code (string-ascii 10)))
  (map-get? ports { port-code: port-code })
)

;; Get vessel details
(define-read-only (get-vessel (vessel-id (string-ascii 20)))
  (map-get? vessels { vessel-id: vessel-id })
)

;; Get container status
(define-read-only (get-container-status (container-id (string-ascii 20)))
  (match (map-get? containers { container-id: container-id })
    container (ok (get status container))
    ERR-CONTAINER-NOT-FOUND
  )
)
