import { calendarDay, quickAdd, shiftDay, weekDates } from "./quick-add.js";
import {
  applyOptimisticCommand,
  dayInZone,
  formatClock,
  localTime,
  localeFor,
  remainingSeconds,
  scheduleFor,
  taskPatch,
  textFor,
  timedRange,
} from "./core.js";

const config = window.pomodoistRuntimeConfig ?? {};
const appName = { local: "Pomodoist-Dev", development: "Pomodoist-Dev", staging: "Pomodoist-Stg" }[config.environment] ?? "Pomodoist";
document.title = appName;
document.querySelector(".eyebrow").textContent = appName;
document.querySelector(".navigation").setAttribute("aria-label", appName);
// Keep the external SDK off the webview's load path. A slow telegram.org
// must not keep Telegram's native splash over the Mini App.
const sdk = loadTelegram();
let WebApp = window.Telegram?.WebApp ?? launchBridge();
const initialSdk = Promise.race([
  sdk,
  new Promise((resolve) => setTimeout(resolve, 900)),
]);
if (!WebApp.initData) WebApp = await initialSdk ?? WebApp;
const telegramContext = typeof WebApp?.initData === "string" &&
  WebApp.initData.length > 0;
const locale = localeFor(
  telegramContext
    ? WebApp.initDataUnsafe?.user?.language_code ?? "en"
    : navigator.language,
);
const text = textFor(locale);
const endpoint = `${config.supabaseUrl ?? ""}/functions/v1/pomodoist-telegram`;
const botName = config.environment === "staging"
  ? "pomodoist_test_bot"
  : "pomodoist_bot";
const draftKey = "pomodoist.telegram.draft.v1";
const draftScheduleKey = "pomodoist.telegram.draft-schedule.v1";
const pendingKey = "pomodoist.telegram.pending.v1";
const elements = Object.fromEntries(
  [...document.querySelectorAll("[id]")].map(
    (element) => [element.id, element],
  ),
);
const timeZone = Intl.DateTimeFormat().resolvedOptions().timeZone || "UTC";
let state = { account: { linked: false }, inbox: [], tasks: [], focus: null };
let serverState = state;
let pendingCommands = [];
let view = "today", page = 0, selectedId = null, editingTask = null;
let selectedDay = null, timeline = true, adding = false;
let routeGeneration = 0, serverGeneration = 0, snapshotRequest = 0;
let snapshotsInFlight = 0, lastUpdatedAt = null, refreshFailed = false;
let busy = false,
  loadingRoute = false,
  detailBusy = false;
let attemptedCompletion, serverOffset = 0;
let searchTimer, lastCompleted = null, toastTimer, draftTimer, clockTimer, refreshTimer;
let storageWrites = Promise.resolve();
let imageSession;

document.documentElement.lang = locale;
document.documentElement.dir = text.direction;
applyText();
if (!elements.boot?.dataset.ready) WebApp.ready();
if (elements.boot) elements.boot.hidden = true;
applyTheme();
if (!telegramContext) {
  elements.loading.hidden = true;
  elements.outside.hidden = false;
} else {
  WebApp.expand();
  bindUi();
  bindTelegram();
  start().catch(showFatal);
}

sdk.then((late) => {
  if (!late || late === WebApp || late.initData !== WebApp.initData) return;
  WebApp = late;
  applyTheme();
  if (telegramContext) {
    bindTelegram();
    syncBackButton();
  }
});

function loadTelegram() {
  if (window.Telegram?.WebApp) return Promise.resolve(window.Telegram.WebApp);
  return new Promise((resolve) => {
    const load = () => {
      const script = document.createElement("script");
      script.src = document.querySelector("[data-telegram-sdk]").dataset.telegramSdk;
      script.onload = () => resolve(window.Telegram?.WebApp);
      script.onerror = () => resolve(null);
      document.head.append(script);
    };
    if (document.readyState === "complete") load();
    else window.addEventListener("load", load, { once: true });
  });
}

function launchBridge() {
  // Only the server authenticates this raw launch string. The user field
  // is a display hint and must never be used to identify an account.
  const hash = location.hash.slice(1);
  const initData = new URLSearchParams(hash.slice(hash.indexOf("?") + 1))
    .get("tgWebAppData") ?? "";
  let user;
  try {
    user = JSON.parse(new URLSearchParams(initData).get("user"));
  } catch { /* Use the default language for a malformed hint. */ }
  function post(eventType, eventData = "") {
    const message = JSON.stringify({ eventType, eventData });
    if (window.TelegramWebviewProxy?.postEvent) {
      window.TelegramWebviewProxy.postEvent(eventType, JSON.stringify(eventData));
    } else if (window.external?.notify) {
      window.external.notify(message);
    } else if (window.parent !== window) {
      window.parent.postMessage(message, "https://web.telegram.org");
    } else return false;
    return true;
  }
  return {
    initData,
    initDataUnsafe: { user },
    ready: () => post("web_app_ready"),
    expand: () => post("web_app_expand"),
    openLink(url) {
      if (new URL(url).protocol !== "https:") return;
      if (!post("web_app_open_link", { url })) {
        window.open(url, "_blank", "noopener,noreferrer");
      }
    },
  };
}

function bindTelegram() {
  WebApp.onEvent?.("themeChanged", applyTheme);
  WebApp.onEvent?.("activated", refreshInBackground);
  WebApp.SettingsButton?.onClick(openSettings);
  WebApp.SettingsButton?.show();
  WebApp.BackButton?.onClick(goBack);
  // Controls live in the Mini App and remain available on every Telegram client.
  WebApp.MainButton?.hide();
  WebApp.SecondaryButton?.hide();
}

function searching() {
  return view === "all" || view === "completed" || view === "any";
}

function query() {
  return {
    view: view === "focus" ? "inbox" : view,
    ...(view === "today" ? { day: selectedDay ?? dayInZone(Date.now(), timeZone) } : {}),
    page,
    timeZone,
    ...(searching() ? { search: elements["search-input"].value.trim() } : {}),
    ...(selectedId ? { taskId: selectedId } : {}),
  };
}

function acceptSnapshot(snapshot) {
  serverState = snapshot;
  const generated = Date.parse(snapshot.generatedAt);
  serverOffset = Number.isFinite(generated) ? generated - Date.now() : 0;
  lastUpdatedAt = new Date();
  refreshFailed = false;
}

async function start() {
  const [draft, pending, initial, schedule] = await Promise.all([
    storageGet(draftKey),
    storageGet(pendingKey),
    api("snapshot", query()),
    storageGet(draftScheduleKey),
  ]);
  let snapshot = initial;
  if (draft) {
    elements["task-input"].value = draft;
    adding = true;
    const [day, time] = (schedule ?? "").split("T");
    if (calendarDay(day) && !day.startsWith("0000")) {
      if (day !== initial.calendar?.day) {
        selectedDay = day;
        snapshot = await api("snapshot", query());
      }
      elements["add-time"].value = time ?? "";
    }
  }
  if (pending) {
    try {
      const parsed = JSON.parse(pending);
      pendingCommands = (Array.isArray(parsed) ? parsed : [parsed])
        .filter((command) => typeof command?.type === "string").map(
          (command) => ({ command }),
        );
    } catch {
      await storageRemove(pendingKey);
    }
  }
  acceptSnapshot(snapshot);
  projectState();
  elements.loading.hidden = true;
  elements.app.hidden = false;
  render();
  syncBackButton();
  if (!clockTimer) clockTimer = window.setInterval(tick, 1000);
  if (!refreshTimer) refreshTimer = window.setInterval(refreshInBackground, 60_000);
  void drainCommands();
}

function captureFields() {
  const today = dayInZone(Date.now(), timeZone);
  return quickAdd(elements["task-input"].value, today, view, selectedDay ?? today);
}

function showPreview() {
  const fields = captureFields();
  elements["quick-preview"].textContent = [
    fields.date && scheduleLabel({ day: fields.date }),
    fields.priority && `P${fields.priority}`,
    fields.estimatedFocusIntervals && `${text.focus} × ${fields.estimatedFocusIntervals}`,
  ].filter(Boolean).join(" · ") || text.quickExample;
}

function saveDraft() {
  draftTimer = null;
  const time = elements["add-time"].value;
  const day = selectedDay ?? dayInZone(Date.now(), timeZone);
  if (view === "today" && (selectedDay || time)) void storageSet(draftScheduleKey, day + "T" + time);
  else void storageRemove(draftScheduleKey);
  void storageSet(draftKey, elements["task-input"].value);
}

function bindUi() {
  elements.week.addEventListener("click", (event) => {
    const day = event.target.closest("[data-day]")?.dataset.day;
    if (day) selectDay(day);
  });
  elements["week-prev"].onclick = () => selectDay(elements["week-prev"].dataset.day);
  elements["week-next"].onclick = () => selectDay(elements["week-next"].dataset.day);
  elements["layout-toggle"].onclick = () => {
    timeline = !timeline;
    render();
  };
  elements["day-add"].onclick = () => {
    adding = !adding;
    render();
    syncBackButton();
    if (adding) elements["task-input"].focus();
  };
  elements["add-form"].addEventListener("keydown", (event) => {
    if (event.key === "Escape" && adding) elements["day-add"].click();
  });
  elements["search-input"].addEventListener("keydown", (event) => {
    if (event.key === "Enter" && !event.isComposing) elements["search-input"].blur();
  });
  elements["search-input"].addEventListener("input", () => {
    window.clearTimeout(searchTimer);
    routeGeneration++;
    loadingRoute = true;
    render();
    searchTimer = window.setTimeout(() => navigate(view), 250);
  });
  elements["task-input"].addEventListener("focus", showPreview);
  document.querySelectorAll("[data-view]").forEach((button) => {
    button.addEventListener("click", () => navigate(button.dataset.view));
  });
  elements["previous-page"].addEventListener(
    "click",
    () => navigate(view, page - 1, selectedDay),
  );
  elements["next-page"].addEventListener(
    "click",
    () => navigate(view, page + 1, selectedDay),
  );
  elements["refresh-button"].addEventListener("click", refreshUi);
  elements["add-form"].addEventListener("submit", async (event) => {
    event.preventDefault();
    const content = elements["task-input"].value.trim();
    if (!content) return;
    const fields = captureFields();
    const time = view === "today" ? elements["add-time"].value : "";
    if (time) {
      try {
        Object.assign(fields, timedRange(fields.date, time, fields.estimatedFocusIntervals));
        delete fields.date;
      } catch {
        showTransient(text.invalidTime);
        elements["add-time"].focus();
        return;
      }
    }
    window.clearTimeout(draftTimer);
    draftTimer = null;
    elements["task-input"].value = "";
    elements["add-time"].value = "";
    elements["task-input"].blur();
    adding = false;
    syncBackButton();
    void storageRemove(draftKey);
    void storageRemove(draftScheduleKey);
    haptic("impactOccurred", "light");
    try {
      await sendCommand({ type: "task.create", ...fields });
    } catch (error) {
      if (!elements["task-input"].value) {
        elements["task-input"].value = content;
        if (view === "today") {
          adding = true;
          elements["add-time"].value = time;
          render();
          syncBackButton();
        }
        showPreview();
        saveDraft();
      }
      showTransient(errorMessage(error));
    }
  });
  elements["add-form"].addEventListener("input", () => {
    showPreview();
    window.clearTimeout(draftTimer);
    draftTimer = window.setTimeout(saveDraft, 250);
  });
  elements["task-list"].addEventListener("click", (event) => {
    const button = event.target.closest("button[data-task]");
    if (button) void openTask(button.dataset.task);
  });
  elements["task-list"].addEventListener("change", (event) => {
    const checkbox = event.target.closest("input[data-complete]");
    const task = state.tasks.find((item) =>
      item.id === checkbox?.dataset.complete
    );
    if (task) void completeTask(task);
  });
  elements["undo-button"].addEventListener("click", async () => {
    if (!lastCompleted) return;
    const task = lastCompleted;
    lastCompleted = null;
    hideToast();
    try {
      await sendCommand({
        type: "task.uncomplete",
        taskId: task.id,
        optimisticTask: task,
      });
    } catch (error) {
      showTransient(errorMessage(error));
    }
  });
  elements["account-button"].addEventListener("click", openSettings);
  elements["close-settings"].addEventListener(
    "click",
    () => elements["settings-dialog"].close(),
  );
  elements["settings-dialog"].addEventListener("close", syncBackButton);
  elements["link-account"].addEventListener("click", beginLink);
  elements["sign-out"].addEventListener("click", signOut);
  elements["open-app"].addEventListener("click", openApp);
  elements["detail-open-app"].addEventListener("click", openApp);
  elements["close-task"].addEventListener(
    "click",
    () => elements["task-dialog"].close(),
  );
  elements["close-preview"].addEventListener("click", () => elements["image-preview"].close());
  elements["task-dialog"].addEventListener("close", () => {
    clearImages();
    detailBusy = false;
    selectedId = null;
    editingTask = null;
    routeGeneration++;
    syncBackButton();
  });
  elements["edit-form"].addEventListener("input", () => {
    if (editingTask) updateScheduleHint();
    saveDetailDraft();
  });
  elements["edit-form"].addEventListener("submit", saveTask);
  elements["complete-task"].addEventListener(
    "click",
    () => void completeTask(state.task),
  );
  elements["start-focus"].addEventListener("click", () => {
    const task = state.task;
    if (!task || state.focus || focusPending()) return;
    elements["task-dialog"].close();
    void navigate("focus");
    void runCommand({ type: "focus.start", taskId: task.id });
  });
  elements["focus-start"].addEventListener("click", () => {
    if (state.focus || focusPending()) return;
    haptic("impactOccurred", "light");
    void runCommand({ type: "focus.start" });
  });
  elements["focus-toggle"].addEventListener(
    "click",
    () => {
      const status = state.focus?.interval.status;
      if (status === "ready" && state.focus.revision == null) return openApp();
      void focusCommand(status === "ready" ? "startReady" : status === "paused" ? "resume" : "pause");
    },
  );
  elements["focus-stop"].addEventListener("click", () => strictExit() ? openApp() : focusCommand("stop"));
  elements["focus-finish"].addEventListener(
    "click",
    () => focusCommand("complete"),
  );
  elements["refresh-task"].addEventListener("click", async () => {
    const id = selectedId;
    if (!detailBusy && await refreshUi() && !detailBusy && selectedId === id && state.task) {
      fillDetail(state.task, true);
    }
  });
  elements["delete-task"].addEventListener("click", () => {
    elements["delete-confirmation"].hidden = false;
  });
  elements["cancel-delete"].addEventListener("click", () => {
    elements["delete-confirmation"].hidden = true;
  });
  elements["confirm-delete"].addEventListener("click", async () => {
    const task = state.task;
    if (!task) return;
    setDetailBusy(true);
    try {
      await sendCommand({
        type: "task.delete",
        taskId: task.id,
        expectedRevision: task.revision,
      });
      if (selectedId === task.id) elements["task-dialog"].close();
    } catch (error) {
      showDetailError(error, task.id);
    } finally {
      setDetailBusy(false);
    }
  });
  elements["retry-button"].addEventListener("click", () => {
    elements.error.hidden = true;
    elements.loading.hidden = false;
    start().catch(showFatal);
  });
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden) refreshInBackground();
  });
  window.addEventListener("online", refreshInBackground);
  window.addEventListener("offline", render);
}

function selectDay(day) {
  void navigate("today", 0, day === dayInZone(Date.now(), timeZone) ? null : day);
}

async function navigate(nextView, nextPage = 0, day = null) {
  window.clearTimeout(searchTimer);
  if (draftTimer) {
    window.clearTimeout(draftTimer);
    saveDraft();
  }
  selectedDay = day;
  adding = false;
  view = nextView;
  if (!searching()) elements["search-input"].value = "";
  page = Math.max(0, nextPage);
  routeGeneration++;
  loadingRoute = true;
  render();
  syncBackButton();
  await refreshUi();
}

async function refreshSnapshot() {
  const route = routeGeneration,
    generation = serverGeneration,
    request = ++snapshotRequest;
  const isCurrent = () => route === routeGeneration &&
    generation === serverGeneration && request === snapshotRequest;
  snapshotsInFlight++;
  try {
    const snapshot = await api("snapshot", query());
    if (!isCurrent()) return false;
    acceptSnapshot(snapshot);
    page = snapshot.page ?? page;
    loadingRoute = false;
    projectState();
    render();
    return true;
  } catch (error) {
    if (!isCurrent()) return false;
    refreshFailed = true;
    renderSyncStatus();
    throw error;
  } finally {
    snapshotsInFlight--;
  }
}

function refreshInBackground() {
  if (elements.app.hidden || document.hidden || WebApp?.isActive === false ||
    !navigator.onLine || busy || detailBusy || snapshotsInFlight) return;
  void refreshUi(true);
}

async function refreshUi(background = false) {
  try {
    const updated = await refreshSnapshot();
    void drainCommands();
    return updated;
  } catch (error) {
    if (background !== true) showTransient(errorMessage(error));
    return false;
  }
}

function sendCommand(command) {
  const queued = {
    ...command,
    id: command.id ?? crypto.randomUUID(),
    optimisticAt: new Date(Date.now() + serverOffset).toISOString(),
  };
  return new Promise((resolve, reject) => {
    const pending = { command: queued, resolve, reject };
    pendingCommands.push(pending);
    pending.persisted = persistPending();
    projectState();
    render();
    void drainCommands();
  });
}

async function runCommand(command) {
  try {
    await sendCommand(command);
    return true;
  } catch (error) {
    showTransient(errorMessage(error));
    return false;
  }
}

async function drainCommands() {
  if (busy) return;
  busy = true;
  try {
    while (pendingCommands.length) {
      const pending = pendingCommands[0];
      const route = routeGeneration;
      const request = snapshotRequest;
      const { optimisticAt: _, optimisticTask: __, ...command } =
        pending.command;
      let snapshot;
      try {
        await pending.persisted;
      } catch (error) {
        // A command that could not be saved must not enter the network queue.
        pendingCommands.shift();
        projectState();
        pending.reject?.(error);
        if (!pending.reject) showTransient(errorMessage(error));
        continue;
      }
      try {
        snapshot = await api("command", { ...query(), command });
        serverGeneration++;
      } catch (error) {
        if (error.retryable !== false) {
          showTransient(errorMessage(error));
          break;
        }
        pendingCommands.shift();
        await persistPending().catch(() => {});
        if (command.type.startsWith("focus.") && error.status === 409) {
          // A different device may have advanced the session.
          await refreshSnapshot().catch(() => {});
        }
        projectState();
        render();
        pending.reject?.(error);
        if (!pending.reject) showTransient(errorMessage(error));
        continue;
      }
      pendingCommands.shift();
      // If cleanup fails, the persisted command can safely replay its receipt.
      await persistPending().catch(() => {});
      if (!pendingCommands.length && elements["undo-button"].hidden) {
        hideToast();
      }
      if (["task.update", "task.delete"].includes(command.type)) {
        localStorage.removeItem(detailDraftKey(command.taskId));
      }
      if (route === routeGeneration && request === snapshotRequest) {
        if (selectedId && snapshot.task?.id !== selectedId) {
          snapshot.task = serverState.task;
        }
        acceptSnapshot(snapshot);
        page = snapshot.page ?? page;
        loadingRoute = false;
        projectState();
        render();
      } else {
        // Navigation or a newer snapshot superseded this command response.
        await refreshSnapshot().catch(() => {});
      }
      pending.resolve?.(snapshot);
    }
  } catch (error) {
    showTransient(errorMessage(error));
  } finally {
    busy = false;
    render();
  }
}

function projectState() {
  state = pendingCommands.reduce(
    (current, pending) => applyOptimisticCommand(current, pending.command),
    serverState,
  );
}

function persistPending() {
  return pendingCommands.length
    ? storageSet(
      pendingKey,
      JSON.stringify(pendingCommands.map((pending) => pending.command)),
    )
    : storageRemove(pendingKey);
}

async function api(action, extra = {}) {
  if (!telegramContext) throw new Error("telegram_context_required");
  const response = await fetch(endpoint, {
    method: "POST",
    signal: AbortSignal.timeout(15000),
    headers: {
      "content-type": "application/json",
      apikey: config.supabaseAnonKey ?? "",
      "X-Telegram-Init-Data": WebApp.initData,
    },
    body: JSON.stringify({ apiVersion: 1, action, ...extra }),
  });
  const payload = await response.json().catch(() => ({
    ok: false,
    code: "invalid_response",
  }));
  if (!response.ok || payload.ok !== true) {
    const error = new Error(payload.code ?? "request_failed");
    error.status = response.status;
    error.retryable = payload.code === "retry_later" ||
      response.status === 401 || response.status === 429 ||
      response.status >= 500;
    throw error;
  }
  return payload.data;
}

const calendarFormat = (options) =>
  new Intl.DateTimeFormat(locale, { timeZone: "UTC", ...options });
const monthFormat = calendarFormat({ month: "long", year: "numeric" });
const weekdayFormat = calendarFormat({ weekday: locale === "ar" ? "narrow" : "short" });
const dateFormat = calendarFormat({ month: "long", day: "numeric" });
const dayFormat = calendarFormat({ day: "numeric" });
const timeFormat = new Intl.DateTimeFormat(locale, {
  timeZone, hour: "2-digit", minute: "2-digit", hourCycle: "h23",
});
const minutesFormat = new Intl.NumberFormat(locale, { style: "unit", unit: "minute" });

function renderCalendar(day, today) {
  elements.month.textContent = monthFormat.format(new Date(day)).replace(/\sг\.$/, "");
  for (const [id, delta, label] of [["week-prev", -7, text.previous], ["week-next", 7, text.next]]) {
    const target = shiftDay(day, delta);
    const button = elements[id];
    button.dataset.day = target;
    button.disabled = !calendarDay(target) || target.startsWith("0000");
    button.setAttribute("aria-label", label + " · " + dateFormat.format(new Date(target)));
  }
  const counts = state.calendar?.counts ?? {};
  weekDates(day).forEach((date, index) => {
    let button = elements.week.children[index];
    if (!button) {
      button = document.createElement("button");
      button.type = "button";
      button.append(document.createElement("span"), document.createElement("strong"));
      elements.week.append(button);
    }
    const value = new Date(date);
    button.dataset.day = date;
    button.disabled = !calendarDay(date) || date.startsWith("0000");
    button.firstChild.textContent = weekdayFormat.format(value);
    button.lastChild.textContent = dayFormat.format(value);
    button.classList.toggle("occupied", counts[date] > 0);
    button.setAttribute("aria-pressed", String(date === day));
    button.setAttribute("aria-label", value.toLocaleDateString(locale, { dateStyle: "full", timeZone: "UTC" }) +
      (counts[date] ? " · " + text.taskCount + ": " + counts[date] : ""));
    if (date === today) button.setAttribute("aria-current", "date");
    else button.removeAttribute("aria-current");
  });
  elements["layout-toggle"].setAttribute("aria-label", timeline ? text.showList : text.showTimeline);
  elements["day-add"].setAttribute("aria-expanded", String(adding));
  elements["day-add"].setAttribute("aria-label", adding ? text.close : text.addPlaceholder);
}

function render() {
  if (elements.app.hidden) return;
  const focusView = view === "focus";
  const planner = view === "today";
  const today = dayInZone(Date.now(), timeZone);
  const day = selectedDay ?? today;
  const scheduleView = planner && timeline;
  elements.app.classList.toggle("planner", planner);
  elements.app.classList.toggle("timeline", scheduleView);
  elements.calendar.hidden = elements["day-controls"].hidden = !planner;
  const accountParent = planner ? elements["week-header"] : elements.topbar;
  if (elements["account-button"].parentNode !== accountParent) accountParent.append(elements["account-button"]);
  if (planner) renderCalendar(day, today);
  elements["inbox-title"].textContent = planner && day !== today
    ? dateFormat.format(new Date(day)) : searching() ? text.search : text[view];
  elements["search-panel"].hidden = !searching();
  elements["search-panel"].querySelectorAll("[data-view]").forEach((button) => {
    button.setAttribute("aria-pressed", String(button.dataset.view === view));
  });
  elements["view-meta"].textContent = planner ? (loadingRoute ? "…" : state.total ?? 0) : focusView
    ? text.focusHint
    : `${text.taskCount}: ${
      loadingRoute ? "…" : state.total ?? 0
    } · ${timeZone}`;
  document.querySelectorAll(".navigation [data-view]").forEach((button) => {
    button.setAttribute(
      "aria-current",
      button.dataset.view === (searching() ? "all" : view) ? "page" : "false",
    );
  });
  elements["add-form"].hidden = focusView || searching() || (planner && !adding);
  elements["quick-time"].hidden = !planner;
  elements["add-time"].disabled = !planner;
  elements["task-list"].hidden = focusView || loadingRoute;
  elements.empty.hidden = focusView || !loadingRoute && state.tasks.length > 0;
  elements.empty.textContent = loadingRoute
    ? text.loading
    : view === "inbox"
    ? text.empty
    : text.emptyView;
  if (!loadingRoute && !focusView) {
    elements["task-list"].replaceChildren(...state.tasks.map((task) => {
      const item = document.createElement("li");
      item.className = `task${
        task.status === "completed" ? " is-completed" : ""
      }`;
      item.style.setProperty("--priority", `var(--p${task.priority ?? 4})`);
      const checkbox = document.createElement("input");
      checkbox.type = "checkbox";
      checkbox.checked = task.status === "completed";
      checkbox.dataset.complete = task.id;
      checkbox.disabled = pendingCommands.some((p) =>
        p.command.taskId === task.id
      );
      checkbox.setAttribute(
        "aria-label",
        `${checkbox.checked ? text.restore : text.complete}: ${task.content}`,
      );
      const button = document.createElement("button");
      button.type = "button";
      button.className = "task-content";
      button.dataset.task = task.id;
      const title = document.createElement("span");
      title.className = "task-title";
      title.textContent = task.content;
      const meta = document.createElement("span");
      meta.className = "task-meta";
      const schedule = scheduleFor(task.dueJson);
      const timing = document.createElement("span");
      if (task.day && task.day < today && !checkbox.checked) timing.className = "overdue";
      const timed = scheduleView && task.day === day && schedule.type === "timed" &&
        Number.isFinite(Date.parse(schedule.start));
      if (timed) {
        const minutes = Math.round((Date.parse(schedule.end) - Date.parse(schedule.start)) / 60000);
        timing.textContent = minutes > 0 ? minutesFormat.format(minutes) : "";
        timing.title = scheduleLabel(task);
      } else {
        timing.textContent = scheduleView && task.day === day ? text.allDay : scheduleLabel(task);
      }
      const project = task.projectId === "inbox" ? text.inbox : task.projectName;
      if (scheduleView && project) {
        const name = document.createElement("span");
        name.className = "project";
        if (/^#[0-9a-f]{6}$/i.test(task.projectColor)) name.style.setProperty("--project", task.projectColor);
        name.textContent = project;
        meta.append(name);
      }
      const extra = [
        scheduleView || task.projectId === "inbox" ? "" : task.projectName,
        schedule.recurrence || schedule.recurrenceSeriesId ? text.repeat : "",
        focusProgress(task),
        !scheduleView && task.priority < 4 ? `P${task.priority}` : "",
        task.id === state.focus?.run.taskId ? text.focus : "",
      ].filter(Boolean).join(" · ");
      if (timing.textContent) {
        if (meta.hasChildNodes()) meta.append(" · ");
        meta.append(timing);
      }
      if (extra) meta.append((meta.hasChildNodes() ? " · " : "") + extra);
      button.append(title, meta);
      const completion = document.createElement("label");
      completion.className = "task-check";
      completion.append(checkbox);
      if (scheduleView) {
        const slot = document.createElement("span");
        slot.className = "slot";
        if (timed) {
          item.dataset.start = Date.parse(schedule.start);
          slot.textContent = timeFormat.format(Number(item.dataset.start));
        } else {
          slot.textContent = "—";
        }
        const card = document.createElement("div");
        card.className = "appointment";
        card.append(button, completion);
        item.append(slot, card);
      } else item.append(completion, button);
      return item;
    }));
    if (scheduleView && day === today) markCurrentTime();
  }
  elements["pagination"].hidden = focusView || loadingRoute ||
    (state.pages ?? 1) < 2;
  elements["previous-page"].disabled = page === 0;
  elements["next-page"].disabled = page >= (state.pages ?? 1) - 1;
  elements["page-number"].textContent = `${page + 1} / ${state.pages ?? 1}`;
  elements["focus-card"].hidden = !state.focus;
  elements["focus-card"].classList.toggle("compact", !focusView);
  elements["focus-empty"].hidden = !focusView || Boolean(state.focus) ||
    loadingRoute;
  const focusTask = state.focusTask ??
    state.inbox.find((task) => task.id === state.focus?.run.taskId);
  const interval = state.focus?.interval;
  const onBreak = ["shortBreak", "longBreak"].includes(interval?.type);
  const ready = interval?.status === "ready";
  const paused = interval?.status === "paused";
  elements["focus-task"].textContent = onBreak ? text.breakLabel : focusTask?.content ?? text.focus;
  elements["focus-toggle"].textContent = ready
    ? (state.focus.revision == null ? text.openApp : onBreak ? text.startBreak : text.startFocus)
    : paused ? text.resume : text.pause;
  elements["focus-stop"].hidden = ready && state.focus.revision == null;
  elements["focus-stop"].textContent = strictExit() ? text.openApp : text.stop;
  elements["focus-status"].textContent = paused ? text.paused
    : onBreak ? focusTask?.content ?? "" : ready ? text.focusReady : text.focusing;
  renderSyncStatus();
  elements["account-status"].textContent = state.account.linked
    ? text.linked
    : text.guest;
  elements["link-account"].hidden = state.account.linked;
  elements["link-account"].disabled = busy || pendingCommands.length > 0;
  elements["sign-out"].hidden = !state.account.linked;
  elements["sign-out"].disabled = busy;
  updateDetailActions();
  tick();
}

function renderSyncStatus() {
  const messages = [];
  if (!navigator.onLine) messages.push(text.offline);
  if (pendingCommands.length) messages.push(text.pending);
  if (navigator.onLine && refreshFailed) messages.push(text.refreshFailed);
  if (lastUpdatedAt) {
    const time = new Intl.DateTimeFormat(locale, {
      hour: "2-digit", minute: "2-digit", second: "2-digit", timeZone,
    }).format(lastUpdatedAt);
    messages.push(text.updatedAt.replace("{time}", time));
  }
  elements["sync-status"].textContent = messages.join(" ");
}

function focusProgress(task) {
  const completed = task.completedFocusIntervals ?? 0;
  if (task.estimatedFocusIntervals) return `${text.focus} ${completed}/${task.estimatedFocusIntervals}`;
  return completed ? `${text.focus} × ${completed}` : "";
}

function scheduleLabel(task) {
  try {
    const schedule = scheduleFor(task.dueJson);
    if (!task.day) return "";
    const date = new Intl.DateTimeFormat(locale, {
      month: "short",
      day: "numeric",
      timeZone: "UTC",
    }).format(new Date(`${task.day}T12:00:00Z`));
    if (schedule.type !== "timed") return date;
    const clock = (value) =>
      new Intl.DateTimeFormat(locale, {
        timeZone,
        hour: "2-digit",
        minute: "2-digit",
      }).format(new Date(value));
    const endDay = new Intl.DateTimeFormat(locale, {
      timeZone,
      month: "short",
      day: "numeric",
    }).format(new Date(schedule.end));
    const startDay = new Intl.DateTimeFormat(locale, {
      timeZone,
      month: "short",
      day: "numeric",
    }).format(new Date(schedule.start));
    return `${date} ${clock(schedule.start)}–${
      endDay === startDay ? "" : endDay + " "
    }${clock(schedule.end)}`;
  } catch {
    return text.noDate;
  }
}

function strictExit() {
  return state.focus?.strictMode && state.focus.interval.status !== "ready";
}

function focusPending() {
  return pendingCommands.some(({ command }) => command.type.startsWith("focus."));
}

let markedMinute;
function markCurrentTime() {
  const list = elements["task-list"];
  const now = Date.now();
  markedMinute = Math.floor(now / 60000);
  list.querySelector(".now")?.remove();
  const timed = [...list.querySelectorAll("[data-start]")];
  if (!timed.length || state.calendar?.previousStart >= now) return;
  const next = timed.find((item) => Number(item.dataset.start) >= now);
  if (!next && state.calendar?.hasMoreTimed) return;
  const marker = document.createElement("li");
  marker.className = "now";
  const time = document.createElement("time");
  time.className = "slot";
  time.textContent = timeFormat.format(now);
  marker.append(time);
  list.insertBefore(marker, next ?? timed.at(-1).nextSibling);
}

function tick() {
  if (view === "today" && timeline && !loadingRoute && markedMinute !== Math.floor(Date.now() / 60000)) {
    markedMinute = Math.floor(Date.now() / 60000);
    if ((selectedDay ?? state.calendar?.day) === dayInZone(Date.now(), timeZone)) markCurrentTime();
  }
  const pending = focusPending();
  elements["focus-start"].disabled = pending;
  if (!state.focus) return;
  const { interval } = state.focus;
  const running = interval.status === "running";
  const awaitingStart = pendingCommands.some(({ command }) => command.type === "focus.start");
  const seconds = awaitingStart ? Number(interval.plannedSeconds || 0)
    : remainingSeconds(state.focus, Date.now() + serverOffset);
  const elapsed = running && seconds === 0 && interval.plannedSeconds > 0 &&
    Number.isFinite(Date.parse(interval.startedAt));
  elements["focus-clock"].textContent = formatClock(seconds);
  elements["focus-toggle"].disabled = pending || elapsed ||
    (running && state.focus.allowPause === false);
  elements["focus-stop"].disabled = pending;
  elements["focus-finish"].hidden = !elapsed;
  elements["focus-finish"].disabled = pending;
  const key = [interval.id, interval.startedAt, interval.pausedTotalSeconds].join("/");
  if (elapsed && !pendingCommands.length && attemptedCompletion !== key) {
    // A rejection must not cause another automatic command on every tick.
    attemptedCompletion = key;
    void focusCommand("complete");
  }
}

async function focusCommand(action) {
  if (!state.focus || focusPending()) return;
  haptic("impactOccurred", "light");
  await runCommand({
    type: `focus.${action}`,
    runId: state.focus.run.id,
    intervalId: state.focus.interval.id,
    focusRevision: state.focus.revision,
  });
}

async function completeTask(task) {
  if (!task) return;
  const completing = task.status !== "completed";
  if (completing) {
    lastCompleted = task;
    showUndo();
  }
  haptic("notificationOccurred", "success");
  const ok = await runCommand({
    type: completing ? "task.complete" : "task.uncomplete",
    taskId: task.id,
    expectedRevision: task.revision,
    optimisticTask: task,
  });
  if (ok && selectedId === task.id) {
    elements["task-dialog"].close();
    if (completing) showUndo();
  }
}

async function openTask(id) {
  selectedId = id;
  editingTask = null;
  routeGeneration++;
  elements["detail-meta"].textContent = text.loading;
  elements["edit-form"].reset();
  elements["detail-error"].hidden = true;
  elements["delete-confirmation"].hidden = true;
  elements["task-dialog"].showModal();
  setDetailBusy(true);
  syncBackButton();
  try {
    if (!await refreshSnapshot() || selectedId !== id) return;
    if (!state.task) throw new Error("task_not_found");
    fillDetail(state.task);
  } catch (error) {
    showDetailError(error, id);
  } finally {
    if (selectedId === id) setDetailBusy(false);
  }
}

// Images are separate sync entities. Never put bytes or signed URLs in drafts.
function clearImages() {
  imageSession?.abort();
  imageSession = null;
  elements["image-preview"].close();
  elements["image-full"].removeAttribute("src");
  elements["image-list"].replaceChildren();
  elements["image-panel"].hidden = true;
  elements["image-files"].value = "";
  elements["image-files"].onchange = null;
  elements["attach-images"].onclick = null;
}

function storageUrl(signed) {
  const url = new URL(signed);
  if (!url.pathname.startsWith("/storage/v1/object/")) throw new Error("invalid_image");
  // Use the configured API origin, also on installations with a custom domain.
  return new URL(url.pathname + url.search, config.supabaseUrl || url.origin);
}

function imageError(error) {
  if (error.message === "invalid_image") return text.imageLimit;
  if (error.message === "quota_exceeded") return text.imageQuota;
  if (error.message === "pro_required") return text.proImages;
  if (error.message === "link_required") return text.linkImages;
  if (error.message === "expired_init_data" || !navigator.onLine) return errorMessage(error);
  return text.imageError;
}

async function loadImages(taskId) {
  clearImages();
  imageSession = new AbortController();
  const { signal } = imageSession;
  const attach = elements["attach-images"];
  const status = elements["image-status"];
  const picker = elements["image-files"];
  elements["image-panel"].hidden = false;
  attach.disabled = true;
  status.textContent = "";
  if (!state.account.linked) {
    attach.disabled = false;
    attach.onclick = () => openSettings();
    status.textContent = text.linkImages;
    return;
  }
  const request = (action, fields) => api("image", { image: { action, taskId, ...fields } });
  let info;
  try {
    info = await request("capabilities");
  } catch (error) {
    if (!signal.aborted) {
      status.textContent = imageError(error);
      attach.disabled = false;
      attach.onclick = () => loadImages(taskId);
    }
    return;
  }
  if (signal.aborted) return;
  info.images.forEach((image, index) => addImage(image, index, request, signal));
  if (!info.canUpload) {
    status.textContent = imageError(new Error(info.reason));
    return;
  }
  attach.disabled = false;
  attach.onclick = () => picker.click();
  picker.onchange = async () => {
    const files = Array.from(picker.files);
    picker.value = "";
    if (!files.length || signal.aborted) return;
    if (files.some((file) => !file.size || file.size > info.maxFileBytes ||
      !picker.accept.split(",").includes(file.type))) {
      status.textContent = text.imageLimit;
      return;
    }
    attach.disabled = true;
    setDetailBusy(true);
    elements["save-task"].textContent = text.uploading;
    let failure;
    try {
      for (const [index, file] of files.entries()) {
        if (signal.aborted) return;
        status.textContent = `${text.uploading} ${index + 1}/${files.length}`;
        const uploadId = crypto.randomUUID();
        const upload = await request("reserveUpload", {
          uploadId, name: file.name, bytes: file.size, contentType: file.type,
        });
        if (upload.finished) continue;
        const response = await fetch(storageUrl(upload.url), {
          method: "PUT", headers: { "content-type": file.type, "x-upsert": "false" },
          body: file, signal: AbortSignal.timeout(180000), redirect: "error",
        });
        if (!response.ok) throw new Error("image_upload_failed");
        await request("finishUpload", { uploadId });
      }
    } catch (error) {
      failure = imageError(error);
    } finally {
      if (!signal.aborted) {
        setDetailBusy(false);
        const refresh = loadImages(taskId);
        const next = imageSession;
        await refresh;
        if (failure && imageSession === next) status.textContent = failure;
      }
    }
  };
}

function addImage(image, index, request, signal) {
  const button = document.createElement("button");
  button.type = "button";
  button.className = "task-image";
  const name = document.createElement("span");
  name.dir = "auto";
  name.textContent = image.name;
  const size = document.createElement("small");
  size.textContent = new Intl.NumberFormat(locale, {
    style: "unit", unit: image.bytes < 1e6 ? "kilobyte" : "megabyte", maximumFractionDigits: 1,
  }).format(image.bytes / (image.bytes < 1e6 ? 1000 : 1e6));
  button.append(name, size);
  elements["image-list"].append(button);
  let pending;
  async function download() {
    const result = await request("download", { attachmentId: image.id });
    signal.throwIfAborted();
    const response = await fetch(storageUrl(result.url), {
      signal: AbortSignal.any([signal, AbortSignal.timeout(60000)]), redirect: "error",
    });
    if (!response.ok) throw new Error("image_download_failed");
    const blob = await response.blob();
    signal.throwIfAborted();
    if (blob.size !== image.bytes || blob.type !== image.contentType) throw new Error("image_download_failed");
    const url = URL.createObjectURL(blob);
    signal.addEventListener("abort", () => URL.revokeObjectURL(url), { once: true });
    const thumb = new Image();
    thumb.alt = "";
    thumb.src = url;
    await thumb.decode();
    signal.throwIfAborted();
    button.prepend(thumb);
    return url;
  }
  button.onclick = async () => {
    button.disabled = true;
    try {
      const url = await (pending ??= download());
      if (signal.aborted) return;
      elements["image-name"].textContent = image.name;
      elements["image-full"].src = url;
      elements["image-preview"].showModal();
    } catch (error) {
      pending = null;
      if (!signal.aborted) elements["image-status"].textContent = imageError(error);
    } finally {
      button.disabled = false;
    }
  };
  // Bound automatic downloads on mobile. Larger files open on demand.
  if (index < 4 && image.bytes <= 1_000_000) {
    pending = download();
    pending.catch(() => { pending = null; });
  }
}

function detailDraftKey(id) {
  return `pomodoist.telegram.task-draft.v1.${id}`;
}
function detailFields() {
  return {
    content: elements["edit-title"].value,
    description: elements["edit-note"].value,
    date: elements["edit-date"].value,
    time: elements["edit-time"].value,
    estimate: elements["edit-estimate"].value,
    priority: Number(elements["edit-priority"].value),
  };
}
function saveDetailDraft() {
  if (editingTask) {
    localStorage.setItem(
      detailDraftKey(editingTask.id),
      JSON.stringify({ task: editingTask, fields: detailFields() }),
    );
  }
}
function fillDetail(task, refresh = false) {
  let draft;
  try {
    draft = JSON.parse(localStorage.getItem(detailDraftKey(task.id)));
  } catch { /* Ignore an unreadable draft. */ }
  editingTask = refresh ? task : draft?.task ?? task;
  const fieldsOf = (item) => ({
    content: item.content,
    description: item.description ?? "",
    date: item.day ?? "",
    time: localTime(scheduleFor(item.dueJson).start),
    estimate: String(item.estimatedFocusIntervals ?? ""),
    priority: item.priority,
  });
  const fields = fieldsOf(task);
  if (draft?.fields && draft.task) {
    const previous = fieldsOf(draft.task);
    for (const key of Object.keys(fields)) {
      if (Object.hasOwn(draft.fields, key) && (!refresh || draft.fields[key] !== previous[key])) {
        fields[key] = draft.fields[key];
      }
    }
  }
  elements["edit-title"].value = fields.content;
  elements["edit-note"].value = fields.description;
  elements["edit-date"].value = fields.date;
  elements["edit-time"].value = fields.time;
  elements["edit-priority"].value = fields.priority;
  elements["edit-estimate"].value = fields.estimate;
  elements["detail-error"].hidden = true;
  const schedule = scheduleFor(task.dueJson);
  updateScheduleHint();
  const deadline = scheduleFor(task.deadlineJson);
  elements["detail-extra"].textContent = [
    focusProgress(task),
    deadline.type === "date"
      ? `${text.deadline}: ${String(deadline.date).slice(0, 10)}`
      : "",
    schedule.recurrence || schedule.recurrenceSeriesId ? text.repeat : "",
  ].filter(Boolean).join(" · ");
  if (refresh && draft) saveDetailDraft();
  void loadImages(task.id);
  updateDetailActions();
}
function updateScheduleHint() {
  const { recurrence } = scheduleFor(editingTask.dueJson);
  const time = elements["edit-time"].value;
  elements["edit-date"].required = Boolean(recurrence || time);
  elements["schedule-hint"].textContent = [
    time ? text.timedHint : "",
    recurrence ? text.recurringHint : "",
  ].filter(Boolean).join(" ");
}
function updateDetailActions() {
  if (!selectedId) return;
  const task = state.task?.id === selectedId ? state.task : null;
  const pending = pendingCommands.some((p) => p.command.taskId === selectedId);
  elements["edit-form"].querySelectorAll("input, textarea, select").forEach(
    (input) => {
      input.disabled = detailBusy || pending || !editingTask;
    },
  );
  elements["complete-task"].textContent = task?.status === "completed"
    ? text.restore
    : text.complete;
  elements["start-focus"].hidden = task?.status === "completed";
  for (
    const id of [
      "complete-task",
      "start-focus",
      "delete-task",
      "confirm-delete",
      "save-task",
    ]
  ) {
    elements[id].disabled = !task || !editingTask || detailBusy || pending ||
      id === "start-focus" && (Boolean(state.focus) || focusPending());
  }
  if (task) {
    elements["detail-meta"].textContent = [
      task.projectId === "inbox" ? text.inbox : task.projectName,
      task.status === "completed" ? text.done : text.open,
      scheduleLabel(task) || text.noDate,
    ].filter(Boolean).join(" · ");
  }
}
function setDetailBusy(value) {
  detailBusy = value;
  elements["edit-form"].querySelectorAll("input, textarea, select").forEach(
    (input) => {
      input.disabled = value;
    },
  );
  elements["save-task"].textContent = value ? text.saving : text.save;
  updateDetailActions();
}
async function saveTask(event) {
  event.preventDefault();
  if (!editingTask) return;
  const task = editingTask;
  let patch;
  try {
    patch = taskPatch(task, detailFields());
  } catch (error) {
    if (!(error instanceof RangeError)) throw error;
    elements["detail-error"].textContent = text.invalidTime;
    elements["detail-error"].hidden = false;
    elements["edit-time"].focus();
    return;
  }
  if (!elements["edit-title"].value.trim()) {
    elements["edit-title"].focus();
    return;
  }
  if (!Object.keys(patch).length) {
    elements["task-dialog"].close();
    return;
  }
  saveDetailDraft();
  setDetailBusy(true);
  try {
    await sendCommand({
      type: "task.update",
      taskId: task.id,
      expectedRevision: task.revision,
      patch,
    });
    if (selectedId === task.id) elements["task-dialog"].close();
  } catch (error) {
    showDetailError(error, task.id);
  } finally {
    if (selectedId === task.id) setDetailBusy(false);
  }
}
function showDetailError(error, id) {
  if (selectedId !== id) {
    showTransient(errorMessage(error));
    return;
  }
  elements["detail-error"].textContent = errorMessage(error);
  elements["detail-error"].hidden = false;
}

function openSettings() {
  elements["account-error"].hidden = true;
  if (!elements["settings-dialog"].open) {
    elements["settings-dialog"].showModal();
  }
  syncBackButton();
}
function goBack() {
  if (elements["image-preview"].open) elements["image-preview"].close();
  else if (elements["settings-dialog"].open) elements["settings-dialog"].close();
  else if (elements["task-dialog"].open) elements["task-dialog"].close();
  else if (adding) elements["day-add"].click();
  else void navigate("today");
}
function syncBackButton() {
  if (
    elements["settings-dialog"].open || elements["task-dialog"].open ||
    view !== "today" || selectedDay || adding
  ) WebApp?.BackButton?.show();
  else WebApp?.BackButton?.hide();
}
function openApp() {
  WebApp.openLink(new URL("/", window.location.href).href, {
    try_instant_view: false,
  });
}
async function beginLink() {
  if (busy || pendingCommands.length) return;
  elements["link-account"].disabled = true;
  elements["link-account"].textContent = text.opening;
  try {
    const result = await api("begin_link");
    WebApp.openLink(result.url, { try_instant_view: false });
  } catch (error) {
    showTransient(errorMessage(error));
  } finally {
    elements["link-account"].disabled = false;
    elements["link-account"].textContent = text.signIn;
  }
}
async function signOut() {
  if (busy || !state.account.linked || !await confirmSignOut()) return;
  if (busy || !state.account.linked) return;
  busy = true;
  elements["sign-out"].textContent = text.signingOut;
  render();
  try {
    const snapshot = await api("unlink_account", {
      view: "today",
      day: dayInZone(Date.now(), timeZone),
      page: 0,
      timeZone,
    });
    await storageRemove(draftKey);
    await storageRemove(draftScheduleKey);
    await storageRemove(pendingKey);
    for (let index = localStorage.length - 1; index >= 0; index--) {
      const key = localStorage.key(index);
      if (key?.startsWith("pomodoist.telegram.task-draft.v1.")) {
        localStorage.removeItem(key);
      }
    }
    window.clearTimeout(draftTimer);
    draftTimer = null;
    elements["task-input"].value = "";
    elements["add-time"].value = "";
    pendingCommands = [];
    lastCompleted = null;
    hideToast();
    if (elements["task-dialog"].open) elements["task-dialog"].close();
    if (elements["settings-dialog"].open) elements["settings-dialog"].close();
    window.clearTimeout(searchTimer);
    elements["search-input"].value = "";
    view = "today";
    selectedDay = null;
    adding = false;
    page = 0;
    selectedId = null;
    editingTask = null;
    loadingRoute = false;
    routeGeneration++;
    serverGeneration++;
    snapshotRequest++;
    acceptSnapshot(snapshot);
    projectState();
  } catch (error) {
    showTransient(errorMessage(error));
  } finally {
    busy = false;
    elements["sign-out"].textContent = text.signOut;
    render();
    syncBackButton();
  }
}
function confirmSignOut() {
  if (typeof WebApp?.showConfirm !== "function") {
    return Promise.resolve(window.confirm(text.signOutConfirm));
  }
  return new Promise((resolve) => {
    try {
      WebApp.showConfirm(text.signOutConfirm, (confirmed) => resolve(Boolean(confirmed)));
    } catch {
      resolve(window.confirm(text.signOutConfirm));
    }
  });
}

function applyText() {
  document.querySelectorAll("[data-text]").forEach((element) => {
    element.textContent = text[element.dataset.text];
  });
  document.querySelectorAll("[data-label]").forEach((element) => {
    element.setAttribute("aria-label", text[element.dataset.label]);
  });
  for (
    const [id, key] of Object.entries({
      "outside-title": "outsideTitle",
      "outside-body": "outsideBody",
      "loading-text": "loading",
      "task-label": "addPlaceholder",
      "add-button": "add",
      "settings-title": "settings",
      "link-account": "signIn",
      "sign-out": "signOut",
      "undo-button": "undo",
      "retry-button": "retry",
    })
  ) elements[id].textContent = text[key];
  elements["open-bot"].textContent = text.openBot.replace(
    "pomodoist_bot",
    botName,
  );
  elements["open-bot"].href = `https://t.me/${botName}?startapp`;
  elements["task-input"].placeholder = text.addPlaceholder;
  elements["search-input"].placeholder = text.search;
  elements["account-button"].setAttribute("aria-label", text.settings);
  elements["close-settings"].setAttribute("aria-label", text.close);
}
function applyTheme() {
  const scheme = WebApp?.colorScheme ??
    (window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light");
  document.documentElement.dataset.theme = scheme;
  document.documentElement.style.colorScheme = scheme;
  const style = getComputedStyle(document.documentElement);
  WebApp?.setHeaderColor?.(style.getPropertyValue("--canvas").trim());
  WebApp?.setBackgroundColor?.(style.getPropertyValue("--canvas").trim());
  if (WebApp?.isVersionAtLeast?.("7.10")) {
    WebApp.setBottomBarColor?.(style.getPropertyValue("--surface").trim());
  }
}
function showUndo() {
  showTransient(text.completed);
  elements["undo-button"].hidden = false;
}
function showTransient(message) {
  window.clearTimeout(toastTimer);
  elements["toast-text"].textContent = message;
  elements["undo-button"].hidden = true;
  // The top-layer dialog needs its own error region; a toast behind it is invisible.
  if (elements["task-dialog"].open) {
    elements["detail-error"].textContent = message;
    elements["detail-error"].hidden = false;
  } else if (elements["settings-dialog"].open) {
    elements["account-error"].textContent = message;
    elements["account-error"].hidden = false;
  } else {
    elements.toast.hidden = false;
    toastTimer = window.setTimeout(hideToast, 8000);
  }
}
function hideToast() {
  elements.toast.hidden = true;
}
function showFatal(error) {
  elements.loading.hidden = true;
  elements.app.hidden = true;
  elements.error.hidden = false;
  elements["error-text"].textContent = errorMessage(error);
}
function errorMessage(error) {
  return ({
    link_conflict: text.linkConflict,
    link_expired: text.linkExpired,
    task_changed: text.changed,
    task_blocked: text.blocked,
    task_not_found: text.notFound,
    recurring_task_requires_app: text.requiresApp,
    task_batch_too_large: text.requiresApp,
    task_has_active_focus: text.activeFocus,
    focus_changed: text.focusChanged,
    focus_already_active: text.focusChanged,
    focus_not_elapsed: text.notElapsed,
    expired_init_data: text.expired,
    invalid_init_data: text.expired,
  })[error?.message] ?? (navigator.onLine ? text.error : text.offline);
}
function haptic(method, value) {
  try {
    WebApp?.HapticFeedback?.[method]?.(value);
  } catch { /* Optional on desktop. */ }
}

async function storageGet(key) {
  const local = localStorage.getItem(key);
  if (local != null) return local;
  // Recover DeviceStorage drafts/outbox in parallel with the initial snapshot.
  if (!WebApp.DeviceStorage) await initialSdk;
  return storageCall("getItem", key);
}

async function storageSet(key, value) {
  localStorage.setItem(key, value);
  storageWrites = storageWrites.then(() => storageCall("setItem", key, value));
  await storageWrites;
}

async function storageRemove(key) {
  localStorage.removeItem(key);
  storageWrites = storageWrites.then(() => storageCall("removeItem", key));
  await storageWrites;
}

function storageCall(method, ...args) {
  const DeviceStorage = WebApp?.DeviceStorage;
  if (typeof DeviceStorage?.[method] !== "function") {
    return Promise.resolve(null);
  }
  return new Promise((resolve) => {
    let settled = false;
    const done = (error, value) => {
      if (settled) return;
      settled = true;
      resolve(error == null ? value ?? null : null);
    };
    try {
      const result = DeviceStorage[method](...args, done);
      if (result?.then) {
        result.then((value) => done(null, value), () => done("error"));
      }
      window.setTimeout(() => done("timeout"), 1500);
    } catch {
      done("error");
    }
  });
}
