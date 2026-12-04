# Sınav Defteri iOS
Bu kaynak paketi mevcut paneli Capacitor ile iOS uygulamasına dönüştürür.
Uygulama içeriği pakete gömülüdür. İlk açılış için Netlify'dan sayfa indirilmez.
Bulut eşitleme ve hesap işlemleri internet gerektirir. Web tarayıcısındaki yerel
kayıtlar uygulamaya otomatik taşınmaz. Aynı hesapla giriş veya JSON yedeği kullanılır.

## Codemagic kurulumu
Paketin tamamını bir kaynak kod deposuna koyun. Codemagic'te bu depoyu ekleyip
codemagic.yaml iş akışını seçin. Apple Developer hesabında App ID ve App Store
Connect'te uygulama kaydı oluşturulmalıdır. Önerilen Bundle ID
app.sinavdefteri.panel olarak ayarlandı. Mevcut bir uygulama kaydı varsa onun
kimliğini capacitor.config.json, Xcode projesi ve codemagic.yaml içinde kullanın.

Codemagic'te App Store Connect entegrasyonunu “Sinav Defteri” adıyla ekleyin.
API anahtarının sertifika ve profil yönetimine uygun erişimi olmalıdır.
Anahtarları kaynak koduna eklemeyin. İlk derlemede uygulama simgesini ve
App Store Connect'teki beta test bilgilerini kontrol edin.

Codemagic imzalama sertifikası ve App Store dağıtım profilini hazırladıktan
sonra IPA üretir ve TestFlight'a yükler. Apple'ın işleme süreci ve gerekiyorsa
harici test incelemesi tamamlandıktan sonra test kullanıcıları davet edilir.

## Yerel hazırlama
mobile dizininde npm ci ve npm run sync komutları çalıştırılır.
Xcode ile arşivleme için macOS gerekir.
Bu paketin Linux ortamında web derlemesi ve Capacitor eşitlemesi yapıldı.
İmzalı iOS derlemesi ve gerçek iPhone kontrolleri henüz yapılmadı.
