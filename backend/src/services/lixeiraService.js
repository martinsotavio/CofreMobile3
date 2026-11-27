const prisma = require('../lib/prisma');
const AppError = require('../errors/AppError');
const { registrarLog } = require('./credencialService');

const DIAS = 30;
const DIA_MS = 24 * 60 * 60 * 1000;

const expiraEm = (excluidoEm) => new Date(excluidoEm.getTime() + DIAS * DIA_MS);

// apaga de vez o que passou dos 30 dias
async function limparVencidos() {
  const limite = new Date(Date.now() - DIAS * DIA_MS);
  const credenciais = await prisma.credencial.deleteMany({ where: { excluidoEm: { lt: limite } } });
  // senha excluída sozinha depois continua com seus 30 dias
  await prisma.credencial.updateMany({
    where: { excluidaComPasta: false, pasta: { excluidoEm: { lt: limite } } },
    data: { pastaId: null },
  });
  const pastas = await prisma.pasta.deleteMany({ where: { excluidoEm: { lt: limite } } });
  return { credenciais: credenciais.count, pastas: pastas.count };
}

async function listar(usuarioId) {
  await limparVencidos();

  const pastas = await prisma.pasta.findMany({
    where: { usuarioId, excluidoEm: { not: null } },
    include: {
      credenciais: {
        where: { excluidaComPasta: true },
        select: { id: true, titulo: true, login: true },
        orderBy: { titulo: 'asc' },
      },
    },
    orderBy: { excluidoEm: 'desc' },
  });

  // excluídas sozinhas (as da pasta aparecem dentro dela)
  const credenciais = await prisma.credencial.findMany({
    where: { usuarioId, excluidoEm: { not: null }, excluidaComPasta: false },
    select: { id: true, titulo: true, login: true, url: true, excluidoEm: true, pasta: { select: { id: true, nome: true } } },
    orderBy: { excluidoEm: 'desc' },
  });

  return {
    diasParaExpirar: DIAS,
    pastas: pastas.map(({ usuarioId: _, ...p }) => ({ ...p, expiraEm: expiraEm(p.excluidoEm) })),
    credenciais: credenciais.map((c) => ({ ...c, expiraEm: expiraEm(c.excluidoEm) })),
  };
}

async function pastaNaLixeira(usuarioId, id) {
  const pasta = await prisma.pasta.findFirst({ where: { id, usuarioId, excluidoEm: { not: null } } });
  if (!pasta) throw AppError.naoEncontrado('Pasta não encontrada na lixeira');
  return pasta;
}

async function credencialNaLixeira(usuarioId, id) {
  const credencial = await prisma.credencial.findFirst({
    where: { id, usuarioId, excluidoEm: { not: null }, excluidaComPasta: false },
    include: { pasta: true },
  });
  if (!credencial) throw AppError.naoEncontrado('Credencial não encontrada na lixeira');
  return credencial;
}

async function restaurarPasta(usuarioId, id) {
  const pasta = await pastaNaLixeira(usuarioId, id);

  // se já tem outra pasta com o mesmo nome, renomeia
  let nome = pasta.nome;
  const mesmoNome = await prisma.pasta.findFirst({ where: { usuarioId, nome, excluidoEm: null } });
  if (mesmoNome) nome = `${nome} (restaurada)`;

  const restauradas = await prisma.credencial.findMany({ where: { pastaId: id, excluidaComPasta: true }, select: { id: true } });
  await prisma.$transaction([
    prisma.credencial.updateMany({
      where: { pastaId: id, excluidaComPasta: true },
      data: { excluidoEm: null, excluidaComPasta: false },
    }),
    prisma.pasta.update({ where: { id }, data: { excluidoEm: null, nome } }),
  ]);
  for (const c of restauradas) await registrarLog(usuarioId, c.id, 'RESTAURAR');

  return { id, nome, credenciaisRestauradas: restauradas.length };
}

async function restaurarCredencial(usuarioId, id) {
  const credencial = await credencialNaLixeira(usuarioId, id);
  // pasta dela também foi excluída -> volta sem pasta
  const pastaId = credencial.pasta?.excluidoEm ? null : credencial.pastaId;
  await prisma.credencial.update({ where: { id }, data: { excluidoEm: null, pastaId } });
  await registrarLog(usuarioId, id, 'RESTAURAR');
  return { id, titulo: credencial.titulo, pastaId };
}

// "excluir agora"
async function excluirPasta(usuarioId, id) {
  await pastaNaLixeira(usuarioId, id);
  // as que foram pra lixeira antes, sozinhas, não vão junto
  await prisma.credencial.updateMany({ where: { pastaId: id, excluidaComPasta: false }, data: { pastaId: null } });
  await prisma.pasta.delete({ where: { id } });
}

async function excluirCredencial(usuarioId, id) {
  await credencialNaLixeira(usuarioId, id);
  await prisma.credencial.delete({ where: { id } });
}

async function esvaziar(usuarioId) {
  await prisma.credencial.deleteMany({ where: { usuarioId, excluidoEm: { not: null } } });
  await prisma.pasta.deleteMany({ where: { usuarioId, excluidoEm: { not: null } } });
}

module.exports = {
  limparVencidos,
  listar,
  restaurarPasta,
  restaurarCredencial,
  excluirPasta,
  excluirCredencial,
  esvaziar,
};
