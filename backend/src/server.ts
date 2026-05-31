import express from 'express';

import authRoutes from './presentation/routes/auth.routes';

const app = express();
app.use(express.json());

app.use('/api/auth', authRoutes);

const PORT = process.env.PORT || 3000;

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok', service: 'datasphere-backend' });
});

app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
});
