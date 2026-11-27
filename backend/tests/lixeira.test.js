const { app, prisma, request, criarUsuarioComCofre } = require('./helpers');
const { limparVencidos } = require('../src/services/lixeiraService');

afterAll(() => prisma.$disconnect());

const DIA = 24 * 60 * 60 * 1000;

async function criarPasta(u, nome) {
  return (await request(app).post('/pastas').set(u.auth).send({ nome }).expect(201)).body;
}
async function criarCredencial(u, dados) {
  return (await request(app).post('/credenciais').set(u.auth).send({ senha: '123', ...dados }).expect(201)).body;
}

describe('/lixeira', () => {
  test('exige autenticação', async () => {
    await request(app).get('/lixeira').expect(401);
  });

  test('credencial excluída aparece na lixeira e pode ser restaurada', async () => {
    const u = await criarUsuarioComCofre();
    const c = await criarCredencial(u, { titulo: 'Gmail' });
    await request(app).delete(`/credenciais/${c.id}`).set(u.auth).expect(204);

    const lixeira = (await request(app).get('/lixeira').set(u.auth).expect(200)).body;
    expect(lixeira.credenciais.map((x) => x.titulo)).toEqual(['Gmail']);
    expect(new Date(lixeira.credenciais[0].expiraEm) - new Date(lixeira.credenciais[0].excluidoEm)).toBe(30 * DIA);

    await request(app).post(`/lixeira/credenciais/${c.id}/restaurar`).set(u.auth).expect(200);
    await request(app).get(`/credenciais/${c.id}`).set(u.auth).expect(200);

    const logs = (await request(app).get(`/credenciais/${c.id}/logs`).set(u.auth)).body.map((l) => l.acao);
    expect(logs).toEqual(['RESTAURAR', 'EXCLUIR', 'CRIAR']);
  });

  test('pasta excluída vai com as credenciais e volta com elas', async () => {
    const u = await criarUsuarioComCofre();
    const p = await criarPasta(u, 'Bancos');
    await criarCredencial(u, { titulo: 'Itaú', pastaId: p.id });
    await criarCredencial(u, { titulo: 'Nubank', pastaId: p.id });
    await request(app).delete(`/pastas/${p.id}`).set(u.auth).expect(204);

    const lixeira = (await request(app).get('/lixeira').set(u.auth)).body;
    expect(lixeira.pastas).toHaveLength(1);
    expect(lixeira.pastas[0].credenciais.map((c) => c.titulo)).toEqual(['Itaú', 'Nubank']);
    // as da pasta não aparecem soltas
    expect(lixeira.credenciais).toHaveLength(0);

    const res = await request(app).post(`/lixeira/pastas/${p.id}/restaurar`).set(u.auth).expect(200);
    expect(res.body.credenciaisRestauradas).toBe(2);
    const pasta = (await request(app).get(`/pastas/${p.id}`).set(u.auth).expect(200)).body;
    expect(pasta.totalCredenciais).toBe(2);
  });

  test('restaurar pasta com nome já usado renomeia', async () => {
    const u = await criarUsuarioComCofre();
    const p = await criarPasta(u, 'Trabalho');
    await request(app).delete(`/pastas/${p.id}`).set(u.auth).expect(204);
    await criarPasta(u, 'Trabalho');

    const res = await request(app).post(`/lixeira/pastas/${p.id}/restaurar`).set(u.auth).expect(200);
    expect(res.body.nome).toBe('Trabalho (restaurada)');
  });

  test('excluir agora apaga de vez', async () => {
    const u = await criarUsuarioComCofre();
    const p = await criarPasta(u, 'Velha');
    const dentro = await criarCredencial(u, { titulo: 'Dentro', pastaId: p.id });
    const solta = await criarCredencial(u, { titulo: 'Solta' });
    await request(app).delete(`/pastas/${p.id}`).set(u.auth).expect(204);
    await request(app).delete(`/credenciais/${solta.id}`).set(u.auth).expect(204);

    await request(app).delete(`/lixeira/pastas/${p.id}`).set(u.auth).expect(204);
    await request(app).delete(`/lixeira/credenciais/${solta.id}`).set(u.auth).expect(204);

    expect(await prisma.credencial.count({ where: { id: { in: [dentro.id, solta.id] } } })).toBe(0);
    expect(await prisma.pasta.count({ where: { id: p.id } })).toBe(0);
    const lixeira = (await request(app).get('/lixeira').set(u.auth)).body;
    expect(lixeira).toMatchObject({ pastas: [], credenciais: [] });
  });

  test('esvaziar lixeira', async () => {
    const u = await criarUsuarioComCofre();
    const c = await criarCredencial(u, { titulo: 'X' });
    await request(app).delete(`/credenciais/${c.id}`).set(u.auth).expect(204);
    await request(app).delete('/lixeira').set(u.auth).expect(204);
    expect(await prisma.credencial.count({ where: { id: c.id } })).toBe(0);
  });

  test('depois de 30 dias apaga sozinho', async () => {
    const u = await criarUsuarioComCofre();
    const velha = await criarCredencial(u, { titulo: 'Velha' });
    const nova = await criarCredencial(u, { titulo: 'Nova' });
    await request(app).delete(`/credenciais/${velha.id}`).set(u.auth);
    await request(app).delete(`/credenciais/${nova.id}`).set(u.auth);
    // simula exclusão há 31 dias
    await prisma.credencial.update({ where: { id: velha.id }, data: { excluidoEm: new Date(Date.now() - 31 * DIA) } });

    await limparVencidos();
    expect(await prisma.credencial.count({ where: { id: velha.id } })).toBe(0);
    expect(await prisma.credencial.count({ where: { id: nova.id } })).toBe(1);
  });

  test('não mexe na lixeira de outro usuário (404)', async () => {
    const dono = await criarUsuarioComCofre();
    const outro = await criarUsuarioComCofre();
    const c = await criarCredencial(dono, { titulo: 'Minha' });
    await request(app).delete(`/credenciais/${c.id}`).set(dono.auth);

    await request(app).post(`/lixeira/credenciais/${c.id}/restaurar`).set(outro.auth).expect(404);
    await request(app).delete(`/lixeira/credenciais/${c.id}`).set(outro.auth).expect(404);
    expect((await request(app).get('/lixeira').set(outro.auth)).body.credenciais).toHaveLength(0);
  });

  test('credencial ativa não pode ser apagada pela lixeira', async () => {
    const u = await criarUsuarioComCofre();
    const c = await criarCredencial(u, { titulo: 'Ativa' });
    await request(app).delete(`/lixeira/credenciais/${c.id}`).set(u.auth).expect(404);
  });
});
