# Cloud Mac se IPA banana — step by step (Windows se, bina Mac)

Ye tareeqa **GitHub Actions** ka free Cloud Mac use karta hai.
GitHub ka macOS runner (Cloud Mac) app compile karke unsigned IPA de deta hai,
phir tum apni free Apple ID se sign karke iPhone par laga lete ho.
Na Mac khareedna hai, na $99 wala Apple Developer account chahiye.

Install ke 2 raste hain:
- **SideStore (behtar):** PC sirf pehli dafa chahiye, phir install aur 7 din wala refresh iPhone se hi ho jata hai. Poori guide isi zip mein hai: `SIDESTORE-GUIDE.md`
- **Sideloadly (fallback):** Har dafa PC se cable laga kar install/refresh karna padta hai. Steps neeche Step 5 mein hain.

## Kya chahiye
- GitHub account (free) — github.com par bana lo
- Apni Apple ID (jo iPhone mein hai)
- iPhone par **iOS 15 ya us se upar** (Settings → General → About → iOS Version se check kar lo) aur passcode laga ho
- iPhone + cable, aur Wi-Fi
- SideStore raste ke liye: PC par iTunes + iloader, iPhone par LocalDevVPN (guide mein links hain)
- Sideloadly raste ke liye: Windows par Sideloadly + iTunes / Apple Devices app

## Shuru karne se pehle 2 minute ka check
1. **iOS version:** Settings → General → About — 15.0 ya upar hona chahiye.
2. **Cable stable hai ya nahi:** iPhone cable se PC se lagao, iTunes / Apple Devices kholo aur 2 minute dekho — iPhone lagatar show hona chahiye, gayab nahi hona chahiye. Agar gayab hota hai to original cable aur PC ke peeche wala USB port try karo. (Yehi masla pehle Sideloadly mein aaya tha; iloader ko bhi stable connection chahiye.)
3. **Wi-Fi** on rakho — mobile data par SideStore refresh theek nahi chalta.

## Step 1 — GitHub par repo banao
1. github.com par login karo.
2. Upar right par **+ → New repository** dabao.
3. Naam rakho: `namaz-quran`
4. **Public** select karo (public repo par macOS build free hota hai).
5. **Create repository** dabao.

## Step 2 — Files upload karo
1. `namaz-quran-cloud-mac.zip` download karke Windows par unzip karo.
2. Repo page par **uploading an existing file** wala link dabao.
3. Unzip wale folder ki **saari files aur folders** drag karke upload karo
   (`project.yml`, `NamazQuran` folder, `.github` folder — teeno zaroori hain).
   - Note: `.github` folder chhupa hua lag sakta hai, lekin wo folder ke andar hai, drag karne se chala jayega.
4. **Commit changes** dabao.

## Step 3 — Cloud Mac par build chalao
1. Repo mein upar **Actions** tab dabao.
2. Left side **Build IPA (Cloud Mac)** select karo.
3. Right par **Run workflow → Run workflow** dabao.
4. 5–15 minute wait karo. Green tick aaye to build ho gaya.
   - Agar red cross aaye to us run par click karke error ka screenshot mujhe bhej do, main theek kar dunga.

## Step 4 — IPA download karo
1. Usi run page ke neeche **Artifacts** mein `NamazQuran-ipa` milega.
2. Us par click karke download karo, unzip karo — andar `NamazQuran.ipa` hogi.

## Step 5 — IPA iPhone par lagao

### Rasta A — SideStore se (behtar)
1. `SIDESTORE-GUIDE.md` ke steps se SideStore setup karo (PC par iloader + iPhone par LocalDevVPN).
2. `NamazQuran.ipa` iPhone ke Files mein download rakho.
3. LocalDevVPN ON karo, SideStore → **My Apps → +** → `NamazQuran.ipa` select karo.
4. App kholo, notifications **Allow** karo, sheher Faisalabad confirm karo.
5. Har 7 din se pehle LocalDevVPN ON karke SideStore mein refresh kar do.

### Rasta B — Sideloadly se (fallback)
1. iPhone cable se Windows PC se lagao, **Trust This Computer** dabao.
2. Sideloadly kholo (Run as administrator se kholna behtar hai).
3. `NamazQuran.ipa` ko Sideloadly par drag karo.
4. Apni Apple ID aur password dalo, **Start** dabao.
5. Install ho jaye to iPhone par: **Settings → General → VPN & Device Management** → apni Apple ID par tap karke **Trust** karo.
6. App kholo, notifications ki ijazat **Allow** karo — tabhi alarm bajega.

## Zaroori baatein
- **Free Apple ID se app 7 din baad expire hoti hai.** SideStore raste mein iPhone se hi refresh ho jata hai; Sideloadly raste mein 7 din baad wahi IPA dobara laga do. Dobara build karne ki zaroorat nahi.
- Free Apple ID se ek waqt mein kul 3 sideload apps chalti hain — SideStore khud bhi un mein ginna jata hai. Matlab: SideStore + Namaz app + sirf ek aur app.
- Apni Apple ID ka password kisi ko mat do — sign sirf tumhare apne PC / iPhone par hota hai.
- Agar iPhone PC par kabhi show ho kabhi na ho, to upar wala cable check karo: original cable, PC ke peeche wala USB port, iTunes mein iPhone stable show hona chahiye.
- IPA wali app mein alarm **band app par bhi bajega** (notification se) — ye web version se bara faida hai.
- App mein jo alarm band karo ge wo band hi rahega (setting yaad rehti hai), aur jo Surah ek dafa khul jaye wo internet ke baghair bhi khul jayegi.

## Agar kuch atke
Build fail ho ya install error de, to error ka screenshot bhej do — main step by step theek kar dunga.
