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
![Müşteri Ekranı](musteripaneli.png)

### Admin Paneli ve Raporlar
![Admin Paneli](adminpaneli.png)

### Veritabanı Diyagramı
![Veritabanı Diyagramı](diagram.png)
