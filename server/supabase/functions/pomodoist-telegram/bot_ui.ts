const en = {
  welcome: 'Pomodoist\n\nSend a message to add an Inbox task. Open the Mini App to organize tasks and focus.\n\nReport tomorrow P1 2p',
  open: 'Open Pomodoist', added: 'Added to Inbox.',
  invalid: 'Send a task title of 1–2000 characters.',
  error: 'Could not add the task. Please try again.',
};
const ru: typeof en = {
  welcome: 'Pomodoist\n\nОтправьте сообщение, чтобы добавить задачу во входящие. Управляйте задачами и фокусом в мини-приложении.\n\nОтчёт завтра P1 2п',
  open: 'Открыть Pomodoist', added: 'Задача добавлена во входящие.',
  invalid: 'Отправьте название задачи длиной от 1 до 2000 символов.',
  error: 'Не удалось добавить задачу. Попробуйте ещё раз.',
};
const pt: typeof en = {
  welcome: 'Pomodoist\n\nEnvie uma mensagem para adicionar uma tarefa à caixa de entrada. Abra o Mini App para organizar tarefas e se concentrar.\n\nRelatório amanhã P1 2p',
  open: 'Abrir Pomodoist', added: 'Adicionada à caixa de entrada.',
  invalid: 'Envie um título de tarefa com 1 a 2000 caracteres.',
  error: 'Não foi possível adicionar a tarefa. Tente novamente.',
};
const ja: typeof en = {
  welcome: 'Pomodoist\n\nメッセージを送信すると、受信トレイにタスクを追加できます。ミニアプリを開いてタスクを整理し、集中しましょう。\n\n報告書 明日 P1 2ポ',
  open: 'Pomodoistを開く', added: '受信トレイに追加しました。',
  invalid: '1〜2000文字のタスク名を送信してください。',
  error: 'タスクを追加できませんでした。もう一度お試しください。',
};
const ko: typeof en = {
  welcome: 'Pomodoist\n\n메시지를 보내 받은 편지함에 작업을 추가하세요. 미니 앱을 열어 작업을 정리하고 집중하세요.\n\n보고서 내일 P1 2뽀',
  open: 'Pomodoist 열기', added: '받은 편지함에 추가했습니다.',
  invalid: '1~2000자의 작업 제목을 보내세요.',
  error: '작업을 추가하지 못했습니다. 다시 시도하세요.',
};
const de: typeof en = {
  welcome: 'Pomodoist\n\nSende eine Nachricht, um eine Aufgabe zum Eingang hinzuzufügen. In der Mini App kannst du Aufgaben organisieren und den Fokus starten.\n\nBericht morgen P1 2p',
  open: 'Pomodoist öffnen', added: 'Zum Eingang hinzugefügt.',
  invalid: 'Sende einen Aufgabentitel mit 1–2000 Zeichen.',
  error: 'Aufgabe konnte nicht hinzugefügt werden. Versuche es erneut.',
};
const es: typeof en = {
  welcome: 'Pomodoist\n\nEnvía un mensaje para añadir una tarea a la bandeja de entrada. Abre la miniaplicación para organizar tareas y concentrarte.\n\nInforme mañana P1 2p',
  open: 'Abrir Pomodoist', added: 'Tarea añadida a la bandeja de entrada.',
  invalid: 'Envía un título de entre 1 y 2000 caracteres.',
  error: 'No se pudo añadir la tarea. Vuelve a intentarlo.',
};
const fr: typeof en = {
  welcome: 'Pomodoist\n\nEnvoyez un message pour ajouter une tâche à la boîte de réception. Ouvrez la mini-app pour organiser vos tâches et vous concentrer.\n\nRapport demain P1 2p',
  open: 'Ouvrir Pomodoist', added: 'Tâche ajoutée à la boîte de réception.',
  invalid: 'Envoyez un titre de tâche de 1 à 2000 caractères.',
  error: 'Impossible d’ajouter la tâche. Réessayez.',
};
const zh: typeof en = {
  welcome: 'Pomodoist\n\n发送消息即可将任务添加到收件箱。打开小程序即可管理任务并开始专注。\n\n报告 明天 P1 2番',
  open: '打开 Pomodoist', added: '任务已添加到收件箱。',
  invalid: '请发送 1 至 2000 个字符的任务标题。',
  error: '无法添加任务，请重试。',
};
const ar: typeof en = {
  welcome: 'Pomodoist\n\nأرسل رسالة لإضافة مهمة إلى الوارد. افتح التطبيق المصغر لتنظيم المهام والتركيز.\n\nالتقرير غدا P1 2ب',
  open: 'فتح Pomodoist', added: 'أُضيفت المهمة إلى الوارد.',
  invalid: 'أرسل عنوان مهمة من حرف واحد إلى 2000 حرف.',
  error: 'تعذرت إضافة المهمة. حاول مرة أخرى.',
};
const messages: Record<string, typeof en> = { en, ru, pt, ja, ko, de, es, fr, zh, ar };
export function copy(language: unknown) { const base = String(language ?? '').toLowerCase().split(/[-_]/)[0]; return Object.hasOwn(messages, base) ? messages[base] : en; }
export function launcher(t: typeof en, url: string, text = t.welcome) {
  return { text, reply_markup: { inline_keyboard: [[{ text: t.open, web_app: { url } }]] } };
}
export type Screen = ReturnType<typeof launcher>;
