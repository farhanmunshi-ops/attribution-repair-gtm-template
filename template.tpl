___TERMS_OF_SERVICE___

By creating or modifying this file you agree to Google Tag Manager's Community
Template Gallery Developer Terms of Service available at
https://developers.google.com/tag-manager/gallery/tos (or such other URL as
Google may provide), as modified from time to time.


___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "AttributionRepair — Single-Click-ID & ECL Normalizer",
  "description": "Enforces strict Google Ads single-click-ID mutual exclusion (gclid vs. wbraid/gbraid) and normalizes emails/E.164 phones for Data Manager API & Meta CAPI.",
  "containerContexts": [
    "SERVER"
  ],
  "brand": {
    "id": "attributionrepair",
    "displayName": "AttributionRepair",
    "thumbnail": ""
  }
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "SELECT",
    "name": "mode",
    "displayName": "Operation Mode",
    "macrosInSelect": false,
    "selectItems": [
      { "value": "single_click_id", "displayValue": "Single Click-ID Guard (gclid > wbraid > gbraid)" },
      { "value": "normalize_email", "displayValue": "Normalize Email (Gmail dots/plus + lowercase)" },
      { "value": "normalize_e164", "displayValue": "Normalize Phone to Strict E.164" }
    ],
    "simpleValueType": true,
    "defaultValue": "single_click_id"
  },
  {
    "type": "TEXT",
    "name": "gclid",
    "displayName": "GCLID Value",
    "simpleValueType": true,
    "enablingConditions": [{ "paramName": "mode", "paramValue": "single_click_id", "type": "EQUALS" }]
  },
  {
    "type": "TEXT",
    "name": "wbraid",
    "displayName": "WBRAID Value",
    "simpleValueType": true,
    "enablingConditions": [{ "paramName": "mode", "paramValue": "single_click_id", "type": "EQUALS" }]
  },
  {
    "type": "TEXT",
    "name": "gbraid",
    "displayName": "GBRAID Value",
    "simpleValueType": true,
    "enablingConditions": [{ "paramName": "mode", "paramValue": "single_click_id", "type": "EQUALS" }]
  },
  {
    "type": "TEXT",
    "name": "email",
    "displayName": "Raw Email Address",
    "simpleValueType": true,
    "enablingConditions": [{ "paramName": "mode", "paramValue": "normalize_email", "type": "EQUALS" }]
  },
  {
    "type": "TEXT",
    "name": "phone",
    "displayName": "Raw Phone Number",
    "simpleValueType": true,
    "enablingConditions": [{ "paramName": "mode", "paramValue": "normalize_e164", "type": "EQUALS" }]
  },
  {
    "type": "TEXT",
    "name": "defaultCountryCode",
    "displayName": "Default Country Calling Code (e.g. 1 for US/CA)",
    "simpleValueType": true,
    "defaultValue": "1",
    "enablingConditions": [{ "paramName": "mode", "paramValue": "normalize_e164", "type": "EQUALS" }]
  }
]


___SANDBOXED_JS_FOR_SERVER___

const makeString = require('makeString');

function cleanId(val) {
  if (!val) return '';
  const s = makeString(val).trim();
  const amp = s.indexOf('&');
  const clean = amp > -1 ? s.substring(0, amp) : s;
  return clean.length >= 15 ? clean : '';
}

if (data.mode === 'single_click_id') {
  const gclid = cleanId(data.gclid);
  if (gclid) return { type: 'gclid', value: gclid };
  const wbraid = cleanId(data.wbraid);
  if (wbraid) return { type: 'wbraid', value: wbraid };
  const gbraid = cleanId(data.gbraid);
  if (gbraid) return { type: 'gbraid', value: gbraid };
  return undefined;
}

if (data.mode === 'normalize_email') {
  if (!data.email) return undefined;
  const raw = makeString(data.email).trim().toLowerCase();
  const parts = raw.split('@');
  if (parts.length !== 2 || !parts[0] || !parts[1]) return undefined;
  let local = parts[0];
  const domain = parts[1];
  if (domain === 'gmail.com' || domain === 'googlemail.com') {
    const plusIdx = local.indexOf('+');
    if (plusIdx > -1) local = local.substring(0, plusIdx);
    local = local.split('.').join('');
  }
  return local + '@' + domain;
}

if (data.mode === 'normalize_e164') {
  if (!data.phone) return undefined;
  const raw = makeString(data.phone).trim();
  let digits = '';
  for (let i = 0; i < raw.length; i++) {
    const ch = raw.charAt(i);
    if (ch >= '0' && ch <= '9') digits += ch;
  }
  if (digits.length < 10 || digits.length > 15) return undefined;
  if (raw.charAt(0) === '+') return '+' + digits;
  const cc = makeString(data.defaultCountryCode || '1').trim();
  if (digits.length === 10) return '+' + cc + digits;
  return '+' + digits;
}

return undefined;


___SERVER_PERMISSIONS___

[]


___TESTS___

scenarios:
- name: Single click ID prefers gclid over gbraid collision
  code: |-
    const result = runCode({
      mode: 'single_click_id',
      gclid: 'Cj0KCQiA-62tBhDSARIsVALID12345',
      gbraid: '0AAAAAD-IOS-CONFLICT'
    });
    assertThat(result.type).isEqualTo('gclid');
- name: Normalizes Gmail dot and plus aliases
  code: |-
    const result = runCode({
      mode: 'normalize_email',
      email: '  Jane.Doe+ads@Gmail.com '
    });
    assertThat(result).isEqualTo('janedoe@gmail.com');
- name: Formats US 10-digit phone to strict E.164
  code: |-
    const result = runCode({
      mode: 'normalize_e164',
      phone: '(415) 555-0192',
      defaultCountryCode: '1'
    });
    assertThat(result).isEqualTo('+14155550192');


___NOTES___

Maintained by AttributionRepair (https://attributionrepair.com/official/).
Docs: https://attributionrepair.com/guides/hubspot-google-ads-deal-revenue/
