const request = require('supertest');
const app = require('../src/app');

describe('CORS', () => {
  test('libera o front', async () => {
    const res = await request(app).get('/').set('Origin', 'http://localhost:5173');
    expect(res.headers['access-control-allow-origin']).toBe('http://localhost:5173');
  });
});
