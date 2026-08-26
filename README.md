# 📚 Web Application Development with PHP, MySQL & Database Design

หลักสูตรการสอนและการเรียนรู้การพัฒนาเว็บแอปพลิเคชันด้วย **PHP**, **MySQL** และ **การออกแบบฐานข้อมูลเชิงสัมพันธ์ (Database Design)** จัดลำดับขั้นตอนตั้งแต่ปูพื้นฐานแนวคิด การออกแบบ การลงมือปฏิบัติจริง (CRUD Workshop) ไปจนถึงมาตรฐานความปลอดภัยระดับมืออาชีพ

---

## 🗺️ แผนการสอนและเนื้อหาหลักสูตร (Curriculum Roadmap)

| ขั้นตอน | หัวข้อบทเรียน | ระยะเวลา | เอกสารเนื้อหาการสอน |
| :---: | :--- | :---: | :--- |
| **ขั้นที่ 1** | **สถาปัตยกรรมระบบ & สภาพแวดล้อม**<br>Client-Server Architecture, วงจร PHP, ติดตั้งและตั้งค่า XAMPP | 30 นาที | 📖 [อ่านบทที่ 1: lessons/01-architecture-and-environment.md](lessons/01-architecture-and-environment.md) |
| **ขั้นที่ 2** | **หลักการออกแบบฐานข้อมูล (Database Design)**<br>Entity/Column/Types, PK & FK, Normalization, ออกแบบด้วย dbdiagram.io (DBML) | 60 นาที | 📖 [อ่านบทที่ 2: lessons/02-database-design-and-dbml.md](lessons/02-database-design-and-dbml.md) |
| **ขั้นที่ 3** | **สร้าง Database บน phpMyAdmin & SQL**<br>กำหนด Collation `utf8mb4_unicode_ci`, ใช้ Designer, คำสั่ง CRUD & JOIN | 45 นาที | 📖 [อ่านบทที่ 3: lessons/03-phpmyadmin-and-sql.md](lessons/03-phpmyadmin-and-sql.md) |
| **ขั้นที่ 4** | **เชื่อมต่อฐานข้อมูลด้วย PHP (PDO)**<br>ทำไมต้องใช้ PDO, DSN, PDO Options, การจัดการ Exception `try...catch` | 30 นาที | 📖 [อ่านบทที่ 4: lessons/04-php-pdo-connection.md](lessons/04-php-pdo-connection.md) |
| **ขั้นที่ 5** | **เวิร์กช็อปพัฒนาฟังก์ชัน CRUD ทีละส่วน**<br>พัฒนาหน้า Read, Create, Update, Delete สมบูรณ์แบบด้วย Bootstrap 5 | 120 นาที | 📖 [อ่านบทที่ 5: lessons/05-crud-workshop.md](lessons/05-crud-workshop.md) |
| **ขั้นที่ 6** | **มาตรฐานความปลอดภัย & ข้อควรระวัง**<br>ป้องกัน SQL Injection, ป้องกัน XSS ด้วย `htmlspecialchars()`, Server-side Validation | 45 นาที | 📖 [อ่านบทที่ 6: lessons/06-security-and-best-practices.md](lessons/06-security-and-best-practices.md) |

---

## 📁 โครงสร้างโปรเจกต์ (Project Directory)

```text
Web-Developmen-PHP-MySQL-Database/
├── lessons/                               # 📂 เอกสารเนื้อหาการสอนรายบทเรียน (Markdown)
│   ├── 01-architecture-and-environment.md
│   ├── 02-database-design-and-dbml.md
│   ├── 03-phpmyadmin-and-sql.md
│   ├── 04-php-pdo-connection.md
│   ├── 05-crud-workshop.md
│   └── 06-security-and-best-practices.md
├── config/                                # 📂 ไฟล์ตั้งค่าระบบและการเชื่อมต่อ
│   └── database.php                       # เชื่อมต่อฐานข้อมูลด้วย PDO
├── sql/                                   # 📂 สคริปต์ฐานข้อมูล
│   └── schema.sql                         # สคริปต์สร้าง Database, Tables และ Seed Data
├── .gitignore
└── README.md                              # สารบัญหลักสูตรและคู่มือการใช้งาน
```

---

## 🚀 การเริ่มต้นใช้งานสำหรับผู้เรียนและผู้สอน (Quick Start)

### 1. ติดตั้งสภาพแวดล้อม
- ติดตั้ง **XAMPP** (หรือ Laragon / Docker)
- เปิด XAMPP Control Panel แล้วกด **Start** ที่โมดูล **Apache** และ **MySQL**

### 2. นำเข้าฐานข้อมูล
1. เข้าเบราว์เซอร์ไปที่ `http://localhost/phpmyadmin`
2. ไปที่แท็บ **Import** (นำเข้า) หรือแท็บ **SQL**
3. รันไฟล์ [`sql/schema.sql`](sql/schema.sql) เพื่อสร้างฐานข้อมูล `inventory_db` พร้อมตารางและข้อมูลตัวอย่าง

### 3. ตั้งค่าการเชื่อมต่อ
ตรวจสอบและแก้ไขการเชื่อมต่อในไฟล์ [`config/database.php`](config/database.php) ให้ตรงกับสภาพแวดล้อมของคุณ

---

## 🔒 Security Best Practices
- ✅ ป้องกัน **SQL Injection** ด้วย **PDO Prepared Statements (Named Parameters)** 100%
- ✅ ป้องกัน **XSS (Cross-Site Scripting)** ด้วย **`htmlspecialchars()`** ในทุกจุดที่แสดงผลบน HTML
- ✅ เข้ารหัสรหัสผ่านด้วย **`password_hash()`** (Argon2 / BCRYPT)
- ✅ ตรวจสอบความถูกต้องของข้อมูลฝั่งเซิร์ฟเวอร์ (**Server-Side Validation**) เสมอ

---

## 📝 License
This course material and source code are open-source and available under the [MIT License](LICENSE).
