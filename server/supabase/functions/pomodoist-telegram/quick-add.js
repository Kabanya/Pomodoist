// Public module shared by the chat webhook and Mini App. Resolve dates at
// capture time so offline delivery and retries cannot move a task to another day.
const todayWords = new Set(["today", "сегодня", "heute", "hoy", "aujourd'hui",
  "aujourd’hui", "aujourdhui", "hoje", "今天", "اليوم", "今日", "오늘"]);
const tomorrowWords = new Set(["tomorrow", "завтра", "morgen", "mañana", "demain",
  "amanhã", "amanha", "明天", "غدا", "غداً", "غدًا", "明日", "내일"]);

export function calendarDay(value) {
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return false;
  const date = new Date(value + "T00:00:00Z");
  return Number.isFinite(+date) && date.toISOString().slice(0, 10) === value;
}

// Calendar arithmetic stays on UTC dates, including local weeks that cross DST.
export function shiftDay(day, offset) {
  const date = new Date(day + "T00:00:00Z");
  date.setUTCDate(date.getUTCDate() + offset);
  return date.toISOString().split("T")[0];
}

export function weekDates(day) {
  const index = (new Date(day + "T00:00:00Z").getUTCDay() + 6) % 7;
  return Array.from({ length: 7 }, (_, i) => shiftDay(day, i - index));
}

/**
 * Only consume an unambiguous suffix. Keep mentions, hashtags, line breaks
 * and metadata-only titles literal.
 * @param {string} input
 * @param {string} today ISO calendar day in the sender's time zone
 * @param {string} view
 * @param {string} selectedDay default date in the Mini App calendar
 */
export function quickAdd(input, today, view = "inbox", selectedDay = today) {
  const title = input.trim();
  const tomorrow = shiftDay(today, 1);
  const defaultDate = view === "today" ? selectedDay : view === "upcoming" ? tomorrow : undefined;
  let content = title, date, priority, estimatedFocusIntervals;
  const tokens = [...title.matchAll(/\S+/gu)];
  for (const match of tokens.reverse()) {
    const token = match[0].toLowerCase();
    const rank = /^(?:p|п|أ|优|優|우|!!)([1-4])$/u.exec(token);
    const estimate = /^([1-9]\d{0,2})(?:p|п|ب|番|ポ|뽀)$/u.exec(token);
    if (rank && !priority) priority = Number(rank[1]);
    else if (estimate && !estimatedFocusIntervals) estimatedFocusIntervals = Number(estimate[1]);
    else if (!date && todayWords.has(token)) date = today;
    else if (!date && tomorrowWords.has(token)) date = tomorrow;
    else if (!date && calendarDay(token)) date = token;
    else break;
    content = title.slice(0, match.index).trimEnd();
  }
  if (!content) return { content: title, date: defaultDate };
  return { content, date: date ?? defaultDate, priority, estimatedFocusIntervals };
}
