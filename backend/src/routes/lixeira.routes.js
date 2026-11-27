const { Router } = require('express');
const autenticar = require('../middlewares/auth');
const { parseId } = require('../middlewares/validate');
const lixeiraService = require('../services/lixeiraService');

const router = Router();
router.use(autenticar);

router.get('/', async (req, res) => {
  res.json(await lixeiraService.listar(req.usuarioId));
});

router.delete('/', async (req, res) => {
  await lixeiraService.esvaziar(req.usuarioId);
  res.status(204).end();
});

router.post('/pastas/:id/restaurar', async (req, res) => {
  res.json(await lixeiraService.restaurarPasta(req.usuarioId, parseId(req.params.id)));
});

router.post('/credenciais/:id/restaurar', async (req, res) => {
  res.json(await lixeiraService.restaurarCredencial(req.usuarioId, parseId(req.params.id)));
});

router.delete('/pastas/:id', async (req, res) => {
  await lixeiraService.excluirPasta(req.usuarioId, parseId(req.params.id));
  res.status(204).end();
});

router.delete('/credenciais/:id', async (req, res) => {
  await lixeiraService.excluirCredencial(req.usuarioId, parseId(req.params.id));
  res.status(204).end();
});

module.exports = router;
