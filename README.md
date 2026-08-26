# Web Application Development with PHP, MySQL & Database Design

Repository สำหรับโปรเจกต์และแบบฝึกหัดการพัฒนาเว็บแอปพลิเคชันด้วย **PHP**, **MySQL** และ **Database Design**

---

## 📌 ภาพรวมโปรเจกต์ (Overview)
- **ภาษาและเทคโนโลยี (Tech Stack):** PHP, MySQL / MariaDB, HTML5, CSS3, JavaScript, Bootstrap / Tailwind CSS
- **ระบบฐานข้อมูล (Database):** MySQL Database Design, Relational Schema, CRUD Operations
- **หัวข้อหลัก (Key Topics):**
  - Database Design & ER-Diagram (Normalized Tables, Relationships, Primary & Foreign Keys)
  - PHP & MySQL Connection (PDO / MySQLi)
  - CRUD System (Create, Read, Update, Delete)
  - Authentication & Session Management (Login/Register, Role-based Access)
  - Security Best Practices (Prepared Statements, SQL Injection Prevention, XSS Protection, Password Hashing)

---

## 📁 โครงสร้างโปรเจกต์ (Project Structure)
```text
.
├── config/             # ไฟล์เชื่อมต่อฐานข้อมูล และการตั้งค่าระบบ (Database connection & configs)
│   └── database.php
├── sql/                # สคริปต์สร้างฐานข้อมูลและตาราง (SQL schemas & seed data)
│   └── schema.sql
├── includes/           # Header, Footer, Navbar, Helper functions
├── assets/             # CSS, JavaScript, รูปภาพ (Images)
├── index.php           # หน้าหลัก (Home page / Dashboard)
└── README.md
```

---

## 🚀 การติดตั้งและใช้งาน (Getting Started)

### 1. Requirements
- Web Server (Apache / Nginx) เช่น XAMPP, Laragon, หรือ Docker
- PHP >= 8.0
- MySQL / MariaDB >= 5.7

### 2. ติดตั้งฐานข้อมูล (Database Setup)
1. เปิด **phpMyAdmin** หรือ MySQL CLI
2. สร้างฐานข้อมูลใหม่
3. นำเข้า (Import) ไฟล์ SQL จากโฟลเดอร์ `sql/schema.sql`

### 3. ตั้งค่าการเชื่อมต่อ (Configuration)
แก้ไขไฟล์การเชื่อมต่อฐานข้อมูลใน `config/database.php`:
```php
define('DB_HOST', 'localhost');
define('DB_USER', 'root');
define('DB_PASS', '');
define('DB_NAME', 'your_database_name');
```

---

## 🔒 Best Practices & Security
- ใช้วิธี **Prepared Statements** (`PDO` หรือ `MySQLi`) ทุกครั้งเพื่อป้องกัน **SQL Injection**
- เข้ารหัสรหัสผ่านด้วย `password_hash()` และตรวจสอบด้วย `password_verify()`
- กรองข้อมูล output ด้วย `htmlspecialchars()` เพื่อป้องกัน **XSS (Cross-Site Scripting)**
- ป้องกัน CSRF Token ในทุกแบบฟอร์มสำคัญ

---

## 📝 License
This project is open-source and available under the [MIT License](LICENSE).
