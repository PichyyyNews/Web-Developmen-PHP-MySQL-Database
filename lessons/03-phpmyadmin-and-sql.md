# ขั้นที่ 3: การสร้าง Database ผ่าน phpMyAdmin & คำสั่ง SQL ฉบับละเอียดสมบูรณ์
> **ระยะเวลาโดยประมาณ:** 45 - 60 นาที  
> **เป้าหมาย:** เข้าใจการจัดหมวดหมู่คำสั่ง SQL (DDL, DML, DQL), การตั้งค่า Database บน phpMyAdmin ให้รองรับภาษาไทย 100%, การใช้งานแท็บ Designer และเจาะลึกไวยากรณ์คำสั่ง SQL ครบทุกมิติ (CRUD, Aggregate Functions, GROUP BY, HAVING, JOINs) พร้อมตัวอย่างจริงและโจทย์ฝึกฝน

---

## 1. การจัดหมวดหมู่คำสั่งภาษา SQL (SQL Command Categories)

ภาษา SQL (Structured Query Language) แบ่งออกเป็นกลุ่มคำสั่งหลักตามลักษณะการทำงาน ดังนี้:

```text
┌────────────────────────────────────────────────────────────────────────┐
│                              SQL COMMANDS                              │
├─────────────────┬─────────────────┬──────────────────┬─────────────────┤
│   DDL (โครงสร้าง) │   DML (จัดการข้อมูล)│   DQL (สืบค้นข้อมูล) │  TCL (ควบคุมธุรกรรม)│
├─────────────────┼─────────────────┼──────────────────┼─────────────────┤
│ • CREATE        │ • INSERT        │ • SELECT         │ • START TRANS   │
│ • ALTER         │ • UPDATE        │   (WHERE, JOIN,  │ • COMMIT        │
│ • DROP          │ • DELETE        │    GROUP BY,     │ • ROLLBACK      │
│ • TRUNCATE      │                 │    HAVING)       │                 │
└─────────────────┴─────────────────┴──────────────────┴─────────────────┘
```

---

## 2. การสร้างและตั้งค่า Database บน phpMyAdmin

1. เปิด Browser แล้วไปที่ `http://localhost/phpmyadmin`
2. คลิกเมนู **New** (สร้างฐานข้อมูลใหม่) ทางแถบซ้าย
3. กำหนดชื่อฐานข้อมูล: `inventory_db`
4. **เลือก Collation:** `utf8mb4_unicode_ci` (หรือ `utf8mb4_general_ci`)

> [!IMPORTANT]
> **ทำไมต้องเลือก `utf8mb4`?**  
> `utf8mb4` รองรับการเข้ารหัสตัวอักษรขนาด 4 Bytes ทำให้จัดเก็บ **ภาษาไทย สระ วรรณยุกต์ อักขระพิเศษ และ Emoji 😃 ได้ครบถ้วน 100%** โดยไม่เกิดปัญหาตัวหนังสือกลายเป็นเครื่องหมายคำถาม `???` หรือสี่เหลี่ยม

---

## 3. เจาะลึกคำสั่ง DDL: สร้างและแก้ไขโครงสร้างตาราง (Data Definition Language)

### 3.1 การสร้างตาราง (`CREATE TABLE`)
สร้างตาราง `categories` และ `products` พร้อมกำหนด Primary Key, Foreign Key, Default Value และ Constraints:

```sql
-- 1. สร้างตารางหมวดหมู่สินค้า
CREATE TABLE IF NOT EXISTS `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL UNIQUE,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. สร้างตารางสินค้า
CREATE TABLE IF NOT EXISTS `products` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `category_id` INT NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `price` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  `amount` INT NOT NULL DEFAULT 0,
  `status` ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_products_categories` 
    FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) 
    ON DELETE RESTRICT 
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

#### อธิบาย Attributes & Constraints สำคัญ:
- `AUTO_INCREMENT`: กำหนดให้ฐานข้อมูลเพิ่มตัวเลข `id` อัตโนมัติ (1, 2, 3, ...)
- `NOT NULL`: บังคับว่าคอลัมน์นี้ต้องมีค่าเสมอ ห้ามว่าง
- `UNIQUE`: ป้องกันค่าซ้ำ (เช่น ชื่อหมวดหมู่ห้ามซ้ำกัน)
- `DECIMAL(10, 2)`: ตัวเลขทศนิยม 10 หลัก รวมทศนิยม 2 ตำแหน่ง สำหรับราคาเงิน
- `ON DELETE RESTRICT`: ป้องกันการลบหมวดหมู่ หากยังมีสินค้าในหมวดหมู่นั้นอ้างอิงอยู่
- `ON UPDATE CASCADE`: เมื่อรหัส `id` ของหมวดหมู่เปลี่ยน รหัสในตารางสินค้าจะเปลี่ยนตามอัตโนมัติ

---

### 3.2 การปรับแต่งโครงสร้างตารางภายหลัง (`ALTER TABLE`)

เมื่อต้องการเพิ่ม ลบ หรือแก้ไขคอลัมน์ในตารางที่มีอยู่แล้ว:

```sql
-- เพิ่มคอลัมน์ barcode เข้าไปในตาราง products
ALTER TABLE `products` ADD `barcode` VARCHAR(50) NULL AFTER `name`;

-- แก้ไขชนิดข้อมูลของคอลัมน์ (เช่น ขยายความยาว name)
ALTER TABLE `products` MODIFY `name` VARCHAR(255) NOT NULL;

-- เปลี่ยนชื่อคอลัมน์
ALTER TABLE `products` CHANGE `amount` `stock_quantity` INT NOT NULL DEFAULT 0;

-- เปลี่ยนชื่อกลับเป็น amount
ALTER TABLE `products` CHANGE `stock_quantity` `amount` INT NOT NULL DEFAULT 0;

-- ลบคอลัมน์ที่ไม่ต้องการออก
ALTER TABLE `products` DROP COLUMN `barcode`;
```

---

### 3.3 การลบตารางและล้างข้อมูล (`DROP` vs `TRUNCATE`)

| คำสั่ง | พฤติกรรม | การรีเซ็ต Auto-Increment | กู้คืน (Rollback) |
| :--- | :--- | :---: | :---: |
| `DROP TABLE products;` | ลบทั้งโครงสร้างตารางและข้อมูลทิ้งทั้งหมด | ตารางหายไป | ❌ ไม่ได้ |
| `TRUNCATE TABLE products;` | ลบข้อมูลทั้งหมดทิ้งอย่างรวดเร็ว แต่โครงสร้างตารางยังอยู่ | ✅ รีเซ็ตเริ่มนับ 1 ใหม่ | ❌ ไม่ได้ |
| `DELETE FROM products;` | ทยอยลบข้อมูลทีละแถว โครงสร้างตารางยังอยู่ | ❌ ไม่รีเซ็ต (นับต่อจากเดิม) | ✅ ได้ (หากใช้ Transaction) |

---

## 4. เจาะลึกคำสั่ง `INSERT INTO`: การเพิ่มข้อมูล

### 4.1 การเพิ่มข้อมูลแถวเดียว (Single Row Insert)
ระบุชื่อคอลัมน์ชัดเจนเสมอ (Best Practice):

```sql
INSERT INTO `categories` (`name`) 
VALUES ('อุปกรณ์คอมพิวเตอร์');
```

### 4.2 การเพิ่มข้อมูลหลายแถวพร้อมกันในคำสั่งเดียว (Multi-Row / Bulk Insert)
ช่วยประหยัดเวลาและลดการเชื่อมต่อ Database:

```sql
-- เพิ่มหมวดหมู่พร้อมกันหลายรายการ
INSERT INTO `categories` (`name`) VALUES 
('เครื่องเขียน & อุปกรณ์สำนักงาน'),
('เครื่องใช้ไฟฟ้าและอิเล็กทรอนิกส์'),
('เฟอร์นิเจอร์สำนักงาน');

-- เพิ่มข้อมูลสินค้าตัวอย่าง
INSERT INTO `products` (`category_id`, `name`, `price`, `amount`, `status`) VALUES 
(1, 'คีย์บอร์ดกลไก Mechanical RGB (Blue Switch)', 1890.00, 25, 'active'),
(1, 'เมาส์ไร้สาย Ergonomic Wireless Mouse', 650.00, 40, 'active'),
(1, 'จอคอมพิวเตอร์ Gaming 27 นิ้ว 165Hz IPS', 6900.00, 8, 'active'),
(1, 'แผ่นรองเมาส์ขนาดใหญ่ Speed Edition', 250.00, 50, 'active'),
(2, 'สมุดบันทึกริมลวด A5 ปกแข็ง สไตล์มินิมอล', 85.00, 120, 'active'),
(2, 'ปากกาเจลหมึกน้ำเงิน 0.5 มม. (กล่อง 12 ด้าม)', 150.00, 60, 'active'),
(3, 'พัดลมตั้งโต๊ะ USB ขนาดพกพาปรับความแรงได้ 3 ระดับ', 290.00, 15, 'active'),
(3, 'ปลั๊กพ่วง 4 ช่อง ยาว 3 เมตร มาตรฐาน มอก.', 420.00, 3, 'active'),
(4, 'เก้าอี้เพื่อสุขภาพ Ergonomic Chair', 4990.00, 5, 'active');
```

---

## 5. เจาะลึกคำสั่ง `SELECT`: การสืบค้นข้อมูลขั้นสูง (DQL)

คำสั่ง `SELECT` เป็นคำสั่งที่มีความยืดหยุ่นและใช้งานบ่อยที่สุดในการพัฒนาเว็บแอปพลิเคชัน

### 5.1 โครงสร้างมาตรฐานของคำสั่ง SELECT

```sql
SELECT column1, column2, ...
FROM table_name
[JOIN another_table ON condition]
[WHERE condition]
[GROUP BY column]
[HAVING group_condition]
[ORDER BY column ASC|DESC]
[LIMIT count OFFSET offset];
```

---

### 5.2 การเลือกคอลัมน์ และการตั้งชื่อ Alias (`AS`)

```sql
-- 1. เลือกเฉพาะคอลัมน์ที่ต้องการ (หลีกเลี่ยง SELECT * บน Production เพื่อ Performance)
SELECT `name`, `price`, `amount` FROM `products`;

-- 2. ตั้งชื่อ Alias ให้อ่านง่าย และคำนวณมูลค่าสต็อกรวมของแต่ละสินค้า
SELECT 
    `name` AS `product_name`,
    `price` AS `unit_price`,
    `amount` AS `stock_qty`,
    (`price` * `amount`) AS `total_stock_value`
FROM `products`;
```

---

### 5.3 การกรองข้อมูลด้วย `WHERE` Clauses

#### 1) การเปรียบเทียบพื้นฐาน (`=`, `!=`, `>`, `<`, `>=`, `<=`)
```sql
-- สินค้าที่มีราคามากกว่า 1,000 บาท
SELECT * FROM `products` WHERE `price` > 1000.00;

-- สินค้าที่สต็อกเหลือน้อยกว่าหรือเท่ากับ 5 ชิ้น (สินค้าใกล้หมด)
SELECT * FROM `products` WHERE `amount` <= 5;
```

#### 2) ตัวดำเนินการช่วง `BETWEEN ... AND`
```sql
-- สินค้าที่มีราคาตั้งแต่ 500 ถึง 2,000 บาท
SELECT * FROM `products` WHERE `price` BETWEEN 500.00 AND 2000.00;
```

#### 3) ตัวดำเนินการกลุ่ม `IN (...)` และ `NOT IN (...)`
```sql
-- สินค้าที่อยู่ในหมวดหมู่ ID 1 หรือ ID 3
SELECT * FROM `products` WHERE `category_id` IN (1, 3);

-- สินค้าที่ไม่อยู่ในหมวดหมู่ 4
SELECT * FROM `products` WHERE `category_id` NOT IN (4);
```

#### 4) การค้นหาข้อความด้วย `LIKE` และ Wildcards
- `%` แทนตัวอักษรใดๆ จำนวนกี่ตัวก็ได้ (0 ตัวขึ้นไป)
- `_` แทนตัวอักษรใดๆ เพียง 1 ตัวอักษร

```sql
-- ค้นหาสินค้าที่มีคำว่า "Wireless" อยู่ตรงไหนก็ได้ในชื่อ
SELECT * FROM `products` WHERE `name` LIKE '%Wireless%';

-- ค้นหาสินค้าที่ขึ้นต้นด้วยคำว่า "เมาส์"
SELECT * FROM `products` WHERE `name` LIKE 'เมาส์%';

-- ค้นหาสินค้าที่ลงท้ายด้วยคำว่า "RGB"
SELECT * FROM `products` WHERE `name` LIKE '%RGB';
```

#### 5) การตรวจสอบค่าว่าง (`IS NULL` และ `IS NOT NULL`)
> ⚠️ **คำเตือน:** ห้ามเขียน `WHERE barcode = NULL` เด็ดขาด เพราะ NULL ใน SQL มีค่า Unknown ต้องใช้ `IS NULL` เสมอ

```sql
-- ค้นหาสินค้าที่ยังไม่ได้กำหนดหมวดหมู่ (ถ้ามี)
SELECT * FROM `products` WHERE `category_id` IS NULL;
```

---

### 5.4 ตัวดำเนินการทางตรรกะ (`AND`, `OR`, `NOT`) และการจัดลำดับด้วยวงเล็บ

```sql
-- สินค้าในหมวดหมู่ 1 ที่มีราคาเกิน 1,000 บาท
SELECT * FROM `products` 
WHERE `category_id` = 1 AND `price` > 1000;

-- สินค้าที่ราคาถูกกว่า 300 หรือ สต็อกเหลือมากกว่า 50 ชิ้น
SELECT * FROM `products` 
WHERE `price` < 300 OR `amount` > 50;

-- 💡 การใช้วงเล็บเพื่อควบคุมลำดับการประมวลผล (Priority)
SELECT * FROM `products` 
WHERE (`category_id` = 1 OR `category_id` = 2) 
  AND `price` >= 500;
```

---

### 5.5 การจัดเรียงลำดับ (`ORDER BY`)

```sql
-- เรียงลำดับจากราคาถูกไปแพง (ASC - Ascending: น้อย -> มาก เป็นค่าเริ่มต้น)
SELECT * FROM `products` ORDER BY `price` ASC;

-- เรียงลำดับจากราคาแพงไปถูก (DESC - Descending: มาก -> น้อย)
SELECT * FROM `products` ORDER BY `price` DESC;

-- เรียงตามหมวดหมู่ก่อน แล้วตามด้วยราคาสูงไปต่ำภายในแต่ละหมวดหมู่
SELECT * FROM `products` ORDER BY `category_id` ASC, `price` DESC;
```

---

### 5.6 การแบ่งหน้าข้อมูล (`LIMIT` & `OFFSET`) สำหรับ Web Pagination

```sql
-- ดึงข้อมูล 5 รายการแรก (หน้า 1)
SELECT * FROM `products` ORDER BY `id` ASC LIMIT 5 OFFSET 0;

-- ดึงข้อมูล 5 รายการถัดไป (หน้า 2: ข้าม 5 แถวแรก)
SELECT * FROM `products` ORDER BY `id` ASC LIMIT 5 OFFSET 5;

-- ดึงข้อมูล 5 รายการถัดไป (หน้า 3: ข้าม 10 แถวแรก)
SELECT * FROM `products` ORDER BY `id` ASC LIMIT 5 OFFSET 10;
```

📌 **สูตรคำนวณ Offset ในภาษา PHP สำหรับทำระบบแบ่งหน้า:**
$$\text{OFFSET} = (\text{Page Number} - 1) \times \text{Items Per Page}$$

---

## 6. ฟังก์ชันสรุปผลข้อมูลและการจัดกลุ่ม (Aggregate Functions & GROUP BY)

### 6.1 ฟังก์ชันสรุปผลสถิติ (Aggregate Functions)

```sql
-- 1. นับจำนวนสินค้าทั้งหมดในระบบ
SELECT COUNT(*) AS total_items FROM `products`;

-- 2. หาผลรวมมูลค่าสต็อกสินค้าทั้งหมดในโกดัง
SELECT SUM(`price` * `amount`) AS total_inventory_value FROM `products`;

-- 3. หาค่าเฉลี่ยราคาสินค้า
SELECT AVG(`price`) AS average_price FROM `products`;

-- 4. หาราคาสูงสุด และราคาต่ำสุด
SELECT MAX(`price`) AS max_price, MIN(`price`) AS min_price FROM `products`;
```

---

### 6.2 การจัดกลุ่มข้อมูล (`GROUP BY`) และการกรองผลลัพธ์กลุ่ม (`HAVING`)

```sql
-- สรุปจำนวนสินค้าและราคาสูงสุดแยกตามแต่ละหมวดหมู่
SELECT 
    `category_id`,
    COUNT(*) AS total_products,
    AVG(`price`) AS avg_price,
    SUM(`amount`) AS total_stock
FROM `products`
GROUP BY `category_id`;
```

#### 💡 ความแตกต่างระหว่าง `WHERE` กับ `HAVING`:

| หัวข้อ | `WHERE` | `HAVING` |
| :--- | :--- | :--- |
| **จังหวะการทำงาน** | กรองข้อมูลทีละแถว **ก่อน** ทำการจัดกลุ่ม | กรองข้อมูลสรุปผล **หลัง** จากทำ `GROUP BY` แล้ว |
| **การใช้ฟังก์ชัน Aggregate** | ❌ ห้ามใช้ (เช่น `WHERE COUNT(*) > 1` ผิดไวยากรณ์) | ✅ ใช้ได้ (เช่น `HAVING COUNT(*) >= 2`) |

```sql
-- ดึงเฉพาะหมวดหมู่ที่มีจำนวนสินค้าตั้งแต่ 2 รายการขึ้นไป
SELECT 
    `category_id`,
    COUNT(*) AS total_products,
    AVG(`price`) AS avg_price
FROM `products`
GROUP BY `category_id`
HAVING COUNT(*) >= 2;
```

---

## 7. การเชื่อมโยงตารางด้วย SQL JOINs (Visual & Detailed Master Guide)

เมื่อเราออกแบบฐานข้อมูลตามหลัก Normalization ข้อมูลจะถูกแยกออกเป็นหลายตาราง (เช่น แยกตารางสินค้าและหมวดหมู่) เมื่อต้องการนำข้อมูลกลับมารวมกันในรายงานหน้าจอเดียว เราจะใช้คำสั่ง **`JOIN`** โดยจับคู่ระหว่าง **Primary Key (PK)** ของตารางหนึ่ง กับ **Foreign Key (FK)** ของอีกตารางหนึ่ง

---

### 7.1 ข้อมูลตัวอย่างสำหรับทำความเข้าใจ (Sample Dataset)

ลองพิจารณาข้อมูล 2 ตารางนี้:

**ตารางซ้าย: `categories` (ตาราง A)**
| id (PK) | name |
| :---: | :--- |
| **1** | อุปกรณ์คอมพิวเตอร์ |
| **2** | เครื่องเขียน |
| **3** | เครื่องใช้ไฟฟ้า |
| **4** | เฟอร์นิเจอร์ *(หมวดหมู่นี้ยังไม่มีสินค้า)* |

**ตารางขวา: `products` (ตาราง B)**
| id (PK) | category_id (FK) | product_name | price |
| :---: | :---: | :--- | :---: |
| 101 | **1** | คีย์บอร์ด RGB | 1,890 |
| 102 | **1** | เมาส์ไร้สาย | 650 |
| 103 | **2** | สมุดบันทึก A5 | 85 |
| 104 | **NULL** | สินค้าตัวอย่างทดลอง *(ไม่มีหมวดหมู่)* | 0 |

---

### 7.2 แผนภาพจับคู่ข้อมูลแบบเห็นภาพจริง (Row-by-Row Matching Diagram)

```text
       ตารางซ้าย: categories (A)                   ตารางขวา: products (B)
 ┌──────────┬──────────────────────┐         ┌───────┬───────────────┬────────────────────────┐
 │ id (PK)  │ name                 │         │ id    │ category_idFK │ product_name           │
 ├──────────┼──────────────────────┤         ├───────┼───────────────┼────────────────────────┤
 │   [1]    │ อุปกรณ์คอมพิวเตอร์   │◄────┬───┤  101  │      [1]      │ คีย์บอร์ด RGB          │
 │          │                      │     └───┤  102  │      [1]      │ เมาส์ไร้สาย            │
 │   [2]    │ เครื่องเขียน         │◄────────┤  103  │      [2]      │ สมุดบันทึก A5          │
 │   [3]    │ เครื่องใช้ไฟฟ้า      │         │  104  │     [NULL]    │ สินค้าตัวอย่างทดลอง    │
 │   [4]    │ เฟอร์นิเจอร์         │         └───────┴───────────────┴────────────────────────┘
 └──────────┴──────────────────────┘
   (ไม่มีสินค้าเชื่อมมาที่ 3, 4)                 (ไม่มีหมวดหมู่อ้างอิงใน 104)
```

---

### 7.3 แผนภาพเปรียบเทียบรูปแบบของ SQL JOINs (Venn Diagrams)

#### 1) แผนภาพสรุปภาพรวม (Venn Matrix ASCII)
```text
  [1] INNER JOIN              [2] LEFT JOIN               [3] RIGHT JOIN
   ┌───────┬───────┐           ┌───────┬───────┐           ┌───────┬───────┬───────┐
   │       │███████│           │███████│███████│           │       │███████│███████│
   │   A   │██ M ██│   B       │██ A ██│██ M ██│   B       │   A   │██ M ██│██ B ██│
   │       │███████│           │███████│███████│           │       │███████│███████│
   └───────┴───────┘           └───────┴───────┘           └───────┴───────┴───────┘
   (เฉพาะส่วนที่ Match)          (เอา A ทั้งหมด + Match)       (เอา B ทั้งหมด + Match)

  [4] LEFT EXCLUSIVE JOIN     [5] RIGHT EXCLUSIVE JOIN    [6] FULL OUTER JOIN
   ┌───────┬───────┐           ┌───────┬───────┬───────┐   ┌───────┬───────┬───────┐
   │███████│       │           │       │       │███████│   │███████│███████│███████│
   │██ A ██│   M   │   B       │   A   │   M   │██ B ██│   │██ A ██│██ M ██│██ B ██│
   │███████│       │           │       │       │███████│   │███████│███████│███████│
   └───────┴───────┘           └───────┴───────┴───────┘   └───────┴───────┴───────┘
   (เอา A ที่ไม่มีใน B)          (เอา B ที่ไม่มีใน A)          (เอาข้อมูลทั้งหมด 100%)
```

#### 2) แผนภาพโครงสร้างลำดับการทำงาน (Mermaid Flowchart)

```mermaid
flowchart TD
    subgraph G1 ["1. INNER JOIN (ตรงกันทั้งสองฝั่ง)"]
        direction LR
        L1["ตารางซ้าย A"] --- M1["★ จุดร่วม (MATCH) ★"] --- R1["ตารางขวา B"]
    end

    subgraph G2 ["2. LEFT JOIN (ซ้ายทั้งหมด + ขวาที่ตรง)"]
        direction LR
        L2["★ ตารางซ้าย A (ครบ 100%) ★"] --- M2["★ จุดร่วม (MATCH) ★"] --- R2["ตารางขวา B (ถ้าไม่มีใส่ NULL)"]
    end

    subgraph G3 ["3. RIGHT JOIN (ขวาทั้งหมด + ซ้ายที่ตรง)"]
        direction LR
        L3["ตารางซ้าย A (ถ้าไม่มีใส่ NULL)"] --- M3["★ จุดร่วม (MATCH) ★"] --- R3["★ ตารางขวา B (ครบ 100%) ★"]
    end

    subgraph G4 ["4. LEFT EXCLUSIVE JOIN (ซ้ายที่ไม่มีคู่ในขวา)"]
        direction LR
        L4["★ ตารางซ้าย A (เฉพาะที่ไม่มีคู่) ★"] -.->|"ตัดส่วนที่ตรงกันทิ้ง"| X4["[X] จุดร่วมที่ Match"]
    end
```

---

### 7.4 เจาะลึกและเปรียบเทียบผลลัพธ์ของแต่ละ JOIN

---

#### 🔹 รูปแบบที่ 1: `INNER JOIN` (เฉพาะแถวที่จับคู่กันได้สมบูรณ์)
> **แนวคิด:** ดึงเฉพาะสินค้าที่มีหมวดหมู่ถูกต้อง **และ** หมวดหมู่นั้นต้องมีสินค้าอยู่จริง (Intersection)

```sql
SELECT 
    p.id AS product_id,
    p.product_name,
    c.name AS category_name,
    p.price
FROM `categories` AS c
INNER JOIN `products` AS p ON c.id = p.category_id;
```

📊 **ผลลัพธ์ที่ได้ (Result):**
| product_id | product_name | category_name | price | หมายเหตุ |
| :---: | :--- | :--- | :---: | :--- |
| 101 | คีย์บอร์ด RGB | อุปกรณ์คอมพิวเตอร์ | 1,890 | ✅ Match (id 1) |
| 102 | เมาส์ไร้สาย | อุปกรณ์คอมพิวเตอร์ | 650 | ✅ Match (id 1) |
| 103 | สมุดบันทึก A5 | เครื่องเขียน | 85 | ✅ Match (id 2) |

*(ตัดหมวดหมู่ 3, 4 ออกเพราะไม่มีสินค้า และตัดสินค้า 104 ออกเพราะไม่มีหมวดหมู่)*

---

#### 🔹 รูปแบบที่ 2: `LEFT JOIN` หรือ `LEFT OUTER JOIN` (ตารางซ้ายมาทั้งหมด)
> **แนวคิด:** ดึง **หมวดหมู่ทุกรายการ (ตาราง A)** ออกมาให้ครบ แม้ว่าหมวดหมู่นั้นจะยังไม่มีสินค้าชิ้นใดเลยก็ตาม (ข้อมูลฝั่งขวาจะเป็น `NULL`)

```sql
SELECT 
    c.id AS category_id,
    c.name AS category_name,
    p.product_name,
    p.price
FROM `categories` AS c
LEFT JOIN `products` AS p ON c.id = p.category_id;
```

📊 **ผลลัพธ์ที่ได้ (Result):**
| category_id | category_name | product_name | price | หมายเหตุ |
| :---: | :--- | :--- | :---: | :--- |
| 1 | อุปกรณ์คอมพิวเตอร์ | คีย์บอร์ด RGB | 1,890 | ✅ มีสินค้า |
| 1 | อุปกรณ์คอมพิวเตอร์ | เมาส์ไร้สาย | 650 | ✅ มีสินค้า |
| 2 | เครื่องเขียน | สมุดบันทึก A5 | 85 | ✅ มีสินค้า |
| 3 | เครื่องใช้ไฟฟ้า | *NULL* | *NULL* | ⚠️ ไม่มีสินค้า แต่ยังแสดงหมวดหมู่ |
| 4 | เฟอร์นิเจอร์ | *NULL* | *NULL* | ⚠️ ไม่มีสินค้า แต่ยังแสดงหมวดหมู่ |

---

#### 🔹 รูปแบบที่ 3: `RIGHT JOIN` หรือ `RIGHT OUTER JOIN` (ตารางขวามาทั้งหมด)
> **แนวคิด:** ดึง **สินค้าทุกรายการ (ตาราง B)** ออกมาให้ครบ แม้ว่าสินค้าชิ้นนั้นจะไม่ได้ระบุหมวดหมู่ (`category_id = NULL`) ก็ตาม

```sql
SELECT 
    p.id AS product_id,
    p.product_name,
    c.name AS category_name,
    p.price
FROM `categories` AS c
RIGHT JOIN `products` AS p ON c.id = p.category_id;
```

📊 **ผลลัพธ์ที่ได้ (Result):**
| product_id | product_name | category_name | price | หมายเหตุ |
| :---: | :--- | :--- | :---: | :--- |
| 101 | คีย์บอร์ด RGB | อุปกรณ์คอมพิวเตอร์ | 1,890 | ✅ Match |
| 102 | เมาส์ไร้สาย | อุปกรณ์คอมพิวเตอร์ | 650 | ✅ Match |
| 103 | สมุดบันทึก A5 | เครื่องเขียน | 85 | ✅ Match |
| 104 | สินค้าตัวอย่างทดลอง | *NULL* | 0 | ⚠️ สินค้าไม่มีหมวดหมู่ แต่ยังแสดง |

---

#### 🔹 รูปแบบที่ 4: `LEFT EXCLUSIVE JOIN` (หาเฉพาะตารางซ้ายที่ "ไม่มีคู่")
> **แนวคิด:** ใช้หา **"หมวดหมู่ที่ยังไม่มีสินค้าวางขายแม้แต่ชิ้นเดียว"** โดยทำ `LEFT JOIN` แล้วเพิ่มเงื่อนไข `WHERE p.id IS NULL`

```sql
SELECT 
    c.id AS empty_category_id,
    c.name AS empty_category_name
FROM `categories` AS c
LEFT JOIN `products` AS p ON c.id = p.category_id
WHERE p.id IS NULL;
```

📊 **ผลลัพธ์ที่ได้ (Result):**
| empty_category_id | empty_category_name |
| :---: | :--- |
| 3 | เครื่องใช้ไฟฟ้า |
| 4 | เฟอร์นิเจอร์ |

💡 *ประโยชน์ทางธุรกิจ: ใช้สร้างรายงานตรวจสอบหมวดหมู่ร้าง หรือหมวดหมู่ที่ยังไม่ได้ลงสินค้าเข้าระบบ*

---

#### 🔹 รูปแบบที่ 5: `CROSS JOIN` (ผลคูณคาร์ทีเซียน - Cartesian Product)
> **แนวคิด:** นำทุกแถวของตารางซ้าย ($N$ แถว) มาจับคู่กับทุกแถวของตารางขวา ($M$ แถว) ทั้งหมด ผลลัพธ์ที่ได้คือ $N \times M$ แถว  
> *มักใช้ในการสร้าง Combination เช่น จับคู่ ไซส์เสื้อ (S, M, L) $\times$ สีเสื้อ (แดง, เขียว, น้ำเงิน)*

```sql
SELECT c.name AS category, p.product_name
FROM `categories` AS c
CROSS JOIN `products` AS p;
```

---

### 7.5 การเชื่อมโยงมากกว่า 2 ตาราง (Multi-Table JOIN: 3+ Tables)

ในระบบจริง เช่น ระบบสั่งซื้อสินค้า (E-Commerce) ข้อมูลจะเชื่อมโยงกันมากกว่า 2 ตาราง:

```mermaid
graph LR
    ORDERS[ตาราง orders\n ใบสั่งซื้อ] 
    -->|id = order_id| ORDER_ITEMS[ตาราง order_items\n รายการสินค้าในบิล]
    ORDER_ITEMS 
    -->|product_id = id| PRODUCTS[ตาราง products\n ข้อมูลสินค้า]
    PRODUCTS 
    -->|category_id = id| CATEGORIES[ตาราง categories\n หมวดหมู่]
```

#### ตัวอย่างคำสั่ง SQL ดึงข้อมูลบิลสั่งซื้อพร้อมชื่อสินค้าและหมวดหมู่:
```sql
SELECT 
    o.id AS order_id,
    o.order_date,
    p.name AS product_name,
    c.name AS category_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS subtotal
FROM `orders` AS o
INNER JOIN `order_items` AS oi ON o.id = oi.order_id
INNER JOIN `products` AS p ON oi.product_id = p.id
INNER JOIN `categories` AS c ON p.category_id = c.id
WHERE o.id = 1001;
```

---

### 7.6 สรุปแนวทางเลือกใช้งาน JOIN (Decision Cheatsheet)

| สถานการณ์ / โจทย์ทางธุรกิจ | ชนิด JOIN ที่ควรเลือก | ตัวอย่างโค้ด |
| :--- | :---: | :--- |
| แสดงรายการสินค้าพร้อมชื่อหมวดหมู่ในหน้าเว็บปกติ | **`INNER JOIN`** | `FROM products p INNER JOIN categories c ON p.category_id = c.id` |
| แสดงตารางรายงานสรุปหมวดหมู่ทั้งหมด พร้อมจำนวนสินค้าในแต่ละหมวด (แม้เป็น 0 ชิ้น) | **`LEFT JOIN` + `COUNT()`** | `FROM categories c LEFT JOIN products p ON c.id = p.category_id GROUP BY c.id` |
| ค้นหาหมวดหมู่ที่ไม่มีสินค้าอยู่เลย | **`LEFT JOIN ... WHERE ... IS NULL`** | `FROM categories c LEFT JOIN products p ON c.id = p.category_id WHERE p.id IS NULL` |
| จับคู่สร้างตารางตัวเลือกสินค้า (เช่น ขนาด $\times$ สี) | **`CROSS JOIN`** | `FROM sizes CROSS JOIN colors` |

---

## 8. เจาะลึกคำสั่ง `UPDATE`: การแก้ไขข้อมูล

> [!CAUTION]
> **กฎเหล็กของ UPDATE:** ต้องระบุเงื่อนไข `WHERE` เสมอ มิฉะนั้นข้อมูลทุกแถวในตารางจะถูกแก้ไขเหมือนกันทั้งหมด!

### 8.1 การแก้ไขข้อมูลเฉพาะเจาะจงตาม ID
```sql
UPDATE `products` 
SET `price` = 1750.00, `amount` = 30 
WHERE `id` = 1;
```

### 8.2 การคำนวณค่าเดิมแบบ Dynamic (เช่น การตัดสต็อกเมื่อขายสินค้า)
```sql
-- ตัดสต็อกสินค้า id = 2 ออก 3 ชิ้น
UPDATE `products` 
SET `amount` = `amount` - 3 
WHERE `id` = 2 AND `amount` >= 3;
```

### 8.3 การปรับราคาขึ้น 10% สำหรับสินค้าในหมวดหมู่ที่ 1
```sql
UPDATE `products` 
SET `price` = `price` * 1.10 
WHERE `category_id` = 1;
```

---

## 9. เจาะลึกคำสั่ง `DELETE`: การลบข้อมูล

> [!CAUTION]
> **กฎเหล็กของ DELETE:** ต้องมี `WHERE` เสมอเพื่อระบุแถวที่ต้องการลบ

```sql
-- ลบสินค้าชิ้นที่มีรหัส id = 9
DELETE FROM `products` 
WHERE `id` = 9;

-- ลบสินค้าที่สต็อกหมดและสถานะปิดการใช้งาน
DELETE FROM `products` 
WHERE `amount` = 0 AND `status` = 'inactive';
```

---

## 10. แบบฝึกหัดทบทวนคำสั่ง SQL เข้มข้น (10 ข้อพร้อมเฉลย)

ให้ผู้เรียนฝึกเขียนและรันคำสั่งบน phpMyAdmin:

| ข้อ | โจทย์ | คำสั่ง SQL เฉลย |
| :---: | :--- | :--- |
| **1** | ค้นหาสินค้าทั้งหมดที่มีราคาเกิน 1,000 บาท เรียงจากแพงไปถูก | `SELECT * FROM products WHERE price > 1000 ORDER BY price DESC;` |
| **2** | ค้นหาสินค้าที่มีคำว่า "RGB" หรือ "Gaming" อยู่ในชื่อ | `SELECT * FROM products WHERE name LIKE '%RGB%' OR name LIKE '%Gaming%';` |
| **3** | ค้นหาสินค้าที่สต็อกเหลือ 0 ถึง 10 ชิ้น | `SELECT * FROM products WHERE amount BETWEEN 0 AND 10;` |
| **4** | แสดงชื่อสินค้า คู่กับชื่อหมวดหมู่ โดยใช้ `INNER JOIN` | `SELECT p.name, c.name AS category FROM products p INNER JOIN categories c ON p.category_id = c.id;` |
| **5** | นับจำนวนสินค้าทั้งหมดในแต่ละหมวดหมู่ | `SELECT category_id, COUNT(*) FROM products GROUP BY category_id;` |
| **6** | หามูลค่าสต็อกรวม (`price * amount`) ของสินค้าทั้งหมด | `SELECT SUM(price * amount) AS grand_total FROM products;` |
| **7** | ค้นหาสินค้าที่มีราคาแพงที่สุด 3 อันดับแรก | `SELECT * FROM products ORDER BY price DESC LIMIT 3;` |
| **8** | อัปเดตสินค้า id = 3 ให้เปลี่ยนชื่อและเพิ่มสต็อกอีก 5 ชิ้น | `UPDATE products SET name = 'จอ Gaming 27 นิ้ว 180Hz', amount = amount + 5 WHERE id = 3;` |
| **9** | ค้นหาหมวดหมู่ที่ไม่มีสินค้าอยู่เลย (ใช้ `LEFT JOIN ... WHERE p.id IS NULL`) | `SELECT c.name FROM categories c LEFT JOIN products p ON c.id = p.category_id WHERE p.id IS NULL;` |
| **10** | ลบสินค้าที่มีสต็อกเท่ากับ 0 และราคาต่ำกว่า 100 บาท | `DELETE FROM products WHERE amount = 0 AND price < 100;` |
