import { ZodError } from 'zod';

export function validateBody(schema) {
  return (req, res, next) => {
    try {
      req.body = schema.parse(req.body);
      next();
    } catch (e) {
      if (e instanceof ZodError) {
        const errors = e.issues.map((i) => ({ field: i.path.join('.'), message: i.message }));
        return res.status(422).json({ success: false, message: 'Validation failed', errors });
      }
      next(e);
    }
  };
}
