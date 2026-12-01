
const express = require('express');
const cors = require('cors');
const Database = require('better-sqlite3');

const app = express();
const db = new Database('incidencias.db');
const PORT = 3000;

app.use(cors());
app.use(express.json());

// Crear tabla de incidencias
db.exec(`
    CREATE TABLE IF NOT EXISTS incidencias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        categoria TEXT NOT NULL,
        fecha TEXT NOT NULL,
        resuelta INTEGER DEFAULT 0
    )
`);

// Consultar todas las incidencias
app.get('/incidencias', (req, res) => {
    try {
        const incidencias = db.prepare(
            'SELECT * FROM incidencias ORDER BY id DESC'
        ).all();

        res.json(incidencias);
    } catch (error) {
        res.status(500).json({ error: 'Error al consultar incidencias' });
    }
});

// Registrar una incidencia
app.post('/incidencias', (req, res) => {
    try {
        const { titulo, descripcion, categoria, fecha } = req.body;

        if (!titulo || !titulo.trim() ||
            !descripcion || !descripcion.trim() ||
            !categoria || !fecha) {
            return res.status(400).json({
                error: 'Todos los campos son obligatorios'
            });
        }

        const resultado = db.prepare(`
            INSERT INTO incidencias (titulo, descripcion, categoria, fecha)
            VALUES (?, ?, ?, ?)
        `).run(titulo.trim(), descripcion.trim(), categoria, fecha);

        const incidencia = db.prepare(
            'SELECT * FROM incidencias WHERE id = ?'
        ).get(resultado.lastInsertRowid);

        res.status(201).json(incidencia);
    } catch (error) {
        res.status(500).json({ error: 'Error al registrar incidencia' });
    }
});

// Cambiar el estado de una incidencia
app.patch('/incidencias/:id/estado', (req, res) => {
    try {
        const id = Number(req.params.id);
        const { resuelta } = req.body;

        if (!Number.isInteger(id) || id <= 0 ||
            typeof resuelta !== 'boolean') {
            return res.status(400).json({
                error: 'Datos de estado no válidos'
            });
        }

        const resultado = db.prepare(
            'UPDATE incidencias SET resuelta = ? WHERE id = ?'
        ).run(resuelta ? 1 : 0, id);

        if (resultado.changes === 0) {
            return res.status(404).json({
                error: 'Incidencia no encontrada'
            });
        }

        const incidencia = db.prepare(
            'SELECT * FROM incidencias WHERE id = ?'
        ).get(id);

        res.json(incidencia);
    } catch (error) {
        res.status(500).json({ error: 'Error al actualizar estado' });
    }
});

// Iniciar servidor
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Servidor InciTech funcionando en http://localhost:${PORT}`);
});
