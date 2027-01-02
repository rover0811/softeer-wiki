-- W1M3 SQL로 비즈니스 데이터를 탐색하고 검증하기
USE sakila;

-- [D-1] 8개 테이블 행 수
SELECT 'customer' AS tbl, COUNT(*) AS cnt FROM customer
UNION ALL SELECT 'rental', COUNT(*) FROM rental
UNION ALL SELECT 'payment', COUNT(*) FROM payment
UNION ALL SELECT 'inventory', COUNT(*) FROM inventory
UNION ALL SELECT 'film', COUNT(*) FROM film
UNION ALL SELECT 'film_category', COUNT(*) FROM film_category
UNION ALL SELECT 'category', COUNT(*) FROM category
UNION ALL SELECT 'store', COUNT(*) FROM store;

-- [D-2] 읽기 전용 사용자로 쓰기 시도 (ERROR 1142 확인 후 주석 처리)
-- INSERT INTO category (name) VALUES ('test');
-- DELETE FROM category WHERE category_id = 1;

-- [G-1] 연결 컬럼과 날짜 컬럼의 NULL 개수
SELECT 'rental.return_date' AS col, COUNT(*) AS null_cnt FROM rental WHERE return_date IS NULL
UNION ALL SELECT 'payment.rental_id', COUNT(*) FROM payment WHERE rental_id IS NULL
UNION ALL SELECT 'film.original_language_id', COUNT(*) FROM film WHERE original_language_id IS NULL
UNION ALL SELECT 'customer.address_id', COUNT(*) FROM customer WHERE address_id IS NULL
UNION ALL SELECT 'rental.staff_id', COUNT(*) FROM rental WHERE staff_id IS NULL;

-- [G-2] 한 영화가 여러 카테고리에 속하는지 (film_category 그레인 확인)
SELECT MAX(cnt) AS max_categories_per_film
FROM (SELECT film_id, COUNT(*) AS cnt FROM film_category GROUP BY film_id) t;

-- [G-3] 대여 한 건에 결제가 여러 건인지 (rental : payment 확인)
SELECT MAX(cnt) AS max_payments_per_rental
FROM (SELECT rental_id, COUNT(*) AS cnt FROM payment WHERE rental_id IS NOT NULL GROUP BY rental_id) t;

-- [0-1] 활성 고객을 성, 이름 순으로
SELECT customer_id, last_name, first_name
FROM customer
WHERE active = 1
ORDER BY last_name, first_name;

-- [0-2] 대여료 4 이상 영화
SELECT title, rating FROM film WHERE rental_rate >= 4;

-- [0-3] 등급별 영화 수와 평균 대여료
SELECT rating, COUNT(*) AS film_cnt, ROUND(AVG(rental_rate), 2) AS avg_rate
FROM film
GROUP BY rating;

-- [0-4] 고객 이름, 이메일, 소속 매장
SELECT c.first_name, c.last_name, c.email, s.store_id
FROM customer c
JOIN store s ON s.store_id = c.store_id;

-- [0-5] 평균보다 대여료가 높은 영화
SELECT title, rental_rate
FROM film
WHERE rental_rate > (SELECT AVG(rental_rate) FROM film);

-- [1-1] 카테고리별 대여 건수와 총 매출
-- 질문: 어떤 장르가 가장 많이 대여되고 매출이 큰가
-- 테이블: category, film_category, inventory, rental, payment
SELECT cat.name AS category,
       COUNT(DISTINCT r.rental_id) AS rental_cnt,
       SUM(p.amount) AS revenue
FROM category cat
JOIN film_category fc ON fc.category_id = cat.category_id
JOIN inventory i ON i.film_id = fc.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY cat.category_id, cat.name
ORDER BY revenue DESC;

-- [1-2] 한 번도 대여하지 않은 고객
-- 질문: 가입만 하고 이용하지 않은 고객은 누구인가
-- 테이블: customer, rental
SELECT c.customer_id, c.first_name, c.last_name, c.email
FROM customer c
LEFT JOIN rental r ON r.customer_id = c.customer_id
WHERE r.rental_id IS NULL;

-- [1-2 확인] 0건이 데이터 때문인지 확인: 대여가 있는 고객 수와 전체 고객 수 비교
SELECT (SELECT COUNT(*) FROM customer) AS customers,
       (SELECT COUNT(DISTINCT customer_id) FROM rental) AS customers_with_rental;

-- [1-3] 대여 30회 이상 고객의 대여 횟수와 총 결제액
-- 질문: 단골 고객은 누구이고 얼마나 결제했는가
-- 테이블: customer, rental, payment (결제는 고객별로 먼저 집계해 대여 행과 곱해지지 않게 함)
WITH p AS (SELECT customer_id, SUM(amount) AS paid FROM payment GROUP BY customer_id)
SELECT c.customer_id, c.first_name, c.last_name, COUNT(r.rental_id) AS rental_cnt, p.paid
FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
JOIN p ON p.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, p.paid
HAVING COUNT(r.rental_id) >= 30
ORDER BY rental_cnt DESC;

-- [1-4] 매장별 활성 고객 수, 대여 건수, 총 매출 (대여한 재고가 있는 매장 기준)
-- 질문: 실제 거래가 일어난 매장별로 이용 고객과 실적이 어떤가
-- 테이블: rental, inventory, customer, payment
SELECT i.store_id,
       COUNT(DISTINCT CASE WHEN c.active = 1 THEN r.customer_id END) AS active_customers,
       COUNT(DISTINCT r.rental_id) AS rentals,
       SUM(p.amount) AS revenue
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN customer c ON c.customer_id = r.customer_id
LEFT JOIN payment p ON p.rental_id = r.rental_id
GROUP BY i.store_id;

-- [1-4 비교] DISTINCT 없이 고객 수를 센 결과
SELECT i.store_id,
       COUNT(CASE WHEN c.active = 1 THEN r.customer_id END) AS active_customers_no_distinct
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN customer c ON c.customer_id = r.customer_id
GROUP BY i.store_id;

-- [1-4 비교] 고객 소속 매장 기준
SELECT c.store_id,
       COUNT(DISTINCT CASE WHEN c.active = 1 THEN c.customer_id END) AS active_customers,
       COUNT(DISTINCT r.rental_id) AS rentals,
       SUM(p.amount) AS revenue
FROM customer c
LEFT JOIN rental r ON r.customer_id = c.customer_id
LEFT JOIN payment p ON p.rental_id = r.rental_id
GROUP BY c.store_id;

-- [1-4 비교] 고객 소속 매장과 재고 매장이 다른 대여 건수
SELECT COUNT(*) AS rentals_at_other_store
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN inventory i ON i.inventory_id = r.inventory_id
WHERE c.store_id <> i.store_id;

-- [2-1] 고객 평균보다 큰 결제
-- 테이블: payment (CTE로 고객별 평균을 한 번만 계산)
WITH avg_pay AS (SELECT customer_id, AVG(amount) AS avg_amount FROM payment GROUP BY customer_id)
SELECT p.customer_id, p.payment_id, p.payment_date, p.amount, ROUND(a.avg_amount, 2) AS avg_amount
FROM payment p
JOIN avg_pay a ON a.customer_id = p.customer_id
WHERE p.amount > a.avg_amount
ORDER BY p.customer_id, p.payment_date;

-- [2-2] VIP, NORMAL, LIGHT 등급별 고객 수와 총 매출
WITH total AS (SELECT customer_id, SUM(amount) AS paid FROM payment GROUP BY customer_id),
     tier AS (SELECT customer_id, paid,
                     CASE WHEN paid >= 150 THEN 'VIP' WHEN paid >= 75 THEN 'NORMAL' ELSE 'LIGHT' END AS grade
              FROM total)
SELECT grade, COUNT(*) AS customers, SUM(paid) AS revenue
FROM tier
GROUP BY grade
ORDER BY revenue DESC;

-- [2-3] 월별 매출과 전월 대비 증감 (결제가 있는 달만)
WITH monthly AS (
  SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym, SUM(amount) AS revenue
  FROM payment GROUP BY ym)
SELECT ym, revenue,
       LAG(revenue) OVER (ORDER BY ym) AS prev_revenue,
       revenue - LAG(revenue) OVER (ORDER BY ym) AS diff
FROM monthly
ORDER BY ym;

-- [2-3 보정] 빈 달을 채운 달력 기준 (LAG가 진짜 전월을 가리키도록)
WITH RECURSIVE cal AS (
  SELECT DATE_FORMAT(MIN(payment_date), '%Y-%m-01') AS m, DATE_FORMAT(MAX(payment_date), '%Y-%m-01') AS last_m FROM payment
  UNION ALL
  SELECT DATE_FORMAT(DATE_ADD(m, INTERVAL 1 MONTH), '%Y-%m-01'), last_m FROM cal WHERE m < last_m),
monthly AS (
  SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym, SUM(amount) AS revenue
  FROM payment GROUP BY ym)
SELECT DATE_FORMAT(c.m, '%Y-%m') AS ym,
       COALESCE(mo.revenue, 0) AS revenue,
       LAG(COALESCE(mo.revenue, 0)) OVER (ORDER BY c.m) AS prev_revenue,
       COALESCE(mo.revenue, 0) - LAG(COALESCE(mo.revenue, 0)) OVER (ORDER BY c.m) AS diff
FROM cal c
LEFT JOIN monthly mo ON mo.ym = DATE_FORMAT(c.m, '%Y-%m')
ORDER BY c.m;

-- [3-1] 검증: 카테고리별 매출 합 = 전체 매출
WITH by_cat AS (
  SELECT cat.category_id, SUM(p.amount) AS revenue
  FROM category cat
  JOIN film_category fc ON fc.category_id = cat.category_id
  JOIN inventory i ON i.film_id = fc.film_id
  JOIN rental r ON r.inventory_id = i.inventory_id
  JOIN payment p ON p.rental_id = r.rental_id
  GROUP BY cat.category_id)
SELECT (SELECT SUM(revenue) FROM by_cat) AS sum_of_categories,
       (SELECT SUM(amount) FROM payment) AS total_revenue,
       (SELECT SUM(amount) FROM payment WHERE rental_id IS NULL) AS revenue_without_rental;

-- [3-1 보조] 다중 JOIN에서 결제 한 건이 여러 번 집계되지 않았는지
SELECT COUNT(*) AS joined_rows, COUNT(DISTINCT p.payment_id) AS distinct_payments
FROM category cat
JOIN film_category fc ON fc.category_id = cat.category_id
JOIN inventory i ON i.film_id = fc.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
JOIN payment p ON p.rental_id = r.rental_id;

-- [3-2] 검증: 이상 데이터 (미반납, 0원 결제, 큰 금액, 재고와 직원 매장 불일치)
SELECT 'unreturned rentals' AS check_item, COUNT(*) AS cnt FROM rental WHERE return_date IS NULL
UNION ALL SELECT 'zero payments', COUNT(*) FROM payment WHERE amount = 0
UNION ALL SELECT 'payments >= 10', COUNT(*) FROM payment WHERE amount >= 10
UNION ALL SELECT 'rental with no payment', COUNT(*) FROM rental r WHERE NOT EXISTS (SELECT 1 FROM payment p WHERE p.rental_id = r.rental_id)
UNION ALL SELECT 'inventory store <> staff store', COUNT(*)
  FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id JOIN staff s ON s.staff_id = r.staff_id
  WHERE i.store_id <> s.store_id;

-- [3-2 보조] 미반납 대여와 0원 결제가 같은 대여인지
SELECT COUNT(*) AS unreturned_and_zero
FROM rental r JOIN payment p ON p.rental_id = r.rental_id
WHERE r.return_date IS NULL AND p.amount = 0;

-- [3-2 보조] 같은 시각에 대여가 몰린 시각과 그중 미반납 건수
SELECT rental_date, COUNT(*) AS rentals, SUM(return_date IS NULL) AS unreturned
FROM rental
GROUP BY rental_date
HAVING COUNT(*) > 3;

-- [3-2 보조] 2006-02 결제와 0원 결제가 모두 그 시각의 대여에서 나왔는지
SELECT COUNT(*) AS payments_2006_02,
       SUM(r.rental_date = '2006-02-14 15:16:03') AS from_batch,
       SUM(p.amount = 0) AS zero_payments,
       SUM(p.amount = 0 AND r.rental_date = '2006-02-14 15:16:03') AS zero_from_batch
FROM payment p
JOIN rental r ON r.rental_id = p.rental_id
WHERE p.payment_date >= '2006-02-01' AND p.payment_date < '2006-03-01';

-- [B-1] 카테고리별 매출 상위 3개 영화
WITH film_rev AS (
  SELECT cat.name AS category, f.title, SUM(p.amount) AS revenue
  FROM category cat
  JOIN film_category fc ON fc.category_id = cat.category_id
  JOIN film f ON f.film_id = fc.film_id
  JOIN inventory i ON i.film_id = f.film_id
  JOIN rental r ON r.inventory_id = i.inventory_id
  JOIN payment p ON p.rental_id = r.rental_id
  GROUP BY cat.name, f.film_id, f.title),
ranked AS (SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM film_rev)
SELECT category, title, revenue, rnk FROM ranked WHERE rnk <= 3 ORDER BY category, rnk;

-- [B-1 확인] 상위 3위 안에 동점이 있는지 (0행이면 동점 없음)
WITH film_rev AS (
  SELECT fc.category_id, f.film_id, SUM(p.amount) AS revenue
  FROM film_category fc JOIN film f ON f.film_id = fc.film_id
  JOIN inventory i ON i.film_id = f.film_id JOIN rental r ON r.inventory_id = i.inventory_id
  JOIN payment p ON p.rental_id = r.rental_id
  GROUP BY fc.category_id, f.film_id),
ranked AS (SELECT *, DENSE_RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC) AS rnk FROM film_rev)
SELECT category_id, rnk, COUNT(*) AS films FROM ranked WHERE rnk <= 3 GROUP BY category_id, rnk HAVING COUNT(*) > 1;

-- [B-1 서브쿼리] 같은 순위를 상관 서브쿼리로 계산
SELECT cat.name AS category, f.title, fr.revenue,
       (SELECT COUNT(DISTINCT fr2.revenue) FROM
          (SELECT fc2.category_id, SUM(p2.amount) AS revenue
           FROM film_category fc2 JOIN inventory i2 ON i2.film_id = fc2.film_id
           JOIN rental r2 ON r2.inventory_id = i2.inventory_id JOIN payment p2 ON p2.rental_id = r2.rental_id
           GROUP BY fc2.category_id, fc2.film_id) fr2
        WHERE fr2.category_id = fr.category_id AND fr2.revenue > fr.revenue) + 1 AS rnk
FROM (SELECT fc.category_id, fc.film_id, SUM(p.amount) AS revenue
      FROM film_category fc JOIN inventory i ON i.film_id = fc.film_id
      JOIN rental r ON r.inventory_id = i.inventory_id JOIN payment p ON p.rental_id = r.rental_id
      GROUP BY fc.category_id, fc.film_id) fr
JOIN category cat ON cat.category_id = fr.category_id
JOIN film f ON f.film_id = fr.film_id
HAVING rnk <= 3
ORDER BY category, rnk;

-- [B-2] 월별, 매장별 고객 월간 결제액 상위 5명
-- 그레인: 월 x 매장(고객 소속 매장) x 고객
WITH monthly AS (
  SELECT DATE_FORMAT(p.payment_date, '%Y-%m') AS ym, c.store_id, p.customer_id, SUM(p.amount) AS paid
  FROM payment p JOIN customer c ON c.customer_id = p.customer_id
  GROUP BY ym, c.store_id, p.customer_id),
ranked AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY ym, store_id ORDER BY paid DESC, customer_id) AS rn FROM monthly)
SELECT ym, store_id, customer_id, paid, rn FROM ranked WHERE rn <= 5 ORDER BY ym, store_id, rn;

-- [B-3] 고객별 가장 최근 대여 1건
WITH x AS (SELECT r.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY rental_date DESC, rental_id DESC) AS rn FROM rental r)
SELECT customer_id, rental_id, rental_date FROM x WHERE rn = 1;

-- [B-4] 고객별 월 결제액과 누적 결제액
WITH monthly AS (
  SELECT customer_id, DATE_FORMAT(payment_date, '%Y-%m') AS ym, SUM(amount) AS paid
  FROM payment GROUP BY customer_id, ym)
SELECT customer_id, ym, paid,
       SUM(paid) OVER (PARTITION BY customer_id ORDER BY ym ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_paid
FROM monthly ORDER BY customer_id, ym;

-- [B-5] 다중 JOIN 쿼리 실행 계획 (1-1)
EXPLAIN
SELECT cat.name, COUNT(DISTINCT r.rental_id), SUM(p.amount)
FROM category cat
JOIN film_category fc ON fc.category_id = cat.category_id
JOIN inventory i ON i.film_id = fc.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY cat.category_id, cat.name;
