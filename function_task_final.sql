-- Table 1: Online Customers (8 Columns)
CREATE TABLE online_customers (
    customer_id SERIAL PRIMARY KEY,     -- Col 1
    first_name VARCHAR(50) NOT NULL,    -- Col 2
    last_name VARCHAR(50) NOT NULL,     -- Col 3
    login_email VARCHAR(100) UNIQUE,    -- Col 4 
    phone_number  varchar(15),           -- Col 5
    billing_address TEXT,               -- Col 6
    registration_date DATE,             -- Col 7
    is_verified BOOLEAN DEFAULT FALSE   -- Col 8
);
drop table online_customers


CREATE OR REPLACE FUNCTION register_online_customer(
    p_first_name VARCHAR, 
    p_last_name VARCHAR, 
    p_email VARCHAR, 
    p_phone varchar, 
    p_address TEXT, 
    p_reg_date DATE,
	p_is_verified BOOLEAN DEFAULT FALSE
) 
RETURNS TEXT AS $$
BEGIN
    -- Condition 1: Check First Name
    IF p_first_name IS NULL OR p_first_name = ' ' THEN
        RETURN 'Error: First Name cannot be empty.';
    END IF;
    -- Condition 2: Check Last Name
    IF p_last_name IS NULL OR p_last_name = '' THEN
        RETURN 'Error: Last Name cannot be empty.';
    END IF;
    -- Condition 3: Check Email Uniqueness
    IF EXISTS (SELECT 1 FROM online_customers WHERE login_email = p_email) THEN
        RETURN 'Error: This email is already registered.';
    END IF;
    -- Condition 4: Strict Email Syntax Check (name@name.com)
    IF p_email !~ '^[A-Za-z0-9]+@[A-Za-z0-9]+\.com$' THEN
        RETURN 'Error: Email syntax is invalid. Must strictly follow: name@domain.com.';
    END IF;
    -- Condition 5: Phone Number Length Check (exactly 10 digits)
    IF p_phone IS NULL OR LENGTH(p_phone) != 10 THEN
        RETURN 'Error: Phone number must be exactly 10 digits.';
    END IF;
    -- Condition 6: Address Check
    IF p_address IS NULL OR LENGTH(p_address) < 10 THEN
        RETURN 'Error: Full billing address required.';
    END IF;
    -- Condition 7: Registration Date (Not in future)
    IF p_reg_date > CURRENT_DATE THEN
        RETURN 'Error: Registration date cannot be in the future.';
    END IF;
    -- Condition 8: First Name Length (> 2 characters)
    IF LENGTH(p_first_name) < 3 THEN
        RETURN 'Error: First name must contain at least 3 characters.';
    END IF;
    -- Condition 9: Last Name Length (> 2 characters)
    IF LENGTH(p_last_name) < 3 THEN
        RETURN 'Error: Last name must contain at least 3 characters.';
    END IF;
    -- Condition 10: Phone Number Prefix (Starts with 7, 8, or 9)
    IF p_phone !~ '^(7|8|9)[0-9]{9}$' THEN
        RETURN 'Error : Invalid phone number prefix.';
    END IF;

    INSERT INTO online_customers (first_name, last_name, login_email, phone_number, billing_address, registration_date, is_verified)
    VALUES (p_first_name, p_last_name, p_email, p_phone, p_address, p_reg_date,p_is_verified );

    RETURN 'Success: Customer registered successfully.';
END;
$$ LANGUAGE plpgsql;

drop function register_online_customer

select * from online_customers
-- Fails Condition 4/10 (Email Syntax: uses .org instead of .com)
SELECT register_online_customer('Ravi', 'Kumar', 'ravi@test.org', '8888888888', 'kapil nagar,nari road', CURRENT_DATE,'true');
SELECT register_online_customer('Ravi', 'Kumar', 'ravi@test.com', '8888888888', 'kapil nagar,nari road', CURRENT_DATE,'true');


- 1. Test Customer Insertion (Valid)
SELECT register_online_customer('Jaya', 'Singh', 'mujhe@maro.com', '9876543210', '101 Main Street, Mumbai', CURRENT_DATE,'false');
SELECT register_online_customer('Jama', 'Singh', 'mujhe@maro.com', '7776543245', '101 Main Street,nagpur', CURRENT_DATE,'true');
SELECT register_online_customer('Jama', 'Singh', 'jaya@bhen.com', '5555543245', '101 Main Street,nagpur', CURRENT_DATE,'true');

select * from online_customers



-- Table 2: Retail Inventory 
CREATE TABLE retail_inventory (
    item_id SERIAL PRIMARY KEY,         -- Col 1
    item_name VARCHAR(100) UNIQUE,      -- Col 2
    category VARCHAR(50),               -- Col 3
    supplier_contact VARCHAR(50),       -- Col 4 
    unit_cost NUMERIC(8, 2),            -- Col 5
    selling_price NUMERIC(8, 2),        -- Col 6
    current_stock INT,                  -- Col 7
    last_restock_date DATE              -- Col 8
);


CREATE OR REPLACE FUNCTION add_retail_item(
    p_name VARCHAR, 
    p_category VARCHAR, 
    p_supplier_contact VARCHAR, 
    p_cost NUMERIC, 
    p_price NUMERIC, 
    p_stock INT, 
    p_restock_date DATE
) 
RETURNS TEXT AS $$
BEGIN
    -- Condition 1: Check Item Name
    IF p_name IS NULL OR p_name = '' THEN
        RETURN 'Error 1/10: Item Name cannot be empty.';
    END IF;
    
    -- Condition 2: Check Item Name Uniqueness
    IF EXISTS (SELECT 1 FROM retail_inventory WHERE item_name = p_name) THEN
        RETURN 'Error 2/10: This item name already exists.';
    END IF;

    -- Condition 3: Check Supplier Contact 
    IF p_supplier_contact IS NULL OR LENGTH(p_supplier_contact) < 5 THEN
        RETURN 'Error 3/10: Supplier contact information is too short.';
    END IF;

    -- Condition 4: Check Unit Cost
    IF p_cost <= 0.01 THEN
        RETURN 'Error 4/10: Unit cost must be positive.';
    END IF;

    -- Condition 5: Check Selling Price vs Cost (Must be profitable)
    IF p_price <= p_cost THEN
        RETURN 'Error 5/10: Selling price must be higher than unit cost.';
    END IF;

    -- Condition 6: Check Markup Limit (Selling price max 300% of cost)
    IF p_price > (p_cost * 3.0) THEN
        RETURN 'Error 6/10: Selling price markup exceeds the 300% limit.';
    END IF;

    -- Condition 7: Check Current Stock (Must be positive on initial entry)
    IF p_stock <= 0 THEN
        RETURN 'Error 7/10: Initial stock count must be greater than zero.';
    END IF;

    -- Condition 8: Check Restock Date (Not in future)
    IF p_restock_date > CURRENT_DATE THEN
        RETURN 'Error 8/10: Restock date cannot be in the future.';
    END IF;
    
    -- Condition 9: Check Category (Specific allowed list)
    IF p_category NOT IN ('Food', 'Apparel', 'Electronics', 'Books') THEN
        RETURN 'Error 9/10: Invalid category. Use Food, Apparel, Electronics, or Books.';
    END IF;

    -- Condition 10: Supplier Contact Format Check (Must contain a hyphen as a separator)
    IF p_supplier_contact NOT LIKE '%-%' THEN
        RETURN 'Error 10/10: Supplier contact must follow the format (e.g., "SUP-101").';
    END IF;

    -- Insert data if all 10 checks pass
    INSERT INTO retail_inventory (item_name, category, supplier_contact, unit_cost, selling_price, current_stock, last_restock_date)
    VALUES (p_name, p_category, p_supplier_contact, p_cost, p_price, p_stock, p_restock_date);

    RETURN 'Success: Retail item added to inventory.';
END;
$$ LANGUAGE plpgsql;

select * from retail_inventory

- 2. Test Inventory Insertion (Valid & Invalid)
-- Success: Electronics Item
SELECT add_retail_item('Laptop XYZ', 'Electronics', 'SUP-TECH-1', 500.00, 750.00, 10, '2025-11-15');

SELECT add_retail_item('mobile XYZ', 'Electronics', 'SUP-TECH-2', 200.00, 400.00, 30, '2025-11-15');

SELECT add_retail_item('pizza XYZ', 'Food', 'SUP-Food-2', 100.00, 200.00, 20, '2025-11-15');
SELECT add_retail_item('burger XYZ', 'Food', 'SUP-Food-2', 100.00, 200.00, 40, '2025-11-15');



-- Fails Condition 10/10 (Supplier Contact format check)
SELECT add_retail_item('Monitor ABC', 'Electronics', 'TECHSUP', 200.00, 300.00, 20, CURRENT_DATE); 






-- Calculate the total stock count and the average selling price for each 'category'.
SELECT
    category,
    SUM(current_stock) AS total_stock_in_category,
    AVG(selling_price) AS avg_price_in_category,
    COUNT(*) AS number_of_unique_items
FROM
    retail_inventory
GROUP BY
    category
ORDER BY
    SUM(current_stock) DESC;

---
select * from retail_inventory
-- Find categories where the average unit cost is greater than $250.00.
SELECT
    category,
    AVG(unit_cost) AS avg_cost
FROM
    retail_inventory
GROUP BY
    category
HAVING
    AVG(unit_cost) > 250.00
ORDER BY
    avg_cost DESC;

