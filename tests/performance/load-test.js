
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '30s', target: 10 },
    { duration: '1m', target: 25 },
    { duration: '1m', target: 50 },
    { duration: '30s', target: 0 },
  ],

  thresholds: {
    http_req_duration: [
      'p(95)<500',
      'p(99)<1000',
    ],
    http_req_failed: [
      'rate<0.01',
    ],
    checks: [
      'rate>0.99',
    ],
  },
};

export default function () {
  const response = http.get(
    `${__ENV.BASE_URL}/health`
  );

  check(response, {
    'status is 200': (r) => r.status === 200,
    'database connected': (r) =>
      r.json('database') === 'connected',
    'response below 500ms': (r) =>
      r.timings.duration < 500,
  });

  sleep(1);
}
