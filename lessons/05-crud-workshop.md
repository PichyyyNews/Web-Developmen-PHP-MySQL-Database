# ขั้นที่ 5: เวิร์กช็อปพัฒนาฟังก์ชัน CRUD ทีละส่วน (Step-by-Step Workshop)
> **ระยะเวลาโดยประมาณ:** 120 นาที  
> **เป้าหมาย:** สร้างระบบเว็บแอปพลิเคชันจัดการสินค้าและสต็อกแบบสมบูรณ์ ครบทั้ง 4 ฟังก์ชันหลัก: **C**reate (เพิ่ม), **R**ead (แสดงผล), **U**pdate (แก้ไข), **D**elete (ลบ) พร้อมตกแต่ง UI ด้วย Bootstrap 5

---

## 1. โครงสร้างโฟลเดอร์สำหรับโปรเจกต์ Workshop

จัดเตรียมโครงสร้างไฟล์ในโฟลเดอร์โปรเจกต์ของคุณดังนี้:

```text
my-inventory-app/
├── config/
│   └── database.php    # ไฟล์เชื่อมต่อ PDO (สร้างไว้แล้วในขั้นที่ 4)
├── index.php           # [Read] หน้ารายการสินค้าทั้งหมด
├── create.php          # [Create] หน้าแบบฟอร์มเพิ่มสินค้าใหม่
├── edit.php            # [Update] หน้าแก้ไขข้อมูลสินค้าเดิม
└── delete.php          # [Delete] สคริปต์ประมวลผลการลบข้อมูล
```

---

## 2. ส่วนที่ 1: Read (แสดงผลรายการสินค้า - `index.php`)

หน้านี้ทำหน้าที่ดึงข้อมูลสินค้าจากตาราง `products` และเชื่อมโยงกับ `categories` เพื่อนำมาแสดงในตาราง HTML พร้อมปุ่ม เพิ่ม/แก้ไข/ลบ

### 📄 โค้ดไฟล์ `index.php`:

```php
<?php
require_once __DIR__ . '/config/database.php';

// ดึงข้อมูลสินค้าพร้อมชื่อหมวดหมู่ด้วยคำสั่ง INNER JOIN
try {
    $sql = "SELECT 
                p.id, 
                p.name AS product_name, 
                p.price, 
                p.amount, 
                p.created_at,
                c.name AS category_name
            FROM `products` AS p
            INNER JOIN `categories` AS c ON p.category_id = c.id
            ORDER BY p.id DESC";

    $stmt = $pdo->query($sql);
    $products = $stmt->fetchAll();
} catch (PDOException $e) {
    die("เกิดข้อผิดพลาดในการโหลดข้อมูล: " . htmlspecialchars($e->getMessage()));
}
?>
<!DOCTYPE html>
<html lang="th">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ระบบจัดการสต็อกสินค้า (Inventory CRUD)</title>
    <!-- Bootstrap 5 CSS CDN -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body class="bg-light">

<div class="container my-5">
    <div class="card shadow-sm border-0">
        <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center py-3">
            <h4 class="mb-0"><i class="bi bi-box-seam me-2"></i>ระบบจัดการสต็อกสินค้า (CRUD Workshop)</h4>
            <a href="create.php" class="btn btn-light btn-sm fw-bold">
                <i class="bi bi-plus-circle me-1"></i> เพิ่มสินค้าใหม่
            </a>
        </div>

        <div class="card-body">
            <!-- แสดงข้อความแจ้งเตือน Flash Messages -->
            <?php if (isset($_GET['msg'])): ?>
                <?php if ($_GET['msg'] === 'created'): ?>
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="bi bi-check-circle-fill me-2"></i>เพิ่มสินค้าใหม่เรียบร้อยแล้ว!
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php elseif ($_GET['msg'] === 'updated'): ?>
                    <div class="alert alert-info alert-dismissible fade show" role="alert">
                        <i class="bi bi-info-circle-fill me-2"></i>อัปเดตข้อมูลสินค้าเรียบร้อยแล้ว!
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php elseif ($_GET['msg'] === 'deleted'): ?>
                    <div class="alert alert-warning alert-dismissible fade show" role="alert">
                        <i class="bi bi-trash-fill me-2"></i>ลบสินค้าออกจากระบบแล้ว!
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>
            <?php endif; ?>

            <!-- ตารางแสดงรายการสินค้า -->
            <div class="table-responsive">
                <table class="table table-hover table-striped align-middle mb-0">
                    <thead class="table-dark">
                        <tr>
                            <th scope="col" style="width: 80px;">รหัส</th>
                            <th scope="col">ชื่อสินค้า</th>
                            <th scope="col">หมวดหมู่</th>
                            <th scope="col" class="text-end">ราคา (บาท)</th>
                            <th scope="col" class="text-center">คงเหลือ</th>
                            <th scope="col" class="text-center" style="width: 180px;">จัดการ</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php if (count($products) > 0): ?>
                            <?php foreach ($products as $row): ?>
                                <tr>
                                    <td>#<?= htmlspecialchars($row['id']) ?></td>
                                    <td class="fw-semibold"><?= htmlspecialchars($row['product_name']) ?></td>
                                    <td>
                                        <span class="badge bg-secondary">
                                            <?= htmlspecialchars($row['category_name']) ?>
                                        </span>
                                    </td>
                                    <td class="text-end text-success fw-bold">
                                        <?= number_format($row['price'], 2) ?>
                                    </td>
                                    <td class="text-center">
                                        <?php if ($row['amount'] <= 5): ?>
                                            <span class="badge bg-danger"><?= htmlspecialchars($row['amount']) ?> ชิ้น (ใกล้หมด)</span>
                                        <?php else: ?>
                                            <span class="badge bg-success"><?= htmlspecialchars($row['amount']) ?> ชิ้น</span>
                                        <?php endif; ?>
                                    </td>
                                    <td class="text-center">
                                        <a href="edit.php?id=<?= $row['id'] ?>" class="btn btn-warning btn-sm me-1">
                                            <i class="bi bi-pencil-square"></i> แก้ไข
                                        </a>
                                        <a href="delete.php?id=<?= $row['id'] ?>" 
                                           class="btn btn-danger btn-sm" 
                                           onclick="return confirm('คุณแน่ใจหรือไม่ว่าต้องการลบสินค้านี้?');">
                                            <i class="bi bi-trash"></i> ลบ
                                        </a>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                        <?php else: ?>
                            <tr>
                                <td colspan="6" class="text-center text-muted py-4">
                                    <i class="bi bi-inbox fs-1 d-block mb-2"></i>ยังไม่มีรายการสินค้าในระบบ
                                </td>
                            </tr>
                        <?php endif; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
```

---

## 3. ส่วนที่ 2: Create (แบบฟอร์มเพิ่มสินค้าใหม่ - `create.php`)

ฟังก์ชันนี้ประกอบด้วย 2 ส่วนในไฟล์เดียวกัน:
1. ดึงรายการ Categories มาทำเป็น Dropdown `<select>`
2. เมื่อผู้ใช้กด Submit ฟอร์ม (Method `POST`) ให้รับค่าและใช้ **Prepared Statement** บันทึกลงฐานข้อมูล

### 📄 โค้ดไฟล์ `create.php`:

```php
<?php
require_once __DIR__ . '/config/database.php';

$errors = [];

// 1. ดึงรายชื่อหมวดหมู่ทั้งหมดมาแสดงใน Dropdown Select
try {
    $catStmt = $pdo->query("SELECT id, name FROM `categories` ORDER BY name ASC");
    $categories = $catStmt->fetchAll();
} catch (PDOException $e) {
    die("ไม่สามารถโหลดหมวดหมู่ได้: " . htmlspecialchars($e->getMessage()));
}

// 2. ตรวจสอบการส่งข้อมูลผ่าน Form POST
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $category_id = trim($_POST['category_id'] ?? '');
    $name        = trim($_POST['name'] ?? '');
    $price       = trim($_POST['price'] ?? '');
    $amount      = trim($_POST['amount'] ?? '');

    // Server-side Form Validation
    if (empty($name)) {
        $errors[] = "กรุณากรอกชื่อสินค้า";
    }
    if (empty($category_id)) {
        $errors[] = "กรุณาเลือกหมวดหมู่สินค้า";
    }
    if ($price === '' || !is_numeric($price) || $price < 0) {
        $errors[] = "ราคาสินค้าต้องเป็นตัวเลขที่มากกว่าหรือเท่ากับ 0";
    }
    if ($amount === '' || !is_numeric($amount) || $amount < 0) {
        $errors[] = "จำนวนสต็อกต้องเป็นจำนวนเต็มบวกหรือศูนย์";
    }

    // หากไม่มี Error ใดๆ ให้บันทึกข้อมูลด้วย Prepared Statements
    if (empty($errors)) {
        try {
            $sql = "INSERT INTO `products` (`category_id`, `name`, `price`, `amount`) 
                    VALUES (:category_id, :name, :price, :amount)";
            $stmt = $pdo->prepare($sql);
            $stmt->execute([
                ':category_id' => $category_id,
                ':name'        => $name,
                ':price'       => $price,
                ':amount'      => (int)$amount
            ]);

            // บันทึกสำเร็จ ให้ Redirect ไปที่หน้า index.php พร้อมส่ง query param แจ้งเตือน
            header("Location: index.php?msg=created");
            exit;
        } catch (PDOException $e) {
            $errors[] = "เกิดข้อผิดพลาดในการบันทึก: " . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="th">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>เพิ่มสินค้าใหม่ - Inventory CRUD</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body class="bg-light">

<div class="container my-5" style="max-width: 650px;">
    <div class="card shadow-sm border-0">
        <div class="card-header bg-success text-white py-3">
            <h4 class="mb-0"><i class="bi bi-plus-circle me-2"></i>เพิ่มสินค้าใหม่</h4>
        </div>
        <div class="card-body p-4">

            <!-- แสดงกล่อง Error หากกรอกข้อมูลไม่ถูกต้อง -->
            <?php if (!empty($errors)): ?>
                <div class="alert alert-danger">
                    <ul class="mb-0">
                        <?php foreach ($errors as $err): ?>
                            <li><?= htmlspecialchars($err) ?></li>
                        <?php endforeach; ?>
                    </ul>
                </div>
            <?php endif; ?>

            <form action="create.php" method="POST" novalidate>
                <div class="mb-3">
                    <label for="name" class="form-label fw-bold">ชื่อสินค้า <span class="text-danger">*</span></label>
                    <input type="text" class="form-control" id="name" name="name" 
                           value="<?= htmlspecialchars($_POST['name'] ?? '') ?>" required placeholder="เช่น คีย์บอร์ดไร้สาย">
                </div>

                <div class="mb-3">
                    <label for="category_id" class="form-label fw-bold">หมวดหมู่สินค้า <span class="text-danger">*</span></label>
                    <select class="form-select" id="category_id" name="category_id" required>
                        <option value="">-- กรุณาเลือกหมวดหมู่ --</option>
                        <?php foreach ($categories as $cat): ?>
                            <option value="<?= $cat['id'] ?>" 
                                <?= (isset($_POST['category_id']) && $_POST['category_id'] == $cat['id']) ? 'selected' : '' ?>>
                                <?= htmlspecialchars($cat['name']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label for="price" class="form-label fw-bold">ราคาขาย (บาท) <span class="text-danger">*</span></label>
                        <input type="number" step="0.01" class="form-control" id="price" name="price" 
                               value="<?= htmlspecialchars($_POST['price'] ?? '') ?>" required placeholder="0.00">
                    </div>

                    <div class="col-md-6 mb-3">
                        <label for="amount" class="form-label fw-bold">จำนวนสต็อก (ชิ้น) <span class="text-danger">*</span></label>
                        <input type="number" class="form-control" id="amount" name="amount" 
                               value="<?= htmlspecialchars($_POST['amount'] ?? '0') ?>" required placeholder="0">
                    </div>
                </div>

                <div class="d-flex justify-content-between align-items-center mt-4">
                    <a href="index.php" class="btn btn-outline-secondary">
                        <i class="bi bi-arrow-left me-1"></i> ย้อนกลับ
                    </a>
                    <button type="submit" class="btn btn-success px-4 fw-bold">
                        <i class="bi bi-save me-1"></i> บันทึกข้อมูล
                    </button>
                </div>
            </form>

        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
```

---

## 4. ส่วนที่ 3: Update (แก้ไขข้อมูลสินค้า - `edit.php`)

ขั้นตอนการทำงานของหน้าแก้ไข:
1. รับค่า `id` จาก URL เช่น `edit.php?id=1`
2. ดึงข้อมูลเดิมของสินค้ารหัสนั้นขึ้นมาเติมใน Form Value
3. เมื่อผู้ใช้กดปุ่มบันทึก ให้รันคำสั่ง `UPDATE products SET ... WHERE id = :id`

### 📄 โค้ดไฟล์ `edit.php`:

```php
<?php
require_once __DIR__ . '/config/database.php';

$errors = [];
$id = $_GET['id'] ?? null;

// ตรวจสอบว่าส่ง ID มาหรือไม่ และต้องเป็นตัวเลข
if (!$id || !is_numeric($id)) {
    header("Location: index.php");
    exit;
}

// 1. ดึงข้อมูลเดิมของสินค้าที่ต้องการแก้ไข
try {
    $stmt = $pdo->prepare("SELECT * FROM `products` WHERE id = :id");
    $stmt->execute([':id' => $id]);
    $product = $stmt->fetch();

    if (!$product) {
        die("ไม่พบสินค้ารหัสนี้ในระบบ <a href='index.php'>กลับหน้าหลัก</a>");
    }

    // ดึงหมวดหมู่ทั้งหมดสำหรับใส่ใน Dropdown
    $catStmt = $pdo->query("SELECT id, name FROM `categories` ORDER BY name ASC");
    $categories = $catStmt->fetchAll();
} catch (PDOException $e) {
    die("เกิดข้อผิดพลาดในการโหลดข้อมูล: " . htmlspecialchars($e->getMessage()));
}

// 2. ประมวลผลเมื่อกดส่งฟอร์มแก้ไข (POST)
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $category_id = trim($_POST['category_id'] ?? '');
    $name        = trim($_POST['name'] ?? '');
    $price       = trim($_POST['price'] ?? '');
    $amount      = trim($_POST['amount'] ?? '');

    // Validate
    if (empty($name))       $errors[] = "กรุณากรอกชื่อสินค้า";
    if (empty($category_id)) $errors[] = "กรุณาเลือกหมวดหมู่";
    if ($price === '' || !is_numeric($price) || $price < 0)  $errors[] = "ราคาต้องเป็นตัวเลขที่ถูกต้อง";
    if ($amount === '' || !is_numeric($amount) || $amount < 0) $errors[] = "จำนวนต้องเป็นตัวเลขที่ถูกต้อง";

    if (empty($errors)) {
        try {
            $sql = "UPDATE `products` 
                    SET `category_id` = :category_id, 
                        `name` = :name, 
                        `price` = :price, 
                        `amount` = :amount 
                    WHERE `id` = :id";
            $updateStmt = $pdo->prepare($sql);
            $updateStmt->execute([
                ':category_id' => $category_id,
                ':name'        => $name,
                ':price'       => $price,
                ':amount'      => (int)$amount,
                ':id'          => $id
            ]);

            header("Location: index.php?msg=updated");
            exit;
        } catch (PDOException $e) {
            $errors[] = "ไม่สามารถแก้ไขข้อมูลได้: " . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="th">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>แก้ไขข้อมูลสินค้า - Inventory CRUD</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body class="bg-light">

<div class="container my-5" style="max-width: 650px;">
    <div class="card shadow-sm border-0">
        <div class="card-header bg-warning text-dark py-3">
            <h4 class="mb-0"><i class="bi bi-pencil-square me-2"></i>แก้ไขข้อมูลสินค้า (รหัส #<?= htmlspecialchars($id) ?>)</h4>
        </div>
        <div class="card-body p-4">

            <?php if (!empty($errors)): ?>
                <div class="alert alert-danger">
                    <ul class="mb-0">
                        <?php foreach ($errors as $err): ?>
                            <li><?= htmlspecialchars($err) ?></li>
                        <?php endforeach; ?>
                    </ul>
                </div>
            <?php endif; ?>

            <form action="edit.php?id=<?= htmlspecialchars($id) ?>" method="POST">
                <div class="mb-3">
                    <label for="name" class="form-label fw-bold">ชื่อสินค้า</label>
                    <input type="text" class="form-control" id="name" name="name" 
                           value="<?= htmlspecialchars($_POST['name'] ?? $product['name']) ?>" required>
                </div>

                <div class="mb-3">
                    <label for="category_id" class="form-label fw-bold">หมวดหมู่สินค้า</label>
                    <select class="form-select" id="category_id" name="category_id" required>
                        <?php foreach ($categories as $cat): ?>
                            <?php 
                                $selected = (($_POST['category_id'] ?? $product['category_id']) == $cat['id']) ? 'selected' : '';
                            ?>
                            <option value="<?= $cat['id'] ?>" <?= $selected ?>>
                                <?= htmlspecialchars($cat['name']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label for="price" class="form-label fw-bold">ราคาขาย (บาท)</label>
                        <input type="number" step="0.01" class="form-control" id="price" name="price" 
                               value="<?= htmlspecialchars($_POST['price'] ?? $product['price']) ?>" required>
                    </div>

                    <div class="col-md-6 mb-3">
                        <label for="amount" class="form-label fw-bold">จำนวนคงเหลือ (ชิ้น)</label>
                        <input type="number" class="form-control" id="amount" name="amount" 
                               value="<?= htmlspecialchars($_POST['amount'] ?? $product['amount']) ?>" required>
                    </div>
                </div>

                <div class="d-flex justify-content-between align-items-center mt-4">
                    <a href="index.php" class="btn btn-outline-secondary">
                        <i class="bi bi-arrow-left me-1"></i> ยกเลิก
                    </a>
                    <button type="submit" class="btn btn-warning px-4 fw-bold">
                        <i class="bi bi-check-lg me-1"></i> บันทึกการแก้ไข
                    </button>
                </div>
            </form>

        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
```

---

## 5. ส่วนที่ 4: Delete (ลบสินค้า - `delete.php`)

สคริปต์นี้ไม่มีหน้า UI สำหรับแสดงผลโดยตรง แต่ทำหน้าที่เป็น Action Script รับ `id` มา ลบแถวข้อมูลในตาราง แล้วใช้ `header()` ส่งกลับไปยัง `index.php`

### 📄 โค้ดไฟล์ `delete.php`:

```php
<?php
require_once __DIR__ . '/config/database.php';

$id = $_GET['id'] ?? null;

// ตรวจสอบความถูกต้องของ ID
if ($id && is_numeric($id)) {
    try {
        $sql = "DELETE FROM `products` WHERE `id` = :id";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([':id' => $id]);

        // เมื่อลบเสร็จ ให้ Redirect กลับไปหน้า index.php พร้อมส่ง status ข้อความ
        header("Location: index.php?msg=deleted");
        exit;
    } catch (PDOException $e) {
        die("เกิดข้อผิดพลาดในการลบข้อมูล: " . htmlspecialchars($e->getMessage()));
    }
} else {
    // ถ้าไม่มี ID ส่งมา ให้ส่งกลับหน้าแรกทันที
    header("Location: index.php");
    exit;
}
```

---

## 6. สรุปภาพรวมการไหลของข้อมูล (CRUD Workflow Summary)

```text
[ index.php (Read) ] 
       │
       ├─── กดปุ่มเพิ่ม ────────► [ create.php ] ────(INSERT)───┐
       │                                                         │
       ├─── กดปุ่มแก้ไข ───────► [ edit.php?id=.. ] ─(UPDATE)───┼──► [ Database (MySQL) ]
       │                                                         │
       └─── กดยืนยันลบ ────────► [ delete.php?id=.. ] ─(DELETE)──┘
                                      │
                                (Redirect กลับ)
                                      ▼
                             [ index.php?msg=.. ]
```
