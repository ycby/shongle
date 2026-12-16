import {afterEach, describe, expect, test, vi} from "vitest";
import request from "supertest";

const {checkDatabaseMock} = vi.hoisted(() => ({
    checkDatabaseMock: vi.fn(),
}));

vi.mock("#root/src/services/HealthService.ts", () => ({
    checkDatabase: checkDatabaseMock,
}));

vi.mock("#root/src/db/db.ts", () => ({
    executeQuery: vi.fn(),
    executeBatch: vi.fn(),
    executeOrchestration: vi.fn(),
    closePool: vi.fn(),
    DBCallType: {
        QUERY: 'query',
        BATCH: 'batch',
    }
}));

import {createApp} from "#root/src/app.js";

describe('App HTTP Tests', () => {

    const app = createApp();

    afterEach(() => {
        vi.resetAllMocks();
        vi.restoreAllMocks();
    });

    test('GET /health returns 200 when the database is healthy', async () => {

        checkDatabaseMock.mockResolvedValueOnce(undefined);

        const res = await request(app).get('/health');

        expect(res.status).toBe(200);
        expect(res.body).toEqual({
            status: 1,
            message: 'ok',
            data: {db: 'up'}
        });
        expect(checkDatabaseMock).toHaveBeenCalledTimes(1);
    });

    test('GET /health returns 503 when the database check fails', async () => {

        vi.spyOn(console, 'error').mockImplementation(() => {});
        checkDatabaseMock.mockRejectedValueOnce(new Error('db down'));

        const res = await request(app).get('/health');

        expect(res.status).toBe(503);
        expect(res.body).toMatchObject({
            status: -1,
            message: 'Service unavailable'
        });
    });

    test('Unknown /api/v1 route returns a JSON 404', async () => {

        const res = await request(app).get('/api/v1/not-a-route');

        expect(res.status).toBe(404);
        expect(res.body).toMatchObject({
            status: -1,
            message: 'Route not found'
        });
    });

    test('Legacy root route is no longer mounted', async () => {

        const res = await request(app).get('/stock');

        expect(res.status).toBe(404);
    });

    test('Validation errors map to 400', async () => {

        vi.spyOn(console, 'error').mockImplementation(() => {});

        const res = await request(app).get('/api/v1/stock?query_type=BOGUS');

        expect(res.status).toBe(400);
        expect(res.body).toMatchObject({
            status: -100,
            message: 'Request failed because one or more parameters were formatted incorrectly'
        });
        expect(res.body.data).toBeDefined();
    });
});
