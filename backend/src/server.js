const { port } = require('./config');
const app = require('./app');
const { limparVencidos } = require('./services/lixeiraService');

// lixeira: apaga o que passou de 30 dias (ao subir e a cada 1h)
const limpar = () => limparVencidos().catch((e) => console.error('Erro ao limpar lixeira:', e.message));
limpar();
setInterval(limpar, 60 * 60 * 1000);

app.listen(port, () => {
  console.log(`Cofre de Senhas API rodando em http://localhost:${port}`);
  console.log(`Documentação: http://localhost:${port}/docs`);
});
