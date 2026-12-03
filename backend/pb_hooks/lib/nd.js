/// <reference path="../../pb_data/types.d.ts" />

// Funções compartilhadas pelos hooks. Os handlers do PocketBase rodam isolados e não enxergam o escopo do
// arquivo: cada handler faz `require(`${__hooks}/lib/nd.js`)` dentro dele.

// Brasil sem horário de verão desde 2019: o "dia" do app é UTC-3.
const TZ_OFFSET_HOURS = -3;
const MAX_PHOTOS_PER_DAY = 3;
// Sem 0/O/1/I para o código não ser lido errado.
const CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const DAILY_SLOTS = ["activity", "conversation"];

function pad(n) {
  return n < 10 ? "0" + n : "" + n;
}

/** Data local (America/Sao_Paulo) no formato YYYY-MM-DD. */
function localDate(now) {
  const d = new Date((now || new Date()).getTime() + TZ_OFFSET_HOURS * 3600 * 1000);
  return d.getUTCFullYear() + "-" + pad(d.getUTCMonth() + 1) + "-" + pad(d.getUTCDate());
}

/** Início do dia local em UTC, no formato que o PocketBase grava nos campos autodate. */
function dayStartUtc(date) {
  const parts = date.split("-").map((p) => parseInt(p, 10));
  const d = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2]) - TZ_OFFSET_HOURS * 3600 * 1000);
  return d.toISOString().replace("T", " ");
}

function isValidDate(date) {
  if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date)) return false;
  const d = new Date(date + "T00:00:00Z");
  return !isNaN(d.getTime()) && d.toISOString().slice(0, 10) === date;
}

/** Só aceita a data que o aparelho diz ser "hoje" se estiver a no máximo 1 dia da data do servidor (fusos). */
function isNearToday(date) {
  const diff = Math.abs(new Date(date + "T00:00:00Z").getTime() - new Date(localDate() + "T00:00:00Z").getTime());
  return diff <= 24 * 3600 * 1000;
}

function generateCode() {
  let code = "";
  for (let i = 0; i < 6; i++) {
    code += CODE_ALPHABET.charAt(Math.floor(Math.random() * CODE_ALPHABET.length));
  }
  return code;
}

/**
 * Escolhe a atividade do slot para o casal: interesse dos dois vale 2 pontos, de um só vale 1; atividade já
 * sugerida ao casal sai da lista (se tudo já foi usado, recomeça). Empate é sorteado.
 */
function pickActivity(app, coupleId, slot, members) {
  const candidates = app.findRecordsByFilter("activities", "kind = {:kind} && active = true", "", 0, 0, { kind: slot });
  if (candidates.length === 0) return null;

  const used = {};
  for (const ca of app.findRecordsByFilter("couple_activities", "couple = {:c} && slot = {:s}", "", 0, 0, { c: coupleId, s: slot })) {
    used[ca.getString("activity")] = true;
  }
  let pool = candidates.filter((a) => !used[a.id]);
  if (pool.length === 0) pool = candidates;

  const weight = {};
  for (const m of members) {
    for (const i of m.getStringSlice("interests")) {
      weight[i] = (weight[i] || 0) + 1;
    }
  }

  let best = [];
  let bestScore = -1;
  for (const a of pool) {
    let score = 0;
    for (const i of a.getStringSlice("interests")) {
      score += weight[i] || 0;
    }
    if (score > bestScore) {
      bestScore = score;
      best = [a];
    } else if (score === bestScore) {
      best.push(a);
    }
  }
  return best[Math.floor(Math.random() * best.length)];
}

// Mês mais antigo aceito para "desde quando estão juntos".
const MIN_TOGETHER_SINCE = "1950-01";
// Cada item de "prefiro não dizer" e os campos que precisam ficar vazios com ele.
const DECLINED_FIELDS = { children: ["children"], location: ["state", "city"], profession: ["profession"] };

/**
 * Confere o perfil já com os dados da requisição aplicados. `currentMonth` = "YYYY-MM" de hoje no horário de
 * Brasília. Devolve a mensagem de erro ou null. Formato e valores de select o próprio schema já recusa.
 */
function validateProfile(record, currentMonth) {
  const since = record.getString("together_since");
  // Comparação de texto funciona porque "YYYY-MM" ordena como data.
  if (since && (since < MIN_TOGETHER_SINCE || since > currentMonth)) {
    return "Escolha um mês entre 1950 e o mês atual.";
  }
  if (record.getString("city") && !record.getString("state")) {
    return "Escolha o estado antes da cidade.";
  }
  for (const item of record.getStringSlice("declined")) {
    for (const field of DECLINED_FIELDS[item] || []) {
      if (record.getString(field)) {
        return "Esse dado está marcado como \"prefiro não dizer\". Tire a marcação para preencher.";
      }
    }
  }
  return null;
}

function serializeCoupleActivity(ca, activity) {
  return {
    id: ca.id,
    date: ca.getString("date"),
    slot: ca.getString("slot"),
    status: ca.getString("status") || "pending",
    activity: {
      id: activity.id,
      title: activity.getString("title"),
      description: activity.getString("description"),
      kind: activity.getString("kind"),
      duration_min: activity.getInt("duration_min"),
    },
  };
}

module.exports = {
  MAX_PHOTOS_PER_DAY,
  DAILY_SLOTS,
  localDate,
  dayStartUtc,
  isValidDate,
  isNearToday,
  generateCode,
  pickActivity,
  serializeCoupleActivity,
  validateProfile,
};
