import http from 'k6/http';
import { check } from 'k6';
import { Rate, Counter } from 'k6/metrics';

const errors = new Rate('application_errors');
const successfulRequests = new Counter('successful_requests');

export const options = {
    scenarios: {
        load_test: {
            executor: 'constant-arrival-rate',

            rate: Number(__ENV.RATE || 500),
            timeUnit: '1s',
            duration: '60s',

            preAllocatedVUs: 150,
            maxVUs: 500,
        },
    },

    thresholds: {
        http_req_failed: ['rate<0.01'],
        http_req_duration: ['p(95)<1000'],
        dropped_iterations: ['count==0'],
    },
};

const BASE_URL = __ENV.BASE_URL || 'http://nginx:80';
const DELAY_MS = __ENV.DELAY_MS || '200';

export default function () {
    const response = http.get(
        `${BASE_URL}/work?delay_ms=${DELAY_MS}`,
        {
            timeout: '15s',
        }
    );

    const success = check(response, {
        'status is 200': (r) => r.status === 200,
        'instance identified': (r) =>
            !!r.headers['X-Instance-Id'],
    });

    errors.add(!success);

    if (success) {
        successfulRequests.add(1);
    }
}