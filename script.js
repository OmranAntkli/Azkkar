const adhkar = [
  { id: 1, categories: ['morning', 'evening'], label: 'أذكار الصباح والمساء', text: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ ﴿اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ...﴾', source: 'آية الكرسي — سورة البقرة: ٢٥٥', target: 1 },
  { id: 2, categories: ['morning'], label: 'ذكر الصباح', text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', source: 'رواه مسلم', target: 1 },
  { id: 3, categories: ['evening'], label: 'ذكر المساء', text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.', source: 'رواه مسلم', target: 1 },
  { id: 4, categories: ['morning'], label: 'ذكر الصباح', text: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.', source: 'رواه الترمذي', target: 1 },
  { id: 5, categories: ['evening'], label: 'ذكر المساء', text: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.', source: 'رواه الترمذي', target: 1 },
  { id: 6, categories: ['morning', 'evening'], label: 'سيد الاستغفار', text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ...', source: 'رواه البخاري', target: 1 },
  { id: 7, categories: ['morning', 'evening'], label: 'ذكر الحفظ', text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.', source: 'رواه أبو داود والترمذي', target: 3 },
  { id: 8, categories: ['morning', 'evening'], label: 'ذكر الرضا', text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا.', source: 'رواه أبو داود والترمذي', target: 3 },
  { id: 9, categories: ['travel'], label: 'دعاء السفر', text: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ. اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى...', source: 'رواه مسلم', target: 1 },
  { id: 10, categories: ['travel'], label: 'عند ركوب الدابة', text: 'بِسْمِ اللَّهِ، وَالْحَمْدُ لِلَّهِ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ.', source: 'رواه أبو داود والترمذي', target: 1 },
  { id: 11, categories: ['travel'], label: 'عند الرجوع من السفر', text: 'آيِبُونَ، تَائِبُونَ، عَابِدُونَ، لِرَبِّنَا حَامِدُونَ.', source: 'متفق عليه', target: 1 },
  { id: 12, categories: ['sleep'], label: 'ذكر النوم', text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.', source: 'رواه البخاري', target: 1 },
  { id: 13, categories: ['sleep'], label: 'دعاء قبل النوم', text: 'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ...', source: 'متفق عليه', target: 1 },
  { id: 14, categories: ['sleep'], label: 'تسبيح فاطمة', text: 'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَاللَّهُ أَكْبَرُ.', source: 'متفق عليه — ٣٣، ٣٣، ٣٤ مرة', target: 100 },
  { id: 15, categories: ['general'], label: 'دعاء جامع', text: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً، وَفِي الْآخِرَةِ حَسَنَةً، وَقِنَا عَذَابَ النَّارِ.', source: 'سورة البقرة: ٢٠١', target: 1 },
  { id: 16, categories: ['general'], label: 'دعاء تفريج الهم', text: 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ.', source: 'سورة الأنبياء: ٨٧', target: 1 },
  { id: 17, categories: ['general'], label: 'دعاء الهداية', text: 'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ.', source: 'سورة آل عمران: ٨', target: 1 },
  { id: 18, categories: ['general'], label: 'دعاء العفو', text: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي.', source: 'رواه الترمذي', target: 1 }
];

const cardsGrid = document.querySelector('#cardsGrid');
const emptyState = document.querySelector('#emptyState');
const searchInput = document.querySelector('#searchInput');
const favoriteCount = document.querySelector('#favoriteCount');
let activeCategory = 'all';
let favorites = JSON.parse(localStorage.getItem('ward-favorites') || '[]');
let counts = {};

function renderCards() {
  const query = searchInput.value.trim();
  const filtered = adhkar.filter(item => {
    const categoryMatch = activeCategory === 'all' || (activeCategory === 'favorites' ? favorites.includes(item.id) : item.categories.includes(activeCategory));
    return categoryMatch && (!query || `${item.text} ${item.label} ${item.source}`.includes(query));
  });
  cardsGrid.innerHTML = filtered.map((item, index) => {
    const count = counts[item.id] || 0;
    const done = count >= item.target;
    return `<article class="dhikr-card" data-id="${item.id}" style="animation-delay:${Math.min(index * 45, 250)}ms">
      <div class="card-top"><span class="category-label">${item.label}</span><button class="favorite-button ${favorites.includes(item.id) ? 'active' : ''}" type="button" aria-label="${favorites.includes(item.id) ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة'}" title="المفضلة">${favorites.includes(item.id) ? '♥' : '♡'}</button></div>
      <p class="dhikr-text">${item.text}</p><p class="dhikr-source">${item.source}</p>
      <div class="card-footer"><button class="counter-button ${done ? 'done' : ''}" type="button">${done ? 'تمّ ✓' : `التكرار ${count} / ${item.target}`}</button><button class="copy-button" type="button">نسخ الذكر</button></div>
    </article>`;
  }).join('');
  emptyState.hidden = filtered.length > 0;
  favoriteCount.textContent = favorites.length;
}

cardsGrid.addEventListener('click', async event => {
  const card = event.target.closest('.dhikr-card'); if (!card) return;
  const id = Number(card.dataset.id); const item = adhkar.find(d => d.id === id);
  if (event.target.closest('.favorite-button')) {
    favorites = favorites.includes(id) ? favorites.filter(f => f !== id) : [...favorites, id];
    localStorage.setItem('ward-favorites', JSON.stringify(favorites)); renderCards();
  }
  if (event.target.closest('.counter-button')) { counts[id] = (counts[id] || 0) >= item.target ? 0 : (counts[id] || 0) + 1; renderCards(); }
  if (event.target.closest('.copy-button')) {
    const button = event.target.closest('.copy-button');
    try { await navigator.clipboard.writeText(`${item.text}\n${item.source}`); button.textContent = 'تم النسخ ✓'; setTimeout(() => button.textContent = 'نسخ الذكر', 1600); } catch { button.textContent = 'تعذّر النسخ'; }
  }
});

document.querySelectorAll('.tab').forEach(tab => tab.addEventListener('click', () => {
  document.querySelectorAll('.tab').forEach(t => { t.classList.remove('active'); t.setAttribute('aria-selected', 'false'); });
  tab.classList.add('active'); tab.setAttribute('aria-selected', 'true'); activeCategory = tab.dataset.category; renderCards();
}));
searchInput.addEventListener('input', renderCards);

const themeToggle = document.querySelector('.theme-toggle');
if (localStorage.getItem('ward-theme') === 'dark' || (!localStorage.getItem('ward-theme') && matchMedia('(prefers-color-scheme: dark)').matches)) document.body.classList.add('dark');
themeToggle.addEventListener('click', () => { document.body.classList.toggle('dark'); localStorage.setItem('ward-theme', document.body.classList.contains('dark') ? 'dark' : 'light'); themeToggle.setAttribute('aria-label', document.body.classList.contains('dark') ? 'تفعيل الوضع النهاري' : 'تفعيل الوضع الليلي'); });

document.querySelector('#randomDhikr').addEventListener('click', () => {
  activeCategory = 'all'; searchInput.value = ''; document.querySelector('[data-category="all"]').click(); renderCards();
  setTimeout(() => { const cards = [...document.querySelectorAll('.dhikr-card')]; cards[Math.floor(Math.random() * cards.length)]?.scrollIntoView({ behavior: 'smooth', block: 'center' }); }, 60);
});
const backToTop = document.querySelector('.back-to-top');
addEventListener('scroll', () => backToTop.classList.toggle('visible', scrollY > 600), { passive: true });
backToTop.addEventListener('click', () => scrollTo({ top: 0, behavior: 'smooth' }));
renderCards();
