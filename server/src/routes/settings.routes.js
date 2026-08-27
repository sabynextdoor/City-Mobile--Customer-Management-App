import { Router } from 'express';
import * as ctrl from '../controllers/settings.controller.js';
import { validateBody } from '../middleware/validate.js';
import { settingsSchema } from '../utils/schemas.js';

const router = Router();

router.get('/', ctrl.getSettings);
router.put('/', validateBody(settingsSchema), ctrl.updateSettings);

export default router;
