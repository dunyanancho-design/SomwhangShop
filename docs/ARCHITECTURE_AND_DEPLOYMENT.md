# สถาปัตยกรรมและการติดตั้ง SomwhangShop

เอกสารนี้อธิบายโครงสร้างระบบ วิธีติดตั้งและรัน และการดูแลรักษา ตามรูปแบบที่ใช้งานจริงในปัจจุบัน ซึ่งเลือกให้ **ต้นทุนต่ำที่สุดในระยะเริ่มต้น** ส่วนวิธีใช้งานโปรแกรมอยู่ที่ [USER_GUIDE.md](USER_GUIDE.md)

## สารบัญ

1. [ภาพรวมและเหตุผลการออกแบบ](#1-ภาพรวมและเหตุผลการออกแบบ)
2. [แผนภาพสถาปัตยกรรม](#2-แผนภาพสถาปัตยกรรม)
3. [โครงสร้างโค้ด](#3-โครงสร้างโค้ด)
4. [การติดตั้งครั้งแรก](#4-การติดตั้งครั้งแรก)
5. [การตั้งค่า secrets](#5-การตั้งค่า-secrets)
6. [Cloudflare Tunnel และโดเมน](#6-cloudflare-tunnel-และโดเมน)
7. [การดูแลและแก้ปัญหา](#7-การดูแลและแก้ปัญหา)
8. [การอัปเดตเวอร์ชัน](#8-การอัปเดตเวอร์ชัน)
9. [ข้อจำกัดและแนวทางพัฒนาต่อ](#9-ข้อจำกัดและแนวทางพัฒนาต่อ)

---

## 1. ภาพรวมและเหตุผลการออกแบบ

ระบบทั้งหมดรันบน **PC เครื่องเดียว (Windows 11)** ประกอบด้วยโปรแกรมเว็บ `SomwhangShop.exe` ฐานข้อมูล MySQL และตัวเชื่อมต่อ Cloudflare Tunnel ผู้ใช้เข้าถึงผ่านโดเมนของร้าน

| การตัดสินใจ | เหตุผล |
|---|---|
| รันบน PC ของร้านเอง | ไม่เสียค่าเช่าเซิร์ฟเวอร์รายเดือน เหมาะกับช่วงที่ปริมาณออเดอร์ยังไม่สูง |
| Cloudflare Tunnel | ไม่ต้องขอ IP จริง ไม่ต้องเปิดพอร์ตที่เราเตอร์ ได้ HTTPS บนโดเมนของร้าน |
| ฐานข้อมูลบนเครื่องเดียวกัน | ลดความหน่วงและลดต้นทุน ไม่ต้องมีบริการฐานข้อมูลแยก |
| Blazor Server (.NET 10) | เขียนทั้งหน้าจอและตรรกะด้วย C# ภาษาเดียว ดูแลง่ายสำหรับทีมเล็ก |

ต้นทุนหลักจึงเหลือค่าโดเมน ค่าไฟ และอินเทอร์เน็ต (ตรวจเงื่อนไขและแผนล่าสุดของ Cloudflare ที่เว็บไซต์ผู้ให้บริการ)

---

## 2. แผนภาพสถาปัตยกรรม

```mermaid
flowchart LR
    U["ลูกค้า / เจ้าหน้าที่<br/>(เบราว์เซอร์)"] -->|HTTPS| CF["Cloudflare<br/>โดเมน + SSL"]
    W["LINE / Facebook<br/>Webhook"] -->|HTTPS| CF
    CF ---|"Tunnel (เชื่อมออกจากเครื่อง)"| CT

    subgraph PC["PC Windows 11 (เครื่องเดียว)"]
        CT["cloudflared"] --> APP["SomwhangShop.exe<br/>Blazor Server / Kestrel"]
        APP --> DB[("MySQL 8.0<br/>localhost")]
        APP --> FS["รูปภาพและไฟล์สำรอง<br/>(โฟลเดอร์ของโปรแกรม)"]
    end

    APP -->|HTTPS ขาออก| EXT["Thunder API (ตรวจสลิป)<br/>Telegram Bot / SMTP อีเมล"]
```

**ทิศทางการเชื่อมต่อ:** `cloudflared` สร้างการเชื่อมต่อ **ขาออก** ไปหา Cloudflare จึงไม่ต้องเปิดพอร์ตขาเข้าบนเราเตอร์ ทราฟฟิกจากอินเทอร์เน็ตเข้ามาที่ Cloudflare แล้วถูกส่งต่อลงมาที่โปรแกรมบนพอร์ตภายในเครื่อง

---

## 3. โครงสร้างโค้ด

| โฟลเดอร์ | หน้าที่ |
|---|---|
| `Components/Pages`, `Components/Layout` | หน้าจอ Blazor ทั้งฝั่งลูกค้าและแอดมิน (26 หน้า) |
| `Services` | ตรรกะทางธุรกิจ เช่น `OrderService` (สั่งซื้อ), `ShippingService` (ค่าส่ง), `SlipVerificationService` (ตรวจสลิป), `StatsService` (สถิติ), `BackupService` (สำรองข้อมูล), `EmailService`, `TelegramService` |
| `Controllers` | รับ Webhook จาก LINE และ Facebook |
| `Data` | `SomwhangShopContext` (EF Core DbContext) |
| `Models` | Entity เช่น `Order`, `OrderItem`, `Product`, `Shop`, `ShippingTier`, `SlipTransaction`, `SlipAuditLog` |
| `Migrations` | EF Core Migration |
| `docs` | เอกสาร และ `schema.sql` (โครงสร้างตาราง ไม่มีข้อมูล) |

**เทคโนโลยี:** .NET 10, Blazor Server, Entity Framework Core 9 (Pomelo MySQL), MySQL 8.0, MailKit, EPPlus, MySqlBackup.NET

**ฐานข้อมูล:** MySQL 22 ตาราง ครอบคลุม ร้านค้า สินค้า ออเดอร์ การจัดส่ง สลิป นายหน้า สถิติเข้าชม และการตั้งค่าบอท ดูโครงสร้างทั้งหมดใน [`schema.sql`](schema.sql)

### การไหลของข้อมูลหลัก: การสั่งซื้อ

```mermaid
sequenceDiagram
    participant C as ลูกค้า
    participant A as SomwhangShop
    participant T as Thunder API
    participant D as MySQL
    participant G as Telegram
    C->>A: ยืนยันการสั่งซื้อ + แนบสลิป
    A->>T: ตรวจสลิป (ยอด, ชื่อผู้รับ)
    T-->>A: ผลการตรวจ
    A->>D: บันทึกผลตรวจ (Audit Log)
    alt สลิปผ่าน
        A->>D: Transaction: ตรวจราคา, คำนวณค่าส่ง, บันทึกออเดอร์, ตัดสต็อก
        A-->>G: แจ้งเตือนออเดอร์ใหม่
        A-->>C: หน้าสั่งซื้อสำเร็จ
    else สลิปไม่ผ่าน
        A-->>C: แสดงเหตุผล ให้แนบใหม่
    end
```

---

## 4. การติดตั้งครั้งแรก

### 4.1 สิ่งที่ต้องมี

- Windows 11 (แนะนำให้เป็นเครื่องที่เปิดตลอด และตั้งค่าไม่ให้หลับ/ไฮเบอร์เนต)
- [.NET 10 SDK](https://dotnet.microsoft.com/download) (สำหรับ build) หรือ .NET 10 Runtime (สำหรับรัน)
- MySQL Community Server 8.0
- [cloudflared](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/) และบัญชี Cloudflare ที่มีโดเมน

### 4.2 สร้างฐานข้อมูล

เปิด MySQL client แล้วสร้างฐานข้อมูลและผู้ใช้เฉพาะสำหรับโปรแกรม (ไม่ควรใช้บัญชี `root` ให้โปรแกรม)

```sql
CREATE DATABASE somwhangshop;
CREATE USER 'somwhang_app'@'localhost' IDENTIFIED BY '<ตั้งรหัสผ่านที่คาดเดายาก>';
GRANT ALL PRIVILEGES ON somwhangshop.* TO 'somwhang_app'@'localhost';
FLUSH PRIVILEGES;
```

นำเข้าโครงสร้างตาราง

```powershell
mysql -u somwhang_app -p somwhangshop < docs\schema.sql
```

หรือใช้ EF Core Migration (ต้องมี `dotnet-ef`)

```powershell
dotnet tool install --global dotnet-ef
dotnet ef database update
```

### 4.3 ตั้งค่าโปรแกรม

คัดลอก `appsettings.example.json` เป็น `appsettings.json` แล้วใส่ค่าจริงตามหัวข้อ [การตั้งค่า secrets](#5-การตั้งค่า-secrets) **ห้ามนำไฟล์ที่มีค่าจริงขึ้น Git**

### 4.4 Build และรัน

สำหรับใช้งานจริงแนะนำ build แบบ Release ไปยังโฟลเดอร์แยกจากโฟลเดอร์ที่พัฒนา

```powershell
dotnet publish -c Release -o C:\SomwhangShop\app
cd C:\SomwhangShop\app
$env:ASPNETCORE_URLS = "http://localhost:5000"
.\SomwhangShop.exe
```

หน้าต่างโปรแกรมจะแสดงสถานะ (จำนวนผู้ใช้ออนไลน์ สถานะร้าน บอท ระบบตรวจสลิป และจำนวนสินค้า) กด `S` เพื่อดูสถานะอีกครั้ง `C` เพื่อล้างหน้าจอ และ `Ctrl+C` เพื่อปิดโปรแกรม

> **หมายเหตุ** ปัจจุบันร้านรันจากโฟลเดอร์ `bin\Debug\net10.0\` ซึ่งใช้งานได้ แต่เป็นเวอร์ชัน Debug ที่ช้ากว่า และไฟล์จะถูกเขียนทับทุกครั้งที่ build ในเครื่องพัฒนา จึงแนะนำให้เปลี่ยนไปใช้โฟลเดอร์ publish แบบ Release ตามข้างต้น

---

## 5. การตั้งค่า secrets

ค่าต่อไปนี้เป็นความลับ **ต้องไม่อยู่ใน Git** เก็บไว้ในไฟล์ `appsettings.json` ที่อยู่เฉพาะบนเครื่องเซิร์ฟเวอร์ หรือในตัวแปรสภาพแวดล้อม (Environment Variable)

| คีย์ | ใช้ทำอะไร |
|---|---|
| `ConnectionStrings:DefaultConnection` | การเชื่อมต่อ MySQL |
| `AdminSettings:Password` | รหัสผ่านเข้าหลังบ้าน (ตั้งให้ยาวและคาดเดายาก) |
| `EmailSettings:SenderEmail`, `SenderPassword`, `SenderName`, `Host`, `Port` | อีเมลผู้ส่ง (ใช้ App Password ไม่ใช่รหัสผ่านหลัก) |
| `TelegramSettings:BotToken`, `ChatId` | แจ้งเตือนออเดอร์ใหม่ |
| `Facebook:VerifyToken` | ใช้ยืนยัน Webhook ของ Facebook |

> **ค่าของระบบตรวจสลิป (Thunder API)** ไม่ได้ตั้งในไฟล์ แต่ตั้งในหน้า **ตั้งค่าสลิป** ของหลังบ้านแยกตามร้าน (API URL, API Token, คีย์เวิร์ดชื่อร้าน และเลขพร้อมเพย์) และเก็บในตาราง `slipconfigs` ของฐานข้อมูล ดังนั้น **ไฟล์สำรองฐานข้อมูลมี Token นี้อยู่ด้วย** ต้องเก็บไฟล์สำรองเป็นความลับ ตรวจ API URL ที่ถูกต้องกับเอกสารล่าสุดของ Thunder ก่อนตั้งค่า

ตัวอย่าง `appsettings.example.json` (ค่าเป็นตัวอย่าง ไม่ใช่ค่าจริง)

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Port=3306;Database=somwhangshop;User=somwhang_app;Password=CHANGE_ME;"
  },
  "AdminSettings": { "Password": "CHANGE_ME" },
  "EmailSettings": {
    "SenderEmail": "your-shop@example.com",
    "SenderPassword": "CHANGE_ME_APP_PASSWORD",
    "SenderName": "SomwhangShop",
    "Host": "smtp.gmail.com",
    "Port": "587"
  },
  "TelegramSettings": { "BotToken": "CHANGE_ME", "ChatId": "CHANGE_ME" },
  "Facebook": { "VerifyToken": "CHANGE_ME_LONG_RANDOM" }
}
```

**ใช้ตัวแปรสภาพแวดล้อมแทนไฟล์** (ระดับเครื่อง ใช้ `__` แทน `:`)

```powershell
setx /M ConnectionStrings__DefaultConnection "Server=localhost;Port=3306;Database=somwhangshop;User=somwhang_app;Password=<รหัสผ่าน>;"
setx /M AdminSettings__Password "<รหัสผ่านแอดมิน>"
```

ในเครื่องพัฒนา ใช้ User Secrets แทนการเขียนค่าลงไฟล์

```powershell
dotnet user-secrets init
dotnet user-secrets set "AdminSettings:Password" "<รหัสผ่านแอดมิน>"
```

**ข้อควรปฏิบัติ**

- ตั้ง `.gitignore` ให้ไม่รวม `appsettings.json` และ `appsettings.*.json` ที่มีค่าจริง
- ห้ามอัปโหลดไฟล์ dump ฐานข้อมูลที่มีข้อมูลจริงขึ้น Git ใช้ `docs/schema.sql` ซึ่งมีเฉพาะโครงสร้าง
- หาก token หรือรหัสผ่านใดเคยเผยแพร่ ให้ถือว่ารั่วไหลแล้ว ต้อง **เพิกถอนและออกใหม่** (ลบออกจากไฟล์อย่างเดียวไม่พอ เพราะยังอยู่ในประวัติ Git)

---

## 6. Cloudflare Tunnel และโดเมน

ขั้นตอนโดยสรุป (ตรวจรายละเอียดล่าสุดที่เอกสารของ Cloudflare)

1. เพิ่มโดเมนเข้า Cloudflare และเปลี่ยน Name Server ตามที่ Cloudflare กำหนด
2. ติดตั้ง `cloudflared` บนเครื่องเซิร์ฟเวอร์ แล้วเข้าสู่ระบบและสร้าง Tunnel

   ```powershell
   cloudflared tunnel login
   cloudflared tunnel create somwhangshop
   cloudflared tunnel route dns somwhangshop shop.example.com
   ```

3. สร้างไฟล์ `config.yml` ชี้ไปที่พอร์ตของโปรแกรม

   ```yaml
   tunnel: <TUNNEL_ID>
   credentials-file: C:\Users\<user>\.cloudflared\<TUNNEL_ID>.json
   ingress:
     - hostname: shop.example.com
       service: http://localhost:5000
     - service: http_status:404
   ```

4. ติดตั้งเป็นบริการของ Windows เพื่อให้ทำงานเองหลังเปิดเครื่อง

   ```powershell
   cloudflared service install
   ```

5. ตั้งค่า Webhook ของ LINE และ Facebook ให้ใช้ URL ที่ขึ้นต้นด้วยโดเมนของร้าน (หน้าตั้งค่าบอทในหลังบ้านแสดง Webhook URL ให้คัดลอก)

---

## 7. การดูแลและแก้ปัญหา

### 7.1 ให้โปรแกรมเปิดเองหลังรีสตาร์ต

โปรแกรมมีหน้าต่างสถานะแบบ Console จึงไม่เหมาะกับการติดตั้งเป็น Windows Service โดยตรง แนะนำให้ใช้ **Task Scheduler** สร้างงานที่รัน `SomwhangShop.exe` ตอน **เมื่อเข้าสู่ระบบ (At log on)** หรือเมื่อเปิดเครื่อง พร้อมตั้งให้เครื่อง Login อัตโนมัติ และตั้ง "Restart on failure" ส่วน `cloudflared` และ MySQL ติดตั้งเป็นบริการอยู่แล้ว จึงเริ่มเองได้

### 7.2 ตรวจสุขภาพระบบ

| รายการ | วิธีตรวจ |
|---|---|
| โปรแกรมทำงานอยู่ | ดูหน้าต่าง Console หรือเปิด `http://localhost:5000` บนเครื่องเซิร์ฟเวอร์ |
| MySQL ทำงานอยู่ | บริการ `MySQL80` ใน Windows Services และบรรทัด Cart System บน Console ต้องขึ้น "พร้อมขาย" |
| Tunnel ทำงานอยู่ | บริการ `cloudflared` ใน Windows Services หรือดูสถานะใน Cloudflare Zero Trust Dashboard |
| เปิดจากภายนอกได้ | เปิดโดเมนของร้านจากอินเทอร์เน็ตมือถือ (ไม่ใช้ Wi-Fi เดียวกัน) |

### 7.3 ปัญหาที่พบบ่อย

| อาการ | สาเหตุที่เป็นไปได้ | วิธีแก้ |
|---|---|---|
| เข้าโดเมนไม่ได้ (Cloudflare error 1033 / 502) | `cloudflared` หยุด หรือโปรแกรมเว็บไม่ได้รัน | เริ่มบริการ `cloudflared` และเปิดโปรแกรมใหม่ |
| หน้าเว็บขึ้นแต่ข้อมูลว่าง / error | MySQL หยุด หรือรหัสผ่านใน connection string เปลี่ยน | เริ่มบริการ MySQL ตรวจ `ConnectionStrings__DefaultConnection` |
| ใช้งานได้บางช่วงแล้วหาย | เครื่องเข้าสู่โหมดหลับ หรือ Windows Update รีสตาร์ต | ปิดโหมดหลับ ตั้งช่วงเวลา Active Hours และเปิดโปรแกรมให้อัตโนมัติ (ข้อ 7.1) |
| ตรวจสลิปไม่ได้ | Token ผิด/หมดอายุ หรือเครื่องออกอินเทอร์เน็ตไม่ได้ | ตรวจหน้า **ตั้งค่าสลิป** และการเชื่อมต่ออินเทอร์เน็ต |
| บอทไม่ตอบ | Webhook URL ไม่ตรงกับโดเมนปัจจุบัน | ตั้งค่า Webhook ใน LINE Developers / Facebook Developer ใหม่ |

### 7.4 การสำรองข้อมูล

- ใช้ปุ่ม **Backup Data** ในหลังบ้านเป็นประจำ (ฐานข้อมูล + รูปภาพ เก็บย้อนหลัง 15 วัน)
- **คัดลอกไฟล์สำรองออกจากเครื่องเซิร์ฟเวอร์** ไปยังที่เก็บอื่น (external drive หรือ cloud) อย่างน้อยสัปดาห์ละครั้ง
- เมื่อเรียกคืน: นำเข้าไฟล์ `.sql` ด้วย `mysql -u <user> -p somwhangshop < backup.sql` และคัดลอกโฟลเดอร์รูปภาพกลับ แล้วทดสอบการกู้คืนบนเครื่องอื่นก่อนอย่างน้อยหนึ่งครั้ง

### 7.5 ความพร้อมใช้งานของเครื่อง

- ใช้ UPS หรืออย่างน้อยปลั๊กกันไฟกระชาก และตั้ง BIOS ให้เปิดเครื่องเองเมื่อไฟกลับ (Restore on AC Power Loss)
- ตั้งเวลาอัปเดต Windows นอกเวลาขาย
- ตรวจพื้นที่ดิสก์เป็นระยะ เพราะรูปสลิปและไฟล์สำรองสะสมขึ้นเรื่อย ๆ

---

## 8. การอัปเดตเวอร์ชัน

1. สำรองข้อมูลจากหลังบ้านและคัดลอกไฟล์สำรองออกนอกเครื่อง
2. (ถ้าเป็นไปได้) แจ้งปิดร้านชั่วคราวด้วยสวิตช์ **ปิดปรับปรุง** ที่หน้าสถิติ
3. ดึงโค้ดใหม่ `git pull`
4. หากมี Migration ใหม่ ให้รัน `dotnet ef database update` (โปรแกรม **ไม่รัน Migration อัตโนมัติ** ตอนเริ่มต้น)
5. `dotnet publish -c Release -o C:\SomwhangShop\app_new` แล้วคัดลอกไฟล์ตั้งค่า (`appsettings.json` หรือใช้ตัวแปรสภาพแวดล้อมที่ตั้งไว้ระดับเครื่อง) และโฟลเดอร์รูปภาพจากโฟลเดอร์เดิมมายังโฟลเดอร์ใหม่
6. ปิดโปรแกรมเดิม สลับโฟลเดอร์ และเปิดโปรแกรมใหม่ ตรวจสถานะบน Console
7. ทดสอบสั่งซื้อและตรวจสลิปด้วยออเดอร์จริงจำนวนเล็กน้อย แล้วเปิดร้านกลับ

---

## 9. ข้อจำกัดและแนวทางพัฒนาต่อ

**ข้อจำกัดของสถาปัตยกรรมปัจจุบัน**

- ระบบทั้งหมดอยู่บนเครื่องเดียว หากไฟดับ อินเทอร์เน็ตหลุด หรือเครื่องเสีย ร้านจะปิดจนกว่าจะแก้ไขเสร็จ
- ไม่มีสำเนาแบบเรียลไทม์ของฐานข้อมูล การกู้คืนพึ่งไฟล์สำรองล่าสุด
- ระบบหลังบ้านใช้รหัสผ่านเดียวร่วมกัน ยังไม่มีบัญชีผู้ใช้แยกรายบุคคลและบันทึกว่าใครทำอะไร
- ยังไม่มีชุดทดสอบอัตโนมัติ

**แผนพัฒนาต่อ**

| ลำดับ | หัวข้อ | แนวทาง |
|---|---|---|
| 1 | ความปลอดภัยหลังบ้าน | เปลี่ยนเป็น ASP.NET Core Authentication แยกบัญชีผู้ใช้ จำกัดจำนวนครั้งที่ลองรหัส |
| 2 | ความปลอดภัย Webhook | ตรวจลายเซ็นของ LINE และ Facebook ทุกคำขอ |
| 3 | การจัดการความลับ | ใช้ User Secrets / ตัวแปรสภาพแวดล้อมทั้งหมด ไม่เก็บค่าลับในไฟล์ใน Git |
| 4 | ที่เก็บไฟล์สำรอง | แยกไฟล์สำรองออกจากพื้นที่ที่เว็บเข้าถึงได้ และส่งสำเนาขึ้น cloud อัตโนมัติ |
| 5 | คุณภาพโค้ด | รวมการเข้าถึงข้อมูลให้ใช้ EF Core แนวทางเดียว เพิ่ม Unit Test ของการคำนวณค่าส่งและการตัดสต็อก |
| 6 | รองรับหลายร้านเต็มรูปแบบ | หน้าประวัติสลิปและตั้งค่าสลิปให้ดึงรายการร้านจากฐานข้อมูล แทนการกำหนดไว้ในหน้า |
| 7 | ความพร้อมใช้งาน | เมื่อออเดอร์เพิ่มขึ้น ย้ายไป VPS/Cloud VM และใช้ฐานข้อมูลที่มีสำรองอัตโนมัติ |

> **ข้อควรระวังเมื่อย้ายไป Linux:** ไฟล์ `schema.sql` ใช้ชื่อตารางตัวพิมพ์เล็ก ขณะที่โค้ดบางส่วนใช้คำสั่ง SQL เขียนชื่อตารางแบบตัวพิมพ์ใหญ่ต้นคำ (เช่น `Products`, `Orders`) บน Windows ไม่มีปัญหา แต่ MySQL บน Linux แยกตัวพิมพ์เล็ก/ใหญ่เป็นค่าเริ่มต้น จึงต้องตรวจสอบหรือตั้งค่า `lower_case_table_names` ก่อนย้าย
