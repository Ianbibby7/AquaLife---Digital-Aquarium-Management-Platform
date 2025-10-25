;; AquaLife - Digital Aquarium Management Platform
;; A blockchain-based platform for aquatic life tracking, tank maintenance logs,
;; and aquarist community engagement

;; Contract constants
(define-constant deployer tx-sender)
(define-constant err-admin-required (err u100))
(define-constant err-resource-missing (err u101))
(define-constant err-duplicate-entry (err u102))
(define-constant err-permission-denied (err u103))
(define-constant err-invalid-parameter (err u104))

;; Token configuration
(define-constant coin-name "AquaLife Keeper Token")
(define-constant coin-symbol "AKT")
(define-constant coin-decimals u6)
(define-constant coin-ceiling u25000000000) ;; 25k tokens with 6 decimals

;; Incentive amounts (in micro-tokens)
(define-constant incentive-maintenance u1500000) ;; 1.5 AKT
(define-constant incentive-advice u2500000) ;; 2.5 AKT
(define-constant incentive-achievement u7000000) ;; 7 AKT

;; Storage variables
(define-data-var circulating-supply uint u0)
(define-data-var fish-counter uint u1)
(define-data-var entry-counter uint u1)

;; Token holdings
(define-map coin-holdings principal uint)

;; Aquarist accounts
(define-map aquarist-accounts
  principal
  {
    display-name: (string-ascii 24),
    tank-category: (string-ascii 12), ;; "freshwater", "saltwater", "reef", "coldwater"
    fish-collection: uint,
    maintenance-entries: uint,
    advice-given: uint,
    aquarist-rank: uint, ;; 1-5
    registration-block: uint
  }
)

;; Fish catalog
(define-map fish-catalog
  uint
  {
    fish-name: (string-ascii 32),
    scientific-name: (string-ascii 24),
    fish-category: (string-ascii 12), ;; "tropical", "goldfish", "betta", "cichlid", "tetra"
    maintenance-level: uint, ;; 1-5
    keeper: principal,
    days-in-tank: uint,
    last-fed: uint,
    thriving: bool
  }
)

;; Maintenance records
(define-map maintenance-records
  uint
  {
    fish-id: uint,
    aquarist: principal,
    task-type: (string-ascii 12), ;; "feeding", "cleaning", "testing", "treatment"
    description: (string-ascii 64),
    task-timestamp: uint
  }
)

;; Aquarium advice
(define-map aquarium-advice
  { fish-id: uint, advisor: principal }
  {
    advice-content: (string-ascii 128),
    advice-topic: (string-ascii 12), ;; "feeding", "temperature", "filtration", "diseases"
    upvotes: uint,
    posted-at: uint
  }
)

;; Aquarist achievements
(define-map aquarist-achievements
  { aquarist: principal, achievement-name: (string-ascii 12) }
  {
    unlocked-at: uint,
    fish-total: uint
  }
)

;; Helper function to retrieve or initialize account
(define-private (fetch-or-init-account (aquarist principal))
  (match (map-get? aquarist-accounts aquarist)
    account account
    {
      display-name: "",
      tank-category: "freshwater",
      fish-collection: u0,
      maintenance-entries: u0,
      advice-given: u0,
      aquarist-rank: u1,
      registration-block: stacks-block-height
    }
  )
)

;; Token interface functions
(define-read-only (get-name)
  (ok coin-name)
)

(define-read-only (get-symbol)
  (ok coin-symbol)
)

(define-read-only (get-decimals)
  (ok coin-decimals)
)

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? coin-holdings account)))
)

(define-private (create-tokens (beneficiary principal) (quantity uint))
  (let (
    (existing-balance (default-to u0 (map-get? coin-holdings beneficiary)))
    (updated-balance (+ existing-balance quantity))
    (updated-supply (+ (var-get circulating-supply) quantity))
  )
    (asserts! (<= updated-supply coin-ceiling) err-invalid-parameter)
    (map-set coin-holdings beneficiary updated-balance)
    (var-set circulating-supply updated-supply)
    (ok quantity)
  )
)

;; Register fish to catalog
(define-public (register-fish (fish-name (string-ascii 32)) (scientific-name (string-ascii 24)) (fish-category (string-ascii 12)) (maintenance-level uint) (days-in-tank uint))
  (let (
    (fish-id (var-get fish-counter))
    (account (fetch-or-init-account tx-sender))
  )
    (asserts! (> (len fish-name) u0) err-invalid-parameter)
    (asserts! (> (len scientific-name) u0) err-invalid-parameter)
    (asserts! (and (>= maintenance-level u1) (<= maintenance-level u5)) err-invalid-parameter)
    
    (map-set fish-catalog fish-id {
      fish-name: fish-name,
      scientific-name: scientific-name,
      fish-category: fish-category,
      maintenance-level: maintenance-level,
      keeper: tx-sender,
      days-in-tank: days-in-tank,
      last-fed: u0,
      thriving: true
    })
    
    ;; Update account
    (map-set aquarist-accounts tx-sender
      (merge account {fish-collection: (+ (get fish-collection account) u1)})
    )
    
    (var-set fish-counter (+ fish-id u1))
    (print {action: "fish-registered", fish-id: fish-id, keeper: tx-sender})
    (ok fish-id)
  )
)

;; Record maintenance task
(define-public (record-maintenance (fish-id uint) (task-type (string-ascii 12)) (description (string-ascii 64)))
  (let (
    (entry-id (var-get entry-counter))
    (fish (unwrap! (map-get? fish-catalog fish-id) err-resource-missing))
    (account (fetch-or-init-account tx-sender))
  )
    (asserts! (is-eq tx-sender (get keeper fish)) err-permission-denied)
    (asserts! (> (len task-type) u0) err-invalid-parameter)
    
    (map-set maintenance-records entry-id {
      fish-id: fish-id,
      aquarist: tx-sender,
      task-type: task-type,
      description: description,
      task-timestamp: stacks-block-height
    })
    
    ;; Update fish if feeding
    (if (is-eq task-type "feeding")
      (map-set fish-catalog fish-id
        (merge fish {last-fed: stacks-block-height})
      )
      true
    )
    
    ;; Update account
    (map-set aquarist-accounts tx-sender
      (merge account {
        maintenance-entries: (+ (get maintenance-entries account) u1),
        aquarist-rank: (+ (get aquarist-rank account) (/ (get maintenance-level fish) u10))
      })
    )
    
    ;; Distribute maintenance tokens
    (try! (create-tokens tx-sender incentive-maintenance))
    
    (var-set entry-counter (+ entry-id u1))
    (print {action: "maintenance-recorded", entry-id: entry-id, fish-id: fish-id})
    (ok entry-id)
  )
)

;; Post aquarium advice
(define-public (post-advice (fish-id uint) (advice-content (string-ascii 128)) (advice-topic (string-ascii 12)))
  (let (
    (fish (unwrap! (map-get? fish-catalog fish-id) err-resource-missing))
    (account (fetch-or-init-account tx-sender))
  )
    (asserts! (> (len advice-content) u0) err-invalid-parameter)
    (asserts! (is-none (map-get? aquarium-advice {fish-id: fish-id, advisor: tx-sender})) err-duplicate-entry)
    
    (map-set aquarium-advice {fish-id: fish-id, advisor: tx-sender} {
      advice-content: advice-content,
      advice-topic: advice-topic,
      upvotes: u0,
      posted-at: stacks-block-height
    })
    
    ;; Update account
    (map-set aquarist-accounts tx-sender
      (merge account {advice-given: (+ (get advice-given account) u1)})
    )
    
    ;; Distribute advice tokens
    (try! (create-tokens tx-sender incentive-advice))
    
    (print {action: "advice-posted", fish-id: fish-id, advisor: tx-sender})
    (ok true)
  )
)

;; Update fish health status
(define-public (update-fish-status (fish-id uint) (thriving bool))
  (let (
    (fish (unwrap! (map-get? fish-catalog fish-id) err-resource-missing))
  )
    (asserts! (is-eq tx-sender (get keeper fish)) err-permission-denied)
    
    (map-set fish-catalog fish-id (merge fish {thriving: thriving}))
    
    (print {action: "fish-status-updated", fish-id: fish-id, thriving: thriving})
    (ok true)
  )
)

;; Unlock achievement
(define-public (unlock-achievement (achievement-name (string-ascii 12)))
  (let (
    (account (fetch-or-init-account tx-sender))
  )
    (asserts! (is-none (map-get? aquarist-achievements {aquarist: tx-sender, achievement-name: achievement-name})) err-duplicate-entry)
    
    ;; Validate achievement criteria
    (let (
      (criteria-met
        (if (is-eq achievement-name "keeper-pro-15") (>= (get maintenance-entries account) u15)
        (if (is-eq achievement-name "collector-5") (>= (get fish-collection account) u5)
        false)))
    )
      (asserts! criteria-met err-permission-denied)
      
      ;; Register achievement
      (map-set aquarist-achievements {aquarist: tx-sender, achievement-name: achievement-name} {
        unlocked-at: stacks-block-height,
        fish-total: (get fish-collection account)
      })
      
      ;; Distribute achievement tokens
      (try! (create-tokens tx-sender incentive-achievement))
      
      (print {action: "achievement-unlocked", aquarist: tx-sender, achievement-name: achievement-name})
      (ok true)
    )
  )
)

;; Update display name
(define-public (update-display-name (new-name (string-ascii 24)))
  (let (
    (account (fetch-or-init-account tx-sender))
  )
    (asserts! (> (len new-name) u0) err-invalid-parameter)
    (map-set aquarist-accounts tx-sender (merge account {display-name: new-name}))
    (print {action: "name-updated", aquarist: tx-sender})
    (ok true)
  )
)

;; Query functions
(define-read-only (get-aquarist-account (aquarist principal))
  (map-get? aquarist-accounts aquarist)
)

(define-read-only (get-fish (fish-id uint))
  (map-get? fish-catalog fish-id)
)

(define-read-only (get-maintenance-record (entry-id uint))
  (map-get? maintenance-records entry-id)
)

(define-read-only (get-aquarium-advice (fish-id uint) (advisor principal))
  (map-get? aquarium-advice {fish-id: fish-id, advisor: advisor})
)

(define-read-only (get-achievement (aquarist principal) (achievement-name (string-ascii 12)))
  (map-get? aquarist-achievements {aquarist: aquarist, achievement-name: achievement-name})
)