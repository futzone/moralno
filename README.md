# Moralno - Top-Down Shooter O'yini

**Moralno** bu Flutter va Flame dvigateli yordamida yaratilgan 2D top-down shooter (yuqoridan ko'rinishdagi otishma) o'yini. Ushbu loyiha mahalliy tarmoq (LAN) orqali multiplayer rejimini va botlarga qarshi single-player rejimini qo'llab-quvvatlaydi.

## 🎮 O'yin Xususiyatlari

*   **Multiplayer (Ko'p o'yinchili rejim):**
    *   Mahalliy tarmoq (Wi-Fi) orqali do'stlaringiz bilan o'ynang.
    *   O'yinni "Host" qiling (server yarating) yoki mavjud o'yinga "Join" qiling (qo'shiling).
    *   Real vaqtda o'yinchilar harakati va otishmalari sinxronizatsiya qilinadi.
    *   Raqib sog'lig'i va o'qlari ko'rinib turadi.
*   **Single Player (Yakkaxon rejim):**
    *   Sun'iy intellekt (AI) boshqaruvidagi botlarga qarshi jang qiling.
    *   Botlar sizni ta'qib qiladi va o'q uzadi.
*   **O'yin Mexanikasi:**
    *   **Harakat:** Joystick yordamida personajni boshqaring.
    *   **Otish:** Nishonga olish va o'q uzish tugmasi.
    *   **Sog'liqni saqlash tizimi:** O'yinchilar va botlar 100 HP (sog'liq) bilan boshlaydi. O'q tegishi masofaga qarab turli xil zarar yetkazadi.
    *   **O'q-dorilar:** Cheklangan o'qlar soni (20 ta).
*   **Interfeys (UI):**
    *   Chiroyli va tushunarli menyu tizimi.
    *   O'yin davomida sog'liq, o'qlar soni va raqib ma'lumotlari ko'rsatiladi.
    *   G'alaba yoki mag'lubiyat oynasi.
    *   To'liq ekran rejimi (Immersive Sticky).

## 🛠 Texnologiyalar

Ushbu loyiha quyidagi texnologiyalar va kutubxonalar asosida qurilgan:

*   **Flutter:** Kross-platforma ilovalar yaratish uchun framework.
*   **Flame:** Flutter uchun o'yin dvigateli (Game Engine).
*   **Flame Audio:** O'yin ichidagi tovushlar va musiqa uchun.
*   **Hive:** Mahalliy ma'lumotlarni saqlash uchun (o'yinchi ismi, statistikalar).
*   **Web Socket Channel:** Multiplayer rejimi uchun real vaqtda ma'lumot almashish.
*   **Network Info Plus:** IP manzilni aniqlash uchun.

## 🚀 O'rnatish va Ishga Tushirish

Loyihani o'z kompyuteringizda ishga tushirish uchun quyidagi qadamlarni bajaring:

1.  **Talablar:**
    *   Flutter SDK o'rnatilgan bo'lishi kerak.
    *   Android Studio yoki VS Code.
    *   Android emulyator yoki haqiqiy qurilma.

2.  **Loyihani yuklab olish:**
    ```bash
    git clone https://github.com/sizning-repo/moralno.git
    cd moralno
    ```

3.  **Kutubxonalarni yuklash:**
    ```bash
    flutter pub get
    ```

4.  **O'yinni ishga tushirish:**
    ```bash
    flutter run
    ```

## 🕹 Qanday O'ynaladi?

1.  **Ism kiritish:** O'yinni birinchi marta ochganingizda ismingizni kiriting.
2.  **Rejimni tanlash:**
    *   **Single Player:** Bot bilan mashq qilish uchun.
    *   **Host Game:** O'zingiz server yaratib, do'stingizni taklif qilish uchun. Sizga IP manzil beriladi.
    *   **Join Game:** Do'stingiz yaratgan o'yinga ulanish uchun uning IP manzilini kiriting.
3.  **Boshqaruv:**
    *   **Chap Joystick:** Yurish uchun.
    *   **O'ng Joystick:** Aylanish va nishonga olish uchun.
    *   **Otish tugmasi:** O'q uzish uchun.
4.  **Maqsad:** Raqibni otib o'ldirish va omon qolish!

## ⚠️ Eslatma

Multiplayer rejimi ishlashi uchun ikkala qurilma ham **bir xil Wi-Fi tarmog'iga** ulangan bo'lishi kerak.

---
**Muallif:** Futzone
**Versiya:** 1.0.0
