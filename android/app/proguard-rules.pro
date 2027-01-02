# WorkManager (reklam kütüphanesi kullanıyor) veritabanını çalışma anında kurar.
# R8 bu sınıfların kurucusunu silerse uygulama açılışta çöker.
-keep class * extends androidx.room.RoomDatabase { void <init>(); }