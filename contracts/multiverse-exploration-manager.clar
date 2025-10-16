;; Multiverse Exploration Manager Contract
;; Manage multiverse exploration and parallel universe research
;; Coordinate dimensional expeditions, track alternative reality discoveries

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u600))
(define-constant ERR_EXPEDITION_NOT_FOUND (err u601))
(define-constant ERR_UNIVERSE_NOT_CATALOGED (err u602))
(define-constant ERR_INSUFFICIENT_RESEARCH_DATA (err u603))
(define-constant ERR_EXPLORATION_FAILED (err u604))
(define-constant ERR_SAFETY_VIOLATION (err u605))
(define-constant MAX_EXPEDITION_SIZE u50)
(define-constant MIN_SAFETY_RATING u60)
(define-constant RESEARCH_DATA_THRESHOLD u100)
(define-constant MULTIVERSE_EXPANSION_RATE u137)

;; Data Maps and Variables
(define-map parallel-universes uint {
  universe-cataloger: principal,
  universe-designation: (string-ascii 100),
  reality-classification: (string-ascii 30),
  dimensional-frequency: uint,
  physics-constants: {
    gravitational-constant: uint,
    speed-of-light: uint,
    planck-constant: uint,
    fine-structure: uint
  },
  timeline-divergence: uint,
  exploration-status: (string-ascii 20),
  safety-level: uint,
  resource-abundance: uint,
  cataloging-timestamp: uint
})

(define-map exploration-expeditions uint {
  expedition-leader: principal,
  target-universe: uint,
  mission-objective: (string-ascii 100),
  team-composition: (list 10 principal),
  expedition-duration: uint,
  safety-protocols: (list 5 (string-ascii 40)),
  scientific-equipment: (list 8 (string-ascii 50)),
  expedition-status: (string-ascii 25),
  launch-timestamp: uint,
  expected-return: uint
})

(define-map research-discoveries uint {
  discovering-expedition: uint,
  universe-origin: uint,
  discovery-type: (string-ascii 40),
  scientific-significance: uint,
  discovery-data: (buff 64),
  verification-status: (string-ascii 20),
  research-value: uint,
  discovery-timestamp: uint,
  peer-review-score: uint
})

(define-map dimensional-researchers principal {
  researcher-specialization: (string-ascii 50),
  expedition-count: uint,
  successful-discoveries: uint,
  safety-record: uint,
  research-reputation: uint,
  dimensional-clearance: uint,
  active-expeditions: (list 3 uint),
  last-expedition: uint
})

(define-map multiverse-resources uint {
  resource-type: (string-ascii 40),
  origin-universe: uint,
  extraction-difficulty: uint,
  resource-abundance: uint,
  strategic-value: uint,
  extraction-safety: uint,
  current-reserves: uint,
  last-assessment: uint
})

(define-map cross-dimensional-communications uint {
  communication-channel: (string-ascii 30),
  origin-universe: uint,
  target-universe: uint,
  message-content: (buff 128),
  transmission-timestamp: uint,
  acknowledgment-received: bool,
  communication-strength: uint,
  dimensional-interference: uint
})

(define-data-var next-universe-id uint u1)
(define-data-var next-expedition-id uint u1)
(define-data-var next-discovery-id uint u1)
(define-data-var next-resource-id uint u1)
(define-data-var next-communication-id uint u1)
(define-data-var total-universes-cataloged uint u0)
(define-data-var active-expeditions uint u0)
(define-data-var total-discoveries uint u0)
(define-data-var multiverse-stability-index uint u90)

;; Private Functions
(define-private (calculate-universe-safety 
  (physics-stability uint) 
  (timeline-stability uint) 
  (dimensional-interference uint))
  (let ((base-safety (/ (+ physics-stability timeline-stability) u2))
        (interference-penalty (/ dimensional-interference u10)))
    (if (> base-safety interference-penalty)
      (- base-safety interference-penalty)
      u0)))

(define-private (validate-expedition-safety 
  (team-size uint) 
  (target-universe uint) 
  (mission-duration uint))
  (let ((universe (unwrap! (map-get? parallel-universes target-universe) false)))
    (and (<= team-size MAX_EXPEDITION_SIZE)
         (>= (get safety-level universe) MIN_SAFETY_RATING)
         (<= mission-duration u365))))

(define-private (assess-research-significance 
  (discovery-type (string-ascii 40)) 
  (data-complexity uint) 
  (universe-rarity uint))
  (let ((type-weight (if (is-eq discovery-type "new-physics-law") u100
                     (if (is-eq discovery-type "alternative-evolution") u80
                     (if (is-eq discovery-type "unique-civilization") u70
                     (if (is-eq discovery-type "rare-resource") u60
                     u40)))))
        (complexity-bonus (/ data-complexity u10))
        (rarity-bonus (/ universe-rarity u5)))
    (+ type-weight complexity-bonus rarity-bonus)))

(define-private (update-multiverse-statistics (new-discovery bool) (expedition-success bool))
  (let ((current-discoveries (var-get total-discoveries))
        (current-expeditions (var-get active-expeditions))
        (stability-index (var-get multiverse-stability-index)))
    (if new-discovery
      (var-set total-discoveries (+ current-discoveries u1))
      false)
    (if expedition-success
      (var-set multiverse-stability-index 
        (if (< stability-index u100) (+ stability-index u1) u100))
      (var-set multiverse-stability-index 
        (if (> stability-index u0) (- stability-index u1) u0)))))

(define-private (generate-universe-signature 
  (designation (string-ascii 100)) 
  (frequency uint))
  (keccak256 (unwrap-panic (to-consensus-buff? frequency))))

;; Public Functions
(define-public (catalog-parallel-universe
  (universe-designation (string-ascii 100))
  (reality-classification (string-ascii 30))
  (dimensional-frequency uint)
  (gravitational-constant uint)
  (speed-of-light uint)
  (planck-constant uint)
  (fine-structure uint)
  (timeline-divergence uint))
  (let ((universe-id (var-get next-universe-id))
        (physics-constants {
          gravitational-constant: gravitational-constant,
          speed-of-light: speed-of-light,
          planck-constant: planck-constant,
          fine-structure: fine-structure
        })
        (safety-rating (calculate-universe-safety u75 u80 u10)))
    
    (asserts! (> (len universe-designation) u5) ERR_INSUFFICIENT_RESEARCH_DATA)
    (asserts! (> dimensional-frequency u0) ERR_INSUFFICIENT_RESEARCH_DATA)
    
    (map-set parallel-universes universe-id {
      universe-cataloger: tx-sender,
      universe-designation: universe-designation,
      reality-classification: reality-classification,
      dimensional-frequency: dimensional-frequency,
      physics-constants: physics-constants,
      timeline-divergence: timeline-divergence,
      exploration-status: "cataloged",
      safety-level: safety-rating,
      resource-abundance: u50,
      cataloging-timestamp: block-height
    })
    
    (var-set next-universe-id (+ universe-id u1))
    (var-set total-universes-cataloged (+ (var-get total-universes-cataloged) u1))
    
    (ok universe-id)))

(define-public (register-dimensional-researcher
  (specialization (string-ascii 50))
  (safety-certification uint)
  (research-credentials uint))
  (begin
    (asserts! (>= safety-certification MIN_SAFETY_RATING) ERR_SAFETY_VIOLATION)
    (asserts! (>= research-credentials u50) ERR_INSUFFICIENT_RESEARCH_DATA)
    
    (map-set dimensional-researchers tx-sender {
      researcher-specialization: specialization,
      expedition-count: u0,
      successful-discoveries: u0,
      safety-record: safety-certification,
      research-reputation: research-credentials,
      dimensional-clearance: u1,
      active-expeditions: (list),
      last-expedition: u0
    })
    
    (ok true)))

(define-public (launch-exploration-expedition
  (target-universe uint)
  (mission-objective (string-ascii 100))
  (team-members (list 10 principal))
  (mission-duration uint)
  (safety-protocols (list 5 (string-ascii 40)))
  (scientific-equipment (list 8 (string-ascii 50))))
  (let ((expedition-id (var-get next-expedition-id))
        (universe (unwrap! (map-get? parallel-universes target-universe) ERR_UNIVERSE_NOT_CATALOGED))
        (team-size (len team-members)))
    
    (asserts! (validate-expedition-safety team-size target-universe mission-duration) ERR_SAFETY_VIOLATION)
    (asserts! (is-eq (get exploration-status universe) "cataloged") ERR_EXPLORATION_FAILED)
    
    (map-set exploration-expeditions expedition-id {
      expedition-leader: tx-sender,
      target-universe: target-universe,
      mission-objective: mission-objective,
      team-composition: team-members,
      expedition-duration: mission-duration,
      safety-protocols: safety-protocols,
      scientific-equipment: scientific-equipment,
      expedition-status: "active",
      launch-timestamp: block-height,
      expected-return: (+ block-height mission-duration)
    })
    
    ;; Update universe exploration status
    (map-set parallel-universes target-universe
      (merge universe { exploration-status: "under-exploration" }))
    
    ;; Update researcher profile
    (let ((researcher (default-to {
            researcher-specialization: "general",
            expedition-count: u0,
            successful-discoveries: u0,
            safety-record: u100,
            research-reputation: u50,
            dimensional-clearance: u1,
            active-expeditions: (list),
            last-expedition: u0
          } (map-get? dimensional-researchers tx-sender))))
      (map-set dimensional-researchers tx-sender
        (merge researcher {
          expedition-count: (+ (get expedition-count researcher) u1),
          last-expedition: block-height
        })))
    
    (var-set next-expedition-id (+ expedition-id u1))
    (var-set active-expeditions (+ (var-get active-expeditions) u1))
    
    (ok expedition-id)))

(define-public (record-scientific-discovery
  (expedition-id uint)
  (discovery-type (string-ascii 40))
  (research-data (buff 64))
  (significance-level uint))
  (let ((discovery-id (var-get next-discovery-id))
        (expedition (unwrap! (map-get? exploration-expeditions expedition-id) ERR_EXPEDITION_NOT_FOUND)))
    
    (asserts! (or (is-eq (get expedition-leader expedition) tx-sender)
                 (is-eq CONTRACT_OWNER tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get expedition-status expedition) "active") ERR_EXPLORATION_FAILED)
    (asserts! (>= significance-level u1) ERR_INSUFFICIENT_RESEARCH_DATA)
    
    (let ((calculated-significance (assess-research-significance 
                                    discovery-type 
                                    significance-level 
                                    u75)))
      
      (map-set research-discoveries discovery-id {
        discovering-expedition: expedition-id,
        universe-origin: (get target-universe expedition),
        discovery-type: discovery-type,
        scientific-significance: calculated-significance,
        discovery-data: research-data,
        verification-status: "pending-review",
        research-value: calculated-significance,
        discovery-timestamp: block-height,
        peer-review-score: u0
      })
      
      ;; Update researcher's discovery count
      (let ((researcher (unwrap! (map-get? dimensional-researchers tx-sender) ERR_UNAUTHORIZED)))
        (map-set dimensional-researchers tx-sender
          (merge researcher {
            successful-discoveries: (+ (get successful-discoveries researcher) u1),
            research-reputation: (+ (get research-reputation researcher) u5)
          })))
      
      (update-multiverse-statistics true true)
      (var-set next-discovery-id (+ discovery-id u1))
      
      (ok discovery-id))))

(define-public (establish-cross-dimensional-communication
  (origin-universe uint)
  (target-universe uint)
  (message-content (buff 128))
  (communication-method (string-ascii 30)))
  (let ((communication-id (var-get next-communication-id))
        (origin-universe-data (unwrap! (map-get? parallel-universes origin-universe) ERR_UNIVERSE_NOT_CATALOGED))
        (target-universe-data (unwrap! (map-get? parallel-universes target-universe) ERR_UNIVERSE_NOT_CATALOGED)))
    
    (asserts! (>= (get safety-level origin-universe-data) u70) ERR_SAFETY_VIOLATION)
    (asserts! (>= (get safety-level target-universe-data) u70) ERR_SAFETY_VIOLATION)
    
    (let ((dimensional-distance (if (> origin-universe target-universe)
                                 (- origin-universe target-universe)
                                 (- target-universe origin-universe)))
          (signal-strength (if (< dimensional-distance u10) u90 u60)))
      
      (map-set cross-dimensional-communications communication-id {
        communication-channel: communication-method,
        origin-universe: origin-universe,
        target-universe: target-universe,
        message-content: message-content,
        transmission-timestamp: block-height,
        acknowledgment-received: false,
        communication-strength: signal-strength,
        dimensional-interference: dimensional-distance
      })
      
      (var-set next-communication-id (+ communication-id u1))
      
      (ok communication-id))))

(define-public (complete-exploration-expedition
  (expedition-id uint)
  (mission-success bool)
  (discoveries-count uint)
  (safety-incidents uint))
  (let ((expedition (unwrap! (map-get? exploration-expeditions expedition-id) ERR_EXPEDITION_NOT_FOUND)))
    
    (asserts! (is-eq (get expedition-leader expedition) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get expedition-status expedition) "active") ERR_EXPLORATION_FAILED)
    
    (map-set exploration-expeditions expedition-id
      (merge expedition {
        expedition-status: (if mission-success "completed" "failed")
      }))
    
    ;; Update universe exploration status
    (let ((universe (unwrap! (map-get? parallel-universes (get target-universe expedition)) ERR_UNIVERSE_NOT_CATALOGED)))
      (map-set parallel-universes (get target-universe expedition)
        (merge universe {
          exploration-status: "explored",
          resource-abundance: (if mission-success u80 u40)
        })))
    
    ;; Update researcher safety record
    (let ((researcher (unwrap! (map-get? dimensional-researchers tx-sender) ERR_UNAUTHORIZED)))
      (map-set dimensional-researchers tx-sender
        (merge researcher {
          safety-record: (if (is-eq safety-incidents u0)
                          (if (< (get safety-record researcher) u100) (+ (get safety-record researcher) u2) u100)
                          (if (> (get safety-record researcher) u10) (- (get safety-record researcher) u5) u0))
        })))
    
    (var-set active-expeditions 
      (if (> (var-get active-expeditions) u0) 
        (- (var-get active-expeditions) u1) 
        u0))
    
    (update-multiverse-statistics false mission-success)
    
    (ok mission-success)))

;; Read-only Functions
(define-read-only (get-parallel-universe (universe-id uint))
  (map-get? parallel-universes universe-id))

(define-read-only (get-exploration-expedition (expedition-id uint))
  (map-get? exploration-expeditions expedition-id))

(define-read-only (get-research-discovery (discovery-id uint))
  (map-get? research-discoveries discovery-id))

(define-read-only (get-dimensional-researcher (researcher principal))
  (map-get? dimensional-researchers researcher))

(define-read-only (get-multiverse-resource (resource-id uint))
  (map-get? multiverse-resources resource-id))

(define-read-only (get-cross-dimensional-communication (communication-id uint))
  (map-get? cross-dimensional-communications communication-id))

(define-read-only (get-multiverse-statistics)
  {
    total-universes: (var-get total-universes-cataloged),
    active-expeditions: (var-get active-expeditions),
    total-discoveries: (var-get total-discoveries),
    stability-index: (var-get multiverse-stability-index)
  })

(define-read-only (calculate-expedition-success-probability (expedition-id uint))
  (let ((expedition (unwrap! (map-get? exploration-expeditions expedition-id) (err ERR_EXPEDITION_NOT_FOUND)))
        (universe (unwrap! (map-get? parallel-universes (get target-universe expedition)) (err ERR_UNIVERSE_NOT_CATALOGED))))
    (let ((team-size (len (get team-composition expedition)))
          (safety-level (get safety-level universe))
          (expedition-duration (get expedition-duration expedition)))
      (let ((size-factor (if (< team-size u10) u90 u70))
            (safety-factor safety-level)
            (duration-factor (if (< expedition-duration u30) u95 u75)))
        (ok (/ (+ size-factor safety-factor duration-factor) u3))))))

