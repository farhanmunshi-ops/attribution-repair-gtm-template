# AttributionRepair — Server-Side GTM Community Template

Official Server-Side Google Tag Manager (sGTM) Variable Template maintained by **[AttributionRepair](https://attributionrepair.com/official/)**.

## What This Template Prevents
1. **Silent `gclid` / `gbraid` Collisions:** Enforces strict single-click-ID mutual exclusion (`gclid` → `wbraid` → `gbraid`) and strips trailing URL parameter garbage so Google Ads Data Manager API / OCT uploads never silently drop.
2. **Enhanced Conversions & Meta CAPI Email Mismatches:** Trims whitespace, lowercases, and normalizes Gmail dot/plus aliases prior to SHA-256 hashing.
3. **E.164 Phone Rejections:** Converts formatted CRM phone numbers like `(415) 555-0192` into strict `+14155550192` format.

## Submitting to the Google Tag Manager Community Template Gallery
1. Ensure this repository is public on GitHub (`farhanmunshi-ops/attribution-repair-gtm-template`).
2. Update `metadata.yaml` with the exact commit SHA of `template.tpl` (automatically done by our publish script).
3. Submit the repository URL at [tagmanager.google.com/gallery](https://tagmanager.google.com/gallery) → **Submit a Template**.

## Companion Free Tools
- [Live Funnel & Click-ID Leak Inspector](https://attributionrepair.com/tools/funnel-inspector/)
- [Google Ads OCT & Meta CAPI Payload Validator](https://attributionrepair.com/tools/payload-validator/)
- [Consent Mode v2 gcs/gcd Decoder](https://attributionrepair.com/tools/consent-mode-decoder/)
