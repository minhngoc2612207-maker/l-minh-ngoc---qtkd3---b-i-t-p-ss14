create database socxinhxinh;
use socxinhxinh;
-- BÀI 1
-- Kết hợp Tổng Tiền Cấp Giao Dịch và Tổng Tiền Cấp Khách Hàng
SELECT payment_id,
	   customer_id,
       amount,
       payment_date,
    SUM(amount) OVER (PARTITION BY customer_id) AS customer_lifetime_total
FROM payment
ORDER BY customer_id, payment_date;
-- Truy vấn Riêng biệt cho Tổng hợp
SELECT customer_id,
    SUM(amount) AS total_amount_paid_by_group
FROM payment
GROUP BY customer_id
ORDER BY customer_id;

-- BÀI 2 
SELECT payment_id,
       customer_id,
       amount,
       payment_date,
-- 1. Tính doanh thu trung bình của từng khách hàng
    AVG(amount) OVER (PARTITION BY customer_id) AS average_customer_amount,
    
-- 2. Phân loại giao dịch so với mức trung bình
    CASE
    WHEN amount > AVG(amount) OVER (PARTITION BY customer_id) THEN 'Trên trung bình'
        ELSE 'Dưới trung bình'
    END AS amount_classification
FROM payment
ORDER BY customer_id, payment_date;

-- BÀI 3
WITH RankedFilms AS (
    SELECT title,
	       rating,
           length,
	-- Sắp xếp phim theo độ dài (length) tăng dần trong mỗi nhóm rating
        ROW_NUMBER() OVER (
            PARTITION BY rating 
            ORDER BY length ASC
        ) AS length_rank_asc,
        -- Sắp xếp phim theo độ dài (length) giảm dần trong mỗi nhóm rating
        -- để xác định phim dài nhất (hạng 1) và dài thứ cấp (hạng 2)
        RANK() OVER (
            PARTITION BY rating 
            ORDER BY length DESC
        ) AS length_rank_desc
    FROM film
)
SELECT title,
       rating,
       length
FROM RankedFilms
-- Chọn những bộ phim có thứ hạng giảm dần (length DESC) bằng 2,
-- tức là bộ phim dài thứ cấp (dài thứ hai) trong nhóm rating đó.
WHERE length_rank_desc = 2
ORDER BY rating;

-- BÀI 4 
SELECT rental_id,
	   customer_id,
       rental_date AS current_rental_date,
    
-- 1. Hiển thị ngày thuê trước đó bằng LAG()
    LAG(rental_date, 1) OVER (
        PARTITION BY customer_id
        ORDER BY rental_date
    ) AS previous_rental_date,
    
-- 2. Tính số ngày chênh lệch
    DATEDIFF(
        rental_date,
        LAG(rental_date, 1) OVER (
            PARTITION BY customer_id
            ORDER BY rental_date
        )
    ) AS days_difference
FROM rental
ORDER BY customer_id, rental_date;

-- BÀI 5
SELECT payment_id,
       customer_id,
       amount,
       payment_date,
-- 1. Lấy ngày thanh toán (bỏ phần giờ/phút/giây)
    DATE(payment_date) AS payment_day,
    
-- 2. Gán thứ hạng cho giao dịch trong ngày
    RANK() OVER (
        PARTITION BY DATE(payment_date)  -- Chia nhóm theo từng ngày
        ORDER BY amount DESC             -- Sắp xếp số lượng (amount) giảm dần
    ) AS daily_amount_rank
FROM payment
ORDER BY payment_day DESC, daily_amount_rank ASC;

-- BÀI 6 
SELECT payment_id,
       customer_id,
       amount,
       payment_date,
-- Tính tổng tiền tích lũy
    SUM(amount) OVER (
        PARTITION BY customer_id  -- Khởi tạo lại tổng cho mỗi khách hàng mới
        ORDER BY payment_date     -- Tổng hợp các giao dịch theo thứ tự thời gian
    ) AS cumulative_amount
FROM payment
ORDER BY customer_id, payment_date;

-- BÀI 7 
WITH CustomerTotals AS (
-- Bước 1: Tính tổng tiền thanh toán cho mỗi khách hàng
    SELECT customer_id,
        SUM(amount) AS total_paid
    FROM payment
    GROUP BY customer_id
)
-- Bước 2: Xếp hạng các khách hàng dựa trên tổng tiền
SELECT customer_id,
	total_paid,
-- Xếp hạng tổng tiền giảm dần. Khách hàng có tổng tiền cao nhất sẽ được hạng 1.
    RANK() OVER (
        ORDER BY total_paid DESC
    ) AS customer_rank
FROM CustomerTotals
ORDER BY customer_rank, total_paid DESC;


