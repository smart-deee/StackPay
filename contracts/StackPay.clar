;; ------------------------------------------------------------
;; Recurring Payments Protocol - Clarity v2
;; ------------------------------------------------------------

;; Features:
;; - Merchants create subscription plans (price + billing period in blocks).
;; - Users subscribe to a plan by merchant.
;; - Anyone can process payments once per billing cycle.
;; - Users may cancel anytime.
;; ------------------------------------------------------------

;; ---------- Errors ----------
(define-constant ERR-NOT-FOUND     (err u100))
(define-constant ERR-BAD-ARGS      (err u101))
(define-constant ERR-UNAUTHORIZED  (err u102))
(define-constant ERR-ALREADY       (err u103))
(define-constant ERR-NOT-DUE       (err u104))
(define-constant ERR-INSUFFICIENT  (err u105))
(define-constant ERR-NOT-ACTIVE    (err u106))

;; ---------- Storage ----------
(define-data-var next-plan-id uint u1)

;; Subscription plan (created by merchant)
(define-map plans
  { id: uint }
  {
    merchant: principal,
    price: uint,         ;; price per cycle in STX
    period: uint,        ;; billing cycle in blocks
    active: bool
  })

;; Active subscriptions (one user per plan)
(define-map subs
  { plan-id: uint, user: principal }
  {
    next-payment: uint,  ;; block height when next payment is due
    active: bool
  })

;; ---------- Helpers ----------
(define-read-only (now) burn-block-height)

;; ---------- Merchant: create plan ----------
(define-public (create-plan (price uint) (period uint))
  (begin
    (asserts! (> price u0) ERR-BAD-ARGS)
    (asserts! (> period u0) ERR-BAD-ARGS)

    (let ((id (var-get next-plan-id)))
      (map-set plans { id: id }
        { merchant: tx-sender, price: price, period: period, active: true })
      (var-set next-plan-id (+ id u1))
      (ok id))))

;; ---------- Merchant: deactivate plan ----------
(define-public (deactivate-plan (id uint))
  (match (map-get? plans { id: id }) p
    (begin
      (asserts! (is-eq (get merchant p) tx-sender) ERR-UNAUTHORIZED)
      (map-set plans { id: id } (merge p { active: false }))
      (ok true))
    ERR-NOT-FOUND))

;; ---------- User: subscribe to plan ----------
(define-public (subscribe (id uint))
  (match (map-get? plans { id: id }) p
    (begin
      (asserts! (get active p) ERR-NOT-ACTIVE)
      (let ((exists? (map-get? subs { plan-id: id, user: tx-sender })))
        (asserts! (is-none exists?) ERR-ALREADY))
      ;; set subscription record (first payment due immediately)
      (map-set subs { plan-id: id, user: tx-sender }
        { next-payment: (now), active: true })
      (ok true))
    ERR-NOT-FOUND))

;; ---------- User: cancel subscription ----------
(define-public (cancel (id uint))
  (match (map-get? subs { plan-id: id, user: tx-sender }) s
    (begin
      (asserts! (get active s) ERR-NOT-ACTIVE)
      (map-set subs { plan-id: id, user: tx-sender } (merge s { active: false }))
      (ok true))
    ERR-NOT-FOUND))

;; ---------- Process recurring payment (anyone can trigger) ----------
(define-public (process-payment (id uint) (user principal))
  (match (map-get? plans { id: id }) p
    (begin
      (match (map-get? subs { plan-id: id, user: user }) s
        (begin
          (asserts! (get active s) ERR-NOT-ACTIVE)
          (asserts! (<= (get next-payment s) (now)) ERR-NOT-DUE)
          ;; transfer subscription price from user to merchant
          (let ((amt (get price p)))
            (match (stx-transfer? amt user (get merchant p))
              success
              (begin
                ;; update next due height
                (map-set subs { plan-id: id, user: user }
                  (merge s { next-payment: (+ (now) (get period p)) }))
                (ok true))
              ;; insufficient balance -> cancel subscription
              failure
              (begin
                (map-set subs { plan-id: id, user: user } (merge s { active: false }))
                ERR-INSUFFICIENT))))
        ERR-NOT-FOUND))
    ERR-NOT-FOUND))

;; ---------- Views ----------
(define-read-only (get-plan (id uint))
  (match (map-get? plans { id: id }) p (ok p) ERR-NOT-FOUND))

(define-read-only (get-sub (id uint) (user principal))
  (match (map-get? subs { plan-id: id, user: user }) s (ok s) ERR-NOT-FOUND))
