#!/usr/bin/env node

/**
 * Build a non-destructive Postman contract run from the documented collection.
 *
 * Protected requests deliberately use an invalid token and must return 401.
 * Public requests exercise their documented validation/authentication envelope.
 * The generated collection is written to stdout so the source collection stays
 * unchanged and Newman can consume it through process substitution.
 */

const fs = require('fs');
const path = require('path');

const source = path.join(__dirname, 'chem_tack_full_api_collection.json');
const collection = JSON.parse(fs.readFileSync(source, 'utf8'));
const mode = process.env.CONTRACT_MODE || 'unauthenticated';

const publicExpectations = new Map([
  ['Autentikasi & Akun / Register', [201]],
  ['Autentikasi & Akun / Resend Verification Email', [200]],
  ['Autentikasi & Akun / Login', [403]],
  ['Autentikasi & Akun / Login (Social - Google/Facebook)', [422]],
  ['Autentikasi & Akun / Forgot Password', [200]],
  ['Autentikasi & Akun / Verify OTP', [422]],
  ['Autentikasi & Akun / Reset Password with OTP', [422]],
]);

const authenticatedExpectations = new Map([
  ['Autentikasi & Akun / Logout', [401]],
  ['Profil Pengguna / Get Profile Info', [200]],
  ['Profil Pengguna / Change Profile', [200]],
  ['Profil Pengguna / Update Password (Authenticated)', [200]],
  ['Pelacakan Emisi (Chem Tracking) / Save Tracking Data', [201]],
  ['Pelacakan Emisi (Chem Tracking) / Get Trip Detail (Rute Perjalanan)', [200]],
  ['Pelacakan Emisi (Chem Tracking) / Get History (Daily/Weekly/Monthly/Yearly)', [200]],
  ['Pelacakan Emisi (Chem Tracking) / Get Daily Recap & Trend', [200]],
  ['Pelacakan Emisi (Chem Tracking) / Get Vehicle History Summary (Single Vehicle)', [200]],
  ['Pelacakan Emisi (Chem Tracking) / Get Vehicle History Detail (Paginated Trip Table)', [200]],
  ['Notifikasi / List Notifikasi', [200]],
  ['Notifikasi / Jumlah Notifikasi Belum Dibaca', [200]],
  ['Notifikasi / Tandai Notifikasi Dibaca', [200]],
  ['Geocoding / Reverse Geocode Koordinat', [200]],
  ['Manajemen Kendaraan (User) / List Vehicles', [200]],
  ['Manajemen Kendaraan (User) / Create Vehicle', [201]],
  ['Manajemen Kendaraan (User) / Get Vehicle Detail', [200]],
  ['Manajemen Kendaraan (User) / Update Vehicle', [200]],
  ['Manajemen Kendaraan (User) / Delete Vehicle', [200]],
  ['FAQ & Info / Get About App Info', [200]],
  ['FAQ & Info / Get Emission Insight', [200]],
  ['FAQ & Info / Get FAQ List (Questions)', [200]],
  ['FAQ & Info / Edit FAQ (Question)', [403]],
  ['FAQ & Info / Delete FAQ (Question)', [403]],
  // Genuinely public routes added alongside the MFA/Passkey/Backup/Media
  // folders below - they never return 401/403 from an auth guard (there is
  // none), so the generic unauthenticated/authenticated defaults would be
  // wrong for them regardless of CONTRACT_MODE.
  ['Media / Get Media File (Foto Publik)', [404]],
  ['Backup Data (Admin) / Download Backup via Token (Publik, Tab Browser Baru)', [403]],
]);

let requestCount = 0;

function addAssertions(items, parents = []) {
  for (const item of items || []) {
    if (item.request) {
      requestCount += 1;
      const fullName = [...parents, item.name].join(' / ');
      const expected = publicExpectations.get(fullName)
        || (mode === 'authenticated'
          ? (authenticatedExpectations.get(fullName) || [403])
          : [401]);

      // Several exported URL objects have a correct `raw` value but broken
      // host/path arrays, causing Newman to send only the query string.
      // Normalizing to the raw URL verifies the documented endpoint itself.
      if (item.request.url && typeof item.request.url === 'object' && item.request.url.raw) {
        item.request.url = item.request.url.raw;
      }

      // Empty optional file fields make Newman emit a local file warning.
      if (item.request.body?.mode === 'formdata') {
        item.request.body.formdata = item.request.body.formdata.filter(
          (field) => !(field.type === 'file' && (!field.src || field.src.length === 0)),
        );
      }

      if (mode === 'authenticated' && fullName === 'Autentikasi & Akun / Logout') {
        const authorization = item.request.header.find((header) => header.key === 'Authorization');
        authorization.value = 'Bearer intentionally-invalid-logout-token';
      }

      // The preceding create request produces vehicle ID 2 in the isolated
      // seed. Delete that row so vehicle ID 1 remains available to the later
      // admin authorization checks.
      if (mode === 'authenticated'
          && fullName === 'Manajemen Kendaraan (User) / Delete Vehicle') {
        item.request.url = '{{base_url}}/api/vehicles/2';
      }

      if (mode === 'authenticated'
          && fullName === 'Pelacakan Emisi (Chem Tracking) / Save Tracking Data') {
        const body = JSON.parse(item.request.body.raw);
        for (const field of ['start_lat', 'start_lng', 'end_lat', 'end_lng', 'route_points']) {
          delete body[field];
        }
        item.request.body.raw = JSON.stringify(body);
      }

      item.event = item.event || [];
      item.event.push({
        listen: 'test',
        script: {
          type: 'text/javascript',
          exec: [
            `const expectedStatuses = ${JSON.stringify(expected)};`,
            "pm.test('HTTP status sesuai kontrak', () => pm.expect(expectedStatuses).to.include(pm.response.code));",
            "pm.test('Tidak terjadi server error', () => pm.expect(pm.response.code).to.be.below(500));",
            "pm.test('Respons menggunakan JSON', () => pm.expect(pm.response.headers.get('Content-Type') || '').to.include('application/json'));",
          ],
        },
      });
    } else if (Array.isArray(item.item)) {
      addAssertions(item.item, [...parents, item.name]);
    }
  }
}

addAssertions(collection.item);
collection.info.name = `${collection.info.name} - Contract Regression`;
collection.variable = [
  { key: 'base_url', value: 'http://127.0.0.1:18080', type: 'string' },
  {
    key: 'token',
    value: mode === 'authenticated'
      ? (process.env.POSTMAN_TOKEN || '')
      : 'intentionally-invalid-contract-token',
    type: 'string',
  },
];
collection._cemtrackRegression = {
  mode: `isolated-local-contract-${mode}`,
  requests: requestCount,
  assertions: requestCount * 3,
};

process.stdout.write(JSON.stringify(collection));
