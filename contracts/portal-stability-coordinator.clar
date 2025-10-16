;; Portal Stability Coordinator Contract
;; Coordinate dimensional portal stability and interdimensional travel
;; Manage portal energy requirements, ensure traveler safety, track dimensional integrity

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u500))
(define-constant ERR_PORTAL_NOT_FOUND (err u501))
(define-constant ERR_INSUFFICIENT_ENERGY (err u502))
(define-constant ERR_PORTAL_UNSTABLE (err u503))
(define-constant ERR_TRAVELER_NOT_FOUND (err u504))
(define-constant ERR_DIMENSIONAL_BREACH (err u505))
(define-constant MAX_STABILITY_INDEX u100)
(define-constant MIN_ENERGY_THRESHOLD u1000)
(define-constant CRITICAL_STABILITY_LEVEL u25)
(define-constant QUANTUM_FIELD_FREQUENCY u432)

;; Data Maps and Variables
(define-map dimensional-portals uint {
  portal-coordinator: principal,
  origin-dimension: (string-ascii 50),
  destination-dimension: (string-ascii 50),
  dimensional-coordinates: {
    x-axis: int,
    y-axis: int,
    z-axis: int,
    temporal-offset: uint
  },
  stability-index: uint,
  energy-requirement: uint,
  quantum-field-strength: uint,
  portal-status: (string-ascii 20),
  creation-timestamp: uint,
  last-stability-check: uint
})

(define-map traveler-profiles principal {
  current-dimension: (string-ascii 50),
  dimensional-signature: (buff 32),
  travel-history: (list 10 uint),
  safety-rating: uint,
  quantum-compatibility: uint,
  current-portal: (optional uint),
  total-jumps: uint,
  last-travel: uint,
  emergency-beacon: bool
})

(define-map portal-energy-fields uint {
  portal-id: uint,
  quantum-energy-level: uint,
  field-stability: uint,
  resonance-frequency: uint,
  energy-consumption-rate: uint,
  field-fluctuations: (list 5 uint),
  backup-power-level: uint,
  last-energy-reading: uint
})

(define-map dimensional-stability-matrix uint {
  dimension-name: (string-ascii 50),
  reality-coherence: uint,
  timeline-integrity: uint,
  quantum-interference: uint,
  dimensional-barriers: uint,
  stability-threats: (list 3 (string-ascii 30)),
  monitoring-timestamp: uint
})

(define-map travel-sessions uint {
  traveler: principal,
  portal-id: uint,
  departure-time: uint,
  expected-arrival: uint,
  actual-arrival: (optional uint),
  journey-status: (string-ascii 20),
  dimensional-anomalies: (list 5 (string-ascii 25)),
  safety-incidents: (list 3 (string-ascii 40))
})

(define-data-var next-portal-id uint u1)
(define-data-var next-session-id uint u1)
(define-data-var next-matrix-id uint u1)
(define-data-var total-portals-created uint u0)
(define-data-var active-travelers uint u0)
(define-data-var network-stability-average uint u85)
(define-data-var emergency-shutdown-active bool false)

;; Private Functions
(define-private (calculate-portal-stability 
  (energy-level uint) 
  (quantum-field uint) 
  (dimensional-interference uint))
  (let ((base-stability (/ (* energy-level u100) MIN_ENERGY_THRESHOLD))
        (field-bonus (/ (* quantum-field u50) u1000))
        (interference-penalty (/ (* dimensional-interference u30) u100)))
    (if (> base-stability interference-penalty)
      (+ base-stability field-bonus (- interference-penalty))
      u0)))

(define-private (validate-dimensional-coordinates (coords {
    x-axis: int,
    y-axis: int,
    z-axis: int,
    temporal-offset: uint
  }))
  (and (>= (get x-axis coords) -1000000)
       (<= (get x-axis coords) 1000000)
       (>= (get y-axis coords) -1000000)
       (<= (get y-axis coords) 1000000)
       (>= (get z-axis coords) -1000000)
       (<= (get z-axis coords) 1000000)
       (<= (get temporal-offset coords) u365)))

(define-private (assess-travel-safety (traveler principal) (portal-id uint))
  (let ((traveler-profile (unwrap! (map-get? traveler-profiles traveler) false))
        (portal (unwrap! (map-get? dimensional-portals portal-id) false)))
    (let ((compatibility-score (get quantum-compatibility traveler-profile))
          (portal-stability (get stability-index portal))
          (safety-rating (get safety-rating traveler-profile)))
      (and (>= compatibility-score u50)
           (> portal-stability CRITICAL_STABILITY_LEVEL)
           (>= safety-rating u60)))))

(define-private (update-network-statistics (portal-created bool) (stability-change int))
  (let ((current-avg (var-get network-stability-average))
        (total-portals (var-get total-portals-created)))
    (if portal-created
      (var-set total-portals-created (+ total-portals u1))
      false)
    (if (> stability-change 0)
      (var-set network-stability-average 
        (if (< current-avg u100) (+ current-avg u1) u100))
    (if (< stability-change 0)
      (var-set network-stability-average 
        (if (> current-avg u0) (- current-avg u1) u0))
      false))))

(define-private (generate-quantum-signature (dimension (string-ascii 50)) (timestamp uint))
  (keccak256 (unwrap-panic (to-consensus-buff? timestamp))))

;; Public Functions
(define-public (create-dimensional-portal
  (origin-dimension (string-ascii 50))
  (destination-dimension (string-ascii 50))
  (x-coordinate int)
  (y-coordinate int)
  (z-coordinate int)
  (temporal-offset uint)
  (initial-energy uint))
  (let ((portal-id (var-get next-portal-id))
        (coords {
          x-axis: x-coordinate,
          y-axis: y-coordinate, 
          z-axis: z-coordinate,
          temporal-offset: temporal-offset
        }))
    
    (asserts! (validate-dimensional-coordinates coords) ERR_DIMENSIONAL_BREACH)
    (asserts! (>= initial-energy MIN_ENERGY_THRESHOLD) ERR_INSUFFICIENT_ENERGY)
    
    (let ((calculated-stability (calculate-portal-stability 
                                  initial-energy 
                                  QUANTUM_FIELD_FREQUENCY 
                                  u10)))
      
      (map-set dimensional-portals portal-id {
        portal-coordinator: tx-sender,
        origin-dimension: origin-dimension,
        destination-dimension: destination-dimension,
        dimensional-coordinates: coords,
        stability-index: calculated-stability,
        energy-requirement: initial-energy,
        quantum-field-strength: QUANTUM_FIELD_FREQUENCY,
        portal-status: "initializing",
        creation-timestamp: block-height,
        last-stability-check: block-height
      })
      
      (map-set portal-energy-fields portal-id {
        portal-id: portal-id,
        quantum-energy-level: initial-energy,
        field-stability: calculated-stability,
        resonance-frequency: QUANTUM_FIELD_FREQUENCY,
        energy-consumption-rate: (/ initial-energy u100),
        field-fluctuations: (list),
        backup-power-level: (/ initial-energy u2),
        last-energy-reading: block-height
      })
      
      (update-network-statistics true 1)
      (var-set next-portal-id (+ portal-id u1))
      
      (ok portal-id))))

(define-public (register-interdimensional-traveler
  (current-dimension (string-ascii 50))
  (quantum-compatibility uint)
  (safety-certification uint))
  (let ((signature (generate-quantum-signature current-dimension block-height)))
    
    (asserts! (<= quantum-compatibility u100) ERR_DIMENSIONAL_BREACH)
    (asserts! (<= safety-certification u100) ERR_DIMENSIONAL_BREACH)
    
    (map-set traveler-profiles tx-sender {
      current-dimension: current-dimension,
      dimensional-signature: signature,
      travel-history: (list),
      safety-rating: safety-certification,
      quantum-compatibility: quantum-compatibility,
      current-portal: none,
      total-jumps: u0,
      last-travel: u0,
      emergency-beacon: false
    })
    
    (ok true)))

(define-public (initiate-dimensional-jump
  (portal-id uint)
  (traveler principal))
  (let ((portal (unwrap! (map-get? dimensional-portals portal-id) ERR_PORTAL_NOT_FOUND))
        (traveler-profile (unwrap! (map-get? traveler-profiles traveler) ERR_TRAVELER_NOT_FOUND))
        (session-id (var-get next-session-id)))
    
    (asserts! (or (is-eq (get portal-coordinator portal) tx-sender)
                 (is-eq traveler tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get portal-status portal) "active") ERR_PORTAL_UNSTABLE)
    (asserts! (> (get stability-index portal) CRITICAL_STABILITY_LEVEL) ERR_PORTAL_UNSTABLE)
    (asserts! (assess-travel-safety traveler portal-id) ERR_DIMENSIONAL_BREACH)
    
    (map-set travel-sessions session-id {
      traveler: traveler,
      portal-id: portal-id,
      departure-time: block-height,
      expected-arrival: (+ block-height u1),
      actual-arrival: none,
      journey-status: "in-transit",
      dimensional-anomalies: (list),
      safety-incidents: (list)
    })
    
    ;; Update traveler status
    (map-set traveler-profiles traveler
      (merge traveler-profile {
        current-portal: (some portal-id),
        total-jumps: (+ (get total-jumps traveler-profile) u1),
        last-travel: block-height
      }))
    
    (var-set next-session-id (+ session-id u1))
    (var-set active-travelers (+ (var-get active-travelers) u1))
    
    (ok session-id)))

(define-public (complete-dimensional-jump
  (session-id uint)
  (arrival-dimension (string-ascii 50))
  (journey-success bool)
  (anomalies (list 5 (string-ascii 25))))
  (let ((session (unwrap! (map-get? travel-sessions session-id) ERR_PORTAL_NOT_FOUND))
        (traveler (get traveler session)))
    
    (asserts! (or (is-eq traveler tx-sender) (is-eq CONTRACT_OWNER tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get journey-status session) "in-transit") ERR_PORTAL_UNSTABLE)
    
    (map-set travel-sessions session-id
      (merge session {
        actual-arrival: (some block-height),
        journey-status: (if journey-success "completed" "failed"),
        dimensional-anomalies: anomalies
      }))
    
    ;; Update traveler profile
    (let ((traveler-profile (unwrap! (map-get? traveler-profiles traveler) ERR_TRAVELER_NOT_FOUND)))
      (map-set traveler-profiles traveler
        (merge traveler-profile {
          current-dimension: arrival-dimension,
          current-portal: none,
          dimensional-signature: (generate-quantum-signature arrival-dimension block-height)
        })))
    
    (var-set active-travelers 
      (if (> (var-get active-travelers) u0) 
        (- (var-get active-travelers) u1) 
        u0))
    
    (ok journey-success)))

(define-public (stabilize-portal-field
  (portal-id uint)
  (additional-energy uint)
  (quantum-adjustment int))
  (let ((portal (unwrap! (map-get? dimensional-portals portal-id) ERR_PORTAL_NOT_FOUND))
        (energy-field (unwrap! (map-get? portal-energy-fields portal-id) ERR_PORTAL_NOT_FOUND)))
    
    (asserts! (is-eq (get portal-coordinator portal) tx-sender) ERR_UNAUTHORIZED)
    
    (let ((new-energy-level (+ (get quantum-energy-level energy-field) additional-energy))
          (base-frequency (get resonance-frequency energy-field))
          (adjusted-frequency (if (>= quantum-adjustment 0)
                               (+ base-frequency (to-uint quantum-adjustment))
                               (if (> base-frequency (to-uint (* quantum-adjustment -1)))
                                 (- base-frequency (to-uint (* quantum-adjustment -1)))
                                 u0)))
          (new-stability (calculate-portal-stability 
                           new-energy-level 
                           adjusted-frequency
                           u5)))
      
      (map-set portal-energy-fields portal-id
        (merge energy-field {
          quantum-energy-level: new-energy-level,
          field-stability: new-stability,
          resonance-frequency: adjusted-frequency,
          last-energy-reading: block-height
        }))
      
      (map-set dimensional-portals portal-id
        (merge portal {
          stability-index: new-stability,
          energy-requirement: new-energy-level,
          portal-status: (if (> new-stability u50) "active" "unstable"),
          last-stability-check: block-height
        }))
      
      (update-network-statistics false (if (> new-stability u50) 1 -1))
      
      (ok new-stability))))

(define-public (activate-emergency-protocols
  (portal-id uint)
  (emergency-type (string-ascii 30)))
  (let ((portal (unwrap! (map-get? dimensional-portals portal-id) ERR_PORTAL_NOT_FOUND)))
    
    (asserts! (or (is-eq (get portal-coordinator portal) tx-sender)
                 (is-eq CONTRACT_OWNER tx-sender)) ERR_UNAUTHORIZED)
    
    (map-set dimensional-portals portal-id
      (merge portal {
        portal-status: "emergency-shutdown",
        last-stability-check: block-height
      }))
    
    (var-set emergency-shutdown-active true)
    
    (ok true)))

;; Read-only Functions
(define-read-only (get-dimensional-portal (portal-id uint))
  (map-get? dimensional-portals portal-id))

(define-read-only (get-traveler-profile (traveler principal))
  (map-get? traveler-profiles traveler))

(define-read-only (get-portal-energy-field (portal-id uint))
  (map-get? portal-energy-fields portal-id))

(define-read-only (get-travel-session (session-id uint))
  (map-get? travel-sessions session-id))

(define-read-only (get-dimensional-stability (matrix-id uint))
  (map-get? dimensional-stability-matrix matrix-id))

(define-read-only (get-network-status)
  {
    total-portals: (var-get total-portals-created),
    active-travelers: (var-get active-travelers),
    network-stability: (var-get network-stability-average),
    emergency-active: (var-get emergency-shutdown-active)
  })

(define-read-only (calculate-travel-risk (traveler principal) (portal-id uint))
  (let ((traveler-profile (unwrap! (map-get? traveler-profiles traveler) (err ERR_TRAVELER_NOT_FOUND)))
        (portal (unwrap! (map-get? dimensional-portals portal-id) (err ERR_PORTAL_NOT_FOUND))))
    (let ((compatibility (get quantum-compatibility traveler-profile))
          (portal-stability (get stability-index portal))
          (safety-rating (get safety-rating traveler-profile)))
      (ok (- u100 (/ (+ compatibility portal-stability safety-rating) u3))))))

