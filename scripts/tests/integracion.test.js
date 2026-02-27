// Pruebas de integracion con MQTT y BD
const mqtt = require('mqtt');
const { Pool } = require('pg');
const app = require('../../src/backend/app');

describe('Pruebas de Integracion - Sistema IIOT', () => {

  let mqttClient;
  let dbPool;

  beforeAll(async () => {
    // Conectar a MQTT
    mqttClient = mqtt.connect('mqtt://localhost:1883', {
      username: 'test',
      password: 'test123'
    });

    // Conectar a BD de prueba
    dbPool = new Pool({
      connectionString: 'postgresql://test:test@localhost:5432/test_db'
    });

    await dbPool.query('DELETE FROM lecturas WHERE id_maquina LIKE $1', ['TEST-%']);
  });

  afterAll(async () => {
    mqttClient.end();
    await dbPool.end();
  });

  test('Flujo completo: MQTT -> API -> BD', (done) => {
    const datosPrueba = {
      id_maquina: 'TEST-001',
      temperatura: 50.2,
      vibracion: 0.15,
      corriente: 2.1,
      timestamp: new Date().toISOString()
    };

    // Publicar por MQTT
    mqttClient.on('connect', () => {
      mqttClient.publish('actuadores/datos', JSON.stringify(datosPrueba));
    });

    // Esperar y verificar en BD
    setTimeout(async () => {
      const result = await dbPool.query(
        'SELECT * FROM lecturas WHERE id_maquina = $1 ORDER BY timestamp DESC LIMIT 1',
        ['TEST-001']
      );

      expect(result.rows[0].temperatura).toBe(50.2);
      expect(result.rows[0].vibracion).toBe(0.15);
      done();
    }, 2000);
  });

});
