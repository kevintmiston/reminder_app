# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# SQFLite & Database
-keep class com.tekartik.sqflite.** { *; }
-keep class com.tekartik.sqflite.SqflitePlugin { *; }

# Pertahankan nama class Model Anda (sesuaikan package name)
# Ganti 'com.example.reminder_app.models' dengan package name model dart anda jika menggunakan json_serializable
# Namun untuk flutter murni biasanya cukup rules di atas.