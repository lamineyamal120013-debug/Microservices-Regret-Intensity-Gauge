;; title: distributed-tracing-prayer-frequency
;; version: 1.0.0
;; summary: Tracks debugging prayer frequency across distributed microservices
;; description: This contract counts how often developers mutter 'please show me the logs'
;;              while hunting bugs across multiple services in a microservices architecture.
;;              It maintains historical records and calculates regret intensity metrics.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-exists (err u104))

;; Maximum values for validation
(define-constant max-service-count u1000)
(define-constant max-prayer-intensity u100)
(define-constant max-session-duration u86400) ;; 24 hours in seconds

;; Data Variables
(define-data-var total-prayers-recorded uint u0)
(define-data-var total-unique-developers uint u0)
(define-data-var contract-paused bool false)
(define-data-var emergency-contact principal contract-owner)

;; Data Maps

;; Stores prayer count for each developer
(define-map prayer-counts
  principal
  {
    total-prayers: uint,
    last-prayer-block: uint,
    lifetime-intensity: uint,
    first-prayer-block: uint
  }
)

;; Stores individual prayer sessions with detailed metadata
(define-map prayer-sessions
  { developer: principal, session-id: uint }
  {
    services-involved: uint,
    duration-minutes: uint,
    intensity-level: uint,
    timestamp-block: uint,
    logs-searched: uint,
    success: bool
  }
)

;; Tracks session IDs for each developer
(define-map developer-session-counter
  principal
  uint
)

;; Stores daily statistics
(define-map daily-stats
  uint ;; block height representing day
  {
    total-prayers: uint,
    unique-developers: uint,
    average-intensity: uint,
    highest-intensity: uint
  }
)

;; Maps service counts to prayer frequency
(define-map service-prayer-correlation
  uint ;; number of services
  uint ;; total prayers for that service count
)

;; Public Functions

;; Records a new debugging prayer session
(define-public (record-prayer (services-involved uint) (duration-minutes uint) (intensity-level uint) (logs-searched uint) (success bool))
  (let
    (
      (developer tx-sender)
      (current-count (get-prayer-count-internal developer))
      (session-id (+ (default-to u0 (map-get? developer-session-counter developer)) u1))
      (current-block stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (not (var-get contract-paused)) (err u105))
    (asserts! (<= services-involved max-service-count) err-invalid-input)
    (asserts! (<= intensity-level max-prayer-intensity) err-invalid-input)
    (asserts! (<= duration-minutes max-session-duration) err-invalid-input)
    (asserts! (> services-involved u0) err-invalid-input)
    
    ;; Update or create developer prayer count
    (match (map-get? prayer-counts developer)
      existing-data
        (map-set prayer-counts developer {
          total-prayers: (+ (get total-prayers existing-data) u1),
          last-prayer-block: current-block,
          lifetime-intensity: (+ (get lifetime-intensity existing-data) intensity-level),
          first-prayer-block: (get first-prayer-block existing-data)
        })
      ;; First time prayer for this developer
      (begin
        (map-set prayer-counts developer {
          total-prayers: u1,
          last-prayer-block: current-block,
          lifetime-intensity: intensity-level,
          first-prayer-block: current-block
        })
        (var-set total-unique-developers (+ (var-get total-unique-developers) u1))
      )
    )
    
    ;; Store the prayer session details
    (map-set prayer-sessions
      { developer: developer, session-id: session-id }
      {
        services-involved: services-involved,
        duration-minutes: duration-minutes,
        intensity-level: intensity-level,
        timestamp-block: current-block,
        logs-searched: logs-searched,
        success: success
      }
    )
    
    ;; Update session counter
    (map-set developer-session-counter developer session-id)
    
    ;; Update global prayer count
    (var-set total-prayers-recorded (+ (var-get total-prayers-recorded) u1))
    
    ;; Update service correlation
    (update-service-correlation services-involved)
    
    ;; Update daily stats
    (update-daily-stats intensity-level)
    
    (ok session-id)
  )
)

;; Allows developers to update their prayer intensity
(define-public (update-prayer-intensity (session-id uint) (new-intensity uint))
  (let
    (
      (developer tx-sender)
      (session-key { developer: developer, session-id: session-id })
    )
    (asserts! (<= new-intensity max-prayer-intensity) err-invalid-input)
    (match (map-get? prayer-sessions session-key)
      existing-session
        (begin
          (map-set prayer-sessions session-key
            (merge existing-session { intensity-level: new-intensity })
          )
          (ok true)
        )
      err-not-found
    )
  )
)

;; Emergency pause function (owner only)
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Resume contract (owner only)
(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; Read-Only Functions

;; Get prayer count for a specific developer
(define-read-only (get-prayer-count (developer principal))
  (ok (get-prayer-count-internal developer))
)

;; Get detailed prayer statistics for a developer
(define-read-only (get-developer-stats (developer principal))
  (match (map-get? prayer-counts developer)
    stats (ok stats)
    err-not-found
  )
)

;; Get specific prayer session details
(define-read-only (get-prayer-session (developer principal) (session-id uint))
  (match (map-get? prayer-sessions { developer: developer, session-id: session-id })
    session (ok session)
    err-not-found
  )
)

;; Calculate the regret intensity for a developer
(define-read-only (calculate-regret-intensity (developer principal))
  (match (map-get? prayer-counts developer)
    stats
      (let
        (
          (total-prayers (get total-prayers stats))
          (lifetime-intensity (get lifetime-intensity stats))
          (blocks-active (- stacks-block-height (get first-prayer-block stats)))
          (intensity-score (if (> total-prayers u0)
                             (/ lifetime-intensity total-prayers)
                             u0))
          (frequency-score (if (> blocks-active u0)
                             (/ (* total-prayers u1000) blocks-active)
                             u0))
          (regret-score (/ (+ intensity-score frequency-score) u2))
        )
        (ok regret-score)
      )
    (ok u0)
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-prayers: (var-get total-prayers-recorded),
    unique-developers: (var-get total-unique-developers),
    contract-paused: (var-get contract-paused),
    current-block: stacks-block-height
  })
)

;; Get daily statistics for a specific day
(define-read-only (get-daily-stats (day-block uint))
  (match (map-get? daily-stats day-block)
    stats (ok stats)
    err-not-found
  )
)

;; Get service-prayer correlation
(define-read-only (get-service-correlation (service-count uint))
  (ok (default-to u0 (map-get? service-prayer-correlation service-count)))
)

;; Get session count for a developer
(define-read-only (get-session-count (developer principal))
  (ok (default-to u0 (map-get? developer-session-counter developer)))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

;; Private Functions

;; Internal helper to get prayer count
(define-private (get-prayer-count-internal (developer principal))
  (match (map-get? prayer-counts developer)
    stats (get total-prayers stats)
    u0
  )
)

;; Update service-prayer correlation map
(define-private (update-service-correlation (service-count uint))
  (let
    (
      (current-count (default-to u0 (map-get? service-prayer-correlation service-count)))
    )
    (map-set service-prayer-correlation service-count (+ current-count u1))
  )
)

;; Update daily statistics
(define-private (update-daily-stats (intensity uint))
  (let
    (
      (day-block (/ stacks-block-height u144)) ;; Approximate daily blocks
    )
    (match (map-get? daily-stats day-block)
      existing-stats
        (let
          (
            (new-total (+ (get total-prayers existing-stats) u1))
            (current-avg (get average-intensity existing-stats))
            (new-avg (/ (+ (* current-avg (get total-prayers existing-stats)) intensity) new-total))
            (new-highest (if (> intensity (get highest-intensity existing-stats))
                           intensity
                           (get highest-intensity existing-stats)))
          )
          (map-set daily-stats day-block {
            total-prayers: new-total,
            unique-developers: (get unique-developers existing-stats),
            average-intensity: new-avg,
            highest-intensity: new-highest
          })
        )
      ;; First entry for this day
      (map-set daily-stats day-block {
        total-prayers: u1,
        unique-developers: u1,
        average-intensity: intensity,
        highest-intensity: intensity
      })
    )
  )
)

