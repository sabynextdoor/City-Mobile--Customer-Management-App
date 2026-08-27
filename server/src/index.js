import 'dotenv/config';
import app from './app.js';
import prisma from './services/prisma.js';

const PORT = process.env.PORT || 4000;

async function start() {
  try {
    await prisma.$connect();
    console.log('✓ Connected to PostgreSQL');
    app.listen(PORT, () => {
      console.log(`✓ City Mobile API running at http://localhost:${PORT}`);
    });
  } catch (err) {
    console.error('Failed to start server:', err.message);
    process.exit(1);
  }
}

start();
