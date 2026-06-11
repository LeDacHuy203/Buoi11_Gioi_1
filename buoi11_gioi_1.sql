CREATE DATABASE buoi11_gioi_1;

CREATE TABLE products
(
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    stock        INT,
    price        NUMERIC(10, 2)
);


CREATE TABLE orders
(
    order_id      SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    total_amount  NUMERIC(10, 2),
    created_at    TIMESTAMP DEFAULT NOW()
);


CREATE TABLE order_items
(
    order_item_id SERIAL PRIMARY KEY,
    order_id      INT REFERENCES orders (order_id),
    product_id    INT REFERENCES products (product_id),
    quantity      INT,
    subtotal      NUMERIC(10, 2)
);



INSERT INTO products(product_name, stock, price)
VALUES ('Laptop', 10, 1000),
       ('Mouse', 20, 20),
       ('Keyboard', 5, 50);



SELECT *
FROM products;
CREATE OR REPLACE PROCEDURE create_order(
    p_customer_name VARCHAR
)
    LANGUAGE plpgsql
AS
$$
DECLARE

    v_stock1   INT;
    v_stock2   INT;
    v_price1   NUMERIC(10, 2);
    v_price2   NUMERIC(10, 2);
    v_order_id INT;
    v_total    NUMERIC(10, 2);


BEGIN


    BEGIN


        -- kiểm tra sản phẩm 1

        SELECT stock, price
        INTO v_stock1, v_price1
        FROM products
        WHERE product_id = 1;


        IF NOT FOUND THEN
            RAISE EXCEPTION
                'Không tồn tại product 1';
        END IF;


        -- kiểm tra sản phẩm 2

        SELECT stock, price
        INTO v_stock2, v_price2
        FROM products
        WHERE product_id = 2;


        IF NOT FOUND THEN
            RAISE EXCEPTION
                'Không tồn tại product 2';
        END IF;


        -- kiểm tra tồn kho

        IF v_stock1 < 2 THEN
            RAISE EXCEPTION
                'Product 1 không đủ hàng';
        END IF;


        IF v_stock2 < 1 THEN
            RAISE EXCEPTION
                'Product 2 không đủ hàng';
        END IF;


        -- tạo order

        v_total :=
                v_price1 * 2 +
                v_price2 * 1;


        INSERT INTO orders(customer_name,
                           total_amount)
        VALUES (p_customer_name,
                v_total)
        RETURNING order_id INTO v_order_id;


        -- thêm sản phẩm 1

        INSERT INTO order_items(order_id,
                                product_id,
                                quantity,
                                subtotal)
        VALUES (v_order_id,
                1,
                2,
                v_price1 * 2);


        -- thêm sản phẩm 2

        INSERT INTO order_items(order_id,
                                product_id,
                                quantity,
                                subtotal)
        VALUES (v_order_id,
                2,
                1,
                v_price2);


        -- trừ kho

        UPDATE products
        SET stock = stock - 2
        WHERE product_id = 1;


        UPDATE products
        SET stock = stock - 1
        WHERE product_id = 2;





    EXCEPTION

        WHEN OTHERS THEN
            ROLLBACK;

            RAISE ;


    END;


END;
$$;

CALL create_order('Nguyen Van A');
DROP PROCEDURE create_order(p_customer_name varchar);
SELECT *
FROM products;

SELECT *
FROM orders;

SELECT *
FROM order_items;



UPDATE products
SET stock = 0
WHERE product_id = 2;

SELECT *
FROM products;



-- chạy lại đặt hàng

CALL create_order(
        'Nguyen Van A'
     );


SELECT *
FROM products;


SELECT *
FROM orders;


SELECT *
FROM order_items;
