-- DropIndex
DROP INDEX "Pasta_usuarioId_nome_key";

-- AlterTable
ALTER TABLE "Pasta" ADD COLUMN "excluidoEm" DATETIME;

-- RedefineTables
PRAGMA defer_foreign_keys=ON;
PRAGMA foreign_keys=OFF;
CREATE TABLE "new_Credencial" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "titulo" TEXT NOT NULL,
    "url" TEXT,
    "login" TEXT,
    "senhaCifrada" TEXT NOT NULL,
    "iv" TEXT NOT NULL,
    "authTag" TEXT NOT NULL,
    "notas" TEXT,
    "pastaId" INTEGER,
    "usuarioId" INTEGER NOT NULL,
    "criadoEm" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizadoEm" DATETIME NOT NULL,
    "excluidoEm" DATETIME,
    "excluidaComPasta" BOOLEAN NOT NULL DEFAULT false,
    CONSTRAINT "Credencial_pastaId_fkey" FOREIGN KEY ("pastaId") REFERENCES "Pasta" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Credencial_usuarioId_fkey" FOREIGN KEY ("usuarioId") REFERENCES "Usuario" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);
INSERT INTO "new_Credencial" ("atualizadoEm", "authTag", "criadoEm", "id", "iv", "login", "notas", "pastaId", "senhaCifrada", "titulo", "url", "usuarioId") SELECT "atualizadoEm", "authTag", "criadoEm", "id", "iv", "login", "notas", "pastaId", "senhaCifrada", "titulo", "url", "usuarioId" FROM "Credencial";
DROP TABLE "Credencial";
ALTER TABLE "new_Credencial" RENAME TO "Credencial";
PRAGMA foreign_keys=ON;
PRAGMA defer_foreign_keys=OFF;

-- CreateIndex
CREATE INDEX "Pasta_usuarioId_idx" ON "Pasta"("usuarioId");

