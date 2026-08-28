import http from 'k6/http';
import { check, sleep } from 'k6';

const baseUrl = __ENV.BASE_URL || 'https://cemtrack.id';
const staticToken = __ENV.PERF_TOKEN;
const email = __ENV.PERF_EMAIL || 'performance-test@cemtrack.invalid';
const password = __ENV.PERF_PASSWORD;
const vus = Number(__ENV.VUS || 5);
const duration = __ENV.DURATION || '10s';

if (!staticToken && !password) {
  throw new Error('PERF_TOKEN atau PERF_PASSWORD akun pengujian wajib diisi.');
}

export const options = {
  vus,
  duration,
  thresholds: {
    checks: [{ threshold: 'rate>0.99', abortOnFail: true, delayAbortEval: '5s' }],
    http_req_failed: [{ threshold: 'rate<0.01', abortOnFail: true, delayAbortEval: '5s' }],
    http_req_duration: [{ threshold: 'p(95)<3000', abortOnFail: true, delayAbortEval: '10s' }],
  },
  summaryTrendStats: ['avg', 'med', 'p(90)', 'p(95)', 'p(99)', 'min', 'max'],
};

const endpoints = [
  ['profile', '/api/user'],
  ['vehicles', '/api/vehicles'],
  ['history_daily', '/api/history?period=daily&date=2026-08-28'],
  ['history_weekly', '/api/history?period=weekly&date=2026-08-28'],
  ['daily_recap', '/api/daily-recap?period=weekly&vehicleId=all'],
  ['notifications', '/api/notifications'],
  ['notifications_unread', '/api/notifications/unread-count'],
  ['about', '/api/about'],
  ['emission_insight', '/api/emission-insight'],
  ['faq', '/api/question'],
];

export function setup() {
  if (staticToken) {
    return { token: staticToken };
  }

  const response = http.post(
    `${baseUrl}/api/login`,
    JSON.stringify({ auth_type: 'normal', email, password }),
    { headers: { Accept: 'application/json', 'Content-Type': 'application/json' } },
  );
  const passed = check(response, {
    'setup login berhasil': (result) => result.status === 200 && Boolean(result.json('access_token')),
  });

  if (!passed) {
    throw new Error(`Login akun performance gagal dengan HTTP ${response.status}.`);
  }

  return { token: response.json('access_token') };
}

export default function (data) {
  const [name, path] = endpoints[Math.floor(Math.random() * endpoints.length)];
  const response = http.get(`${baseUrl}${path}`, {
    headers: {
      Accept: 'application/json',
      Authorization: `Bearer ${data.token}`,
    },
    tags: { endpoint: name, name: `GET ${path.split('?')[0]}` },
    timeout: '10s',
  });

  check(response, {
    'status 200': (result) => result.status === 200,
    'content-type JSON': (result) =>
      (result.headers['Content-Type'] || '').includes('application/json'),
  });

  sleep(1);
}
