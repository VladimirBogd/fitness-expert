<template>
  <div class="app">
    <div class="bg-grid"></div>
    <div class="bg-glow"></div>

    <header class="header">
      <div class="header-inner">
        <div class="logo">
          <span class="logo-icon">⚡</span>
          <span class="logo-text">FitExpert<span class="logo-ai">AI</span></span>
        </div>
        <div class="header-tag">На основе CLIPS · Экспертная система</div>
      </div>
    </header>

    <main class="main">
      <section class="hero">
        <h1 class="hero-title">
          Твой личный<br/>
          <span class="hero-accent">фитнес-план</span>
        </h1>
        <p class="hero-sub">Заполни анкету — экспертная система подберёт программу тренировок, питания и восстановления</p>
      </section>

      <div class="card form-card">
        <div class="card-label">Анкета пользователя</div>
        <form @submit.prevent="submit" class="form">
          <div class="form-grid">

            <div class="field">
              <label class="field-label">Возраст</label>
              <div class="input-wrap">
                <span class="input-icon">🎂</span>
                <input v-model="form.age" type="number" min="10" max="100" class="input" placeholder="25" />
                <span class="input-unit">лет</span>
              </div>
            </div>

            <div class="field">
              <label class="field-label">Пол</label>
              <div class="select-wrap">
                <select v-model="form.gender" class="select">
                  <option value="male">👨 Мужской</option>
                  <option value="female">👩 Женский</option>
                </select>
              </div>
            </div>

            <div class="field">
              <label class="field-label">Вес</label>
              <div class="input-wrap">
                <span class="input-icon">⚖️</span>
                <input v-model="form.weight" type="number" step="0.5" min="30" max="300" class="input" placeholder="75" />
                <span class="input-unit">кг</span>
              </div>
            </div>

            <div class="field">
              <label class="field-label">Рост</label>
              <div class="input-wrap">
                <span class="input-icon">📏</span>
                <input v-model="form.height" type="number" min="100" max="250" class="input" placeholder="175" />
                <span class="input-unit">см</span>
              </div>
            </div>

            <div class="field field-wide">
              <label class="field-label">ИМТ (индекс массы тела)</label>
              <div class="bmi-row">
                <div class="input-wrap bmi-input">
                  <span class="input-icon">📊</span>
                  <input v-model="form.bmi" type="number" step="0.1" min="10" max="60" class="input" placeholder="24.0" />
                </div>
                <button type="button" class="bmi-calc-btn" @click="calcBmi">Рассчитать по весу и росту</button>
              </div>
              <div class="bmi-bar">
                <div class="bmi-fill" :style="{ width: bmiPercent + '%', background: bmiColor }"></div>
              </div>
              <div class="field-hint">
                <span :class="bmiClass">{{ bmiLabel }}</span>
                <span class="bmi-value">ИМТ: {{ form.bmi }}</span>
              </div>
            </div>

            <div class="field field-wide">
              <label class="field-label">Цель</label>
              <div class="goal-buttons">
                <button v-for="g in goals" :key="g.value" type="button"
                  class="goal-btn" :class="{ active: form.goal === g.value }"
                  @click="form.goal = g.value">
                  <span class="goal-icon">{{ g.icon }}</span>
                  <span>{{ g.label }}</span>
                </button>
              </div>
            </div>

            <div class="field field-wide">
              <label class="field-label">Уровень подготовки</label>
              <div class="level-buttons">
                <button v-for="l in levels" :key="l.value" type="button"
                  class="level-btn" :class="{ active: form.level === l.value }"
                  @click="form.level = l.value">
                  <span>{{ l.icon }}</span>
                  <span>{{ l.label }}</span>
                  <span class="level-desc">{{ l.desc }}</span>
                </button>
              </div>
            </div>

            <div class="field field-wide">
              <label class="field-label">Где тренируешься?</label>
              <div class="equipment-buttons">
                <button v-for="e in equipmentList" :key="e.value" type="button"
                  class="equip-btn" :class="{ active: form.equipment === e.value }"
                  @click="form.equipment = e.value">
                  <span class="equip-icon">{{ e.icon }}</span>
                  <span class="equip-label">{{ e.label }}</span>
                  <span class="equip-desc">{{ e.desc }}</span>
                </button>
              </div>
            </div>

            <div class="field">
              <label class="field-label">Дней тренировок в неделю</label>
              <div class="days-wrap">
                <button v-for="d in 7" :key="d" type="button"
                  class="day-btn" :class="{ active: form.days >= d }"
                  @click="form.days = d">{{ d }}</button>
              </div>
              <div class="field-hint">Выбрано: {{ form.days }} {{ daysLabel }}</div>
            </div>

            <div class="field">
              <label class="field-label">Длительность тренировки</label>
              <div class="duration-buttons">
                <button v-for="d in durations" :key="d.value" type="button"
                  class="duration-btn" :class="{ active: form.duration === d.value }"
                  @click="form.duration = d.value">{{ d.label }}</button>
              </div>
            </div>

            <div class="field field-wide">
              <label class="field-label">Состояние здоровья</label>
              <div class="select-wrap">
                <select v-model="form.health" class="select">
                  <option value="healthy">✅ Без ограничений</option>
                  <option value="back-problems">🦴 Проблемы со спиной</option>
                  <option value="heart-problems">❤️ Проблемы с сердцем</option>
                  <option value="joint-problems">🦵 Проблемы с суставами</option>
                </select>
              </div>
            </div>

          </div>

          <button type="submit" class="submit-btn" :class="{ loading: isLoading }">
            <span v-if="!isLoading">Получить рекомендации →</span>
            <span v-else class="spinner-wrap"><span class="spinner"></span> Анализирую...</span>
          </button>

          <div v-if="errorMsg" class="error-msg">⚠️ {{ errorMsg }}</div>
        </form>
      </div>

      <transition name="fade-up">
        <div v-if="result" class="results">

          <div class="stats-bar">
            <div class="stat">
              <span class="stat-val">{{ result.recommendations.length }}</span>
              <span class="stat-label">рекомендаций</span>
            </div>
            <div class="stat">
              <span class="stat-val">{{ result.explanation.length }}</span>
              <span class="stat-label">правил сработало</span>
            </div>
            <div class="stat">
              <span class="stat-val">{{ warnings.length }}</span>
              <span class="stat-label">предупреждений</span>
            </div>
          </div>

          <div v-if="warnings.length" class="warnings-block">
            <div class="block-title">⚠️ Важные предупреждения</div>
            <div v-for="w in warnings" :key="w.text" class="warning-item" :class="w.priority">
              <span class="warning-dot"></span>
              <span>{{ w.text }}</span>
            </div>
          </div>

          <div class="recs-grid">
            <div v-for="cat in filledCategories" :key="cat.key"
              class="rec-card">
              <div class="rec-card-header">
                <span class="rec-icon">{{ cat.icon }}</span>
                <span class="rec-title">{{ cat.label }}</span>
                <span class="rec-count">{{ cat.recs.length }}</span>
              </div>
              <div class="rec-list">
                <div v-for="rec in cat.recs" :key="rec.text"
                  class="rec-item" :class="rec.priority">
                  <span class="rec-dot"></span>
                  <p>{{ rec.text }}</p>
                </div>
              </div>
            </div>
          </div>

          <div class="card explanation-card">
            <div class="card-label">🧠 Цепочка логического вывода CLIPS</div>
            <div class="explanation-list">
              <div v-for="(rule, i) in result.explanation" :key="rule.rule" class="explanation-item">
                <div class="exp-index">{{ i + 1 }}</div>
                <div class="exp-content">
                  <div class="exp-rule">{{ rule.rule }}</div>
                  <div class="exp-reason">{{ rule.reason }}</div>
                </div>
              </div>
            </div>
          </div>

        </div>
      </transition>
    </main>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import axios from 'axios'

const form = ref({
  age: 25,
  gender: 'male',
  weight: 75,
  height: 175,
  goal: 'lose-weight',
  level: 'beginner',
  bmi: 24.5,
  days: 3,
  duration: 60,
  equipment: 'gym',
  health: 'healthy'
})

const result = ref(null)
const isLoading = ref(false)
const errorMsg = ref('')

const goals = [
  { value: 'lose-weight', icon: '🔥', label: 'Похудение' },
  { value: 'gain-muscle', icon: '💪', label: 'Набор мышц' },
  { value: 'maintain',    icon: '⚡', label: 'Поддержание' },
]
const levels = [
  { value: 'beginner',     icon: '🌱', label: 'Новичок',    desc: 'до 6 мес.' },
  { value: 'intermediate', icon: '🔥', label: 'Средний',     desc: '6 мес. – 2 года' },
  { value: 'advanced',     icon: '🏆', label: 'Продвинутый', desc: '2+ года' },
]
const equipmentList = [
  { value: 'gym',    icon: '🏋️', label: 'Тренажёрный зал', desc: 'Полный инвентарь' },
  { value: 'home',   icon: '🏠', label: 'Дома',             desc: 'Без инвентаря' },
  { value: 'street', icon: '🌳', label: 'Улица',            desc: 'Воркаут / бег' },
]
const durations = [
  { value: 30, label: '30 мин' },
  { value: 45, label: '45 мин' },
  { value: 60, label: '60 мин' },
  { value: 90, label: '90 мин' },
]
const recCategories = [
  { key: 'workout',    icon: '🏋️', label: 'Тренировки' },
  { key: 'nutrition',  icon: '🥗', label: 'Питание' },
  { key: 'rest',       icon: '😴', label: 'Восстановление' },
  { key: 'stretching', icon: '🧘', label: 'Растяжка' },
  { key: 'progress',   icon: '📈', label: 'Прогрессия' },
]

function calcBmi() {
  const h = form.value.height / 100
  form.value.bmi = parseFloat((form.value.weight / (h * h)).toFixed(1))
}

const bmiLabel = computed(() => {
  const b = parseFloat(form.value.bmi)
  if (b < 17.5) return 'Дефицит веса'
  if (b < 25)   return 'Норма'
  if (b < 30)   return 'Избыточный вес'
  if (b < 35)   return 'Ожирение I'
  return 'Ожирение II–III'
})
const bmiClass = computed(() => {
  const b = parseFloat(form.value.bmi)
  if (b < 17.5 || b >= 30) return 'bmi-bad'
  if (b < 25) return 'bmi-good'
  return 'bmi-warn'
})
const bmiColor = computed(() => {
  const b = parseFloat(form.value.bmi)
  if (b < 17.5 || b >= 30) return '#ff6b6b'
  if (b < 25) return '#6bffb8'
  return '#ffb86b'
})
const bmiPercent = computed(() =>
  Math.min(100, Math.max(0, ((parseFloat(form.value.bmi) - 15) / 25) * 100))
)
const daysLabel = computed(() => {
  const d = form.value.days
  if (d === 1) return 'день'
  if (d < 5) return 'дня'
  return 'дней'
})
const warnings = computed(() =>
  result.value ? result.value.recommendations.filter(r => r.category === 'warning') : []
)
const filledCategories = computed(() => {
  if (!result.value) return []
  return recCategories
    .map(cat => ({ ...cat, recs: result.value.recommendations.filter(r => r.category === cat.key) }))
    .filter(cat => cat.recs.length > 0)
})

async function submit() {
  isLoading.value = true
  result.value = null
  errorMsg.value = ''
  try {
    const response = await axios.post('http://localhost:8000/api/analyze/', form.value)
    result.value = response.data
    setTimeout(() => document.querySelector('.results')?.scrollIntoView({ behavior: 'smooth' }), 100)
  } catch (e) {
    errorMsg.value = 'Ошибка соединения с сервером. Убедись что Django запущен на порту 8000.'
    console.error(e)
  } finally {
    isLoading.value = false
  }
}
</script>

<style>
@import url('https://fonts.googleapis.com/css2?family=Syne:wght@400;600;700;800&family=DM+Sans:wght@300;400;500&display=swap');
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
:root { --bg:#0a0a0f; --surface:#13131a; --surface2:#1c1c26; --border:#2a2a3a; --accent:#7c6bff; --accent2:#ff6b6b; --accent3:#6bffb8; --text:#e8e8f0; --text-muted:#6b6b8a; --radius:16px; }
body { background:var(--bg); color:var(--text); font-family:'DM Sans',sans-serif; min-height:100vh; }
.app { position:relative; min-height:100vh; overflow-x:hidden; }
.bg-grid { position:fixed; inset:0; z-index:0; background-image:linear-gradient(rgba(124,107,255,.04) 1px,transparent 1px),linear-gradient(90deg,rgba(124,107,255,.04) 1px,transparent 1px); background-size:40px 40px; pointer-events:none; }
.bg-glow { position:fixed; top:-200px; left:50%; transform:translateX(-50%); width:800px; height:600px; background:radial-gradient(ellipse,rgba(124,107,255,.12) 0%,transparent 70%); z-index:0; pointer-events:none; }
.header { position:sticky; top:0; z-index:100; backdrop-filter:blur(20px); background:rgba(10,10,15,.8); border-bottom:1px solid var(--border); }
.header-inner { max-width:900px; margin:0 auto; padding:16px 24px; display:flex; align-items:center; justify-content:space-between; }
.logo { display:flex; align-items:center; gap:10px; }
.logo-icon { font-size:22px; }
.logo-text { font-family:'Syne',sans-serif; font-weight:800; font-size:20px; letter-spacing:-0.5px; }
.logo-ai { color:var(--accent); }
.header-tag { font-size:12px; color:var(--text-muted); background:var(--surface2); border:1px solid var(--border); padding:4px 12px; border-radius:20px; }
.main { position:relative; z-index:1; max-width:900px; margin:0 auto; padding:48px 24px 80px; }
.hero { margin-bottom:48px; }
.hero-title { font-family:'Syne',sans-serif; font-size:clamp(40px,6vw,72px); font-weight:800; line-height:1.05; letter-spacing:-2px; margin-bottom:16px; }
.hero-accent { background:linear-gradient(135deg,var(--accent),var(--accent2)); -webkit-background-clip:text; -webkit-text-fill-color:transparent; }
.hero-sub { color:var(--text-muted); font-size:17px; max-width:500px; line-height:1.6; }
.card { background:var(--surface); border:1px solid var(--border); border-radius:var(--radius); padding:32px; }
.card-label { font-family:'Syne',sans-serif; font-size:11px; font-weight:700; letter-spacing:2px; text-transform:uppercase; color:var(--accent); margin-bottom:28px; }
.form-grid { display:grid; grid-template-columns:1fr 1fr; gap:24px; margin-bottom:32px; }
.field { display:flex; flex-direction:column; gap:8px; }
.field-wide { grid-column:1/-1; }
.field-label { font-size:13px; font-weight:500; color:var(--text-muted); letter-spacing:0.3px; }
.field-hint { font-size:12px; color:var(--text-muted); margin-top:4px; display:flex; justify-content:space-between; }
.bmi-good { color:var(--accent3); } .bmi-warn { color:#ffb86b; } .bmi-bad { color:var(--accent2); } .bmi-value { color:var(--text-muted); }
.input-wrap { display:flex; align-items:center; background:var(--surface2); border:1px solid var(--border); border-radius:10px; padding:0 14px; transition:border-color .2s; }
.input-wrap:focus-within { border-color:var(--accent); }
.input-icon { font-size:16px; margin-right:8px; }
.input-unit { font-size:13px; color:var(--text-muted); margin-left:4px; white-space:nowrap; }
.input { flex:1; background:transparent; border:none; outline:none; color:var(--text); font-family:'DM Sans',sans-serif; font-size:15px; padding:12px 0; min-width:0; }
input[type=number]::-webkit-inner-spin-button { opacity:0.3; }
.bmi-row { display:flex; gap:12px; align-items:stretch; }
.bmi-input { flex:1; }
.bmi-calc-btn { background:rgba(124,107,255,.1); border:1px solid rgba(124,107,255,.3); border-radius:10px; color:var(--accent); font-family:'DM Sans',sans-serif; font-size:13px; padding:0 16px; cursor:pointer; white-space:nowrap; transition:all .2s; }
.bmi-calc-btn:hover { background:rgba(124,107,255,.2); }
.bmi-bar { height:4px; background:var(--surface2); border-radius:2px; margin-top:8px; overflow:hidden; }
.bmi-fill { height:100%; border-radius:2px; transition:width .4s,background .4s; }
.select-wrap { background:var(--surface2); border:1px solid var(--border); border-radius:10px; transition:border-color .2s; }
.select-wrap:focus-within { border-color:var(--accent); }
.select { width:100%; background:transparent; border:none; outline:none; color:var(--text); font-family:'DM Sans',sans-serif; font-size:15px; padding:12px 14px; cursor:pointer; appearance:none; background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='8' fill='none'%3E%3Cpath d='M1 1l5 5 5-5' stroke='%236b6b8a' stroke-width='1.5' stroke-linecap='round'/%3E%3C/svg%3E"); background-repeat:no-repeat; background-position:right 14px center; }
.select option { background:#1c1c26; }
.goal-buttons { display:flex; gap:12px; }
.goal-btn { flex:1; display:flex; flex-direction:column; align-items:center; gap:6px; padding:14px 8px; background:var(--surface2); border:1px solid var(--border); border-radius:12px; cursor:pointer; color:var(--text-muted); font-family:'DM Sans',sans-serif; font-size:13px; font-weight:500; transition:all .2s; }
.goal-icon { font-size:22px; }
.goal-btn:hover { border-color:var(--accent); color:var(--text); }
.goal-btn.active { border-color:var(--accent); background:rgba(124,107,255,.1); color:var(--text); box-shadow:0 0 20px rgba(124,107,255,.15); }
.level-buttons { display:flex; gap:12px; }
.level-btn { flex:1; display:flex; flex-direction:column; align-items:center; gap:4px; padding:14px 8px; background:var(--surface2); border:1px solid var(--border); border-radius:12px; cursor:pointer; color:var(--text-muted); font-family:'DM Sans',sans-serif; font-size:13px; font-weight:500; transition:all .2s; }
.level-desc { font-size:10px; color:var(--text-muted); }
.level-btn:hover { border-color:var(--accent3); color:var(--text); }
.level-btn.active { border-color:var(--accent3); background:rgba(107,255,184,.08); color:var(--text); }
.equipment-buttons { display:flex; gap:12px; }
.equip-btn { flex:1; display:flex; flex-direction:column; align-items:center; gap:6px; padding:16px 8px; background:var(--surface2); border:1px solid var(--border); border-radius:12px; cursor:pointer; color:var(--text-muted); font-family:'DM Sans',sans-serif; transition:all .2s; }
.equip-icon { font-size:24px; }
.equip-label { font-size:13px; font-weight:500; color:var(--text); }
.equip-desc { font-size:11px; color:var(--text-muted); }
.equip-btn:hover { border-color:#ffb86b; }
.equip-btn.active { border-color:#ffb86b; background:rgba(255,184,107,.08); }
.days-wrap { display:flex; gap:8px; }
.day-btn { width:40px; height:40px; background:var(--surface2); border:1px solid var(--border); border-radius:8px; cursor:pointer; color:var(--text-muted); font-family:'Syne',sans-serif; font-size:14px; font-weight:700; transition:all .15s; }
.day-btn:hover { border-color:var(--accent); }
.day-btn.active { background:var(--accent); border-color:var(--accent); color:white; }
.duration-buttons { display:flex; gap:8px; }
.duration-btn { flex:1; padding:10px 4px; background:var(--surface2); border:1px solid var(--border); border-radius:8px; cursor:pointer; color:var(--text-muted); font-family:'DM Sans',sans-serif; font-size:13px; font-weight:500; transition:all .15s; }
.duration-btn:hover { border-color:var(--accent); color:var(--text); }
.duration-btn.active { background:var(--accent); border-color:var(--accent); color:white; }
.submit-btn { width:100%; padding:16px; background:linear-gradient(135deg,var(--accent),#9b6bff); border:none; border-radius:12px; color:white; font-family:'Syne',sans-serif; font-size:16px; font-weight:700; letter-spacing:0.5px; cursor:pointer; transition:all .2s; box-shadow:0 4px 24px rgba(124,107,255,.3); }
.submit-btn:hover { transform:translateY(-1px); box-shadow:0 6px 32px rgba(124,107,255,.4); }
.submit-btn:active { transform:translateY(0); }
.submit-btn.loading { opacity:0.8; cursor:not-allowed; }
.spinner-wrap { display:flex; align-items:center; justify-content:center; gap:10px; }
.spinner { width:16px; height:16px; border:2px solid rgba(255,255,255,.3); border-top-color:white; border-radius:50%; animation:spin .7s linear infinite; }
@keyframes spin { to { transform:rotate(360deg); } }
.results { margin-top:48px; display:flex; flex-direction:column; gap:24px; }
.stats-bar { display:flex; gap:16px; }
.stat { flex:1; background:var(--surface); border:1px solid var(--border); border-radius:12px; padding:16px; text-align:center; }
.stat-val { display:block; font-family:'Syne',sans-serif; font-size:32px; font-weight:800; color:var(--accent); }
.stat-label { font-size:12px; color:var(--text-muted); }
.warnings-block { background:rgba(255,107,107,.06); border:1px solid rgba(255,107,107,.3); border-radius:var(--radius); padding:24px; }
.block-title { font-family:'Syne',sans-serif; font-size:14px; font-weight:700; margin-bottom:16px; color:var(--accent2); }
.warning-item { display:flex; gap:12px; align-items:flex-start; padding:10px 0; border-bottom:1px solid rgba(255,107,107,.1); font-size:14px; line-height:1.5; }
.warning-item:last-child { border-bottom:none; }
.warning-dot { width:8px; height:8px; border-radius:50%; background:var(--accent2); flex-shrink:0; margin-top:5px; }
.warning-item.critical .warning-dot { background:#ff3b3b; box-shadow:0 0 8px #ff3b3b; }
.recs-grid { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
.rec-card { background:var(--surface); border:1px solid var(--border); border-radius:var(--radius); padding:24px; transition:border-color .2s; }
.rec-card:hover { border-color:rgba(124,107,255,.4); }
.rec-card-header { display:flex; align-items:center; gap:10px; margin-bottom:16px; padding-bottom:14px; border-bottom:1px solid var(--border); }
.rec-icon { font-size:20px; }
.rec-title { font-family:'Syne',sans-serif; font-size:14px; font-weight:700; flex:1; }
.rec-count { background:rgba(124,107,255,.15); color:var(--accent); font-family:'Syne',sans-serif; font-size:11px; font-weight:700; padding:2px 8px; border-radius:20px; }
.rec-item { display:flex; gap:10px; align-items:flex-start; padding:8px 0; border-bottom:1px solid rgba(255,255,255,.04); font-size:13px; line-height:1.6; color:#c0c0d8; }
.rec-item:last-child { border-bottom:none; }
.rec-dot { width:6px; height:6px; border-radius:50%; background:var(--accent); flex-shrink:0; margin-top:6px; }
.rec-item.high .rec-dot { background:var(--accent3); }
.rec-item.medium .rec-dot { background:#ffb86b; }
.rec-item.low .rec-dot { background:var(--text-muted); }
.explanation-card { }
.explanation-list { display:flex; flex-direction:column; gap:10px; }
.explanation-item { display:flex; gap:14px; align-items:flex-start; padding:12px 16px; background:var(--surface2); border-radius:10px; border:1px solid var(--border); transition:border-color .2s; }
.explanation-item:hover { border-color:var(--accent); }
.exp-index { width:24px; height:24px; background:rgba(124,107,255,.15); border:1px solid rgba(124,107,255,.3); border-radius:6px; display:flex; align-items:center; justify-content:center; font-family:'Syne',sans-serif; font-size:11px; font-weight:700; color:var(--accent); flex-shrink:0; }
.exp-rule { font-family:'Syne',sans-serif; font-size:12px; font-weight:700; color:var(--accent); letter-spacing:0.5px; margin-bottom:3px; }
.exp-reason { font-size:13px; color:var(--text-muted); line-height:1.5; }
.fade-up-enter-active { transition:all .5s cubic-bezier(.16,1,.3,1); }
.fade-up-enter-from { opacity:0; transform:translateY(30px); }
.error-msg { margin-top:16px; padding:12px 16px; background:rgba(255,107,107,.08); border:1px solid rgba(255,107,107,.3); border-radius:10px; color:var(--accent2); font-size:14px; }
@media (max-width:640px) {
  .form-grid { grid-template-columns:1fr; }
  .recs-grid { grid-template-columns:1fr; }
  .goal-buttons,.level-buttons,.equipment-buttons { flex-direction:column; }
  .hero-title { font-size:36px; }
  .stats-bar { flex-direction:column; }
}
</style>