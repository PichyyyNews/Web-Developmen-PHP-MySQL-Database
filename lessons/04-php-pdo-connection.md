# ขั้นที่ 4: การเชื่อมต่อฐานข้อมูลด้วย PHP และ PDO (PHP Data Objects)
> **ระยะเวลาโดยประมาณ:** 30 นาที  
> **เป้าหมาย:** ทำความเข้าใจข้อดีของ PDO, โครงสร้าง DSN, การตั้งค่าความปลอดภัย (Options) และการจัดการข้อผิดพลาด (Exception Handling) ด้วยโครงสร้าง `try...catch`

---

## 1. ทำไมถึงควรเลือกใช้ PDO (PHP Data Objects)?

ในอดีต PHP มีวิธีเชื่อมต่อฐานข้อมูลหลักๆ 3 วิธี:
1. `mysql_*` (เช่น `mysql_connect()`): **ล้าสมัยและถูกถอดออกจาก PHP 7+ แล้ว ห้ามใช้เด็ดขาด**
2. `mysqli_*`: ใช้งานได้เฉพาะกับ MySQL/MariaDB เท่านั้น
3. **`PDO` (มาตรฐานที่แนะนำ):** เป็น Database Abstraction Layer แบบ OOP ที่เป็นมาตรฐานสากล

### ตารางเปรียบเทียบระหว่าง PDO กับ MySQLi:

| คุณสมบัติ | PDO (PHP Data Objects) | MySQLi |
| :--- | :---: | :---: |
| **รองรับหลายฐานข้อมูล** | ✅ (12 ฐานข้อมูล เช่น MySQL, PostgreSQL, SQLite) | ❌ (เฉพาะ MySQL เท่านั้น) |
| **Named Parameters (เช่น `:id`, `:name`)** | ✅ รองรับ อ่านง่าย ปลอดภัย | ❌ รองรับเฉพาะเครื่องหมาย `?` |
| **Error Handling ผ่าน Exception** | ✅ มี `PDOException` ดักจับง่าย | ⚠️ ตั้งค่ายากกว่า |
| **ความปลอดภัย (Prepared Statements)** | ✅ รองรับ Native Prepared Statements เต็มรูปแบบ | ✅ รองรับ |

---

## 2. โครงสร้างการเชื่อมต่อ PDO

การเชื่อมต่อผ่าน PDO ต้องกำหนดส่วนประกอบสำคัญ 4 อย่าง:

```text
new PDO($dsn, $username, $password, $options);
```

1. **DSN (Data Source Name):** ข้อความระบุ Driver, Host, Database Name และ Charset  
   เช่น `mysql:host=localhost;dbname=inventory_db;charset=utf8mb4`
2. **Username:** ชื่อผู้ใช้ฐานข้อมูล (ค่าเริ่มต้นของ XAMPP คือ `root`)
3. **Password:** รหัสผ่าน (ค่าเริ่มต้นของ XAMPP คือค่าว่าง `""`)
4. **Options:** Array กำหนดพฤติกรรมการทำงานของ PDO

---

## 3. การตั้งค่า PDO Options ที่จำเป็นสำหรับ Production

```php
$options = [
    // 1. สั่งให้ PDO โยน Error เป็น Exception เมื่อเกิดข้อผิดพลาดในการรัน SQL
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,

    // 2. ให้คืนผลลัพธ์กลับมาเป็น Associative Array (เข้าถึงผ่านชื่อคอลัมน์ เช่น $row['name'])
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,

    // 3. ปิดการจำลอง Prepared Statements เพื่อให้ใช้ฟังก์ชันความปลอดภัยระดับ Database Engine จริง
    PDO::ATTR_EMULATE_PREPARES   => false,
];
```

---

## 4. ลงมือเขียนโค้ด: ไฟล์ `config/database.php` (หรือ `db.php`)

สร้างไฟล์ `config/database.php` (หรือ `db.php` ในโฟลเดอร์โปรเจกต์ของคุณ) และเขียนโค้ดดังนี้:

```php
<?php
/**
 * ไฟล์ตั้งค่าและเชื่อมต่อฐานข้อมูลด้วย PDO
 * Database Connection using PDO
 */

$host     = 'localhost';
$dbname   = 'inventory_db';
$username = 'root';
$password = ''; // XAMPP ค่าเริ่มต้นคือรหัสผ่านว่าง
$charset  = 'utf8mb4';

// สร้าง Data Source Name (DSN)
$dsn = "mysql:host={$host};dbname={$dbname};charset={$charset}";

$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    // ทำการเชื่อมต่อฐานข้อมูล
    $pdo = new PDO($dsn, $username, $password, $options);
} catch (PDOException $e) {
    // 🔒 ความปลอดภัย: ห้ามแสดงรหัสผ่านหรือ Connection string ตัวเต็มออกสู่หน้าจอสำหรับผู้ใช้ทั่วไป
    // บันทึก Log ลงระบบสำหรับโปรแกรมเมอร์
    error_log("Database Connection Error: " . $e->getMessage());

    // แสดงข้อความแจ้งเตือนอย่างปลอดภัย
    die("เกิดข้อผิดพลาดในการเชื่อมต่อฐานข้อมูล กรุณาลองใหม่อีกครั้งในภายหลัง");
}
```

---

## 5. การทดสอบการเชื่อมต่อ (Verification Test)

สร้างไฟล์ `test_db.php` ขึ้นมาเพื่อทดสอบการเรียกใช้งาน:

```php
<?php
require_once __DIR__ . '/config/database.php';

// ทดสอบรันคำสั่งง่ายๆ เพื่อนับจำนวนสินค้า
try {
    $stmt = $pdo->query("SELECT COUNT(*) AS total_products FROM `products`");
    $result = $stmt->fetch();
    echo "<h2 style='color: green;'>✅ เชื่อมต่อฐานข้อมูลสำเร็จ!</h2>";
    echo "<p>จำนวนสินค้าปัจจุบันในระบบ: <strong>" . $result['total_products'] . "</strong> ชิ้น</p>";
} catch (PDOException $e) {
    echo "<h2 style='color: red;'>❌ เกิดข้อผิดพลาดในการดึงข้อมูล: " . htmlspecialchars($e->getMessage()) . "</h2>";
}
?>
```

---

## 6. ข้อผิดพลาดที่พบบ่อยในการเชื่อมต่อ PDO (Troubleshooting)

| ข้อความ Error | สาเหตุ | วิธีแก้ไข |
| :--- | :--- | :--- |
| `SQLSTATE[HY000] [2002] Connection refused` | MySQL Service ใน XAMPP ยังไม่ได้กด Start หรือใช้ Port อื่น | ตรวจสอบ XAMPP Control Panel กด Start MySQL ให้แถบเป็นสีเขียว |
| `SQLSTATE[HY000] [1049] Unknown database '...'` | พิมพ์ชื่อ Database ใน `$dbname` ผิด หรือยังไม่ได้สร้าง DB | ตรวจสอบใน phpMyAdmin ว่าชื่อ DB สะกดตรงกับในโค้ดหรือไม่ |
| `SQLSTATE[HY000] [1045] Access denied for user 'root'@'localhost'` | ระบุ Username หรือ Password ของฐานข้อมูลไม่ถูกต้อง | ตรวจสอบว่าใน XAMPP มีการตั้งรหัสผ่านของ `root` ไว้หรือไม่ |

---

## 7. แบบฝึกหัดท้ายบท
1. ทำไมเราจึงต้องกำหนด `PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION`? หากไม่กำหนดไว้จะเกิดอะไรขึ้นเมื่อคำสั่ง SQL ทำงานผิดพลาด?
2. เพราะเหตุใดเราจึงไม่ควรแสดงผล `$e->getMessage()` ตรงๆ ให้กับผู้ใช้งานทั่วไปบน Production Server?
