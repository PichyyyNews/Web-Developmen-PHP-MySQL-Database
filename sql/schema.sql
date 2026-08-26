-- Database: `inventory_db`
-- Charset: utf8mb4 / Collation: utf8mb4_unicode_ci

CREATE DATABASE IF NOT EXISTS `inventory_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `inventory_db`;

-- 1. Table structure for table `categories`
CREATE TABLE IF NOT EXISTS `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Table structure for table `products`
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

-- 3. Seed data for `categories`
INSERT INTO `categories` (`id`, `name`) VALUES 
(1, 'อุปกรณ์คอมพิวเตอร์'),
(2, 'เครื่องเขียน & อุปกรณ์สำนักงาน'),
(3, 'เครื่องใช้ไฟฟ้าและอิเล็กทรอนิกส์')
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);

-- 4. Seed data for `products`
INSERT INTO `products` (`id`, `category_id`, `name`, `price`, `amount`) VALUES 
(1, 1, 'คีย์บอร์ดกลไก Mechanical Keyboard RGB', 1890.00, 25),
(2, 1, 'เมาส์ไร้สาย Ergonomic Wireless Mouse', 650.00, 40),
(3, 1, 'จอคอมพิวเตอร์ Gaming 27 นิ้ว 165Hz', 6900.00, 10),
(4, 2, 'สมุดบันทึกริมลวด A5 ปกแข็ง สไตล์มินิมอล', 85.00, 120),
(5, 2, 'ปากกาเจลหมึกน้ำเงิน 0.5 มม. (กล่อง 12 ด้าม)', 150.00, 50),
(6, 3, 'พัดลมตั้งโต๊ะ USB ขนาดพกพาปรับระดับได้', 290.00, 15)
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);
