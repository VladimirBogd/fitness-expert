;;; =========================================
;;; ФИТНЕС ЭКСПЕРТНАЯ СИСТЕМА — БАЗА ЗНАНИЙ
;;; Версия 2.0 — расширенная
;;; =========================================

;;; =========================================
;;; ШАБЛОНЫ
;;; =========================================

(deftemplate user
  (slot age       (type INTEGER))   ; возраст
  (slot gender)                     ; male | female
  (slot goal)                       ; lose-weight | gain-muscle | maintain
  (slot level)                      ; beginner | intermediate | advanced
  (slot bmi       (type FLOAT))     ; ИМТ
  (slot weight    (type FLOAT))     ; вес в кг
  (slot height    (type INTEGER))   ; рост в см
  (slot days      (type INTEGER))   ; дней тренировок в неделю
  (slot duration  (type INTEGER))   ; длительность тренировки в минутах
  (slot equipment)                  ; gym | home | street
  (slot health))                    ; healthy | back-problems | heart-problems | joint-problems

(deftemplate recommendation
  (slot category)   ; workout | nutrition | rest | warning | stretching | progress
  (slot text)
  (slot priority))  ; low | medium | high | critical

(deftemplate fired-rule
  (slot name)
  (slot reason))


;;; =========================================
;;; БЛОК 1 — ПРЕДУПРЕЖДЕНИЯ
;;; =========================================

(defrule warning-critical-bmi-high
  (declare (salience 100))
  (user (bmi ?b&:(> ?b 40)))
  =>
  (assert (recommendation
    (category warning)
    (text "ИМТ выше 40 (ожирение III степени) — обязательна консультация врача и диетолога перед любыми нагрузками")
    (priority critical)))
  (assert (fired-rule (name "warning-critical-bmi-high")
    (reason "ИМТ пользователя превышает 40 — ожирение III степени"))))

(defrule warning-high-bmi
  (declare (salience 100))
  (user (bmi ?b&:(and (> ?b 30) (<= ?b 40))))
  =>
  (assert (recommendation
    (category warning)
    (text "ИМТ 30–40 — начинайте только с низкоинтенсивных нагрузок: ходьба, плавание. Исключите прыжки и бег")
    (priority high)))
  (assert (fired-rule (name "warning-high-bmi")
    (reason "ИМТ пользователя в диапазоне 30–40 — ожирение I-II степени"))))

(defrule warning-low-bmi
  (declare (salience 100))
  (user (bmi ?b&:(< ?b 17.5)))
  =>
  (assert (recommendation
    (category warning)
    (text "ИМТ ниже 17.5 — возможна анорексия или истощение. Интенсивные тренировки противопоказаны, нужна консультация врача")
    (priority critical)))
  (assert (fired-rule (name "warning-low-bmi")
    (reason "ИМТ ниже 17.5 — дефицит веса критического уровня"))))

(defrule warning-heart
  (declare (salience 100))
  (user (health heart-problems))
  =>
  (assert (recommendation
    (category warning)
    (text "При сердечно-сосудистых заболеваниях запрещены силовые и высокоинтенсивные нагрузки без разрешения кардиолога. Пульс не выше 100–110 уд/мин")
    (priority critical)))
  (assert (fired-rule (name "warning-heart")
    (reason "У пользователя сердечно-сосудистые заболевания"))))

(defrule warning-back
  (declare (salience 100))
  (user (health back-problems))
  =>
  (assert (recommendation
    (category warning)
    (text "При проблемах со спиной исключены: становая тяга, глубокие приседания со штангой, скручивания, наклоны с весом")
    (priority high)))
  (assert (fired-rule (name "warning-back")
    (reason "У пользователя проблемы с позвоночником"))))

(defrule warning-joints
  (declare (salience 100))
  (user (health joint-problems))
  =>
  (assert (recommendation
    (category warning)
    (text "При проблемах с суставами исключите бег по асфальту и прыжки. Замените плаванием, велотренажёром или эллипсом")
    (priority high)))
  (assert (fired-rule (name "warning-joints")
    (reason "У пользователя проблемы с суставами"))))

(defrule warning-age-senior
  (declare (salience 100))
  (user (age ?a&:(>= ?a 60)))
  =>
  (assert (recommendation
    (category warning)
    (text "Возраст 60+ — перед началом тренировок необходимы ЭКГ, анализ крови и консультация кардиолога")
    (priority high)))
  (assert (fired-rule (name "warning-age-senior")
    (reason "Возраст пользователя 60 лет и более"))))

(defrule warning-too-many-days
  (declare (salience 100))
  (user (days ?d&:(> ?d 6)))
  =>
  (assert (recommendation
    (category warning)
    (text "7 дней тренировок без отдыха ведёт к перетренированности, снижению иммунитета и риску травм. Минимум 1 выходной")
    (priority high)))
  (assert (fired-rule (name "warning-too-many-days")
    (reason "Пользователь планирует тренироваться каждый день без отдыха"))))

(defrule warning-short-duration-gain
  (declare (salience 90))
  (user (duration ?d&:(< ?d 30)) (goal gain-muscle))
  =>
  (assert (recommendation
    (category warning)
    (text "Тренировка менее 30 минут недостаточна для роста мышц. Минимальная эффективная сессия — 45–60 минут")
    (priority medium)))
  (assert (fired-rule (name "warning-short-duration-gain")
    (reason "Длительность тренировки меньше 30 мин при цели набора мышц"))))

(defrule warning-teen-heavy-weights
  (declare (salience 90))
  (user (age ?a&:(< ?a 18)) (goal gain-muscle))
  =>
  (assert (recommendation
    (category warning)
    (text "До 18 лет скелет ещё формируется. Тяжёлые веса могут повредить зоны роста костей. Акцент на технику и умеренные веса")
    (priority high)))
  (assert (fired-rule (name "warning-teen-heavy-weights")
    (reason "Пользователь младше 18 лет хочет набирать мышечную массу"))))

; Блокируем похудение при низком ИМТ
(defrule block-lose-weight-low-bmi
  (declare (salience 95))
  (user (bmi ?b&:(< ?b 18.5)) (goal lose-weight))
  =>
  (assert (recommendation
    (category warning)
    (text "Цель «похудение» при ИМТ ниже 18.5 опасна для здоровья. Дефицит веса уже есть — дальнейшее снижение вызовет потерю мышц, проблемы с гормонами и иммунитетом")
    (priority critical)))
  (assert (fired-rule (name "block-lose-weight-low-bmi")
    (reason "ИМТ ниже 18.5 при цели похудения — противопоказание"))))

; Предлагаем что делать вместо этого
(defrule recommend-gain-instead-low-bmi
  (declare (salience 94))
  (user (bmi ?b&:(< ?b 18.5)) (goal lose-weight))
  =>
  (assert (recommendation
    (category workout)
    (text "При низком ИМТ рекомендуется сменить цель на набор мышечной массы. Лёгкие силовые 3 раза в неделю помогут набрать здоровый вес без жировых отложений")
    (priority critical)))
  (assert (recommendation
    (category nutrition)
    (text "Увеличь калорийность на 300–500 ккал выше нормы. Белок 2г/кг, углеводы 4–5г/кг. Питайся 4–5 раз в день. Без этого тренировки будут разрушать мышцы, а не строить их")
    (priority critical)))
  (assert (fired-rule (name "recommend-gain-instead-low-bmi")
    (reason "Автоматическая смена стратегии: похудение → набор веса при ИМТ < 18.5"))))


;;; =========================================
;;; БЛОК 2 — ТРЕНИРОВКИ (по цели × уровню × инвентарю)
;;; =========================================

;;; --- Похудение в зале ---

(defrule workout-gym-beginner-lose-weight
  (user (level beginner) (goal lose-weight) (equipment gym) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Зал, новичок, похудение: 3 раза/нед. 10 мин разминка на беговой → 3×15 приседания с весом тела → 3×15 жим ногами → 3×12 тяга верхнего блока → 20 мин эллипс. Пульс 120–140")
    (priority high)))
  (assert (fired-rule (name "workout-gym-beginner-lose-weight")
    (reason "Новичок с доступом в зал, цель — похудение"))))

(defrule workout-gym-intermediate-lose-weight
  (user (level intermediate) (goal lose-weight) (equipment gym) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Зал, средний, похудение: 4 раза/нед. Чередуй силовую (3×10–12 базовых) и HIIT (8 раундов 30с/30с). Добавь 10 000 шагов ежедневно")
    (priority high)))
  (assert (fired-rule (name "workout-gym-intermediate-lose-weight")
    (reason "Средний уровень, зал, цель — похудение"))))

(defrule workout-gym-advanced-lose-weight
  (user (level advanced) (goal lose-weight) (equipment gym))
  =>
  (assert (recommendation
    (category workout)
    (text "Зал, продвинутый, похудение: 5 раза/нед. 3 силовые (суперсеты, дропсеты) + 2 кардио-сессии (30 мин LISS или 20 мин HIIT). Дефицит не более 500 ккал")
    (priority high)))
  (assert (fired-rule (name "workout-gym-advanced-lose-weight")
    (reason "Продвинутый уровень, зал, цель — жиросжигание"))))

;;; --- Похудение дома ---

(defrule workout-home-beginner-lose-weight
  (user (level beginner) (goal lose-weight) (equipment home) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Дома, новичок, похудение: 3 раза/нед. Круговая 3 раунда: 15 приседаний → 10 отжиманий с колен → 20 выпадов → 30с планка → 20 прыжков на месте. Отдых 60с между раундами")
    (priority high)))
  (assert (fired-rule (name "workout-home-beginner-lose-weight")
    (reason "Новичок тренируется дома, цель — похудение"))))

(defrule workout-home-intermediate-lose-weight
  (user (level intermediate) (goal lose-weight) (equipment home))
  =>
  (assert (recommendation
    (category workout)
    (text "Дома, средний, похудение: 4 раза/нед. Табата 8 раундов (20с/10с): берпи, прыжки, mountain climbers, скалолаз. + ходьба 40 мин в дни между тренировками")
    (priority high)))
  (assert (fired-rule (name "workout-home-intermediate-lose-weight")
    (reason "Средний уровень, тренировки дома, цель — похудение"))))

;;; --- Похудение на улице ---

(defrule workout-street-beginner-lose-weight
  (user (level beginner) (goal lose-weight) (equipment street) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Улица, новичок, похудение: ходьба 40–50 мин в темпе 5–6 км/ч, 4 раза/нед. Через 2 недели добавляй интервалы: 1 мин бег / 2 мин ходьба")
    (priority high)))
  (assert (fired-rule (name "workout-street-beginner-lose-weight")
    (reason "Новичок тренируется на улице, цель — похудение"))))

(defrule workout-street-intermediate-lose-weight
  (user (level intermediate) (goal lose-weight) (equipment street))
  =>
  (assert (recommendation
    (category workout)
    (text "Улица, средний, похудение: бег 30–40 мин при пульсе 140–160, 3–4 раза/нед. + воркаут на турнике и брусьях 2 раза/нед.")
    (priority high)))
  (assert (fired-rule (name "workout-street-intermediate-lose-weight")
    (reason "Средний уровень, улица, цель — похудение"))))

;;; --- Набор мышц в зале ---

(defrule workout-gym-beginner-gain-muscle
  (user (level beginner) (goal gain-muscle) (equipment gym) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Зал, новичок, мышцы: 3 раза/нед Full Body. Приседания 3×10, жим лёжа 3×10, тяга штанги в наклоне 3×10, жим гантелей стоя 3×10, подтягивания (или тяга верхнего блока) 3×10. Прогрессия: +2.5 кг каждую неделю")
    (priority high)))
  (assert (fired-rule (name "workout-gym-beginner-gain-muscle")
    (reason "Новичок, зал, цель — набор мышечной массы"))))

(defrule workout-gym-intermediate-gain-muscle
  (user (level intermediate) (goal gain-muscle) (equipment gym) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Зал, средний, мышцы: 4 дня, сплит Верх/Низ. Пн/Чт — жим лёжа, тяга верхнего блока, жим плечами, бицепс/трицепс. Вт/Пт — приседания, румынская тяга, выпады, икры. 4×8–10")
    (priority high)))
  (assert (fired-rule (name "workout-gym-intermediate-gain-muscle")
    (reason "Средний уровень, зал, цель — набор мышц, сплит Верх/Низ"))))

(defrule workout-gym-advanced-gain-muscle
  (user (level advanced) (goal gain-muscle) (equipment gym))
  =>
  (assert (recommendation
    (category workout)
    (text "Зал, продвинутый, мышцы: 5 дней, классический сплит. Пн-грудь/трицепс, Вт-спина/бицепс, Ср-ноги, Чт-плечи, Пт-руки/пресс. 4–5×6–12, периодизация по неделям")
    (priority high)))
  (assert (fired-rule (name "workout-gym-advanced-gain-muscle")
    (reason "Продвинутый уровень, зал, 5-дневный сплит"))))

;;; --- Набор мышц дома ---

(defrule workout-home-beginner-gain-muscle
  (user (level beginner) (goal gain-muscle) (equipment home))
  =>
  (assert (recommendation
    (category workout)
    (text "Дома, новичок, мышцы: 3 раза/нед. Отжимания 4×12, приседания с паузой 4×15, обратные отжимания от стула 3×12, планка 3×45с, болгарские выпады 3×10 на каждую ногу")
    (priority high)))
  (assert (fired-rule (name "workout-home-beginner-gain-muscle")
    (reason "Новичок, дома, цель — набор мышц из доступных упражнений"))))

(defrule workout-home-intermediate-gain-muscle
  (user (level intermediate) (goal gain-muscle) (equipment home))
  =>
  (assert (recommendation
    (category workout)
    (text "Дома, средний, мышцы: 4 раза/нед. Отжимания с узкой/широкой постановкой, пистолетики, пайк-отжимания, планки с поднятием ноги. Добавь гантели или резинки для прогрессии")
    (priority high)))
  (assert (fired-rule (name "workout-home-intermediate-gain-muscle")
    (reason "Средний уровень, дома, прогрессия через усложнение упражнений"))))

;;; --- Поддержание ---

(defrule workout-maintain-beginner
  (user (level beginner) (goal maintain))
  =>
  (assert (recommendation
    (category workout)
    (text "Поддержание, новичок: 3 раза/нед. 20 мин кардио + круговая из 6 упражнений на всё тело. Главное — регулярность, а не интенсивность")
    (priority medium)))
  (assert (fired-rule (name "workout-maintain-beginner")
    (reason "Новичок, цель — поддержание активности"))))

(defrule workout-maintain-intermediate
  (user (level intermediate) (goal maintain))
  =>
  (assert (recommendation
    (category workout)
    (text "Поддержание, средний: 3–4 раза/нед. 2 силовые + 1–2 кардио. Разнообразь: каждые 4–6 недель меняй упражнения чтобы не было адаптации")
    (priority medium)))
  (assert (fired-rule (name "workout-maintain-intermediate")
    (reason "Средний уровень, цель — поддержание формы"))))

;;; --- По здоровью ---

(defrule workout-back-safe
  (user (health back-problems) (level beginner))
  =>
  (assert (recommendation
    (category workout)
    (text "Спина, новичок: планка 3×30с, ягодичный мост 3×15, птица-собака 3×10, мёртвый жук 3×10. Всё лёжа и без осевой нагрузки. Плавание — идеальное кардио")
    (priority high)))
  (assert (fired-rule (name "workout-back-safe")
    (reason "Новичок с проблемами спины — только безопасные упражнения"))))

(defrule workout-back-intermediate
  (user (health back-problems) (level intermediate))
  =>
  (assert (recommendation
    (category workout)
    (text "Спина, средний: разрешены тяга горизонтального блока, жим лёжа, жим ногами в тренажёре, гиперэкстензия с умеренным весом. Исключены: становая, приседания со штангой на спине")
    (priority high)))
  (assert (fired-rule (name "workout-back-intermediate")
    (reason "Средний уровень с проблемами спины — модифицированная программа"))))

(defrule workout-heart-safe
  (user (health heart-problems))
  =>
  (assert (recommendation
    (category workout)
    (text "Сердце: только ходьба 20–30 мин, пульс строго до 110 уд/мин. Никаких силовых до разрешения кардиолога. Тренируйся с пульсоксиметром")
    (priority high)))
  (assert (fired-rule (name "workout-heart-safe")
    (reason "Сердечные проблемы — строго ограниченный режим"))))

(defrule workout-joints-safe
  (user (health joint-problems))
  =>
  (assert (recommendation
    (category workout)
    (text "Суставы: плавание, велотренажёр, эллипс — основное кардио. Силовые в неполной амплитуде, избегай ударных нагрузок. Упражнения на укрепление мышц вокруг суставов обязательны")
    (priority high)))
  (assert (fired-rule (name "workout-joints-safe")
    (reason "Проблемы с суставами — безударные альтернативы"))))

;;; --- Комбинированные правила (возраст + ИМТ + цель) ---

(defrule workout-combo-young-overweight-lose
  (user (age ?a&:(and (>= ?a 18) (< ?a 30))) (bmi ?b&:(and (> ?b 25) (<= ?b 30))) (goal lose-weight) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "Молодой возраст + лишний вес: метаболизм высокий, результат придёт быстро. Упор на кардио 4 раза/нед + силовые 2 раза/нед. Реальный результат — минус 1–1.5 кг в месяц")
    (priority high)))
  (assert (fired-rule (name "workout-combo-young-overweight-lose")
    (reason "Молодой пользователь (18–30) с избыточным весом (ИМТ 25–30), цель — похудение"))))

(defrule workout-combo-senior-gain-muscle
  (user (age ?a&:(>= ?a 50)) (goal gain-muscle) (health healthy))
  =>
  (assert (recommendation
    (category workout)
    (text "После 50 лет набор мышц замедляется (саркопения). Нужно 3–4 силовые в неделю, белок 2–2.2г/кг, сон 8 часов. Результат медленнее, но реален при систематичности")
    (priority high)))
  (assert (fired-rule (name "workout-combo-senior-gain-muscle")
    (reason "Пользователь 50+ с целью набора мышечной массы — учёт саркопении"))))

(defrule workout-combo-female-lose-weight-gym
  (user (gender female) (goal lose-weight) (equipment gym) (level beginner))
  =>
  (assert (recommendation
    (category workout)
    (text "Женщина, зал, похудение: не бойся силовых — они ускоряют метаболизм. Приоритет: ягодичный мост, приседания, тяга нижнего блока. Кардио после силовой эффективнее сжигает жир")
    (priority medium)))
  (assert (fired-rule (name "workout-combo-female-lose-weight-gym")
    (reason "Женщина-новичок в зале с целью похудения — развеивание мифов"))))


;;; =========================================
;;; БЛОК 3 — ПИТАНИЕ С РАСЧЁТОМ КАЛОРИЙ
;;; =========================================

(defrule nutrition-calories-lose-weight-male
  (user (gender male) (weight ?w) (goal lose-weight))
  =>
  (bind ?bmr (* 10 ?w))
  (bind ?target (- ?bmr 400))
  (assert (recommendation
    (category nutrition)
    (text (str-cat "Мужчина, похудение: ориентировочный дефицит 400–500 ккал от нормы. Белок: " (integer (* ?w 1.8)) "–" (integer (* ?w 2)) "г/день. Исключи быстрые углеводы вечером"))
    (priority high)))
  (assert (fired-rule (name "nutrition-calories-lose-weight-male")
    (reason "Расчёт питания для мужчины с целью похудения"))))

(defrule nutrition-calories-lose-weight-female
  (user (gender female) (weight ?w) (goal lose-weight))
  =>
  (assert (recommendation
    (category nutrition)
    (text (str-cat "Женщина, похудение: дефицит 300–400 ккал (не больше — риск замедления метаболизма). Белок: " (integer (* ?w 1.6)) "–" (integer (* ?w 1.8)) "г/день. Жиры не ниже 40–50г/день"))
    (priority high)))
  (assert (fired-rule (name "nutrition-calories-lose-weight-female")
    (reason "Расчёт питания для женщины с целью похудения"))))

(defrule nutrition-calories-gain-muscle-male
  (user (gender male) (weight ?w) (goal gain-muscle))
  =>
  (assert (recommendation
    (category nutrition)
    (text (str-cat "Мужчина, набор мышц: профицит 200–300 ккал. Белок: " (integer (* ?w 2)) "–" (integer (* ?w 2.2)) "г/день. Углеводы: " (integer (* ?w 4)) "–" (integer (* ?w 5)) "г/день. Жиры: " (integer (* ?w 1)) "г/день"))
    (priority high)))
  (assert (fired-rule (name "nutrition-calories-gain-muscle-male")
    (reason "Расчёт КБЖУ для мужчины, набор мышечной массы"))))

(defrule nutrition-calories-gain-muscle-female
  (user (gender female) (weight ?w) (goal gain-muscle))
  =>
  (assert (recommendation
    (category nutrition)
    (text (str-cat "Женщина, набор мышц: профицит 150–200 ккал (женщинам нужен меньший профицит). Белок: " (integer (* ?w 1.8)) "–" (integer (* ?w 2)) "г/день"))
    (priority high)))
  (assert (fired-rule (name "nutrition-calories-gain-muscle-female")
    (reason "Расчёт КБЖУ для женщины, набор мышечной массы"))))

(defrule nutrition-water
  (user (weight ?w))
  =>
  (bind ?water (integer (* ?w 33)))
  (assert (recommendation
    (category nutrition)
    (text (str-cat "Норма воды: " ?water "–" (integer (* ?w 35)) " мл/день (33–35 мл на кг). В дни тренировок добавь ещё 500–700 мл"))
    (priority medium)))
  (assert (fired-rule (name "nutrition-water")
    (reason "Расчёт индивидуальной нормы воды по весу пользователя"))))

(defrule nutrition-pre-workout-carbs
  (user (goal gain-muscle) (duration ?d&:(>= ?d 45)))
  =>
  (assert (recommendation
    (category nutrition)
    (text "За 1.5–2 часа до тренировки: 60–80г медленных углеводов (гречка, овсянка, рис) + 25–30г белка. Это заряжает мышцы гликогеном")
    (priority medium)))
  (assert (fired-rule (name "nutrition-pre-workout-carbs")
    (reason "Тренировка 45+ минут на набор мышц — важно питание до"))))

(defrule nutrition-post-workout
  (user (goal gain-muscle))
  =>
  (assert (recommendation
    (category nutrition)
    (text "В течение 30–45 минут после тренировки: 30–40г белка (творог 5%, яйца, куриная грудка или протеин) + 40–60г быстрых углеводов (банан, рис, хлеб)")
    (priority high)))
  (assert (fired-rule (name "nutrition-post-workout")
    (reason "Анаболическое окно после тренировки при наборе мышц"))))

(defrule nutrition-female-specific
  (user (gender female))
  =>
  (assert (recommendation
    (category nutrition)
    (text "Для женщин: следи за железом (норма 18 мг/день), витамином D (600–800 МЕ) и фолатами. Источники железа: красное мясо, шпинат, чечевица, тыквенные семечки")
    (priority low)))
  (assert (fired-rule (name "nutrition-female-specific")
    (reason "Специфические нутриционные потребности женского организма"))))

(defrule nutrition-senior-supplements
  (user (age ?a&:(>= ?a 50)))
  =>
  (assert (recommendation
    (category nutrition)
    (text "После 50 лет: белок 2–2.2г/кг (усвоение снижается), кальций 1200 мг/день, витамин D 800–1000 МЕ, омега-3 2–3г/день для суставов и сердца")
    (priority medium)))
  (assert (fired-rule (name "nutrition-senior-supplements")
    (reason "Возраст 50+ — специфические потребности в нутриентах"))))

(defrule nutrition-maintain-balance
  (user (goal maintain) (weight ?w))
  =>
  (assert (recommendation
    (category nutrition)
    (text (str-cat "Поддержание: питайся на уровне TDEE. Белок: " (integer (* ?w 1.5)) "–" (integer (* ?w 1.8)) "г/день. Пропорции: 40% углеводы / 30% белки / 30% жиры"))
    (priority medium)))
  (assert (fired-rule (name "nutrition-maintain-balance")
    (reason "Цель — поддержание, нужен баланс КБЖУ без дефицита и профицита"))))


;;; =========================================
;;; БЛОК 4 — ВОССТАНОВЛЕНИЕ
;;; =========================================

(defrule rest-beginner
  (user (level beginner))
  =>
  (assert (recommendation
    (category rest)
    (text "Новичок: минимум 48 часов между тренировками одних мышечных групп. 2 полных дня отдыха в неделю. Сон 7–9 часов — в это время выделяется гормон роста")
    (priority high)))
  (assert (fired-rule (name "rest-beginner")
    (reason "Новичок — мышцы и нервная система восстанавливаются медленно"))))

(defrule rest-intermediate
  (user (level intermediate))
  =>
  (assert (recommendation
    (category rest)
    (text "Средний уровень: 24–48 часов между тренировками группы мышц. 1–2 полных дня отдыха. Раз в 4–6 недель делай разгрузочную неделю (50% от рабочих весов)")
    (priority medium)))
  (assert (fired-rule (name "rest-intermediate")
    (reason "Средний уровень — стандартный режим восстановления с периодизацией"))))

(defrule rest-advanced
  (user (level advanced))
  =>
  (assert (recommendation
    (category rest)
    (text "Продвинутый: используй периодизацию — тяжёлая неделя (85–90% от 1ПМ) / средняя (70%) / лёгкая (60%). Раз в 2 месяца — полная разгрузочная неделя")
    (priority medium)))
  (assert (fired-rule (name "rest-advanced")
    (reason "Продвинутый уровень — периодизация для предотвращения плато"))))

(defrule rest-overtraining-risk
  (user (days ?d&:(>= ?d 5)) (level beginner))
  =>
  (assert (recommendation
    (category rest)
    (text "5+ дней при начальном уровне — высокий риск перетренированности. Признаки: раздражительность, падение силы, плохой сон, частые простуды. Начни с 3 дней")
    (priority high)))
  (assert (fired-rule (name "rest-overtraining-risk")
    (reason "Новичок планирует слишком частые тренировки — риск перетренированности"))))

(defrule rest-sleep-muscle-growth
  (user (goal gain-muscle))
  =>
  (assert (recommendation
    (category rest)
    (text "Для роста мышц сон критичен: 80% гормона роста выделяется в первые 2 часа сна. Ложись до 23:00, не менее 8 часов. Хронический недосып сводит тренировки к нулю")
    (priority high)))
  (assert (fired-rule (name "rest-sleep-muscle-growth")
    (reason "Набор мышц — сон является ключевым анаболическим фактором"))))

(defrule rest-active-recovery
  (user (level intermediate))
  =>
  (assert (recommendation
    (category rest)
    (text "В дни отдыха практикуй активное восстановление: лёгкая ходьба 30–40 мин, плавание, йога или растяжка. Ускоряет вывод молочной кислоты и кровоснабжение мышц")
    (priority low)))
  (assert (fired-rule (name "rest-active-recovery")
    (reason "Средний уровень — активное восстановление улучшает прогресс"))))

(defrule rest-long-workout-recovery
  (user (duration ?d&:(>= ?d 90)))
  =>
  (assert (recommendation
    (category rest)
    (text "Тренировка 90+ минут сильно нагружает ЦНС. После таких сессий нужен минимум 48 часов полного отдыха. Контролируй кортизол — длинные тренировки катаболичны")
    (priority medium)))
  (assert (fired-rule (name "rest-long-workout-recovery")
    (reason "Длительность тренировки 90+ минут — повышенная нагрузка на нервную систему"))))


;;; =========================================
;;; БЛОК 5 — РАСТЯЖКА
;;; =========================================

(defrule stretching-warmup-always
  (user)
  =>
  (assert (recommendation
    (category stretching)
    (text "Разминка обязательна всегда: 5–10 мин динамической растяжки или лёгкого кардио. Суставная гимнастика: круговые движения плечами, коленями, тазом")
    (priority high)))
  (assert (fired-rule (name "stretching-warmup-always")
    (reason "Разминка необходима всем для профилактики травм"))))

(defrule stretching-cooldown-always
  (user)
  =>
  (assert (recommendation
    (category stretching)
    (text "Заминка после тренировки: 5–10 мин статической растяжки. Каждую позу удерживай 20–30 секунд. Не тяни до боли — только до лёгкого дискомфорта")
    (priority medium)))
  (assert (fired-rule (name "stretching-cooldown-always")
    (reason "Заминка снижает крепатуру и ускоряет восстановление"))))

(defrule stretching-back-rehab
  (user (health back-problems))
  =>
  (assert (recommendation
    (category stretching)
    (text "Растяжка при проблемах спины: поза ребёнка 30с, колени к груди 30с, кошка-корова 10 повторений, скручивание лёжа 30с каждую сторону. Ежедневно утром")
    (priority high)))
  (assert (fired-rule (name "stretching-back-rehab")
    (reason "Ежедневная растяжка для реабилитации и профилактики болей в спине"))))

(defrule stretching-senior-flexibility
  (user (age ?a&:(>= ?a 50)))
  =>
  (assert (recommendation
    (category stretching)
    (text "После 50 лет гибкость снижается на 30–50%. Ежедневно 15–20 мин растяжки или йоги. Особое внимание: тазобедренные суставы, плечи, грудной отдел позвоночника")
    (priority medium)))
  (assert (fired-rule (name "stretching-senior-flexibility")
    (reason "Возраст 50+ — критически важна работа над гибкостью"))))

(defrule stretching-foam-roller
  (user (level intermediate) (goal gain-muscle))
  =>
  (assert (recommendation
    (category stretching)
    (text "Добавь пенный ролик (foam rolling) после тренировки: 60–90 сек на каждую группу мышц. Разбивает спайки фасции, ускоряет восстановление и улучшает диапазон движений")
    (priority low)))
  (assert (fired-rule (name "stretching-foam-roller")
    (reason "Средний уровень, набор мышц — миофасциальный релиз для прогресса"))))


;;; =========================================
;;; БЛОК 6 — ПРОГРЕССИЯ НАГРУЗКИ
;;; =========================================

(defrule progress-beginner-first-month
  (user (level beginner))
  =>
  (assert (recommendation
    (category progress)
    (text "Первый месяц: не гонись за весами — учи технику. Каждые 1–2 недели добавляй 1 повторение в подходе. Только когда делаешь верхнюю границу (например 12 повт.) — добавляй вес")
    (priority high)))
  (assert (fired-rule (name "progress-beginner-first-month")
    (reason "Новичок — прогрессия через повторения перед увеличением веса"))))

(defrule progress-intermediate-overload
  (user (level intermediate) (goal gain-muscle))
  =>
  (assert (recommendation
    (category progress)
    (text "Принцип прогрессивной перегрузки: каждую неделю увеличивай либо вес (+2.5 кг), либо повторения (+1–2), либо подходы (+1). Без прогрессии мышцы не растут")
    (priority high)))
  (assert (fired-rule (name "progress-intermediate-overload")
    (reason "Средний уровень — без прогрессивной перегрузки нет роста мышц"))))

(defrule progress-advanced-periodization
  (user (level advanced))
  =>
  (assert (recommendation
    (category progress)
    (text "Линейная прогрессия уже не работает. Используй волновую периодизацию: нед.1 — 3×10 (70%), нед.2 — 4×8 (75%), нед.3 — 5×5 (80%), нед.4 — разгрузка 3×12 (60%)")
    (priority high)))
  (assert (fired-rule (name "progress-advanced-periodization")
    (reason "Продвинутый уровень — только периодизация даёт дальнейший прогресс"))))

(defrule progress-plateau-cardio
  (user (goal lose-weight) (level intermediate))
  =>
  (assert (recommendation
    (category progress)
    (text "Если вес встал: поменяй вид кардио (бег → велосипед → плавание), добавь 1 тренировку в неделю или уменьши калории на 100–150 ккал. Тело адаптируется — нужны новые стимулы")
    (priority medium)))
  (assert (fired-rule (name "progress-plateau-cardio")
    (reason "Средний уровень, похудение — стратегия выхода из плато"))))

(defrule progress-equipment-upgrade-home
  (user (equipment home) (level intermediate))
  =>
  (assert (recommendation
    (category progress)
    (text "Дома на среднем уровне: для дальнейшего прогресса нужны гантели (2 пары: лёгкие и тяжёлые), резиновые эспандеры или турник. Без прогрессии нагрузки рост остановится")
    (priority medium)))
  (assert (fired-rule (name "progress-equipment-upgrade-home")
    (reason "Домашние тренировки на среднем уровне требуют оборудования для прогрессии"))))
