# SideStore wala tareeqa — CORRECTED guide (2 December 2026)

**Purani guide (AltServer + StosVPN + iDevice Pair) follow mat karna.**
SideStore ki official docs ke mutabiq wo tareeqa ab "Alternative/Outdated" hai.
Current official tareeqa hai: **iloader (PC par) + LocalDevVPN (iPhone par)**.
Pairing file bhi iloader khud laga deta hai — alag se file banane ki zaroorat nahi.

Official source: https://docs.sidestore.io/docs/installation/prerequisites
aur https://docs.sidestore.io/docs/installation/install

## Pehle ye check karo
- iPhone par **iOS 15.0 ya us se upar** ho, aur passcode laga ho
- PC: Windows 8 ya upar, 64-bit (32-bit aur Windows-on-ARM supported nahi)
- **Wi-Fi** zaroori hai — mobile data par refresh theek nahi chalta
- Apple Account (free wali chalegi; iloader mein sign-in case-sensitive hai)

## Step 1 — iPhone par LocalDevVPN
1. App Store se **LocalDevVPN** install karo: https://apps.apple.com/us/app/localdevvpn/id6755608044
2. App kholo, **Connect** dabao, VPN configuration ki ijazat **Allow** karo, passcode dalo
3. Yaad rakho: jab bhi SideStore se app install/update/refresh karna ho, LocalDevVPN ON hona chahiye

## Step 2 — PC par iTunes + iloader
1. **iTunes** install karo — Apple ki website wala version behtar hai: https://www.apple.com/itunes/download/win64/
   (Microsoft Store wala bhi chal sakta hai; dono na chalein to Apple Devices App try karo)
2. **iloader** download karo (MSI recommended): https://github.com/nab138/iloader/releases/latest/download/iloader-windows-x86_64.msi
3. iloader install karo

## Step 3 — iloader se SideStore lagao (PC, ek dafa)
1. iPhone cable se PC se lagao, iPhone par **Trust** dabao, passcode dalo
2. iloader kholo, apni Apple Account se sign in karo
3. Apna iPhone select karo
4. **Install SideStore (Stable)** select karo — Nightly mat lena, aur purana 0.6.0 build bilkul mat use karna (docs mein "DO NOT use" likha hai)
5. Install hone do

## Step 4 — iPhone par finishing steps
1. iOS 16 ya upar hai to: **Settings → Privacy & Security → Developer Mode ON** karo (phone restart hoga)
2. **Settings → General → VPN & Device Management** → apni Apple Account wale Developer App ko **Trust** karo
3. **LocalDevVPN** kholo → **Connect**
4. **SideStore** kholo → wahi Apple Account se sign in karo jo iloader mein use ki thi
5. **My Apps** mein SideStore ke saath wale **7 DAYS** counter par tap karke pehla refresh karo; certificate wala prompt aaye to **Yes / Refresh** dabao

## Step 5 — Namaz wali IPA install karo (mobile se)
1. GitHub Cloud Mac se bani `NamazQuran.ipa` iPhone ke **Files** mein download rakho
2. **LocalDevVPN ON** karo, Wi-Fi par raho
3. SideStore → **My Apps → +** → `NamazQuran.ipa` select karo — install ho jayegi
4. Namaz app kholo, notifications **Allow** karo, sheher Faisalabad confirm karo

## 7 din wala refresh (mobile se hi)
- Har 7 din se pehle: LocalDevVPN ON → SideStore kholo → apps refresh karo (7 DAYS counter)
- Free Apple Account se kul **3 apps** chalti hain, SideStore khud bhi un mein ginna jata hai — matlab SideStore + Namaz app + ek aur app
- iOS update ya phone reset ke baad pairing file expire ho sakti hai; tab PC par iloader kholo → **Manage Pairing File → Place** (SideStore ke saamne) — "Pairing file placed successfully!" aana chahiye

## Agar atko to
- iPhone PC par kabhi show ho kabhi na ho: original cable, PC ke peeche wala USB port, iTunes mein check karo ke iPhone stable show hota hai ya nahi — yehi masla pehle Sideloadly mein bhi aaya tha, iloader ko bhi stable connection chahiye
- VPN error aaye: StosVPN/WireGuard use kar rahe ho to LocalDevVPN par switch karo (official docs ki hidayat)
- Error aaye to screenshot bhej do, main step by step theek kar dunga
