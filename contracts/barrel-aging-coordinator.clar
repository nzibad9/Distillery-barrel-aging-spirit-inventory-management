;; title: barrel-aging-coordinator
;; version: 1.0.0
;; summary: Craft spirits platform tracking barrel locations, monitoring aging periods, and managing production batches
;; description: Manages barrel inventory, aging duration, warehouse locations, tasting coordination, and spirit maturation optimization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-capacity (err u104))
(define-constant err-invalid-location (err u105))
(define-constant err-barrel-inactive (err u106))

;; Barrel types: 1=Bourbon, 2=Sherry, 3=Wine, 4=Cognac, 5=Rum
(define-constant min-barrel-type u1)
(define-constant max-barrel-type u5)

;; Data Variables
(define-data-var barrel-id-nonce uint u0)
(define-data-var warehouse-id-nonce uint u0)
(define-data-var tasting-id-nonce uint u0)
(define-data-var batch-id-nonce uint u0)

;; Data Maps

;; Barrel Inventory
(define-map barrels
  { barrel-id: uint }
  {
    barrel-type: uint,
    capacity-liters: uint,
    fill-level: uint,
    warehouse-id: uint,
    zone: (string-ascii 50),
    rack-position: (string-ascii 50),
    fill-date: uint,
    spirit-type: (string-ascii 100),
    batch-id: uint,
    owner: principal,
    active: bool
  }
)

;; Aging Tracking
(define-map aging-records
  { barrel-id: uint }
  {
    start-date: uint,
    target-age-months: uint,
    current-age-blocks: uint,
    last-checked: uint,
    temperature-avg: uint,
    humidity-avg: uint,
    evaporation-rate: uint
  }
)

;; Warehouse Locations
(define-map warehouses
  { warehouse-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    total-capacity: uint,
    current-occupancy: uint,
    climate-controlled: bool,
    manager: principal,
    active: bool
  }
)

;; Tasting Records
(define-map tastings
  { tasting-id: uint }
  {
    barrel-id: uint,
    taster: principal,
    tasting-date: uint,
    aroma-score: uint,
    taste-score: uint,
    finish-score: uint,
    overall-score: uint,
    notes: (string-ascii 500),
    recommendation: uint
  }
)

;; Production Batches
(define-map batches
  { batch-id: uint }
  {
    batch-number: (string-ascii 50),
    spirit-type: (string-ascii 100),
    production-date: uint,
    barrel-count: uint,
    total-volume: uint,
    distiller: principal,
    active: bool
  }
)

;; Barrel Movement History
(define-map barrel-movements
  { barrel-id: uint, movement-index: uint }
  {
    from-warehouse: uint,
    to-warehouse: uint,
    from-zone: (string-ascii 50),
    to-zone: (string-ascii 50),
    moved-at: uint,
    moved-by: principal,
    reason: (string-ascii 200)
  }
)

;; Movement counter for each barrel
(define-map barrel-movement-count
  { barrel-id: uint }
  { count: uint }
)

;; Maturation Optimization Data
(define-map optimization-metrics
  { metric-key: (string-ascii 50) }
  { value: uint }
)

;; Private Functions

(define-private (is-valid-barrel-type (barrel-type uint))
  (and (>= barrel-type min-barrel-type) (<= barrel-type max-barrel-type))
)

(define-private (calculate-age-in-months (start-block uint))
  ;; Approximate: assuming ~144 blocks per day, ~4320 blocks per month
  (/ (- block-height start-block) u4320)
)

;; Public Functions

;; Register a new barrel
(define-public (register-barrel (barrel-type uint) (capacity-liters uint) (warehouse-id uint) (zone (string-ascii 50)) (rack-position (string-ascii 50)) (spirit-type (string-ascii 100)) (batch-id uint))
  (let
    (
      (new-barrel-id (+ (var-get barrel-id-nonce) u1))
      (warehouse-data (map-get? warehouses { warehouse-id: warehouse-id }))
    )
    (asserts! (is-valid-barrel-type barrel-type) err-invalid-capacity)
    (asserts! (> capacity-liters u0) err-invalid-capacity)
    (asserts! (is-some warehouse-data) err-not-found)
    
    (map-set barrels
      { barrel-id: new-barrel-id }
      {
        barrel-type: barrel-type,
        capacity-liters: capacity-liters,
        fill-level: capacity-liters,
        warehouse-id: warehouse-id,
        zone: zone,
        rack-position: rack-position,
        fill-date: block-height,
        spirit-type: spirit-type,
        batch-id: batch-id,
        owner: tx-sender,
        active: true
      }
    )
    
    ;; Initialize aging record
    (map-set aging-records
      { barrel-id: new-barrel-id }
      {
        start-date: block-height,
        target-age-months: u36,
        current-age-blocks: u0,
        last-checked: block-height,
        temperature-avg: u20,
        humidity-avg: u60,
        evaporation-rate: u2
      }
    )
    
    (var-set barrel-id-nonce new-barrel-id)
    (ok new-barrel-id)
  )
)

;; Create a warehouse
(define-public (create-warehouse (name (string-ascii 100)) (location (string-ascii 200)) (total-capacity uint) (climate-controlled bool))
  (let
    (
      (new-warehouse-id (+ (var-get warehouse-id-nonce) u1))
    )
    (map-set warehouses
      { warehouse-id: new-warehouse-id }
      {
        name: name,
        location: location,
        total-capacity: total-capacity,
        current-occupancy: u0,
        climate-controlled: climate-controlled,
        manager: tx-sender,
        active: true
      }
    )
    (var-set warehouse-id-nonce new-warehouse-id)
    (ok new-warehouse-id)
  )
)

;; Record a tasting
(define-public (record-tasting (barrel-id uint) (aroma-score uint) (taste-score uint) (finish-score uint) (overall-score uint) (notes (string-ascii 500)) (recommendation uint))
  (let
    (
      (new-tasting-id (+ (var-get tasting-id-nonce) u1))
      (barrel-data (map-get? barrels { barrel-id: barrel-id }))
    )
    (asserts! (is-some barrel-data) err-not-found)
    
    (map-set tastings
      { tasting-id: new-tasting-id }
      {
        barrel-id: barrel-id,
        taster: tx-sender,
        tasting-date: block-height,
        aroma-score: aroma-score,
        taste-score: taste-score,
        finish-score: finish-score,
        overall-score: overall-score,
        notes: notes,
        recommendation: recommendation
      }
    )
    (var-set tasting-id-nonce new-tasting-id)
    (ok new-tasting-id)
  )
)

;; Create a production batch
(define-public (create-batch (batch-number (string-ascii 50)) (spirit-type (string-ascii 100)) (barrel-count uint) (total-volume uint))
  (let
    (
      (new-batch-id (+ (var-get batch-id-nonce) u1))
    )
    (map-set batches
      { batch-id: new-batch-id }
      {
        batch-number: batch-number,
        spirit-type: spirit-type,
        production-date: block-height,
        barrel-count: barrel-count,
        total-volume: total-volume,
        distiller: tx-sender,
        active: true
      }
    )
    (var-set batch-id-nonce new-batch-id)
    (ok new-batch-id)
  )
)

;; Move barrel to new location
(define-public (move-barrel (barrel-id uint) (to-warehouse uint) (to-zone (string-ascii 50)) (to-rack (string-ascii 50)) (reason (string-ascii 200)))
  (let
    (
      (barrel-data (map-get? barrels { barrel-id: barrel-id }))
      (movement-count-data (default-to { count: u0 } (map-get? barrel-movement-count { barrel-id: barrel-id })))
      (new-movement-index (+ (get count movement-count-data) u1))
    )
    (asserts! (is-some barrel-data) err-not-found)
    (asserts! (is-eq tx-sender (get owner (unwrap-panic barrel-data))) err-unauthorized)
    
    ;; Record movement
    (map-set barrel-movements
      { barrel-id: barrel-id, movement-index: new-movement-index }
      {
        from-warehouse: (get warehouse-id (unwrap-panic barrel-data)),
        to-warehouse: to-warehouse,
        from-zone: (get zone (unwrap-panic barrel-data)),
        to-zone: to-zone,
        moved-at: block-height,
        moved-by: tx-sender,
        reason: reason
      }
    )
    
    ;; Update barrel location
    (map-set barrels
      { barrel-id: barrel-id }
      (merge (unwrap-panic barrel-data)
        {
          warehouse-id: to-warehouse,
          zone: to-zone,
          rack-position: to-rack
        }
      )
    )
    
    ;; Update movement count
    (map-set barrel-movement-count
      { barrel-id: barrel-id }
      { count: new-movement-index }
    )
    
    (ok true)
  )
)

;; Update aging conditions
(define-public (update-aging-conditions (barrel-id uint) (temperature uint) (humidity uint) (evaporation-rate uint))
  (let
    (
      (aging-data (map-get? aging-records { barrel-id: barrel-id }))
      (barrel-data (map-get? barrels { barrel-id: barrel-id }))
    )
    (asserts! (is-some aging-data) err-not-found)
    (asserts! (is-some barrel-data) err-not-found)
    
    (map-set aging-records
      { barrel-id: barrel-id }
      (merge (unwrap-panic aging-data)
        {
          current-age-blocks: (- block-height (get start-date (unwrap-panic aging-data))),
          last-checked: block-height,
          temperature-avg: temperature,
          humidity-avg: humidity,
          evaporation-rate: evaporation-rate
        }
      )
    )
    (ok true)
  )
)

;; Update barrel fill level
(define-public (update-fill-level (barrel-id uint) (new-fill-level uint))
  (let
    (
      (barrel-data (map-get? barrels { barrel-id: barrel-id }))
    )
    (asserts! (is-some barrel-data) err-not-found)
    (asserts! (is-eq tx-sender (get owner (unwrap-panic barrel-data))) err-unauthorized)
    (asserts! (<= new-fill-level (get capacity-liters (unwrap-panic barrel-data))) err-invalid-capacity)
    
    (map-set barrels
      { barrel-id: barrel-id }
      (merge (unwrap-panic barrel-data)
        { fill-level: new-fill-level }
      )
    )
    (ok true)
  )
)

;; Deactivate barrel (emptied/bottled)
(define-public (deactivate-barrel (barrel-id uint))
  (let
    (
      (barrel-data (map-get? barrels { barrel-id: barrel-id }))
    )
    (asserts! (is-some barrel-data) err-not-found)
    (asserts! (is-eq tx-sender (get owner (unwrap-panic barrel-data))) err-unauthorized)
    
    (map-set barrels
      { barrel-id: barrel-id }
      (merge (unwrap-panic barrel-data)
        { active: false, fill-level: u0 }
      )
    )
    (ok true)
  )
)

;; Update optimization metric
(define-public (update-optimization-metric (metric-key (string-ascii 50)) (value uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set optimization-metrics
      { metric-key: metric-key }
      { value: value }
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get barrel details
(define-read-only (get-barrel (barrel-id uint))
  (map-get? barrels { barrel-id: barrel-id })
)

;; Get aging record
(define-read-only (get-aging-record (barrel-id uint))
  (map-get? aging-records { barrel-id: barrel-id })
)

;; Get warehouse details
(define-read-only (get-warehouse (warehouse-id uint))
  (map-get? warehouses { warehouse-id: warehouse-id })
)

;; Get tasting record
(define-read-only (get-tasting (tasting-id uint))
  (map-get? tastings { tasting-id: tasting-id })
)

;; Get batch details
(define-read-only (get-batch (batch-id uint))
  (map-get? batches { batch-id: batch-id })
)

;; Get barrel movement
(define-read-only (get-barrel-movement (barrel-id uint) (movement-index uint))
  (map-get? barrel-movements { barrel-id: barrel-id, movement-index: movement-index })
)

;; Get barrel movement count
(define-read-only (get-movement-count (barrel-id uint))
  (default-to { count: u0 } (map-get? barrel-movement-count { barrel-id: barrel-id }))
)

;; Get optimization metric
(define-read-only (get-optimization-metric (metric-key (string-ascii 50)))
  (map-get? optimization-metrics { metric-key: metric-key })
)

;; Calculate current age in months
(define-read-only (get-barrel-age-months (barrel-id uint))
  (match (map-get? aging-records { barrel-id: barrel-id })
    aging-data (ok (calculate-age-in-months (get start-date aging-data)))
    err-not-found
  )
)

;; Get total barrels
(define-read-only (get-total-barrels)
  (ok (var-get barrel-id-nonce))
)

;; Get total warehouses
(define-read-only (get-total-warehouses)
  (ok (var-get warehouse-id-nonce))
)

;; Get total tastings
(define-read-only (get-total-tastings)
  (ok (var-get tasting-id-nonce))
)

;; Get total batches
(define-read-only (get-total-batches)
  (ok (var-get batch-id-nonce))
)

