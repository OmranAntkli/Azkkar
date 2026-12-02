const adhkar = Array.isArray(window.ADHKAR) ? window.ADHKAR : [];
const cardsGrid = document.querySelector('#cardsGrid');
const emptyState = document.querySelector('#emptyState');
const searchInput = document.querySelector('#searchInput');
const favoriteCount = document.querySelector('#favoriteCount');
const resultsStatus = document.querySelector('#resultsStatus');
const resetProgress = document.querySelector('#resetProgress');
const themeToggle = document.querySelector('.theme-toggle');
const themeColor = document.querySelector('meta[name="theme-color"]');
const visitCounter = document.querySelector('#visitCounter');
const visitCount = document.querySelector('#visitCount');
const arabicNumber = new Intl.NumberFormat('ar-EG');

let activeCategory = 'all';

function readStorage(key, fallback) {
  try {
    const value = JSON.parse(localStorage.getItem(key));
    return value ?? fallback;
  } catch {
    return fallback;
  }
}

const validIds = new Set(adhkar.map(item => item.id));
let favorites = readStorage('ward-favorites-v2', []).filter(id => validIds.has(id));
let counts = readStorage('ward-counts-v2', {});

function validateData() {
  const ids = adhkar.map(item => item.id);
  const errors = [];
  if (new Set(ids).size !== ids.length) errors.push('توجد معرّفات مكررة في بيانات الأذكار.');
  adhkar.forEach(item => {
    if (!item.id || !item.text || !item.source || !Array.isArray(item.categories)) errors.push(`بيانات ناقصة: ${item.id || 'بلا معرّف'}`);
    if (!Number.isInteger(item.target) || item.target < 1) errors.push(`عدد تكرار غير صالح: ${item.id}`);
  });
  if (errors.length) console.error('أخطاء بيانات وِرد:', errors);
}

function normalizeArabic(value = '') {
  return value
    .normalize('NFKD')
    .replace(/[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]/g, '')
    .replace(/ـ/g, '')
    .replace(/[أإآٱ]/g, 'ا')
    .replace(/ى/g, 'ي')
    .replace(/ؤ/g, 'و')
    .replace(/ئ/g, 'ي')
    .replace(/ة/g, 'ه')
    .replace(/[^\u0621-\u063A\u0641-\u064A0-9\s]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();
}

function categoryName(categories) {
  const labels = {
    morning: 'أذكار الصباح', evening: 'أذكار المساء', sleep: 'أذكار النوم',
    travel: 'أذكار السفر', daily: 'اليوم والليلة', prayer: 'بعد الصلاة', general: 'دعاء جامع'
  };
  if (categories.includes('morning') && categories.includes('evening')) return 'الصباح والمساء';
  return labels[categories[0]] || 'ذكر ودعاء';
}

function formatCount(value) {
  return arabicNumber.format(value);
}

async function updateVisitCounter() {
  if (!visitCounter || !visitCount) return;

  const publishedHost = location.hostname.toLowerCase() === 'omranantkli.github.io';
  let countedInSession = false;
  try {
    countedInSession = sessionStorage.getItem('ward-visit-counted') === '1';
  } catch {
    // The counter still works when session storage is unavailable.
  }

  const action = publishedHost && !countedInSession ? 'hit' : 'get';
  const endpoint = `https://abacus.jasoncameron.dev/${action}/omranantkli.github.io/azkkar-visits`;

  try {
    const response = await fetch(endpoint, {
      cache: 'no-store',
      credentials: 'omit',
      referrerPolicy: 'no-referrer'
    });
    if (!response.ok) throw new Error(`counter request failed: ${response.status}`);

    const data = await response.json();
    const value = Number(data.value);
    if (!Number.isFinite(value) || value < 0) throw new Error('invalid counter value');

    if (action === 'hit') {
      try { sessionStorage.setItem('ward-visit-counted', '1'); } catch { /* no-op */ }
    }

    const formattedValue = formatCount(value);
    visitCount.textContent = formattedValue;
    visitCounter.setAttribute('aria-label', `عدد زيارات موقع وِرد: ${formattedValue}`);
    visitCounter.classList.remove('is-unavailable');
  } catch {
    visitCount.textContent = '—';
    visitCounter.setAttribute('aria-label', 'تعذّر عرض عدد زيارات موقع وِرد حاليًا');
    visitCounter.classList.add('is-unavailable');
  }
}

function progressLabel(item, count) {
  if (count >= item.target) return 'اكتمل الذكر ✓';
  return `التكرار ${formatCount(count)} من ${formatCount(item.target)}`;
}

function textMarkup(text) {
  return text.split(/\n{2,}/).map(paragraph => `<span class="dhikr-paragraph">${paragraph}</span>`).join('');
}

function renderCards() {
  const query = normalizeArabic(searchInput.value);
  const filtered = adhkar.filter(item => {
    const categoryMatch = activeCategory === 'all'
      || (activeCategory === 'favorites' ? favorites.includes(item.id) : item.categories.includes(activeCategory));
    const haystack = normalizeArabic(`${item.title} ${item.text} ${item.source}`);
    return categoryMatch && (!query || haystack.includes(query));
  });

  cardsGrid.innerHTML = filtered.map((item, index) => {
    const count = Math.min(Number(counts[item.id]) || 0, item.target);
    const done = count >= item.target;
    const favorite = favorites.includes(item.id);
    const longClass = item.text.length > 430 ? ' long-card' : '';
    return `<article class="dhikr-card${longClass}" data-id="${item.id}" tabindex="-1" style="animation-delay:${Math.min(index * 35, 210)}ms">
      <div class="card-top">
        <div class="card-heading"><span class="category-label">${categoryName(item.categories)}</span><h3>${item.title}</h3></div>
        <button class="favorite-button ${favorite ? 'active' : ''}" type="button" aria-label="${favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة'}" aria-pressed="${favorite}" title="${favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة'}">${favorite ? '♥' : '♡'}</button>
      </div>
      ${item.instruction ? `<p class="dhikr-instruction"><span aria-hidden="true">◌</span>${item.instruction}</p>` : ''}
      <div class="dhikr-text">${textMarkup(item.text)}</div>
      <p class="dhikr-source"><span>المصدر</span>${item.source}</p>
      <div class="card-footer">
        <button class="counter-button ${done ? 'done' : ''}" type="button" ${done ? 'disabled' : ''} aria-label="${progressLabel(item, count)}">${progressLabel(item, count)}</button>
        <button class="copy-button" type="button">نسخ النص</button>
      </div>
    </article>`;
  }).join('');

  emptyState.hidden = filtered.length > 0;
  favoriteCount.textContent = formatCount(favorites.length);
  resultsStatus.textContent = filtered.length
    ? `يُعرض الآن ${formatCount(filtered.length)} من أصل ${formatCount(adhkar.length)} ذكرًا ودعاءً`
    : 'لم نعثر على ذكر يطابق بحثك.';
}

function saveProgress() {
  localStorage.setItem('ward-counts-v2', JSON.stringify(counts));
}

function announce(message) {
  resultsStatus.textContent = message;
}

async function copyText(value) {
  if (navigator.clipboard && window.isSecureContext) {
    await navigator.clipboard.writeText(value);
    return;
  }
  const textarea = document.createElement('textarea');
  textarea.value = value;
  textarea.setAttribute('readonly', '');
  textarea.style.position = 'fixed';
  textarea.style.opacity = '0';
  document.body.appendChild(textarea);
  textarea.select();
  const copied = document.execCommand('copy');
  textarea.remove();
  if (!copied) throw new Error('copy failed');
}

cardsGrid.addEventListener('click', async event => {
  const card = event.target.closest('.dhikr-card');
  if (!card) return;
  const item = adhkar.find(entry => entry.id === card.dataset.id);
  if (!item) return;

  const favoriteButton = event.target.closest('.favorite-button');
  if (favoriteButton) {
    favorites = favorites.includes(item.id)
      ? favorites.filter(id => id !== item.id)
      : [...favorites, item.id];
    localStorage.setItem('ward-favorites-v2', JSON.stringify(favorites));
    renderCards();
    return;
  }

  const counterButton = event.target.closest('.counter-button');
  if (counterButton && !counterButton.disabled) {
    const nextCount = Math.min((Number(counts[item.id]) || 0) + 1, item.target);
    counts[item.id] = nextCount;
    saveProgress();
    const done = nextCount >= item.target;
    counterButton.textContent = progressLabel(item, nextCount);
    counterButton.setAttribute('aria-label', progressLabel(item, nextCount));
    if (done) {
      counterButton.classList.add('done');
      counterButton.disabled = true;
      announce(`أتممت «${item.title}». تقبّل الله منك.`);
    }
    return;
  }

  const copyButton = event.target.closest('.copy-button');
  if (copyButton) {
    try {
      await copyText(`${item.title}\n\n${item.text}\n\n${item.source}`);
      copyButton.textContent = 'تم النسخ ✓';
      announce(`تم نسخ «${item.title}».`);
      setTimeout(() => { copyButton.textContent = 'نسخ النص'; }, 1600);
    } catch {
      copyButton.textContent = 'تعذّر النسخ';
      announce('تعذّر النسخ في هذا المتصفح.');
    }
  }
});

document.querySelectorAll('.tab').forEach(tab => tab.addEventListener('click', () => {
  document.querySelectorAll('.tab').forEach(button => {
    button.classList.remove('active');
    button.setAttribute('aria-pressed', 'false');
  });
  tab.classList.add('active');
  tab.setAttribute('aria-pressed', 'true');
  activeCategory = tab.dataset.category;
  renderCards();
}));

searchInput.addEventListener('input', renderCards);

function syncThemeControl() {
  const dark = document.body.classList.contains('dark');
  themeToggle.setAttribute('aria-label', dark ? 'تفعيل الوضع النهاري' : 'تفعيل الوضع الليلي');
  themeToggle.setAttribute('aria-pressed', String(dark));
  themeColor.setAttribute('content', dark ? '#0b2823' : '#123c35');
}

const storedTheme = localStorage.getItem('ward-theme');
if (storedTheme === 'dark' || (!storedTheme && matchMedia('(prefers-color-scheme: dark)').matches)) {
  document.body.classList.add('dark');
}
syncThemeControl();

themeToggle.addEventListener('click', () => {
  document.body.classList.toggle('dark');
  localStorage.setItem('ward-theme', document.body.classList.contains('dark') ? 'dark' : 'light');
  syncThemeControl();
});

document.querySelector('#randomDhikr').addEventListener('click', () => {
  activeCategory = 'all';
  searchInput.value = '';
  const allTab = document.querySelector('[data-category="all"]');
  document.querySelectorAll('.tab').forEach(button => {
    button.classList.toggle('active', button === allTab);
    button.setAttribute('aria-pressed', String(button === allTab));
  });
  renderCards();
  requestAnimationFrame(() => {
    const cards = [...document.querySelectorAll('.dhikr-card')];
    const card = cards[Math.floor(Math.random() * cards.length)];
    if (!card) return;
    card.classList.add('spotlight');
    card.scrollIntoView({ behavior: 'smooth', block: 'center' });
    card.focus({ preventScroll: true });
    setTimeout(() => card.classList.remove('spotlight'), 1800);
  });
});

resetProgress.addEventListener('click', () => {
  if (!Object.keys(counts).length) {
    announce('لا يوجد تقدّم محفوظ لتصفيره.');
    return;
  }
  if (window.confirm('هل تريد تصفير جميع عدّادات الورد؟')) {
    counts = {};
    saveProgress();
    renderCards();
    announce('تم تصفير تقدّم الورد.');
  }
});

const backToTop = document.querySelector('.back-to-top');
addEventListener('scroll', () => backToTop.classList.toggle('visible', scrollY > 600), { passive: true });
backToTop.addEventListener('click', () => scrollTo({ top: 0, behavior: 'smooth' }));

validateData();
renderCards();
updateVisitCounter();
