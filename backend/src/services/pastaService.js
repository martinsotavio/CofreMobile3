const prisma = require('../lib/prisma');
const AppError = require('../errors/AppError');
const credencialService = require('./credencialService');

// conta só as que não estão na lixeira
const comContagem = { _count: { select: { credenciais: { where: { excluidoEm: null } } } } };
const ativa = { excluidoEm: null };

const formatar = ({ _count, ...pasta }) => ({ ...pasta, totalCredenciais: _count.credenciais });

async function garantirNomeLivre(usuarioId, nome, ignorarId) {
  const existente = await prisma.pasta.findFirst({ where: { usuarioId, nome, ...ativa } });
  if (existente && existente.id !== ignorarId) {
    throw new AppError(409, 'Já existe uma pasta com esse nome', 'FOLDER_NAME_IN_USE');
  }
}

async function listar(usuarioId) {
  const pastas = await prisma.pasta.findMany({ where: { usuarioId, ...ativa }, include: comContagem, orderBy: { nome: 'asc' } });
  return pastas.map(formatar);
}

/** Busca filtrando pelo dono: pasta de outro usuário responde 404, sem revelar que existe. */
async function buscar(usuarioId, id) {
  const pasta = await prisma.pasta.findFirst({ where: { id, usuarioId, ...ativa }, include: comContagem });
  if (!pasta) throw AppError.naoEncontrado('Pasta não encontrada');
  return formatar(pasta);
}

async function criar(usuarioId, { nome }) {
  await garantirNomeLivre(usuarioId, nome);
  return formatar(await prisma.pasta.create({ data: { nome, usuarioId }, include: comContagem }));
}

async function atualizar(usuarioId, id, { nome }) {
  await buscar(usuarioId, id);
  await garantirNomeLivre(usuarioId, nome, id);
  return formatar(await prisma.pasta.update({ where: { id }, data: { nome }, include: comContagem }));
}

// manda a pasta e as senhas dela pra lixeira
async function remover(usuarioId, id) {
  await buscar(usuarioId, id);
  const agora = new Date();
  await prisma.$transaction([
    prisma.credencial.updateMany({
      where: { pastaId: id, excluidoEm: null },
      data: { excluidoEm: agora, excluidaComPasta: true },
    }),
    prisma.pasta.update({ where: { id }, data: { excluidoEm: agora } }),
  ]);
}

async function listarCredenciais(usuarioId, id) {
  const pasta = await buscar(usuarioId, id);
  const credenciais = await credencialService.listar(usuarioId, { pastaId: id });
  return { ...pasta, credenciais };
}

module.exports = { listar, buscar, criar, atualizar, remover, listarCredenciais };
