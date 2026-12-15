# Tur Acentesi Otomasyonu (C# Windows Forms & SQL Server)

C# Windows Forms (.NET Framework 4.7.2) ve Microsoft SQL Server kullanılarak geliştirilmiş, Stored Procedure tabanlı Tur Acentesi Yönetim ve Rezervasyon Otomasyonu.

## Özellikler

### Müşteri Ekranı
- Aktif turları listeleme
- Bölge, ulaşım türü, tur türü, fiyat aralığı, anahtar kelime ve kontenjan durumuna göre çoklu filtreleme
- Seçili tura rezervasyon oluşturma (otomatik kontenjan kontrolü ve düşümü)

### Admin Paneli
- SHA2_256 ile şifrelenmiş güvenli admin girişi
- Tur ekleme, güncelleme ve silme (rezervasyonu bulunan turlar veri bütünlüğü için pasife alınır)
- Yapılan tüm rezervasyonları listeleme

## Kullanılan Teknolojiler
- **Dil / Arayüz:** C# Windows Forms (.NET Framework 4.7.2)
- **Veritabanı:** Microsoft SQL Server (SSMS)
- **Veri Erişimi:** ADO.NET (`System.Data.SqlClient`), Stored Procedures, Views

## Kurulum

### 1. Veritabanı Kurulumu
1. SQL Server Management Studio (SSMS) uygulamasını açın.
2. Proje klasöründeki `TurAcentesi_Veritabani.sql` dosyasını açıp çalıştırın (**F5**).
3. `TurAcentesiDB` veritabanı, tablolar, örnek veriler ve stored procedure'ler otomatik olarak oluşturulacaktır.

### 2. Proje Ayarları
1. Projeyi Visual Studio ile açın (`TurAcentesi.sln`).
2. `App.config` dosyasındaki `Data Source` değerini kendi SQL Server sunucu adınıza göre güncelleyin (varsayılan: `localhost`):
   ```xml
   <add name="TurAcentesiDBConnectionString"
        connectionString="Data Source=localhost;Initial Catalog=TurAcentesiDB;Integrated Security=True;"
        providerName="System.Data.SqlClient" />
   ```
3. **F5** ile projeyi başlatın.

## Varsayılan Admin Giriş Bilgileri
- **Kullanıcı Adı:** `admin`
- **Şifre:** `admin123`
## Ekran Görüntüleri

### Müşteri Ekranı
![Müşteri Ekranı](<img width="1282" height="830" alt="Ekran görüntüsü 2026-12-15 102829" src="https://github.com/user-attachments/assets/03bccf1a-3927-4b24-a53f-8b75545a32f0" />)

### Admin Paneli ve Raporlar
![Admin Paneli](<img width="1283" height="857" alt="Ekran görüntüsü 2026-12-15 102848" src="https://github.com/user-attachments/assets/31ebc929-ba6a-4e85-9b4b-b83f86e620b2" />)

![Veritabanı Diyagramı](<img width="1197" height="788" alt="Ekran görüntüsü 2026-12-15 102927" src="https://github.com/user-attachments/assets/90fe2518-4171-4e09-a9db-f678ce30844f" />)
