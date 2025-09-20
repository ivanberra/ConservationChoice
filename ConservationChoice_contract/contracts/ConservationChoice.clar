
;; title: ConservationChoice
;; version: 1.0.0
;; summary: Community-driven natural resource protection and wildlife management system
;; description: Smart contract for managing conservation projects, community participation, and resource allocation

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-UNAUTHORIZED (err u104))
(define-constant ERR-PROJECT-ENDED (err u105))
(define-constant ERR-INSUFFICIENT-FUNDS (err u106))

;; data vars
(define-data-var next-project-id uint u1)
(define-data-var contract-active bool true)

;; data maps
;; Conservation projects with their details
(define-map conservation-projects
  { project-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    target-amount: uint,
    current-amount: uint,
    end-block: uint,
    status: (string-ascii 20),
    location: (string-ascii 100),
    wildlife-species: (string-ascii 200)
  }
)

;; Community member contributions to projects
(define-map project-contributions
  { project-id: uint, contributor: principal }
  { amount: uint, block-height: uint }
)

;; Total contributions per member
(define-map member-contributions
  { member: principal }
  { total-amount: uint, projects-supported: uint }
)

;; Project voting system for community governance
(define-map project-votes
  { project-id: uint, voter: principal }
  { vote: bool, block-height: uint }
)

;; Vote counts for each project
(define-map project-vote-counts
  { project-id: uint }
  { yes-votes: uint, no-votes: uint }
)

;; public functions

;; Create a new conservation project
(define-public (create-project
  (title (string-ascii 100))
  (description (string-ascii 500))
  (target-amount uint)
  (duration-blocks uint)
  (location (string-ascii 100))
  (wildlife-species (string-ascii 200)))
  (let
    (
      (project-id (var-get next-project-id))
      (end-block (+ block-height duration-blocks))
    )
    (asserts! (var-get contract-active) ERR-UNAUTHORIZED)
    (asserts! (> target-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> duration-blocks u0) ERR-INVALID-AMOUNT)

    (map-set conservation-projects
      { project-id: project-id }
      {
        title: title,
        description: description,
        creator: tx-sender,
        target-amount: target-amount,
        current-amount: u0,
        end-block: end-block,
        status: "active",
        location: location,
        wildlife-species: wildlife-species
      }
    )

    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

;; Contribute STX to a conservation project
(define-public (contribute-to-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? conservation-projects { project-id: project-id }) ERR-NOT-FOUND))
      (current-contribution (default-to { amount: u0, block-height: u0 }
        (map-get? project-contributions { project-id: project-id, contributor: tx-sender })))
      (member-stats (default-to { total-amount: u0, projects-supported: u0 }
        (map-get? member-contributions { member: tx-sender })))
    )
    (asserts! (var-get contract-active) ERR-UNAUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-eq (get status project) "active") ERR-PROJECT-ENDED)
    (asserts! (<= block-height (get end-block project)) ERR-PROJECT-ENDED)

    ;; Transfer STX from contributor to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    ;; Update project contribution
    (map-set project-contributions
      { project-id: project-id, contributor: tx-sender }
      {
        amount: (+ (get amount current-contribution) amount),
        block-height: block-height
      }
    )

    ;; Update member total contributions
    (map-set member-contributions
      { member: tx-sender }
      {
        total-amount: (+ (get total-amount member-stats) amount),
        projects-supported: (if (is-eq (get amount current-contribution) u0)
                             (+ (get projects-supported member-stats) u1)
                             (get projects-supported member-stats))
      }
    )

    ;; Update project current amount
    (map-set conservation-projects
      { project-id: project-id }
      (merge project { current-amount: (+ (get current-amount project) amount) })
    )

    (ok true)
  )
)

;; Vote on a conservation project (governance feature)
(define-public (vote-on-project (project-id uint) (vote bool))
  (let
    (
      (project (unwrap! (map-get? conservation-projects { project-id: project-id }) ERR-NOT-FOUND))
      (existing-vote (map-get? project-votes { project-id: project-id, voter: tx-sender }))
      (vote-counts (default-to { yes-votes: u0, no-votes: u0 }
        (map-get? project-vote-counts { project-id: project-id })))
    )
    (asserts! (var-get contract-active) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status project) "active") ERR-PROJECT-ENDED)
    (asserts! (is-none existing-vote) ERR-ALREADY-EXISTS)

    ;; Record the vote
    (map-set project-votes
      { project-id: project-id, voter: tx-sender }
      { vote: vote, block-height: block-height }
    )

    ;; Update vote counts
    (map-set project-vote-counts
      { project-id: project-id }
      (if vote
        { yes-votes: (+ (get yes-votes vote-counts) u1), no-votes: (get no-votes vote-counts) }
        { yes-votes: (get yes-votes vote-counts), no-votes: (+ (get no-votes vote-counts) u1) }
      )
    )

    (ok true)
  )
)

;; Withdraw funds from a successfully funded project (creator only)
(define-public (withdraw-project-funds (project-id uint))
  (let
    (
      (project (unwrap! (map-get? conservation-projects { project-id: project-id }) ERR-NOT-FOUND))
      (withdrawal-amount (get current-amount project))
    )
    (asserts! (var-get contract-active) ERR-UNAUTHORIZED)
    (asserts! (is-eq tx-sender (get creator project)) ERR-UNAUTHORIZED)
    (asserts! (>= (get current-amount project) (get target-amount project)) ERR-INSUFFICIENT-FUNDS)
    (asserts! (is-eq (get status project) "active") ERR-PROJECT-ENDED)

    ;; Transfer funds to project creator
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender (get creator project))))

    ;; Mark project as completed
    (map-set conservation-projects
      { project-id: project-id }
      (merge project { status: "completed", current-amount: u0 })
    )

    (ok withdrawal-amount)
  )
)

;; Emergency functions (owner only)
(define-public (emergency-pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set contract-active false)
    (ok true)
  )
)

(define-public (emergency-resume-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set contract-active true)
    (ok true)
  )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? conservation-projects { project-id: project-id })
)

;; Get project contribution by member
(define-read-only (get-contribution (project-id uint) (contributor principal))
  (map-get? project-contributions { project-id: project-id, contributor: contributor })
)

;; Get member's total contribution stats
(define-read-only (get-member-stats (member principal))
  (map-get? member-contributions { member: member })
)

;; Get project vote counts
(define-read-only (get-project-votes (project-id uint))
  (map-get? project-vote-counts { project-id: project-id })
)

;; Get user's vote on a project
(define-read-only (get-user-vote (project-id uint) (voter principal))
  (map-get? project-votes { project-id: project-id, voter: voter })
)

;; Get next project ID
(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

;; Check if contract is active
(define-read-only (is-contract-active)
  (var-get contract-active)
)

;; Get contract info
(define-read-only (get-contract-info)
  {
    owner: CONTRACT-OWNER,
    active: (var-get contract-active),
    next-project-id: (var-get next-project-id)
  }
)

;; private functions

;; Helper function to check if project funding goal is met
(define-private (is-project-funded (project-id uint))
  (match (map-get? conservation-projects { project-id: project-id })
    project (>= (get current-amount project) (get target-amount project))
    false
  )
)

;; Helper function to check if project has ended
(define-private (has-project-ended (project-id uint))
  (match (map-get? conservation-projects { project-id: project-id })
    project (>= block-height (get end-block project))
    true
  )
)
