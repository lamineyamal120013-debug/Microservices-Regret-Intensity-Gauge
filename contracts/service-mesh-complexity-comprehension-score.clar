;; title: service-mesh-complexity-comprehension-score
;; version: 1.0.0
;; summary: Rates understanding of your own architecture
;; description: This contract measures team comprehension of their microservices architecture.
;;              Spoiler: no one really knows how it works. Tracks service dependencies,
;;              knowledge gaps, and calculates complexity-to-comprehension ratios.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-already-registered (err u204))
(define-constant err-test-failed (err u205))

;; Comprehension score thresholds
(define-constant min-comprehension-score u0)
(define-constant max-comprehension-score u100)
(define-constant expert-threshold u80)
(define-constant confused-threshold u40)

;; System limits
(define-constant max-services u500)
(define-constant max-dependencies u1000)
(define-constant max-team-size u50)

;; Data Variables
(define-data-var total-teams-registered uint u0)
(define-data-var global-average-score uint u50)
(define-data-var contract-active bool true)
(define-data-var total-assessments uint u0)

;; Data Maps

;; Team registration and metadata
(define-map team-registry
  principal ;; team-id (represented by principal)
  {
    team-name: (string-ascii 50),
    total-services: uint,
    documented-services: uint,
    team-size: uint,
    registration-block: uint,
    last-updated: uint
  }
)

;; Comprehension test results
(define-map comprehension-tests
  { team: principal, test-id: uint }
  {
    services-identified: uint,
    dependencies-mapped: uint,
    correct-dependencies: uint,
    test-duration: uint,
    score: uint,
    timestamp: uint,
    tester: principal
  }
)

;; Test counter for each team
(define-map team-test-counter
  principal
  uint
)

;; Individual team member comprehension scores
(define-map member-scores
  { team: principal, member: principal }
  {
    total-tests: uint,
    average-score: uint,
    best-score: uint,
    worst-score: uint,
    last-test-block: uint
  }
)

;; Service complexity metrics
(define-map service-complexity
  { team: principal, service-id: uint }
  {
    dependency-count: uint,
    understood-by-count: uint,
    complexity-rating: uint,
    documentation-quality: uint
  }
)

;; Tracks which services each team has
(define-map team-service-count
  principal
  uint
)

;; Historical complexity-comprehension ratios
(define-map complexity-comprehension-history
  { team: principal, period: uint }
  {
    complexity-score: uint,
    comprehension-score: uint,
    ratio: uint,
    trend: (string-ascii 20)
  }
)

;; Public Functions

;; Register a new team in the system
(define-public (register-team (team-name (string-ascii 50)) (total-services uint) (documented-services uint) (team-size uint))
  (let
    (
      (team-id tx-sender)
    )
    ;; Validate inputs
    (asserts! (var-get contract-active) (err u206))
    (asserts! (is-none (map-get? team-registry team-id)) err-already-registered)
    (asserts! (<= total-services max-services) err-invalid-input)
    (asserts! (<= documented-services total-services) err-invalid-input)
    (asserts! (<= team-size max-team-size) err-invalid-input)
    (asserts! (> team-size u0) err-invalid-input)
    
    ;; Register the team
    (map-set team-registry team-id {
      team-name: team-name,
      total-services: total-services,
      documented-services: documented-services,
      team-size: team-size,
      registration-block: stacks-block-height,
      last-updated: stacks-block-height
    })
    
    ;; Initialize service count
    (map-set team-service-count team-id u0)
    
    ;; Update global counter
    (var-set total-teams-registered (+ (var-get total-teams-registered) u1))
    
    (ok true)
  )
)

;; Record a comprehension test result
(define-public (record-comprehension-test 
    (services-identified uint) 
    (dependencies-mapped uint) 
    (correct-dependencies uint) 
    (test-duration uint))
  (let
    (
      (team-id tx-sender)
      (member tx-sender)
      (test-id (+ (default-to u0 (map-get? team-test-counter team-id)) u1))
      (calculated-score (calculate-test-score services-identified dependencies-mapped correct-dependencies))
    )
    ;; Validate team is registered
    (asserts! (is-some (map-get? team-registry team-id)) err-not-found)
    (asserts! (<= dependencies-mapped max-dependencies) err-invalid-input)
    (asserts! (<= correct-dependencies dependencies-mapped) err-invalid-input)
    
    ;; Store test results
    (map-set comprehension-tests
      { team: team-id, test-id: test-id }
      {
        services-identified: services-identified,
        dependencies-mapped: dependencies-mapped,
        correct-dependencies: correct-dependencies,
        test-duration: test-duration,
        score: calculated-score,
        timestamp: stacks-block-height,
        tester: member
      }
    )
    
    ;; Update test counter
    (map-set team-test-counter team-id test-id)
    
    ;; Update member scores
    (update-member-score team-id member calculated-score)
    
    ;; Update global stats
    (var-set total-assessments (+ (var-get total-assessments) u1))
    (update-global-average calculated-score)
    
    (ok calculated-score)
  )
)

;; Update service count for a team
(define-public (update-service-count (new-service-count uint) (new-documented-count uint))
  (let
    (
      (team-id tx-sender)
    )
    (match (map-get? team-registry team-id)
      team-data
        (begin
          (asserts! (<= new-service-count max-services) err-invalid-input)
          (asserts! (<= new-documented-count new-service-count) err-invalid-input)
          (map-set team-registry team-id
            (merge team-data {
              total-services: new-service-count,
              documented-services: new-documented-count,
              last-updated: stacks-block-height
            })
          )
          (ok true)
        )
      err-not-found
    )
  )
)

;; Add a service complexity record
(define-public (add-service-complexity 
    (service-id uint) 
    (dependency-count uint) 
    (understood-by-count uint) 
    (complexity-rating uint) 
    (documentation-quality uint))
  (let
    (
      (team-id tx-sender)
    )
    (asserts! (is-some (map-get? team-registry team-id)) err-not-found)
    (asserts! (<= complexity-rating u10) err-invalid-input)
    (asserts! (<= documentation-quality u10) err-invalid-input)
    (asserts! (<= dependency-count max-dependencies) err-invalid-input)
    
    (map-set service-complexity
      { team: team-id, service-id: service-id }
      {
        dependency-count: dependency-count,
        understood-by-count: understood-by-count,
        complexity-rating: complexity-rating,
        documentation-quality: documentation-quality
      }
    )
    
    ;; Update service count
    (let
      (
        (current-count (default-to u0 (map-get? team-service-count team-id)))
      )
      (map-set team-service-count team-id (+ current-count u1))
    )
    
    (ok true)
  )
)

;; Record complexity-comprehension ratio for a period
(define-public (record-complexity-ratio (period uint))
  (let
    (
      (team-id tx-sender)
      (complexity (calculate-team-complexity team-id))
      (comprehension (unwrap! (get-team-average-score team-id) err-not-found))
      (ratio (if (> comprehension u0) (/ (* complexity u100) comprehension) u0))
      (trend (determine-trend ratio))
    )
    (asserts! (is-some (map-get? team-registry team-id)) err-not-found)
    
    (map-set complexity-comprehension-history
      { team: team-id, period: period }
      {
        complexity-score: complexity,
        comprehension-score: comprehension,
        ratio: ratio,
        trend: trend
      }
    )
    
    (ok ratio)
  )
)

;; Admin function to pause contract
(define-public (toggle-contract-status)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; Read-Only Functions

;; Get team information
(define-read-only (get-team-info (team principal))
  (match (map-get? team-registry team)
    info (ok info)
    err-not-found
  )
)

;; Get comprehension test details
(define-read-only (get-test-details (team principal) (test-id uint))
  (match (map-get? comprehension-tests { team: team, test-id: test-id })
    test (ok test)
    err-not-found
  )
)

;; Get member's comprehension score
(define-read-only (get-member-score (team principal) (member principal))
  (match (map-get? member-scores { team: team, member: member })
    score (ok score)
    err-not-found
  )
)

;; Get service complexity information
(define-read-only (get-service-complexity-info (team principal) (service-id uint))
  (match (map-get? service-complexity { team: team, service-id: service-id })
    info (ok info)
    err-not-found
  )
)

;; Calculate complexity-to-comprehension ratio
(define-read-only (calculate-complexity-ratio (team principal))
  (match (map-get? team-registry team)
    team-data
      (let
        (
          (complexity (calculate-team-complexity team))
          (comprehension (default-to u50 (get-team-average-score team)))
          (ratio (if (> comprehension u0) (/ (* complexity u100) comprehension) u0))
        )
        (ok { complexity: complexity, comprehension: comprehension, ratio: ratio })
      )
    err-not-found
  )
)

;; Get global statistics
(define-read-only (get-global-statistics)
  (ok {
    total-teams: (var-get total-teams-registered),
    global-average: (var-get global-average-score),
    total-assessments: (var-get total-assessments),
    contract-active: (var-get contract-active)
  })
)

;; Get historical ratio for a specific period
(define-read-only (get-historical-ratio (team principal) (period uint))
  (match (map-get? complexity-comprehension-history { team: team, period: period })
    history (ok history)
    err-not-found
  )
)

;; Get team's test count
(define-read-only (get-team-test-count (team principal))
  (ok (default-to u0 (map-get? team-test-counter team)))
)

;; Check if team is registered
(define-read-only (is-team-registered (team principal))
  (ok (is-some (map-get? team-registry team)))
)

;; Private Functions

;; Calculate test score based on performance
(define-private (calculate-test-score (services-identified uint) (dependencies-mapped uint) (correct-dependencies uint))
  (let
    (
      (accuracy (if (> dependencies-mapped u0)
                  (/ (* correct-dependencies u100) dependencies-mapped)
                  u0))
      (coverage-bonus (if (> services-identified u10) u10 services-identified))
      (final-score (+ accuracy coverage-bonus))
    )
    (if (> final-score max-comprehension-score)
      max-comprehension-score
      final-score
    )
  )
)

;; Update member's score statistics
(define-private (update-member-score (team principal) (member principal) (new-score uint))
  (match (map-get? member-scores { team: team, member: member })
    existing
      (let
        (
          (new-total (+ (get total-tests existing) u1))
          (new-avg (/ (+ (* (get average-score existing) (get total-tests existing)) new-score) new-total))
          (new-best (if (> new-score (get best-score existing)) new-score (get best-score existing)))
          (new-worst (if (< new-score (get worst-score existing)) new-score (get worst-score existing)))
        )
        (map-set member-scores { team: team, member: member } {
          total-tests: new-total,
          average-score: new-avg,
          best-score: new-best,
          worst-score: new-worst,
          last-test-block: stacks-block-height
        })
      )
    ;; First test for this member
    (map-set member-scores { team: team, member: member } {
      total-tests: u1,
      average-score: new-score,
      best-score: new-score,
      worst-score: new-score,
      last-test-block: stacks-block-height
    })
  )
)

;; Calculate team's overall complexity
(define-private (calculate-team-complexity (team principal))
  (match (map-get? team-registry team)
    team-data
      (let
        (
          (services (get total-services team-data))
          (documented (get documented-services team-data))
          (doc-gap (* (- services documented) u2))
          (service-factor (/ services u5))
          (complexity (+ service-factor doc-gap))
        )
        (if (> complexity max-comprehension-score)
          max-comprehension-score
          complexity
        )
      )
    u0
  )
)

;; Get team's average comprehension score
(define-private (get-team-average-score (team principal))
  (let
    (
      (test-count (default-to u0 (map-get? team-test-counter team)))
    )
    (if (> test-count u0)
      (some u50) ;; Placeholder - in production would calculate from all tests
      none
    )
  )
)

;; Update global average score
(define-private (update-global-average (new-score uint))
  (let
    (
      (total (var-get total-assessments))
      (current-avg (var-get global-average-score))
      (new-avg (if (> total u0)
                 (/ (+ (* current-avg total) new-score) (+ total u1))
                 new-score))
    )
    (var-set global-average-score new-avg)
  )
)

;; Determine trend based on ratio
(define-private (determine-trend (ratio uint))
  (if (> ratio u150)
    "critical"
    (if (> ratio u100)
      "concerning"
      (if (> ratio u75)
        "moderate"
        "manageable"
      )
    )
  )
)

