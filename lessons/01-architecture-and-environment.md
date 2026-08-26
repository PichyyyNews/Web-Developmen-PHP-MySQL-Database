# ขั้นที่ 1: สถาปัตยกรรมระบบเว็บและการเตรียมสภาพแวดล้อม (Web Architecture & Environment Setup)
> **ระยะเวลาโดยประมาณ:** 30 นาที  
> **เป้าหมาย:** เข้าใจภาพรวมการทำงานของ Web Application แบบ Client-Server, เข้าใจหน้าที่ของ Apache, PHP และ MySQL รวมถึงติดตั้งและเริ่มรันสภาพแวดล้อมจำลอง (XAMPP) ได้อย่างถูกต้อง

---

## 1. ภาพรวมสถาปัตยกรรม Client-Server (Web Architecture)

ในการพัฒนา Web Application ทั่วไป มีการแบ่งบทบาทการทำงานออกเป็น 2 ฝั่งหลัก ได้แก่ **ฝั่งลูกข่าย (Client/Frontend)** และ **ฝั่งแม่ข่าย (Server/Backend)**

```mermaid
sequenceDiagram
    autonumber
    actor User as ผู้ใช้งาน (User)
    participant Browser as Client (Web Browser)
    participant Apache as Web Server (Apache)
    participant PHP as PHP Engine
    participant DB as Database (MySQL)

    User->>Browser: พิมพ์ URL (เช่น http://localhost/products.php)
    Browser->>Apache: ส่ง HTTP Request ร้องขอไฟล์
    Apache->>PHP: ส่งต่อไฟล์ .php ให้ประมวลผล
    PHP->>DB: ส่งคำสั่ง SQL Query เพื่อขอข้อมูล
    DB-->>PHP: ส่งผลลัพธ์ข้อมูลกลับมา (Data Recordset)
    PHP->>PHP: แปลงข้อมูลเป็นเนื้อหา HTML / CSS / JS
    PHP-->>Apache: ส่งผลลัพธ์ HTML สำเร็จรูป
    Apache-->>Browser: ส่ง HTTP Response (HTML/CSS)
    Browser-->>User: แสดงผลหน้าเว็บ (Render UI)
```

### หน้าที่ของแต่ละส่วนประกอบ:
1. **Client (Web Browser):** เช่น Chrome, Edge, Safari ทำหน้าที่ส่งคำขอ (HTTP Request) และนำโค้ด HTML, CSS, JavaScript ที่ได้รับมา Render แสดงผลเป็นหน้าจอที่สวยงาม
2. **Web Server (Apache / Nginx):** ทำหน้าที่เป็นด่านหน้าคอยรับ Request ผ่านพอร์ต (ปกติคือพอร์ต 80 หรือ 443) และตัดสินใจว่า:
   - ถ้าเป็นไฟล์ธรรมดา (`.html`, `.css`, `.jpg`) จะส่งกลับทันที
   - ถ้าเป็นไฟล์สคริปต์ (`.php`) จะส่งต่อให้ PHP Engine ประมวลผล
3. **PHP Engine (Preprocessor):** ตัวแปลภาษาฝั่งเซิร์ฟเวอร์ (Server-Side Scripting) ทำหน้าที่รันตรรกะทางธุรกิจ (Business Logic), จัดการ Session, ตรวจสอบความถูกต้องของข้อมูล และติดต่อฐานข้อมูล
4. **Database Management System (MySQL / MariaDB):** ระบบจัดการฐานข้อมูลเชิงสัมพันธ์ ทำหน้าที่เก็บรักษาข้อมูลอย่างเป็นระบบ ค้นหา แก้ไข และคืนค่าข้อมูลตามคำสั่ง SQL

> [!NOTE]
> **ทำไมถึงดับเบิลคลิกเปิดไฟล์ `.php` โดยตรงไม่ได้?**  
> เพราะ Browser อ่านและประมวลผลโค้ดภาษา PHP ไม่ได้ Browser รู้จักเฉพาะ HTML/CSS/JS เท่านั้น ดังนั้นไฟล์ PHP ต้องถูกส่งผ่าน Web Server ให้ประมวลผลจนกลายเป็น HTML เสียก่อน

---

## 2. การเตรียมสภาพแวดล้อมด้วย XAMPP

**XAMPP** เป็นแพ็กเกจซอฟต์แวร์จำลองเซิร์ฟเวอร์แบบ All-in-one ที่รวม:
- **X** = Cross-Platform (รองรับ Windows, macOS, Linux)
- **A** = Apache (Web Server)
- **M** = MariaDB / MySQL (Database Server)
- **P** = PHP (Programming Language)
- **P** = Perl

---

## 3. ขั้นตอนการติดตั้งและเปิดใช้งาน XAMPP

1. **เปิด XAMPP Control Panel:**
   - ค้นหาโปรแกรม **XAMPP Control Panel** ในเครื่องของคุณ (แนะนำให้ Run as Administrator)
2. **เริ่มต้น Service ที่จำเป็น:**
   - กดปุ่ม **Start** ที่โมดูล **Apache** (สังเกตสถานะจะเปลี่ยนเป็นสีเขียว พร้อมแสดง Port เช่น 80, 443)
   - กดปุ่ม **Start** ที่โมดูล **MySQL** (สถานะจะเปลี่ยนเป็นสีเขียว พร้อมแสดง Port เช่น 3306)

![XAMPP Control Panel Example](https://raw.githubusercontent.com/PichyyyNews/Web-Developmen-PHP-MySQL-Database/main/assets/xampp-status.png)

---

## 4. โฟลเดอร์สำหรับรันโปรเจกต์ (Document Root)

บนระบบปฏิบัติการ Windows เมื่อติดตั้ง XAMPP โฟลเดอร์รากของเว็บเซิร์ฟเวอร์จะอยู่ที่:
```text
C:\xampp\htdocs\
```

- ทุกโฟลเดอร์หรือไฟล์ที่อยู่ใน `htdocs` จะสามารถเข้าถึงผ่าน Browser ได้ด้วยโดเมนจำลอง `http://localhost/`
- ตัวอย่าง: หากเราสร้างโฟลเดอร์ชื่อ `my-shop` ใน `C:\xampp\htdocs\my-shop\`  
  URL ที่ใช้เรียกคือ: `http://localhost/my-shop/`

---

## 5. การทดสอบสภาพแวดล้อม (Hands-on Practice)

### กิจกรรมที่ 1.1: ทดสอบ PHP Info
1. เข้าไปที่โฟลเดอร์โปรเจกต์ของคุณ
2. สร้างไฟล์ชื่อ `info.php`
3. เขียนโค้ดทดสอบดังนี้:

```php
<?php
// แสดงข้อมูลสถานะและเวอร์ชันของ PHP
phpinfo();
?>
```

4. เปิด Browser แล้วพิมพ์: `http://localhost/<ชื่อโฟลเดอร์โปรเจกต์>/info.php`
5. **ผลลัพธ์ที่คาดหวัง:** ต้องปรากฏหน้าตารางสีม่วง-น้ำเงิน แสดงรายละเอียดเวอร์ชัน PHP, ส่วนขยายที่เปิดใช้งาน (เช่น `pdo_mysql`)

### กิจกรรมที่ 1.2: ทดสอบเปิด phpMyAdmin
1. เปิด Browser แล้วไปที่ URL: `http://localhost/phpmyadmin`
2. **ผลลัพธ์ที่คาดหวัง:** เข้าสู่หน้าจอ Dashboard ของ phpMyAdmin สำหรับจัดการฐานข้อมูล MySQL ได้อย่างราบรื่น

---

## 6. ปัญหายอดฮิตและแนวทางแก้ไข (Troubleshooting)

| ปัญหา | สาเหตุที่พบบ่อย | แนวทางแก้ไข |
| :--- | :--- | :--- |
| **Apache Start ไม่ติด (Port 80 Conflict)** | มีโปรแกรมอื่นใช้งานพอร์ต 80 หรือ 443 อยู่ เช่น Skype, IIS หรือ VMware | 1. ใน XAMPP กดปุ่ม **Config** ของ Apache -> เลือก `httpd.conf`<br>2. ค้นหา `Listen 80` เปลี่ยนเป็น `Listen 8080`<br>3. เข้าใช้งานผ่าน `http://localhost:8080/` |
| **MySQL Start ไม่ติด (Port 3306 Conflict / Corrupted Data)** | มี MySQL ตัวอื่นที่เคยลงไว้รันค้างอยู่ หรือไฟล์ log เสียหาย | 1. ตรวจสอบใน Task Manager ปิด `mysqld.exe` ที่ค้างอยู่<br>2. เข้าไปที่ `xampp/mysql/data/` แบ็กอัปไว้ แล้วลบไฟล์ `ib_logfile0`, `ib_logfile1` ออก แล้ว Start ใหม่ |
| **ไฟล์ PHP ขึ้นโค้ดตรงๆ เป็นตัวหนังสือ** | เปิดไฟล์ด้วยการคลิกเปิดตรงๆ หรือไม่ได้รัน Apache | ต้องเปิดผ่าน URL `http://localhost/...` เท่านั้น |

---

## 7. แบบฝึกหัดท้ายบท (Checklist ทบทวน)
- [ ] อธิบายได้ว่าเมื่อพิมพ์ URL ใน Browser เกิดขั้นตอนอะไรขึ้นบ้างก่อนที่หน้าเว็บจะแสดงผล
- [ ] สตาร์ท Service ทั้ง Apache และ MySQL ใน XAMPP สำเร็จ
- [ ] สามารถสร้างไฟล์ PHP และรันผ่าน `http://localhost/` ได้สำเร็จ
- [ ] สามารถเข้าหน้า `http://localhost/phpmyadmin` ได้สำเร็จ
