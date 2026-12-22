# Business Requirement Document (BRD)
## MyBOS dan CorSite — MVP Minimum Viable System

**Versi:** 0.1 Draft Baseline  
**Status:** Untuk validasi dan fine-tuning lapangan  
**Pemilik bisnis:** DS Global  
**Sistem:** MyBOS — Business Operating System  
**Website:** CorSite — Corporate Website

## 1. Tujuan Dokumen

Dokumen ini mendefinisikan kebutuhan minimum agar MyBOS dan CorSite dapat digunakan untuk mendukung proses lead, sales, quotation, sourcing, shipment, customer portal, dan monitoring invoice. Dokumen ini merupakan baseline awal dan dapat disempurnakan setelah uji coba dengan proses nyata perusahaan.

## 2. Tujuan Sistem

MyBOS harus menjadi pusat data operasional yang menghubungkan proses:

`Lead → Opportunity → Quotation → Order/Project → Shipment/Operation → Invoice → Monitoring`

CorSite berfungsi sebagai website publik dan portal customer yang mengambil data terbatas dari MyBOS melalui API.

## 3. Ruang Lingkup MVP

### 3.1 MyBOS

- User, role, permission, approval, dan audit trail.
- Master customer, supplier, contact, product, service, country, port, currency, dan Incoterms.
- Lead management dan sales activity.
- Opportunity/deal management.
- Quotation bilingual, multi-currency, bernomor otomatis, memiliki masa berlaku dan version control.
- Approval quotation, diskon, dan perubahan harga.
- Sourcing request dan supplier comparison sederhana.
- Shipment dasar untuk Air Freight, Ocean Freight, dan Drayage.
- Shipment milestone dan notifikasi dasar.
- Invoice inquiry dan aging receivable.
- Dashboard sales, quotation, shipment, dan invoice.

### 3.2 CorSite

- Halaman informasi layanan perusahaan.
- Form inquiry yang membuat lead di MyBOS.
- Customer portal bilingual.
- Undangan user customer.
- Melihat quotation, invoice, project/service status, dan shipment tracking.
- Download dokumen milik customer.
- Update data customer dengan log perubahan.
- Customer complaint/ticketing sederhana.

## 4. Di Luar Scope MVP

- Accounting penuh dan penggantian Soho Accounting.
- Bank integration dan payment reconciliation.
- Vendor bill dan expense management.
- Customs, warehouse, insurance, dan layanan tambahan lainnya.
- Integrasi carrier otomatis, jika API belum tersedia.
- Komisi salesperson dan target sales.
- Lead scoring dan AI automation.
- Two-factor authentication.
- Laporan laba-rugi dan cash flow penuh.

## 5. Profil Organisasi dan Operating Assumptions

| Item | Baseline |
|---|---|
| User internal awal | 15 |
| Target user tiga tahun | 50 |
| Site office | Jakarta, Indonesia; California, US |
| Pasar utama | US dan Uni Eropa |
| Pasar tambahan | Canada, Asia, China |
| Mata uang utama | USD |
| Multi-currency | Wajib didukung |
| Accounting saat ini | Soho Accounting |
| Server awal | DigitalOcean US |
| Rencana lokasi lanjutan | Jakarta atau Singapore |
| Backup minimum | Mingguan, weekend |
| Retention awal | Maksimal satu tahun, perlu konfigurasi per tipe data |

## 6. Modul dan Kebutuhan Fungsional

### 6.1 Identity, Role, dan Approval

Sistem harus menyediakan role Maker, Checker, dan Approval. Satu user dapat memiliki lebih dari satu role. Checker dan Approval dapat melihat margin/profit. Approval diperlukan untuk quotation, diskon, dan perubahan harga.

Aturan approval minimal:

- Customer tertentu atau kategori customer tertentu.
- Nilai quotation.
- Diskon.
- Margin di bawah batas minimum.
- Perubahan harga setelah approval.

Seluruh tindakan approval, penolakan, perubahan, dan komentar harus tercatat pada audit trail.

### 6.2 Master Data

Data minimum yang harus tersedia:

- Customer ID dan profil perusahaan.
- Supplier ID dan profil supplier.
- Contact person, jabatan, email, telepon, dan alamat.
- Produk: SKU, nama, kategori, deskripsi, origin, unit, packaging, MOQ, spesifikasi, cost, selling price, currency, dan dokumen.
- Service catalog: Air Freight, Ocean Freight, Drayage, dan jasa terkait.
- Negara, pelabuhan, currency, Incoterms, payment terms, dan status aktif/nonaktif.

Customer dan supplier boleh berasal dari entitas yang sama.

### 6.3 Lead dan CRM

Tahap lead minimum:

`Search → Input Lead → Hubungi → Lengkapi Data Jika Merespons`

Fungsi minimum:

- Input manual dan dari CorSite inquiry.
- Sumber lead.
- Owner/penanggung jawab.
- Riwayat telepon, email, meeting, dan catatan.
- Next Action wajib untuk setiap aktivitas sales.
- Reminder follow-up.
- Konversi ke opportunity/customer.

### 6.4 Opportunity

Tahap opportunity minimum:

`Profiling Hasil Lead → Buat Penawaran → Follow-up → Won/Lost`

Opportunity harus menyimpan customer/prospect, kebutuhan, nilai estimasi, owner, probabilitas opsional, next action, dan hubungan ke quotation.

### 6.5 Quotation

Quotation harus mendukung:

- Bahasa Indonesia atau Inggris.
- Multi-currency dengan USD sebagai default.
- Nomor quotation otomatis.
- Validitas default 30 hari atau berdasarkan tipe layanan.
- Product/service line item.
- Quantity, unit price, cost, discount, margin, freight, dan biaya tambahan.
- Payment term, Incoterms, delivery estimate, exclusions, dan terms and conditions.
- Status draft, submitted, negotiation, approved, rejected, expired, won, dan lost.
- Revisi dan version control.
- PDF quotation.
- Approval dan audit trail.

### 6.6 Sourcing

Sourcing request minimal harus dapat menyimpan spesifikasi barang, quantity, target price, customer, deadline, dan status. Sistem harus dapat membandingkan minimal dua supplier berdasarkan harga, MOQ, lead time, payment term, origin, dan rating supplier.

### 6.7 Shipment dan Operation

MVP mendukung Air Freight, Ocean Freight, dan Drayage. Shipment dapat memiliki banyak container/package dan menyimpan BL/AWB number.

Milestone awal:

`RFQ → Quotation → Booking Confirmed → Cargo Received → Documents Completed → ETD → In Transit → ETA → BL/AWB Released → Delivered → Closed`

Sistem harus mengirim notifikasi untuk ETD, ETA, delay, arrival, dan delivery. Tracking carrier otomatis menjadi extension point; update manual wajib tersedia pada MVP.

### 6.8 Invoice dan Finance Monitoring

MVP harus dapat menampilkan invoice atau invoice inquiry, payment term, due date, status pembayaran, dan aging receivable. Invoice dapat dibuat di MyBOS secara opsional atau direferensikan dari sistem eksternal.

MyBOS belum menggantikan Soho Accounting.

### 6.9 Customer Portal

Customer portal harus menyediakan login berbasis undangan, bilingual, dan pembatasan akses berdasarkan Customer ID. Fitur minimum:

- Melihat dan memperbarui data customer.
- Melihat quotation dan invoice miliknya.
- Melihat project/service status.
- Melihat shipment berdasarkan customer dan nomor BL/AWB.
- Download dokumen miliknya.
- Inquiry tagihan.
- Complaint/ticketing.
- Log perubahan data.

Secara teknis, satu Customer ID sebaiknya dapat memiliki lebih dari satu user portal, meskipun tahap awal dapat dimulai dengan satu user utama.

## 7. Kebutuhan Non-Fungsional

### Keamanan

- Role-based access control.
- SSO dengan Identity Provider yang akan ditentukan.
- Audit trail untuk perubahan data penting.
- Customer hanya dapat melihat data miliknya.
- Margin, harga beli, dan catatan internal tidak boleh terlihat oleh customer.
- HTTPS untuk deployment production.

### Kinerja dan Skalabilitas

- Mendukung minimal 15 user awal dan rancangan untuk 50 user.
- Data dapat dicari berdasarkan nomor customer, quotation, shipment, BL/AWB, invoice, dan contact.
- Dashboard harus menggunakan filter periode, customer, owner, status, dan site office jika diperlukan.

### Availability dan Backup

- Backup minimum satu kali seminggu pada weekend.
- Backup disimpan terpisah dari server aplikasi.
- Restore backup harus diuji secara berkala.
- Retention backup dan data harus dapat dikonfigurasi.

### Bahasa dan Branding

- MyBOS dan CorSite menggunakan identitas Gold, Navy, dan Monochrome.
- CorSite customer portal bilingual Indonesia-Inggris.
- Template quotation dapat menggunakan Bahasa Indonesia atau Inggris.

## 8. Integrasi

Integrasi yang direncanakan:

- CorSite inquiry form ke MyBOS.
- CorSite customer portal ke MyBOS melalui API.
- SSO Identity Provider.
- Soho Accounting pada tahap lanjutan.
- Carrier tracking pada tahap lanjutan atau jika API tersedia.
- Email, WhatsApp, dan Google Calendar sebagai extension tahap berikutnya.

## 9. Acceptance Criteria MVP

MVP dianggap berjalan apabila:

1. User dapat login dan memperoleh menu sesuai role.
2. Maker dapat membuat lead, activity, opportunity, quotation, sourcing request, dan shipment.
3. Checker/Approval dapat melakukan review, approve, reject, atau meminta revisi.
4. Sistem menyimpan audit trail untuk tindakan kritikal.
5. Quotation dapat dibuat dalam Bahasa Indonesia/Inggris dan multi-currency.
6. Quotation memiliki nomor otomatis, masa berlaku, PDF, dan version control.
7. Shipment dapat dicatat dengan BL/AWB, container/package, dan milestone.
8. Customer dapat diundang ke portal dan hanya melihat datanya sendiri.
9. Customer dapat melihat quotation, invoice, shipment, dokumen, dan membuat ticket.
10. Dashboard dasar menampilkan pipeline, quotation, shipment, dan aging receivable.
11. Backup database dapat dijalankan dan dipulihkan.
12. Data dummy dapat diganti dengan data nyata tanpa perubahan struktur besar.

## 10. Data Dummy Awal

Development akan menggunakan data dummy yang mewakili:

- Customer US, EU, Canada, Asia, dan China.
- Supplier produk kopi, spices, suplemen, gula kelapa, dan gula aren.
- Quotation USD, EUR, CAD, CNY, dan IDR.
- Shipment Air Freight, Ocean Freight, dan Drayage.
- User Maker, Checker, dan Approval dari Jakarta dan California.
- Invoice dengan status paid, partially paid, overdue, dan pending.

Data dummy harus diberi penanda `DEMO` atau `DUMMY` dan tidak boleh tercampur dengan data production.

## 11. Risiko dan Catatan

- Detail proses operasional freight forwarding belum final dan perlu validasi lapangan.
- Format quotation belum memiliki standar perusahaan.
- Aturan landed cost belum final.
- Provider SSO belum dipilih.
- Integrasi carrier bergantung pada ketersediaan API.
- Retention satu tahun mungkin tidak cukup untuk dokumen transaksi dan dispute; perlu kebijakan final.
- Integrasi Soho Accounting bukan bagian MVP.

## 12. Persetujuan dan Fine-Tuning

BRD ini menjadi baseline versi 0.1. Setelah prototype digunakan oleh perwakilan Sales, Operation, Finance, dan Management, kebutuhan akan dievaluasi melalui sesi user acceptance dan diperbarui menjadi BRD versi berikutnya.

Keputusan yang masih terbuka untuk tahap desain berikutnya adalah provider SSO, format nomor dokumen, format quotation final, detail approval matrix, kebijakan retention, dan prioritas integrasi carrier.
