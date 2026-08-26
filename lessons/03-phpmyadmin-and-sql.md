# ขั้นที่ 3: การสร้าง Database ผ่าน phpMyAdmin & คำสั่ง SQL พื้นฐาน
> **ระยะเวลาโดยประมาณ:** 45 นาที  
> **เป้าหมาย:** สร้างฐานข้อมูลจริงบน phpMyAdmin, กำหนด Charset/Collation ที่ถูกต้อง, นำเข้าสคริปต์ SQL, ใช้เครื่องมือ Designer และฝึกฝนคำสั่ง SQL สำคัญ (INSERT, SELECT, UPDATE, DELETE, JOIN)

---

## 1. การสร้างฐานข้อมูล (Database Creation) บน phpMyAdmin

1. เปิด Browser แล้วไปที่ `http://localhost/phpmyadmin`
2. คลิกเมนู **New** (หรือ "ฐานข้อมูล / Databases") ทางแถบเมนูด้านซ้าย
3. กำหนดชื่อฐานข้อมูล: `inventory_db`
4. **การเลือก Collation (การจัดเรียงและการเข้ารหัสตัวอักษร):**
   - เลือกเป็น: `utf8mb4_unicode_ci`

> [!IMPORTANT]
> **ทำไมต้องเป็น `utf8mb4` แทนที่จะเป็น `utf8` ธรรมดา?**  
> ใน MySQL มาตรฐานเดิม `utf8` เก็บตัวอักษรได้สูงสุด 3 Bytes ทำให้ไม่สามารถรองรับ Emoji 😃 หรือตัวอักษรภาษาพิเศษบางประเภทได้  
> การเลือก `utf8mb4` จะเก็บได้เต็ม 4 Bytes รองรับภาษาไทย สัญลักษณ์พิเศษ และ Emoji ได้สมบูรณ์ 100%

---

## 2. การสร้างตารางด้วย SQL Script (DDL)

คลิกที่ฐานข้อมูล `inventory_db` -> ไปที่แท็บ **SQL** แล้วนำโค้ดด้านล่างนี้ไปวางและกดปุ่ม **Go (ลงมือทำ)**:

```sql
-- 1. สร้างตาราง categories (หมวดหมู่สินค้า)
CREATE TABLE IF NOT EXISTS `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. สร้างตาราง products (สินค้า)
CREATE TABLE IF NOT EXISTS `products` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `category_id` INT NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `price` DECIMAL(10, 2) NOT NULL,
  `amount` INT NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `fk_products_categories` 
    FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) 
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### คำอธิบาย Option สำคัญ:
- `ENGINE=InnoDB`: Storage Engine มาตรฐานที่รองรับ Transaction และ Foreign Key Constraint
- `ON DELETE RESTRICT`: ป้องกันไม่ให้ลบหมวดหมู่ หากยังมีสินค้าในหมวดหมู่นั้นเหลืออยู่
- `ON UPDATE CASCADE`: หากมีการเปลี่ยนรหัส `id` ของหมวดหมู่ รหัสในตารางสินค้าจะอัปเดตตามอัตโนมัติ

---

## 3. การตรวจสอบความสัมพันธ์ผ่านแท็บ "Designer"

1. คลิกเลือกฐานข้อมูล `inventory_db` ทางแถบซ้าย
2. คลิกที่แท็บ **More** -> เลือก **Designer (ผู้ออกแบบ)**
3. จะปรากฏหน้าจอ Visual แสดงกล่องตาราง `categories` และ `products` พร้อมเส้นโยง Foreign Key ชี้หากัน ช่วยให้เห็นภาพรวมความสัมพันธ์ได้อย่างชัดเจน

---

## 4. ทดสอบคำสั่ง SQL พื้นฐาน (DML - Data Manipulation Language)

### 4.1 คำสั่ง `INSERT` (เพิ่มข้อมูล)

```sql
-- เพิ่มข้อมูลหมวดหมู่
INSERT INTO `categories` (`name`) VALUES 
('อุปกรณ์คอมพิวเตอร์'),
('เครื่องเขียน'),
('เครื่องใช้ไฟฟ้า');

-- เพิ่มข้อมูลสินค้า (ระบุ category_id ให้ตรงกับ id ของ categories)
INSERT INTO `products` (`category_id`, `name`, `price`, `amount`) VALUES 
(1, 'คีย์บอร์ดกลไก Mechanical Keyboard RGB', 1890.00, 25),
(1, 'เมาส์ไร้สาย Ergonomic Wireless Mouse', 650.00, 40),
(1, 'จอคอมพิวเตอร์ Gaming 27 นิ้ว 165Hz', 6900.00, 10),
(2, 'สมุดบันทึกริมลวด A5 ปกแข็ง', 85.00, 100),
(3, 'พัดลมตั้งโต๊ะ USB ขนาดพกพา', 290.00, 15);
```

---

### 4.2 คำสั่ง `SELECT` (ค้นหาและแสดงผล)

```sql
-- 1. ดึงข้อมูลสินค้าทั้งหมด
SELECT * FROM `products`;

-- 2. ดึงเฉพาะชื่อและราคา พร้อมตั้งชื่อ Alias
SELECT `name` AS `product_name`, `price` FROM `products`;

-- 3. ค้นหาแบบมีเงื่อนไข (WHERE) สินค้าที่มีราคามากกว่า 500 บาท
SELECT * FROM `products` WHERE `price` > 500;

-- 4. การจัดเรียง (ORDER BY) จากราคาสูงไปต่ำ (DESC)
SELECT * FROM `products` ORDER BY `price` DESC;

-- 5. การจำกัดจำนวนแถว (PAGINATION: LIMIT, OFFSET)
SELECT * FROM `products` LIMIT 3 OFFSET 0;
```

---

### 4.3 คำสั่ง `INNER JOIN` (ดึงข้อมูลข้ามตาราง)

เนื่องจากตาราง `products` เก็บแค่ `category_id` (เป็นตัวเลข) หากเราต้องการแสดง **"ชื่อหมวดหมู่"** ควบคู่ไปด้วย ต้องใช้คำสั่ง `JOIN`:

```sql
SELECT 
    p.id,
    p.name AS product_name,
    c.name AS category_name,
    p.price,
    p.amount,
    p.created_at
FROM `products` AS p
INNER JOIN `categories` AS c ON p.category_id = c.id
ORDER BY p.id ASC;
```

---

### 4.4 คำสั่ง `UPDATE` (แก้ไขข้อมูล)

> [!CAUTION]
> **สำคัญมาก:** ต้องระบุเงื่อนไข `WHERE` เสมอ! หากไม่ใส่ `WHERE` ข้อมูลทุกแถวในตารางจะถูกเปลี่ยนทั้งหมด

```sql
-- อัปเดตราคาและจำนวนสต็อกของสินค้ารหัส id = 1
UPDATE `products` 
SET `price` = 1750.00, `amount` = 30 
WHERE `id` = 1;
```

---

### 4.5 คำสั่ง `DELETE` (ลบข้อมูล)

```sql
-- ลบสินค้าที่มีรหัส id = 5
DELETE FROM `products` 
WHERE `id` = 5;
```

---

## 5. แบบฝึกหัดทบทวนคำสั่ง SQL
1. เขียนคำสั่ง SQL เพื่อค้นหาสินค้าที่มีจำนวนสต็อกเหลือน้อยกว่า 20 ชิ้น (`amount < 20`)
2. เขียนคำสั่ง SQL เพื่อค้นหาสินค้าที่มีคำว่า "Wireless" อยู่ในชื่อ (ใช้ `LIKE '%Wireless%'`)
3. ทดลองลบหมวดหมู่ `id = 1` ผ่าน phpMyAdmin สังเกตว่าระบบยอมให้ลบหรือไม่ เพราะเหตุใด? (ทบทวนเรื่อง `ON DELETE RESTRICT`)
