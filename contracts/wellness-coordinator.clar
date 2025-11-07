;; title: wellness-coordinator
;; version: 1.0.0
;; summary: Corporate wellness platform managing fitness challenges, mental health resources, biometric screening, and wellness incentives
;; description: Organize wellness challenges, provide health resources, schedule screenings, track participation, and distribute incentives

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-participant (err u103))
(define-constant err-challenge-inactive (err u104))
(define-constant err-already-registered (err u105))
(define-constant err-insufficient-points (err u106))
(define-constant err-screening-exists (err u107))
(define-constant err-invalid-date (err u108))
(define-constant err-challenge-ended (err u109))
(define-constant err-not-registered (err u110))

;; data vars
(define-data-var challenge-counter uint u0)
(define-data-var resource-counter uint u0)
(define-data-var screening-counter uint u0)
(define-data-var total-participants uint u0)
(define-data-var total-points-distributed uint u0)

;; data maps
;; Challenge registry
(define-map challenges
  { challenge-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    start-block: uint,
    end-block: uint,
    goal-metric: uint,
    active: bool,
    total-participants: uint,
    reward-points: uint,
    created-by: principal
  }
)

;; Participant records
(define-map participants
  { participant: principal }
  {
    total-points: uint,
    challenges-completed: uint,
    resources-accessed: uint,
    screenings-completed: uint,
    rewards-claimed: uint,
    registered-block: uint
  }
)

;; Challenge registrations
(define-map challenge-registrations
  { challenge-id: uint, participant: principal }
  {
    registered-block: uint,
    progress: uint,
    completed: bool,
    completion-block: uint
  }
)

;; Health resources library
(define-map resources
  { resource-id: uint }
  {
    title: (string-ascii 100),
    category: (string-ascii 50),
    content-hash: (string-ascii 64),
    access-count: uint,
    created-block: uint,
    created-by: principal
  }
)

;; Resource access tracking
(define-map resource-access
  { resource-id: uint, participant: principal }
  {
    access-count: uint,
    last-accessed-block: uint
  }
)

;; Biometric screening schedule
(define-map screenings
  { screening-id: uint }
  {
    participant: principal,
    scheduled-block: uint,
    screening-type: (string-ascii 50),
    completed: bool,
    completion-block: uint,
    result-hash: (optional (string-ascii 64))
  }
)

;; Incentive claims
(define-map incentive-claims
  { participant: principal, claim-id: uint }
  {
    points-claimed: uint,
    claimed-block: uint,
    incentive-type: (string-ascii 50)
  }
)

;; public functions

;; Create a new wellness challenge
(define-public (create-challenge (name (string-ascii 100)) (description (string-ascii 500)) (start-block uint) (end-block uint) (goal-metric uint) (reward-points uint))
  (let
    (
      (challenge-id (+ (var-get challenge-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> end-block start-block) err-invalid-date)
    (asserts! (> end-block block-height) err-invalid-date)
    
    (map-set challenges
      { challenge-id: challenge-id }
      {
        name: name,
        description: description,
        start-block: start-block,
        end-block: end-block,
        goal-metric: goal-metric,
        active: true,
        total-participants: u0,
        reward-points: reward-points,
        created-by: tx-sender
      }
    )
    (var-set challenge-counter challenge-id)
    (ok challenge-id)
  )
)

;; Register for a wellness challenge
(define-public (register-for-challenge (challenge-id uint))
  (let
    (
      (challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
      (existing-reg (map-get? challenge-registrations { challenge-id: challenge-id, participant: tx-sender }))
    )
    (asserts! (get active challenge) err-challenge-inactive)
    (asserts! (>= block-height (get start-block challenge)) err-invalid-date)
    (asserts! (< block-height (get end-block challenge)) err-challenge-ended)
    (asserts! (is-none existing-reg) err-already-registered)
    
    ;; Initialize participant if not exists
    (if (is-none (map-get? participants { participant: tx-sender }))
      (begin
        (map-set participants
          { participant: tx-sender }
          {
            total-points: u0,
            challenges-completed: u0,
            resources-accessed: u0,
            screenings-completed: u0,
            rewards-claimed: u0,
            registered-block: block-height
          }
        )
        (var-set total-participants (+ (var-get total-participants) u1))
      )
      true
    )
    
    ;; Register for challenge
    (map-set challenge-registrations
      { challenge-id: challenge-id, participant: tx-sender }
      {
        registered-block: block-height,
        progress: u0,
        completed: false,
        completion-block: u0
      }
    )
    
    ;; Update challenge participant count
    (map-set challenges
      { challenge-id: challenge-id }
      (merge challenge { total-participants: (+ (get total-participants challenge) u1) })
    )
    
    (ok true)
  )
)

;; Log activity progress for a challenge
(define-public (log-activity (challenge-id uint) (progress-amount uint))
  (let
    (
      (challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
      (registration (unwrap! (map-get? challenge-registrations { challenge-id: challenge-id, participant: tx-sender }) err-not-registered))
      (new-progress (+ (get progress registration) progress-amount))
    )
    (asserts! (get active challenge) err-challenge-inactive)
    (asserts! (< block-height (get end-block challenge)) err-challenge-ended)
    (asserts! (not (get completed registration)) err-already-exists)
    
    ;; Check if goal reached
    (if (>= new-progress (get goal-metric challenge))
      (begin
        ;; Mark as completed and award points
        (map-set challenge-registrations
          { challenge-id: challenge-id, participant: tx-sender }
          (merge registration { progress: new-progress, completed: true, completion-block: block-height })
        )
        (try! (award-points tx-sender (get reward-points challenge)))
        (ok { completed: true, progress: new-progress })
      )
      (begin
        ;; Update progress
        (map-set challenge-registrations
          { challenge-id: challenge-id, participant: tx-sender }
          (merge registration { progress: new-progress })
        )
        (ok { completed: false, progress: new-progress })
      )
    )
  )
)

;; Add a wellness resource
(define-public (add-resource (title (string-ascii 100)) (category (string-ascii 50)) (content-hash (string-ascii 64)))
  (let
    (
      (resource-id (+ (var-get resource-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set resources
      { resource-id: resource-id }
      {
        title: title,
        category: category,
        content-hash: content-hash,
        access-count: u0,
        created-block: block-height,
        created-by: tx-sender
      }
    )
    (var-set resource-counter resource-id)
    (ok resource-id)
  )
)

;; Access a wellness resource
(define-public (access-resource (resource-id uint))
  (let
    (
      (resource (unwrap! (map-get? resources { resource-id: resource-id }) err-not-found))
      (participant-data (unwrap! (map-get? participants { participant: tx-sender }) err-invalid-participant))
      (access-record (map-get? resource-access { resource-id: resource-id, participant: tx-sender }))
    )
    ;; Update resource access count
    (map-set resources
      { resource-id: resource-id }
      (merge resource { access-count: (+ (get access-count resource) u1) })
    )
    
    ;; Update participant's resource access
    (match access-record
      existing-access
      (map-set resource-access
        { resource-id: resource-id, participant: tx-sender }
        { access-count: (+ (get access-count existing-access) u1), last-accessed-block: block-height }
      )
      (map-set resource-access
        { resource-id: resource-id, participant: tx-sender }
        { access-count: u1, last-accessed-block: block-height }
      )
    )
    
    ;; Update participant stats
    (map-set participants
      { participant: tx-sender }
      (merge participant-data { resources-accessed: (+ (get resources-accessed participant-data) u1) })
    )
    
    (ok true)
  )
)

;; Schedule a biometric screening
(define-public (schedule-screening (participant principal) (scheduled-block uint) (screening-type (string-ascii 50)))
  (let
    (
      (screening-id (+ (var-get screening-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> scheduled-block block-height) err-invalid-date)
    (asserts! (is-some (map-get? participants { participant: participant })) err-invalid-participant)
    
    (map-set screenings
      { screening-id: screening-id }
      {
        participant: participant,
        scheduled-block: scheduled-block,
        screening-type: screening-type,
        completed: false,
        completion-block: u0,
        result-hash: none
      }
    )
    (var-set screening-counter screening-id)
    (ok screening-id)
  )
)

;; Complete a biometric screening
(define-public (complete-screening (screening-id uint) (result-hash (string-ascii 64)))
  (let
    (
      (screening (unwrap! (map-get? screenings { screening-id: screening-id }) err-not-found))
      (participant-data (unwrap! (map-get? participants { participant: (get participant screening) }) err-invalid-participant))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get participant screening))) err-owner-only)
    (asserts! (not (get completed screening)) err-already-exists)
    
    ;; Mark screening as completed
    (map-set screenings
      { screening-id: screening-id }
      (merge screening { completed: true, completion-block: block-height, result-hash: (some result-hash) })
    )
    
    ;; Update participant stats
    (map-set participants
      { participant: (get participant screening) }
      (merge participant-data { screenings-completed: (+ (get screenings-completed participant-data) u1) })
    )
    
    ;; Award points for completion
    (try! (award-points (get participant screening) u50))
    (ok true)
  )
)

;; Claim incentive rewards
(define-public (claim-incentive (points-to-claim uint) (incentive-type (string-ascii 50)))
  (let
    (
      (participant-data (unwrap! (map-get? participants { participant: tx-sender }) err-invalid-participant))
      (current-rewards (get rewards-claimed participant-data))
      (claim-id (+ current-rewards u1))
    )
    (asserts! (>= (get total-points participant-data) points-to-claim) err-insufficient-points)
    
    ;; Record incentive claim
    (map-set incentive-claims
      { participant: tx-sender, claim-id: claim-id }
      {
        points-claimed: points-to-claim,
        claimed-block: block-height,
        incentive-type: incentive-type
      }
    )
    
    ;; Update participant stats
    (map-set participants
      { participant: tx-sender }
      (merge participant-data 
        { 
          total-points: (- (get total-points participant-data) points-to-claim),
          rewards-claimed: claim-id
        }
      )
    )
    
    (ok claim-id)
  )
)

;; Deactivate a challenge
(define-public (deactivate-challenge (challenge-id uint))
  (let
    (
      (challenge (unwrap! (map-get? challenges { challenge-id: challenge-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set challenges
      { challenge-id: challenge-id }
      (merge challenge { active: false })
    )
    (ok true)
  )
)

;; read only functions

;; Get challenge details
(define-read-only (get-challenge-details (challenge-id uint))
  (ok (map-get? challenges { challenge-id: challenge-id }))
)

;; Get participant statistics
(define-read-only (get-participant-stats (participant principal))
  (ok (map-get? participants { participant: participant }))
)

;; Get challenge registration status
(define-read-only (get-registration-status (challenge-id uint) (participant principal))
  (ok (map-get? challenge-registrations { challenge-id: challenge-id, participant: participant }))
)

;; Get resource information
(define-read-only (get-resource-info (resource-id uint))
  (ok (map-get? resources { resource-id: resource-id }))
)

;; Get screening details
(define-read-only (get-screening-status (screening-id uint))
  (ok (map-get? screenings { screening-id: screening-id }))
)

;; Get resource access record
(define-read-only (get-resource-access-record (resource-id uint) (participant principal))
  (ok (map-get? resource-access { resource-id: resource-id, participant: participant }))
)

;; Get incentive claim details
(define-read-only (get-incentive-claim (participant principal) (claim-id uint))
  (ok (map-get? incentive-claims { participant: participant, claim-id: claim-id }))
)

;; Get total participants
(define-read-only (get-total-participants)
  (ok (var-get total-participants))
)

;; Get total points distributed
(define-read-only (get-total-points-distributed)
  (ok (var-get total-points-distributed))
)

;; Get challenge counter
(define-read-only (get-challenge-counter)
  (ok (var-get challenge-counter))
)

;; Get resource counter
(define-read-only (get-resource-counter)
  (ok (var-get resource-counter))
)

;; Get screening counter
(define-read-only (get-screening-counter)
  (ok (var-get screening-counter))
)

;; private functions

;; Award points to a participant
(define-private (award-points (participant principal) (points uint))
  (let
    (
      (participant-data (unwrap! (map-get? participants { participant: participant }) err-invalid-participant))
    )
    (map-set participants
      { participant: participant }
      (merge participant-data 
        { 
          total-points: (+ (get total-points participant-data) points),
          challenges-completed: (+ (get challenges-completed participant-data) u1)
        }
      )
    )
    (var-set total-points-distributed (+ (var-get total-points-distributed) points))
    (ok true)
  )
)

