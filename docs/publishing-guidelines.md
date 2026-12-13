# Connect IQ store publishing guidelines

Our notes for publishing this app to the Connect IQ store. They summarize Garmin's rules and map them onto this app. This is not a copy of Garmin's text; read the source before submitting.

- **Source:** [Garmin Connect IQ App Review Guidelines](https://developer.garmin.com/connect-iq/app-review-guidelines/) (page says "Last Updated: Oct 13th, 2021")
- **Captured:** 2026-12-12
- **Also binding:** [Connect IQ Developer Agreement](https://developer.garmin.com/downloads/connect-iq/sdks/agreement.html) (not yet reviewed here) and Garmin's [Terms of Use](https://www.garmin.com/en-US/legal/terms-of-use/) (DMCA policy)
- **Questions:** [Connect IQ developer forums](https://forums.garmin.com/developer/connect-iq/)

Sideloading doesn't go through review. Everything below matters only if we publish, including a private beta.

---

## Summary of Garmin's guidelines

The guidelines cover every Connect IQ app type: apps, widgets, watch faces, data fields and audio providers. Garmin can remove an app even without a specific violation.

### 1. Content and subject matter
- **Prohibited content:** sexual or obscene content, harassment, profanity, defamatory or unlawful content, ad or affiliate spam, gambling, or anything Garmin judges risky to users or its reputation.
- **Physical safety:**
  - No apps that endanger users, including apps that create a *false sense of security* (for example, "safety awareness" apps).
  - No harmful challenges, and no apps designed only for dangerous activities (diving, skydiving and similar).
  - No promoting violence, drugs, tobacco or excess alcohol.
  - Aviation apps need a specific disclaimer.
  - The developer is responsible for any legally required disclaimers, especially for medical, legal or financial topics.
- **Medical:** any diagnosis, treatment or prevention claim needs regulatory clearance. Otherwise the app must be described as informational only.
- **No malware or security exploits. No cryptocurrency mining.**
- **No apps designed for children under 13.**
- **User-generated content:** requires an end-user agreement, a way to report content, and a DMCA takedown policy.

### 2. Performance
- Don't interfere with other features, the activity experience, device performance or **battery life**.
- Don't require settings changes that hurt the device, such as disconnecting the phone.
- Don't override Garmin-sourced data in Garmin Connect.
- Don't encourage use that could damage the device.
- **Submit only finished, tested apps:** no broken links or features.
- **Support:** the developer handles support and must state a support policy.

### 3. Intellectual property and privacy
- Own or license all IP: code, content, icons, store images and developer name. Be careful with other brands' names and logos.
- **Privacy:**
  - Follow privacy law and the Developer Agreement.
  - Minimize the personal data you collect.
  - **Publish your own privacy notice** (Garmin's policy doesn't cover you).
  - Get permission before collecting location or other sensitive data.

### 4. Promotion and monetization
- The description must be accurate and complete, including **all requirements, limitations and dependencies** (Garmin or third-party hardware and software).
- Use a real name or a non-impersonating alias, keep contact info current, and don't claim affiliation with Garmin.
- List supported devices accurately (and ANT+ profiles, if any).
- No review or rating manipulation, including rating your own app.
- State whether the app requires payment. Be honest about trials, refunds and auto-renewal.

### 5. Enforcement
- The app should meet all guidelines at submission.
- Garmin may suspend or remove an app without notice, but usually lets the developer resubmit with feedback.

---

## How this applies to Running Days

| Guideline | What it means for us | Status |
|---|---|---|
| Physical safety: no false sense of security | The app says when feels-like temperature is in *your* range. It must not present windows as "safe" for heat or cold. Use wording like "within your temperature range" and add a short "forecast only, use your judgment" note to the description. | To do at publish |
| Medical | No heat-illness or health-prevention claims in the description or UI. | Keep in mind |
| Battery life | If we add a background refresh, use a modest interval (for example, every 1–3 hours, not every 5 minutes). Fetch only when the forecast is stale. | Design constraint |
| No required system changes | The app works with the phone connected normally. Show a clear message when the phone or internet is unavailable, rather than failing silently. | Design constraint |
| Tested and complete | Handle errors for no phone, an HTTP error, a bad or missing location, and an empty forecast. Test in the simulator on `venu3` before submitting. | To do |
| Disclose dependencies | The description must state that the app needs a paired phone running Garmin Connect with internet access, uses a third-party forecast service (Open-Meteo, if chosen), and uses your location. | To do at publish |
| Supported devices | List only the devices we actually build and test for (initially `venu3`). | To do at publish |
| Privacy notice and minimization | Approximate location is sent to the weather API. Round coordinates (for example, to 2 decimals, about 1 km) before sending. Store nothing off-device. Publish a short privacy note (a `PRIVACY.md` in this repo can serve). Request only the permissions we use in `manifest.xml` (`Communications`, plus `Positioning` only if we use GPS). | To do |
| Third-party IP and terms | Check the weather provider's terms before publishing. My understanding, still to verify, is that Open-Meteo's free API is for non-commercial use and its data is CC BY 4.0, so we'd credit it in the store description or app. Use our own icon, not Garmin or weather-brand logos. | Verify before publish |
| No Garmin affiliation | Don't say "official", and don't use Garmin logos. Naming compatible devices factually is fine. | Keep in mind |
| Support policy | Point users to GitHub Issues on this repo as the support channel. | To do at publish |
| Monetization | Free, no payments, so nothing to disclose beyond "free". | N/A |
| User-generated content, children, aviation, ANT+ | Not applicable. | N/A |

### Pre-submission checklist

- [ ] Read the current guidelines and the Developer Agreement (both may have changed since 2026-12-12)
- [ ] Description: features, limitations, dependencies (phone, Garmin Connect, internet, location, weather provider), supported devices
- [ ] "Forecast only" note; no safety or health claims
- [ ] Weather-provider attribution and terms checked
- [ ] Privacy note published and linked
- [ ] Support contact (GitHub Issues) listed
- [ ] Original icon and store images
- [ ] Battery check: background refresh interval reasonable
- [ ] Error states tested: no phone, no network, HTTP error, no location
- [ ] `manifest.xml` permissions limited to what's used
