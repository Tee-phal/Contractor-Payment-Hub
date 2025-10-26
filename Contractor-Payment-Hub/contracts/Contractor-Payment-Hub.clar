;; Contractor Payment Hub - Freelance Payment Contract
;; Requires sign-off from both project manager and client

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-project-not-found (err u101))
(define-constant err-already-approved (err u102))
(define-constant err-not-fully-approved (err u103))
(define-constant err-already-paid (err u104))
(define-constant err-insufficient-funds (err u105))

;; Data Variables
(define-data-var project-nonce uint u0)

;; Data Maps
(define-map projects
  uint
  {
    contractor: principal,
    project-manager: principal,
    client: principal,
    amount: uint,
    description: (string-ascii 256),
    manager-approved: bool,
    client-approved: bool,
    paid: bool
  }
)

;; Read-only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

(define-read-only (get-project-nonce)
  (var-get project-nonce)
)

(define-read-only (is-fully-approved (project-id uint))
  (match (map-get? projects project-id)
    project (and (get manager-approved project) (get client-approved project))
    false
  )
)

;; Public functions

;; Create a new project payment request
(define-public (create-project 
    (contractor principal)
    (project-manager principal)
    (client principal)
    (amount uint)
    (description (string-ascii 256)))
  (let
    (
      (project-id (var-get project-nonce))
    )
    (map-set projects project-id
      {
        contractor: contractor,
        project-manager: project-manager,
        client: client,
        amount: amount,
        description: description,
        manager-approved: false,
        client-approved: false,
        paid: false
      }
    )
    (var-set project-nonce (+ project-id u1))
    (ok project-id)
  )
)

;; Project manager approves payment
(define-public (manager-approve (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get project-manager project)) err-not-authorized)
    (asserts! (not (get manager-approved project)) err-already-approved)
    (asserts! (not (get paid project)) err-already-paid)
    
    (map-set projects project-id
      (merge project { manager-approved: true })
    )
    (ok true)
  )
)

;; Client approves payment
(define-public (client-approve (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get client project)) err-not-authorized)
    (asserts! (not (get client-approved project)) err-already-approved)
    (asserts! (not (get paid project)) err-already-paid)
    
    (map-set projects project-id
      (merge project { client-approved: true })
    )
    (ok true)
  )
)

;; Release payment to contractor after both approvals
(define-public (release-payment (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-project-not-found))
      (amount (get amount project))
      (contractor (get contractor project))
    )
    ;; Check that both manager and client have approved
    (asserts! (get manager-approved project) err-not-fully-approved)
    (asserts! (get client-approved project) err-not-fully-approved)
    (asserts! (not (get paid project)) err-already-paid)
    
    ;; Transfer STX to contractor
    (try! (stx-transfer? amount tx-sender contractor))
    
    ;; Mark as paid
    (map-set projects project-id
      (merge project { paid: true })
    )
    (ok true)
  )
)

;; Cancel project approval (only before payment)
(define-public (revoke-manager-approval (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get project-manager project)) err-not-authorized)
    (asserts! (not (get paid project)) err-already-paid)
    
    (map-set projects project-id
      (merge project { manager-approved: false })
    )
    (ok true)
  )
)

(define-public (revoke-client-approval (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get client project)) err-not-authorized)
    (asserts! (not (get paid project)) err-already-paid)
    
    (map-set projects project-id
      (merge project { client-approved: false })
    )
    (ok true)
  )
)