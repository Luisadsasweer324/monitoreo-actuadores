// Pruebas unitarias para el backend IIOT
const request = require('supertest');
const app = require('../../src/backend/app');

describe('Pruebas Unitarias - API de Actuadores', () => {

  test('POST /api/datos - Recibir datos IIOT', async () => {
    const datosActuador = {
      id_maquina: 'ACT-001',
      temperatura: 45.6,
      vibracion: 0.23,
      corriente: 1.45,
      timestamp: new Date().toISOString()
    };

    const response = await request(app)
      .post('/api/datos')
      .send(datosActuador)
      .expect(201);

    expect(response.body.message).toBe('Datos recibidos correctamente');
  });

  test('GET /api/actuadores - Listar actuadores', async () => {
    const response = await request(app)
      .get('/api/actuadores')
      .expect(200);

    expect(Array.isArray(response.body)).toBe(true);
  });

  test('GET /api/metricas/oee - Calcular OEE', async () => {
    const response = await request(app)
      .get('/api/metricas/oee?linea=1&fecha=2024-01-15')
      .expect(200);

    expect(response.body).toHaveProperty('disponibilidad');
    expect(response.body).toHaveProperty('rendimiento');
    expect(response.body).toHaveProperty('calidad');
    expect(response.body).toHaveProperty('oee_total');
  });

});
